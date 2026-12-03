# Create Directories

*Ansible › Ad-Hoc Commands*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-create-directories

Advik joined a logistics startup in Hyderabad as its second DevOps engineer. The company ran 12 Ubuntu app servers that planned delivery routes for about 3,000 trucks a night. A new reconciliation service was going live on Thursday, and Advik's job was simple: make sure every server had `/opt/recon/releases`, `/opt/recon/shared` and `/opt/recon/logs`, owned by the `recon` service user.

Advik wrote a quick loop that ran `ssh` and `sudo mkdir -p` against each server. It finished in a minute, the terminal looked clean, and the deploy started at 11:40 PM. On every server the service crashed on start. The folders existed, but root owned them, so `recon` could not write a single log line. Two servers had also timed out during the loop and had no folders at all. Fixing it by hand took 55 minutes while route plans for the morning shift waited. The next day the team lead showed Advik one Ansible command that would have done the whole job correctly, and this lesson is about that command.

![Map of this topic. At the top is a black header node, Create Directories, pointing to a dashed box with six parts. The file module with state=directory. Owner, group and mode, set in the same step. Your first command, one line for many servers. Safe checks with --check, --diff and re-runs. Many directories, using loops and playbooks. And Advik's failed deploy, fixed in two minutes.](../images/ansible-create-directories/1796031516785-990108667.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Creating a Directory with Ansible Means

> 💡 **In one line**
> 
> To create a directory with Ansible you call the `ansible.builtin.file` module with `state=directory`, and it makes sure the path exists as a directory with the owner, group and mode you asked for, changing only what is different.

There is no separate "mkdir module" in Ansible. The **file** module manages paths: directories, empty files, symlinks, permissions and removal. You choose what you want with the `state` option, and `state=directory` is the one for folders.

The big difference from `mkdir` is that you describe the *end state*, not the action. You say "this folder must exist, owned by recon, with mode 0750", and Ansible fixes only what is off.

---

## 2. Your First Ad-Hoc Command

Here is the command Advik's team lead ran from the control node. The inventory has a group called `app` with all 12 servers.

```bash
ansible app -i inventory.ini -b -m ansible.builtin.file \
  -a "path=/opt/recon/logs state=directory owner=recon group=recon mode=0750"
```

*Create /opt/recon/logs on every host in the app group, owned by recon with mode 0750.*

On an Ubuntu 24.04 host the first run prints something like this for each server. The output is trimmed to two hosts, and your IDs will differ.

```plaintext
app01 | CHANGED => {
    "changed": true,
    "gid": 998,
    "group": "recon",
    "mode": "0750",
    "owner": "recon",
    "path": "/opt/recon/logs",
    "size": 4096,
    "state": "directory",
    "uid": 998
}
app02 | CHANGED => {
    "changed": true,
    "gid": 998,
    "group": "recon",
    "mode": "0750",
    "owner": "recon",
    "path": "/opt/recon/logs",
    "size": 4096,
    "state": "directory",
    "uid": 998
}
```

**CHANGED** means Ansible had to do something on that host. The fields show the final state. `/opt/recon` did not exist either, so Ansible created it on the way, just like `mkdir -p`.

Run the exact same command again and every host reports **SUCCESS** with `"changed": false`. This is *idempotence*, and it makes the command safe to repeat.

```plaintext
app01 | SUCCESS => {
    "changed": false,
    "gid": 998,
    "group": "recon",
    "mode": "0750",
    "owner": "recon",
    "path": "/opt/recon/logs",
    "size": 4096,
    "state": "directory",
    "uid": 998
}
```

#### Reading the command piece by piece

![Anatomy of the ad-hoc command in two rows. Top row, left to right: app is the host pattern, -i inventory.ini is the host list, and -b means sudo to root. Bottom row, left to right: -m file picks which module and -a args gives the desired end state, both highlighted in yellow, and the result per host, CHANGED or SUCCESS, sits in a black box.](../images/ansible-create-directories/1796031519382-653186511.png)

*The pattern and inventory choose the hosts. The module and its arguments describe the end state.*

| Part | Meaning | What happens without it |
|---|---|---|
| `app` | Host pattern, a group from the inventory | Ansible does not know which hosts to touch |
| `-i inventory.ini` | Which inventory file to read | Ansible falls back to ansible.cfg or /etc/ansible/hosts |
| `-b` (or `--become`) | Run the module as root through sudo | Creating anything under /opt or /var fails with Permission denied |
| `-m ansible.builtin.file` | The module to run; the full name avoids clashes | The default module is command, which would try to run your arguments as a program |
| `-a "..."` | Module arguments as key=value pairs | The file module fails because path is required |

If your user needs a sudo password, add `-K` (short for `--ask-become-pass`) and Ansible will prompt once for it.

---

## 3. The Options You Will Actually Use

| Option | Example | What it does |
|---|---|---|
| `path` | `path=/opt/recon/logs` | The directory to manage. Required. Aliases are dest and name |
| `state` | `state=directory` | Make sure the path is a directory, creating parents as needed |
| `owner` | `owner=recon` | User that must own it. The user must already exist on the host |
| `group` | `group=recon` | Group that must own it |
| `mode` | `mode=0750` or `mode=u=rwx,g=rx,o=` | Permissions in octal or symbolic form |
| `recurse` | `recurse=true` | Apply owner, group and mode to everything inside as well |

`mode=0750` means the owner can read, write and enter the folder, the group can read and enter, and everyone else gets nothing. That is a good default for application data and logs. Avoid `0777`; it lets any user on the box write there.

#### Fixing ownership of an existing tree

Advik's broken servers already had folders owned by root, with a few files inside. One command fixes the folder and everything under it.

```bash
ansible app -i inventory.ini -b -m ansible.builtin.file \
  -a "path=/opt/recon state=directory owner=recon group=recon recurse=true"
```

*recurse=true changes owner and group on every file and subfolder under /opt/recon.*

> **Note**
> 
> Be careful with `recurse=true` together with `mode`. A mode like 0750 would also be set on plain files inside, making every file executable. For trees that hold files, set only owner and group recursively, or use a symbolic mode such as `u=rwX,g=rX,o=`, where the capital X adds execute only to directories.

---

## 4. What the Module Does on Each Host

Ansible copies the file module to each host as a small Python program, runs it and reads back JSON.

![Decision flow inside the file module from top to bottom. It starts on the host with path=/opt/recon/logs, in a black box. A yellow box looks at the path: is it missing, a folder or a file? Three branches follow. If missing, it creates the directory and its parents. If it is already a folder, it goes straight to compare attributes: owner, group and mode. If a file, it reports FAILED, exists as a file, in a grey box. The create branch also flows into the compare step. Finally it reports back CHANGED or SUCCESS, in a black box.](../images/ansible-create-directories/1796031518194-762430886.png)

*The module checks first and changes only what differs. A regular file at the path is the one case it refuses to fix.*

1. **Look at the path:** is it missing, a directory, or something else?
2. **Create if missing:** make the directory and any missing parents.
3. **Compare attributes:** check owner, group and mode against what you asked for.
4. **Fix only the difference:** a chown, a chmod, or nothing at all.
5. **Report:** `changed` is true if any step did real work.

Two failures come up often. If the `recon` user does not exist yet, the module stops with a clear message. Create the user first, which is its own topic later in this course.

```plaintext
app03 | FAILED! => {
    "changed": false,
    "msg": "chown failed: failed to look up user recon",
    "path": "/opt/recon/logs"
}
```

If a plain file already sits at the path, Ansible will not delete it to make room. It fails with `/opt/recon/logs already exists as a file`, and you decide what to do.

---

## 5. Preview Before You Change Anything

On production servers, look first. `--check` runs the module without making changes, and `--diff` shows what would change.

```bash
ansible app -i inventory.ini -b -m ansible.builtin.file \
  -a "path=/opt/recon/shared state=directory owner=recon group=recon mode=0750" \
  --check --diff
```

For a host where the folder is missing, the output looks like this (trimmed):

```plaintext
--- before
+++ after
@@ -1,4 +1,4 @@
 {
     "path": "/opt/recon/shared",
-    "state": "absent"
+    "state": "directory"
 }

app07 | CHANGED => {
    "changed": true,
    "path": "/opt/recon/shared"
}
```

CHANGED here means "would change". Nothing was created. Hosts that already match report SUCCESS.

---

## 6. Creating Several Directories at Once

An ad-hoc command runs one module call per host, so it creates one path at a time. For three folders you have two honest options.

#### Option 1: a small shell loop around ansible

```bash
#!/usr/bin/env bash
set -euo pipefail
for d in releases shared logs; do
  ansible app -i inventory.ini -b -m ansible.builtin.file \
    -a "path=/opt/recon/$d state=directory owner=recon group=recon mode=0750" "$@"
done
```

*Three ad-hoc runs, one per folder. Extra flags such as --check or --limit pass through, and set -e stops on a failure.*

#### Option 2: a short playbook with a loop

```yaml
---
- name: Prepare recon directories
  hosts: app
  become: true
  tasks:
    - name: Create recon directories
      ansible.builtin.file:
        path: "/opt/recon/{{ item }}"
        state: directory
        owner: recon
        group: recon
        mode: "0750"
      loop:
        - releases
        - shared
        - logs
```

*The same job as a playbook. Notice mode is quoted as a string.*

Rule of thumb: quick one off fixes go ad-hoc. Anything you repeat on every new server goes in a playbook in Git.

---

## 7. Ad-Hoc File Module Compared With Other Ways

|  | ssh + mkdir loop | ansible -m shell -a "mkdir -p ..." | ansible -m ansible.builtin.file |
|---|---|---|---|
| Sets owner and mode | Only if you remember extra commands | Only if you chain chown and chmod | Yes, in the same call |
| Safe to re-run | Mostly, but reports nothing useful | Always reports CHANGED | Yes, reports SUCCESS when nothing changed |
| Unreachable hosts | Easy to miss in scrolling output | Shown as UNREACHABLE | Shown as UNREACHABLE |
| Check mode preview | No | No, shell skips in check mode | Yes, with --check --diff |
| Readable later | Lives in someone's shell history | Hides intent in a shell string | The arguments describe the end state |

This is exactly what went wrong for Advik. The ssh loop did half the job, and nothing in its output said so.

---

## 8. Mistakes Beginners Make and Common Myths

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting `-b` | Permission denied when creating under /opt, /var or /etc | Add -b, and -K if sudo needs a password |
| Leaving out owner and group | The folder belongs to root and the app cannot write to it | Always set owner, group and mode for app folders |
| Writing `mode: 750` unquoted in YAML | YAML reads it as decimal 750, which gives strange permissions | Write "0750" with quotes, or use a symbolic mode |
| Using `state=absent` to tidy a folder | It removes the directory and everything inside it | Double check the path and run with --check first |
| Using recurse=true with mode=0750 | Every file inside becomes executable | Recurse owner and group, or use u=rwX,g=rX,o= |
| Running against `all` by habit | Folders appear on database and bastion hosts too | Target the right group, and use --limit for tests |

#### Myth vs reality

**✅ Pros**

- Reality: state=directory creates missing parent folders on its own, like mkdir -p.
- Reality: re-running is safe; a matching folder is left alone and reported as SUCCESS.
- Reality: ad-hoc commands are fine for one off fixes; playbooks are for repeatable setup.
- Reality: owner, group and mode are set in the same call, so no extra chown or chmod is needed.

**❌ Cons**

- Myth: you must create each parent folder in its own command.
- Myth: running the command twice might wipe or reset the folder.
- Myth: real engineers never use ad-hoc commands.
- Myth: Ansible only creates the folder and permissions need a separate shell step.

---

## 9. Advik's Thursday, Replayed Properly

A week later another service, `billing-sync`, needed the same layout on the same 12 servers. This time Advik did it the Ansible way, and the whole job took under two minutes.

1. **Preview:** pointed the loop script at `/opt/billing-sync` and ran it with `--check --diff`; all 12 hosts said they would change.
2. **Apply:** ran it for real; 11 hosts showed CHANGED and `app09` showed UNREACHABLE.
3. **Fix the straggler:** once app09 was back, ran the same script with `--limit app09`.
4. **Prove it:** ran it once more for all hosts; every line came back SUCCESS.
5. **Verify on the box:** asked each host for owner and mode with `stat`.

```bash
ansible app -i inventory.ini -m ansible.builtin.command \
  -a "stat -c '%U:%G %a %n' /opt/billing-sync/releases /opt/billing-sync/shared /opt/billing-sync/logs"
```

```plaintext
app01 | CHANGED | rc=0 >>
billing-sync:billing-sync 750 /opt/billing-sync/releases
billing-sync:billing-sync 750 /opt/billing-sync/shared
billing-sync:billing-sync 750 /opt/billing-sync/logs
```

*The command module always reports CHANGED because Ansible cannot know whether a command changed anything.*

> 💡 **What changed**
> 
> Advik used the same servers and the same 12 hosts. The difference was describing the end state instead of typing actions, so Ansible could fix only what was wrong and clearly report every host it could not reach.

The deploy went out at 11:40 PM like before. This time the service started on all 12 servers, and the route plans were ready an hour before the morning shift.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you create a directory on 50 servers with Ansible? | file module, state=directory, owner, group, mode, -b, a host pattern |
| Why not just use the shell module with mkdir -p? | Idempotence, real changed status, check mode support, attributes in one call |
| What does recurse=true do? | Applies owner, group and mode to everything under the directory, and the mode risk on files |
| How do you preview the change on production? | --check with --diff, and --limit to try one host first |
| Why quote the mode in YAML? | Unquoted 750 becomes a decimal number; "0750" stays octal |

#### A weak answer and a strong one

> I would SSH to each server and run mkdir, or use the shell module to run mkdir -p.

> I would use the file module with state=directory and set owner, group and mode in the same call, with become. I preview with --check --diff and --limit one host first. It is idempotent, so a second run reports SUCCESS and proves every server matches. If it is part of server setup, I move it into a playbook with a loop. I once replaced an ssh mkdir loop that had left folders owned by root on 12 servers.

---

## 11. Try This Today

You can do this for free with two local VMs, or two free tier Ubuntu instances on AWS.

- **Set up:** install Ansible on your machine with `pipx install ansible-core` and write an inventory with two hosts in a group called `lab`.
- **Create:** run the file module to create `/opt/lab/data/cache` owned by your SSH user with mode 0750, and note the CHANGED result.
- **Re-run:** run the same command and confirm every host reports SUCCESS.
- **Break it:** on one host run `sudo chown root:root /opt/lab/data/cache`, then use `--check --diff` to spot the drift and fix it with one more run.

---

## 12. Key Takeaways

- Use `ansible.builtin.file` with `state=directory`; it also creates missing parent folders.
- Set owner, group and mode in the same call so applications can actually write to the folder.
- Add `-b` for system paths, and preview with `--check --diff` before touching production.
- A second run that shows SUCCESS everywhere is your proof that every server matches.
- Quote modes like "0750" in YAML, and be careful with recurse and state=absent.
- Next up is **Install Packages**, which uses the same ad-hoc pattern to put software like nginx and git on every server with apt, dnf and the package module.
