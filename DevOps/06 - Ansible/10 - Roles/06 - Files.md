# Files

*Ansible › Roles*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-files

Samar was the only DevOps engineer at a cold chain logistics company in Pune. Forty eight warehouse servers each ran a small PostgreSQL database that tracked freezer temperatures and truck loads, and a nightly script backed each one up to a 200 GB backup disk. Samar had written an Ansible role called `pgbackup` to install that script, and for eight months it worked perfectly from Samar's MacBook.

Then the company moved all Ansible runs to a shared Jenkins agent so every change would be logged. The first night, the role failed on all 48 hosts at its very first task with `Could not find or access '/Users/samar/ops/scripts/pg_backup.sh'`. The task pointed at a folder that only existed on Samar's laptop. The old script stayed in place, and the old script had a retention bug that the new one fixed. By the third night, backup disks on 11 servers were 100% full and backups had quietly stopped. Cleaning up took six hours. The fix was a folder every role already has, called `files`.

![Map of this topic. A black header node says Files and points to six parts. What files/ holds, static content copied as is. How Ansible finds it, the search path. Copying it right, mode, validate and folders. files or templates, the one question. Samar's role at work, 48 warehouse servers. And interview questions, what they really ask.](../images/ansible-files/1796032089497-250203784.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the files Directory Holds

> 💡 **In one line**
> 
> The `files` directory of a role holds static content, such as scripts, config snippets, certificates and small binaries, that the role's tasks send to managed nodes byte for byte, with no Jinja2 rendering, by naming the file without any path.

You met `templates` in the previous topic. `files` sits right next to it in every role, and `ansible-galaxy role init` creates both folders for you. The difference is simple. A template is rendered first, so `{{ variables }}` get replaced. A file in `files` is copied exactly as it is, every byte the same on every host.

```plaintext
roles/pgbackup/
  defaults/main.yml
  files/
    pg_backup.sh
    container_health.sh
    sudoers-pgbackup
    sql/
      vacuum_report.sql
      table_sizes.sql
  handlers/main.yml
  tasks/main.yml
  templates/
    pgbackup.env.j2
```

*The pgbackup role after Samar's fix. Everything the role ships lives inside the role.*

Because the file travels with the role, the role works the same from a laptop, a Jenkins agent, AWX or a teammate's machine. Nothing outside the role folder needs to exist.

---

## 2. How Ansible Finds a File

When a task inside a role uses a bare name like `src: pg_backup.sh`, Ansible does not look in your current folder. It walks a fixed search path on the controller and uses the first match.

![Search path for src: pg_backup.sh, shown in black at the top. Row one, left to right: 1, roles/pgbackup/files/, the normal home, in yellow. 2, roles/pgbackup/, the role root. 3, tasks/files/ inside the role. Row two continues: 4, roles/pgbackup/tasks/, next to main.yml. 5, the playbook's files/ folder outside the role. 6, the playbook folder itself, the last place checked. If the file is still not found, a grey node says the task fails and lists every path it searched.](../images/ansible-files/1796032090360-215917289.png)

*The role's own files/ folder is checked first. The playbook folders come last.*

You can see the exact order when a file is missing. This is ansible-core 2.21 on the Jenkins agent, trimmed for width; your paths will differ.

```plaintext
TASK [pgbackup : Copy backup script] *******************************************
[ERROR]: Task failed: Unexpected AnsibleActionFail error: Could not find or access 'pg_backup.sh'
Searched in:
	/var/lib/jenkins/workspace/infra/roles/pgbackup/files/pg_backup.sh
	/var/lib/jenkins/workspace/infra/roles/pgbackup/pg_backup.sh
	/var/lib/jenkins/workspace/infra/roles/pgbackup/tasks/files/pg_backup.sh
	/var/lib/jenkins/workspace/infra/roles/pgbackup/tasks/pg_backup.sh
	/var/lib/jenkins/workspace/infra/files/pg_backup.sh
	/var/lib/jenkins/workspace/infra/pg_backup.sh on the Ansible Controller.
```

That list is the fastest debugging tool you have. If the file name is misspelt, or the file sits in `template/` instead of `files/`, the list shows you exactly where Ansible looked. An absolute path like Samar's `/Users/samar/...` skips the search completely, which is why it only ever worked on one machine.

---

## 3. Modules That Read From files/

`copy` is the most common, but several modules and plugins use the same search path.

| Module or plugin | What it does with the file | Typical use |
|---|---|---|
| `ansible.builtin.copy` | Sends the file or folder to the node unchanged | Scripts, static configs, certificates |
| `ansible.builtin.script` | Uploads the script, runs it on the node, then removes it | One off checks or setup scripts |
| `ansible.builtin.unarchive` | Uploads a local archive and extracts it on the node | A small tarball of tools |
| `lookup('ansible.builtin.file', ...)` | Reads the file's text on the controller into a variable | A public key passed to another module |
| `ansible.builtin.template` | Uses `templates/`, not `files/` | Anything with variables |

> **Note**
> 
> The search happens on the controller. If the file already exists on the managed node and you want to copy it from one remote path to another, set `remote_src: true` and Ansible skips the controller search.

---

## 4. Copying Files the Right Way

Here is the task file from Samar's fixed role. Every `src` is a bare name, so Ansible finds it in `roles/pgbackup/files/`.

```yaml
- name: Create backup tool folder
  ansible.builtin.file:
    path: /opt/pgbackup
    state: directory
    owner: postgres
    group: postgres
    mode: "0750"

- name: Copy backup script
  ansible.builtin.copy:
    src: pg_backup.sh
    dest: /opt/pgbackup/pg_backup.sh
    owner: postgres
    group: postgres
    mode: "0750"

- name: Copy container health check
  ansible.builtin.copy:
    src: container_health.sh
    dest: /usr/local/bin/container_health.sh
    owner: root
    group: root
    mode: "0755"

- name: Copy SQL report queries
  ansible.builtin.copy:
    src: sql/
    dest: /opt/pgbackup/sql/
    owner: postgres
    group: postgres
    mode: "0640"
    directory_mode: "0750"

- name: Allow postgres to mount the backup disk
  ansible.builtin.copy:
    src: sudoers-pgbackup
    dest: /etc/sudoers.d/pgbackup
    owner: root
    group: root
    mode: "0440"
    validate: /usr/sbin/visudo -cf %s
```

*roles/pgbackup/tasks/main.yml*

- **mode:** always set it, quoted, with a leading zero. If you leave it out, a new file gets the node's default umask and a script may not be executable.
- **src: sql/:** the trailing slash copies the *contents* of the folder. Without it, `src: sql` copies the folder itself, giving `/opt/pgbackup/sql/sql/`.
- **directory_mode:** permissions for folders created during a recursive copy. `mode` covers the files.
- **validate:** runs a check on the uploaded temp file before it replaces the real one. `%s` is the temp path. A broken sudoers file can lock everyone out of sudo, so this line matters.

The backup script itself is plain bash. It belongs in `files` because nothing in it changes per host; the database name comes from an environment file rendered by a template.

```bash
#!/usr/bin/env bash
set -euo pipefail

backup_dir="/backup/pg"
keep_days="${PGBACKUP_KEEP_DAYS:-7}"
stamp="$(date +%Y%m%d-%H%M)"

mkdir -p "$backup_dir"
pg_dump --format=custom --file="$backup_dir/${PGDATABASE}-${stamp}.dump" "$PGDATABASE"
find "$backup_dir" -name '*.dump' -mtime +"$keep_days" -delete
df -h /backup | tail -1
```

*roles/pgbackup/files/pg_backup.sh. The find line is the retention fix the old script was missing.*

Run the role against two warehouse servers with `--diff` to see what changes.

```bash
ansible-playbook -i inventory.ini site.yml --limit wh-pune-01,wh-pune-02 --diff
```

On Ubuntu 24.04 nodes where only wh-pune-01 had the old script, the output looks like this (other tasks trimmed); your host names will differ.

```plaintext
TASK [pgbackup : Copy backup script] *******************************************
--- before: /opt/pgbackup/pg_backup.sh
+++ after: /var/lib/jenkins/workspace/infra/roles/pgbackup/files/pg_backup.sh
@@ -7,4 +7,5 @@
 
 mkdir -p "$backup_dir"
 pg_dump --format=custom --file="$backup_dir/${PGDATABASE}-${stamp}.dump" "$PGDATABASE"
+find "$backup_dir" -name '*.dump' -mtime +"$keep_days" -delete
 df -h /backup | tail -1

changed: [wh-pune-01]
ok: [wh-pune-02]

PLAY RECAP *********************************************************************
wh-pune-01                 : ok=6    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
wh-pune-02                 : ok=6    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

wh-pune-02 reported `ok` because its script was already identical. That is not luck. It is how `copy` works inside.

![How the copy module decides, in two rows. Row one, left to right: find src using the search path on the controller. Compare checksums of the local file and the remote file, in yellow. If they are the same, report ok and stop here. If they are different, row two runs: upload the file to a temp file on the managed node. Run validate, for example visudo -cf %s, in yellow. Move the file into place and report changed, in black.](../images/ansible-files/1796032091140-324910300.png)

*copy compares checksums first, so a second run with no changes transfers nothing.*

---

## 5. files or templates: The One Question

Ask one question: does any part of this content change per host, group or environment? If yes, it is a template. If no, it is a file.

|  | files/ with copy | templates/ with template |
|---|---|---|
| Rendering | None, bytes copied as is | Jinja2 runs first, variables replaced |
| Same on every host? | Yes, always | Can differ per host |
| Binary content | Fine, such as a .tar.gz or .jar | Not suitable |
| Text with `{{ }}` that is not Jinja | Safe, copied untouched | Breaks with a syntax error |
| Typical extension | The real name, like pg_backup.sh | Usually ends in .j2 |

That fourth row bit Samar on the same week. The container health script uses Docker's own Go template syntax, and someone had moved it into `templates/`.

```plaintext
status=$(docker inspect --format '{{.State.Health.Status}}' "$1")
```

*One line from container_health.sh. The double braces belong to Docker, not to Ansible.*

```plaintext
TASK [pgbackup : Copy health check script] *************************************
[ERROR]: Task failed: Syntax error in template: unexpected '.'
fatal: [wh-pune-01]: FAILED! => {"changed": false, "msg": "Task failed: Syntax error in template: unexpected '.'"}
```

Jinja2 tried to read `{{.State.Health.Status}}` as an Ansible variable and failed. The same thing happens with Prometheus alert rules that use `{{ $labels.instance }}` and Helm style snippets. Static text that happens to contain braces belongs in `files`.

> 💡 **A simple habit**
> 
> If you ever feel the urge to add one small variable to a file in `files`, stop and move it to `templates` with a .j2 name. If a file in `templates` has no Ansible variables at all, move it back to `files`. Each folder then tells the next engineer exactly what to expect.

---

## 6. Samar's Role, Fixed Properly

Here is how Samar cleaned up the role in one afternoon, and how the next nightly run went.

1. **Pull everything in:** moved `pg_backup.sh`, `container_health.sh`, the sudoers rule and the SQL folder from the laptop into `roles/pgbackup/files/` and committed them to Git.
2. **Remove absolute paths:** replaced every `src: /Users/samar/...` with a bare file name.
3. **Sort files from templates:** moved the health script back to `files`, and kept only `pgbackup.env.j2` in `templates` because it holds the database name.
4. **Lock down permissions:** added `owner`, `group` and a quoted `mode` to every copy task, plus `validate` on the sudoers file.
5. **Dry run from Jenkins:** ran `--check --diff` on the agent itself, so any missing file would show up before a real run.
6. **Roll out:** the real run changed the script on all 48 servers in under four minutes, and the next night every backup disk stayed under 60%.

---

## 7. Common Myths

**✅ Pros**

- Reality: Ansible checks the role's files/ folder first, then a few fallbacks, and lists every path when it fails.
- Reality: copy compares checksums and skips identical files, so repeat runs stay fast and report ok.
- Reality: files/ is the right home for any static text, even text that contains double braces.
- Reality: files/ can hold small binaries, but large artifacts belong in an artifact store fetched with get_url.

**❌ Cons**

- Myth: a bare src name is resolved from whatever folder you run the command in.
- Myth: copy uploads every file again on every run.
- Myth: if a file contains {{ }} it must go in templates.
- Myth: files/ is a good place for 2 GB application builds.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Absolute src paths to a laptop folder | The role fails on every other machine | Put the file in files/ and use a bare name |
| No mode on scripts | The script lands without execute permission | Always set a quoted mode like "0755" |
| Static text with {{ }} in templates/ | Jinja2 syntax error at run time | Keep it in files/ and use copy |
| Forgetting the trailing slash rule | You get sql/sql/ on the node | Use src: sql/ to copy contents only |
| No validate on sudoers or sshd files | One typo can lock out sudo or SSH | Add validate with visudo -cf %s or sshd -t -f %s |

---

## 9. Interview Questions on This Topic

Roles questions often include a quick check on how files and templates differ.

| Question | What a strong answer includes |
|---|---|
| What goes in a role's files directory? | Static content copied as is, referenced by bare name from copy, script or unarchive |
| How does Ansible find src: app.sh in a role? | Role files/ first, then role and tasks fallbacks, then the playbook folder |
| files or templates for a config? | Templates only if something varies; files for identical content |
| Why does a repeat copy report ok? | Checksums match, so nothing is uploaded |
| How do you copy a sudoers file safely? | mode 0440 plus validate: visudo -cf %s on the temp file |

#### A weak answer and a strong one

> The files folder is where you keep files that Ansible copies to servers.

> files holds static content that a role ships unchanged. Tasks reference it by bare name and Ansible resolves it from the role's files directory first, so the role works from any controller. I use templates only when something varies per host, and I keep text with Docker or Prometheus braces in files so Jinja2 never touches it. Copy compares checksums, so repeat runs report ok, and for sudoers I add mode 0440 and validate with visudo. We once broke 48 backup hosts with an absolute laptop path, and moving the script into files fixed it for good.

The strong answer explains resolution, the files versus templates rule, idempotency and safety, then ends with a real story the interviewer can dig into.

---

## 10. Try This Today

Everything here runs free on your own machine or a free tier VM in about 20 minutes.

- **Create a role:** run `ansible-galaxy role init demo` inside a `roles` folder.
- **Add a file:** put a two line script with a Docker style `{{.Names}}` string into `roles/demo/files/hello.sh`.
- **Copy it:** write a copy task with `src: hello.sh`, a `dest` under `/tmp` and `mode: "0755"`, then run it against a VM or WSL with `--diff`.
- **Break it on purpose:** rename the file and run again. Read the *Searched in* list. Then move the script into `templates/` with the template module and read the Jinja2 error.
- **Prove idempotency:** fix everything, run twice and confirm the second run reports `ok`.

---

## 11. Key Takeaways

- A role's files directory holds static content that is copied byte for byte, with no Jinja2 rendering.
- Use bare names in src; Ansible checks the role's files folder first, then a few fallbacks, and lists every path when it fails.
- Never point src at an absolute path on your laptop; the role must carry everything it ships.
- Choose templates only when content varies; text with Docker or Prometheus braces stays in files.
- Always set owner, group and a quoted mode, and add validate for sudoers and sshd files.
- Next up is **Meta**, which covers the meta/main.yml file where a role describes itself, its supported platforms and the roles it depends on.
