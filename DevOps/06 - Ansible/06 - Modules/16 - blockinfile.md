# blockinfile

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-blockinfile

Charvi was the only platform engineer at a quick commerce startup in Pune, looking after 48 Ubuntu servers that ran the order, payment and search services. To let those services reach each other by name, an old playbook added three lines to `/etc/hosts` on every server. The task was a simple `shell: echo ... >> /etc/hosts`, and it ran every night from a cron job on the control node.

Nobody noticed that every run appended the same three lines again. After 23 nights each server had 69 extra lines. Then the orders database moved from `10.0.4.21` to `10.0.4.25`. Charvi changed the IP in the echo command and ran the playbook. The new line landed at the bottom of the file, while 23 copies of the old line sat above it, so lookups for `orders-db.internal` kept returning the old address first. For 35 minutes the order service tried a database that no longer existed, and about 1,900 orders failed during the evening rush.

The fix was not a cleverer shell command. Charvi needed a way to say "this group of lines belongs to Ansible, keep exactly one copy, and update it in place". That is what the `blockinfile` module does.

![Map of this topic. A black header node named blockinfile points to a dashed box with six parts. Marker lines, how blocks are found, in yellow. Placement, insertafter and insertbefore, in yellow. Your first task, one hosts block. Safe edits, validate, backup and absent. Picking the module, versus lineinfile and template. And interview questions, what they really ask, in grey.](../images/ansible-blockinfile/1796031778133-430942295.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What blockinfile Actually Is

> 💡 **In one line**
> 
> `ansible.builtin.blockinfile` inserts, updates or removes a block of several lines in a text file, wrapped between two marker lines, so Ansible can find that exact block again on every run and keep only one copy of it.

Many config files are mostly owned by the operating system or a package, but you need to add your own small section: a few host entries, a `Match` section in `sshd_config`, some limits in `limits.conf`. Replacing the whole file with a template is too heavy, and editing one line at a time with `lineinfile` gets messy when the lines belong together.

`blockinfile` sits in between. It owns only the lines between its markers and leaves the rest of the file alone. It ships with ansible-core, so no collection install is needed, and it supports check mode and diff mode fully.

> blockinfile does not care what the rest of the file says. It only cares about the lines between its own markers.

---

## 2. How the Markers Work

By default the module writes this pair of lines around your block:

```plaintext
# BEGIN ANSIBLE MANAGED BLOCK
...your lines...
# END ANSIBLE MANAGED BLOCK
```

The default `marker` is `# {mark} ANSIBLE MANAGED BLOCK`. The `{mark}` placeholder is replaced with the value of `marker_begin` (default `BEGIN`) and `marker_end` (default `END`). Every time the task runs, the module reads the file and looks for both marker lines.

![Decision flow of blockinfile from top to bottom. Task runs and reads the whole target file. Search for markers, the BEGIN and END lines, in yellow. It splits into two paths. Markers found: replace the lines between them. No markers: insert at insertafter or at the end of file. Both paths lead to compare with current file, where the same text means no write, in yellow. The final black node is the result, ok or changed.](../images/ansible-blockinfile/1796031779777-83876924.png)

*The markers are the whole trick. Found means replace in place, missing means insert once.*

- **Markers found:** everything between them is replaced with your new block. Nothing is appended.
- **Markers missing:** the block is inserted, by default at the end of the file, together with fresh marker lines.
- **Content identical:** the file is not written at all and the task reports `ok`. That is what makes the task idempotent.

> **Note**
> 
> The marker line is the identity of your block. If you change the marker text later, the module can no longer find the old block and inserts a second one. Pick a marker name once and keep it.

---

## 3. Your First blockinfile Task

Here is the task that replaced Charvi's echo command. It uses a custom marker with a name, so the block is easy to spot in the file and other blocks can live beside it.

```yaml
---
- name: Manage internal host entries
  hosts: app_servers
  become: true
  tasks:
    - name: Add internal service entries
      ansible.builtin.blockinfile:
        path: /etc/hosts
        marker: "# {mark} ANSIBLE MANAGED BLOCK internal-services"
        block: |
          10.0.4.21  orders-db.internal
          10.0.4.30  redis.internal
          10.0.4.41  payments-api.internal
        backup: true
```

*The `|` after `block:` is a YAML literal block, so line breaks are kept exactly.*

Run it with `--diff` to see what changes. The output below is from ansible-core 2.21 against one Ubuntu 24.04 server; your host names will differ.

```bash
ansible-playbook -i inventory.ini hosts.yml --diff --limit app01
```

```plaintext
TASK [Add internal service entries] ********************************************
--- before: /etc/hosts (content)
+++ after: /etc/hosts (content)
@@ -1,2 +1,7 @@
 127.0.0.1 localhost
 10.0.2.15 app01
+# BEGIN ANSIBLE MANAGED BLOCK internal-services
+10.0.4.21  orders-db.internal
+10.0.4.30  redis.internal
+10.0.4.41  payments-api.internal
+# END ANSIBLE MANAGED BLOCK internal-services

changed: [app01]

PLAY RECAP *********************************************************************
app01                      : ok=1    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

Run it a second time and the recap shows `changed=0`, because the block is already there. With `backup: true`, each real change also leaves a timestamped copy next to the file, named like `/etc/hosts.6383.2026-11-30@15:10:59~`.

---

## 4. The Parameters You Will Actually Use

| Parameter | Default | What it does |
|---|---|---|
| path | required | File to edit. Old aliases dest, destfile and name still work |
| block | empty string | The lines to place between the markers. Alias content. Empty means remove the block |
| marker | # {mark} ANSIBLE MANAGED BLOCK | Template for the marker lines. Must contain {mark} |
| marker_begin / marker_end | BEGIN / END | Words that replace {mark} in the two marker lines |
| insertafter | EOF | Regex or EOF. Used only when markers are not found yet |
| insertbefore | none | Regex or BOF. Used only when markers are not found yet |
| state | present | absent removes the block and both markers |
| create | false | Create the file if it does not exist |
| backup | false | Keep a timestamped copy before changing the file |
| validate | none | Command run on a temp copy first. Must contain %s |
| owner, group, mode | unchanged | Set file ownership and permissions, quote modes like "0440" |

Two newer options, `prepend_newline` and `append_newline`, add a blank line before or after the block when it is not at the start or end of the file. They are handy for readability in long config files.

---

## 5. Placing the Block and Managing Several Blocks

#### Putting the block in the right spot

Position matters in some files. Ubuntu's `/etc/security/limits.conf` ends with a `# End of file` comment, so it is neat to insert before it.

```yaml
- name: Raise open file limits for the app user
  ansible.builtin.blockinfile:
    path: /etc/security/limits.conf
    marker: "# {mark} ANSIBLE MANAGED BLOCK app-limits"
    insertbefore: "^# End of file"
    block: |
      app  soft  nofile  65535
      app  hard  nofile  65535
```

Remember the rule: `insertafter` and `insertbefore` only decide where the block goes the first time. Once the markers exist, the block stays where it is and only its content is updated. If an `insertafter` regex matches nothing, the block goes to the end of the file.

#### Several blocks in one file

Two tasks using the same default marker on the same file will fight. Each one overwrites the other's block, and both report `changed` on every run. Give every block its own marker. With a loop, put the loop item into the marker.

```yaml
- name: Add per team sudo rules
  ansible.builtin.blockinfile:
    path: /etc/sudoers.d/teams
    create: true
    mode: "0440"
    marker: "# {mark} ANSIBLE MANAGED BLOCK {{ item.team }}"
    block: "{{ item.rules }}"
    validate: /usr/sbin/visudo -cf %s
  loop:
    - team: payments
      rules: "%payments ALL=(root) NOPASSWD: /usr/bin/systemctl restart payments"
    - team: search
      rules: "%search ALL=(root) NOPASSWD: /usr/bin/systemctl restart opensearch"
```

*One file, two independent blocks, each checked by visudo before it is saved.*

#### Files that do not use # comments

The marker must be a valid comment in the target file. For HTML or XML, change the marker format.

```yaml
- name: Add a banner to the status page
  ansible.builtin.blockinfile:
    path: /var/www/html/index.html
    marker: "<!-- {mark} ANSIBLE MANAGED BLOCK -->"
    insertafter: "<body>"
    block: |
      <p class="banner">Maintenance tonight from 1 AM to 2 AM IST</p>
```

---

## 6. Validate, Back Up and Remove Safely

A broken `sshd_config` can lock you out of a server. The `validate` option protects you: the module writes the new content to a temporary file, runs your command against it, and only replaces the real file when the command exits with 0.

```yaml
- name: Restrict partner SFTP users
  ansible.builtin.blockinfile:
    path: /etc/ssh/sshd_config
    marker: "# {mark} ANSIBLE MANAGED BLOCK sftp-partners"
    insertafter: EOF
    block: |
      Match Group sftp-partners
          ChrootDirectory /srv/sftp/%u
          ForceCommand internal-sftp
          AllowTcpForwarding no
    validate: /usr/sbin/sshd -t -f %s
    backup: true
  notify: Reload sshd
```

*A Match section applies until the end of the file, so it belongs at EOF.*

![Flow of the validate option from top to bottom. New file content is built with the block placed between markers. A temp file is written while the real file is not touched yet. The validate command runs, sshd -t -f on the temp file, in yellow. It splits into two outcomes. Exit code 0: the temp file is moved over the real one. Non zero exit, shown in black: the task fails and the real file is untouched.](../images/ansible-blockinfile/1796031780856-894828154.png)

*validate tests the new file before it replaces the real one.*

The `%s` is required; it becomes the temp file path. The command runs without a shell, so pipes and variables like `$HOME` will not work inside it.

To take a block out, use the same marker with `state: absent`. Both marker lines and everything between them disappear.

```yaml
- name: Remove the old partner block
  ansible.builtin.blockinfile:
    path: /etc/ssh/sshd_config
    marker: "# {mark} ANSIBLE MANAGED BLOCK sftp-legacy"
    state: absent
```

If the file does not exist and `create` is false, the task fails with a clear message. This is from a real run; the path will be yours.

```plaintext
fatal: [app01]: FAILED! => {"changed": false, "msg": "Path /etc/app/limits.conf does not exist !", "rc": 257}
```

---

## 7. blockinfile, lineinfile or template?

| Situation | Best module | Why |
|---|---|---|
| Change one setting such as PermitRootLogin | lineinfile | One line, matched by a regex |
| Add several related lines to a file you do not own | blockinfile | Keeps the group together with one copy |
| You own the whole file and it varies per host | template | Full file from Jinja2, easy to review |
| Static file that is identical everywhere | copy | No logic needed |
| Replace a pattern in many places in a file | replace | Regex across every matching line |

> 💡 **A simple rule**
> 
> If the lines make sense only together, use blockinfile. If you would be happy owning every line of the file, use template. If it is one line, use lineinfile.

---

## 8. Charvi's Incident, Replayed Properly

This is how Charvi cleaned up all 48 servers and made the database move a one line change.

1. **Clean the mess once:** a `lineinfile` task with `state: absent` and `regexp: '\.internal$'` removed every old copy of the duplicated lines.
2. **Add the block:** the `blockinfile` task from section 3 wrote one marked block per server.
3. **Preview first:** `ansible-playbook hosts.yml --check --diff` showed exactly three new lines per host.
4. **Change the IP:** the orders database line became `10.0.4.25` in the playbook.
5. **Roll out:** the next run showed a one line diff, `-10.0.4.21` and `+10.0.4.25`, inside the block.
6. **Verify:** `getent hosts orders-db.internal` on a sample server printed only the new address.

```plaintext
@@ -1,7 +1,7 @@
 127.0.0.1 localhost
 10.0.2.15 app01
 # BEGIN ANSIBLE MANAGED BLOCK internal-services
-10.0.4.21  orders-db.internal
+10.0.4.25  orders-db.internal
 10.0.4.30  redis.internal
 10.0.4.41  payments-api.internal
 # END ANSIBLE MANAGED BLOCK internal-services
```

The whole change took under 4 minutes across 48 servers, and every later nightly run reported `changed=0`.

---

## 9. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: the module finds its own markers, so running it 100 times leaves one block.
- Reality: insertafter only applies the first time; after that the block stays in place.
- Reality: other lines in the file are never touched, only the lines between the markers.
- Reality: with validate, a bad block never reaches the real file.

**❌ Cons**

- Myth: blockinfile appends the block again on every run.
- Myth: changing insertafter moves an existing block.
- Myth: blockinfile rewrites the whole file like template.
- Myth: editing sshd_config with Ansible is too risky to automate.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Renaming the marker later | Old block stays and a second block appears | Keep marker names stable, remove the old one with state absent |
| Same default marker in two tasks | Blocks overwrite each other, changed on every run | Give each block a unique marker |
| Marker without {mark} | BEGIN and END lines look the same, block keeps repeating | Always include {mark} in a custom marker |
| Using # markers in HTML or JSON | File breaks or service fails to parse it | Use the file's own comment syntax, or a template |
| Using blockinfile on a templated file | Next template run wipes the block | Put the lines in the template itself |
| Forgetting create on a new file | Task fails with Path does not exist | Add create: true and set mode |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does blockinfile stay idempotent? | It finds its BEGIN and END markers and replaces content between them, writes nothing if identical |
| blockinfile vs lineinfile? | Several related lines as one unit versus a single line matched by regex |
| What happens if you change the marker? | Old block is orphaned and a new one is inserted, so clean up with state absent |
| How do you edit sshd_config safely? | validate with sshd -t -f %s, backup, a handler to reload, test with --check --diff |
| When would you avoid blockinfile? | When you own the whole file, or the format has no comments, use template |

#### A weak answer and a strong one

> blockinfile is used to add a block of text into a file.

> blockinfile manages a group of lines between BEGIN and END marker lines. On each run it looks for those markers, replaces the content between them, and writes nothing if it already matches, so it is idempotent. I give each block a unique marker, use validate with sshd -t for SSH config, and run with --check --diff first. We used it to replace a shell echo that had duplicated /etc/hosts entries 23 times on 48 servers.

The strong answer explains the marker mechanism, shows safety habits and ends with a real problem the candidate solved.

---

## 11. Try This Today

You need only a laptop with Python. It takes about 15 minutes and touches only a test file.

- **Install:** `python3 -m pip install ansible-core` in a virtual environment, or use WSL on Windows.
- **Create a test file:** `printf '127.0.0.1 localhost\n' > test-hosts`.
- **Write a playbook:** target `localhost` with `connection: local` and a blockinfile task on `{{ playbook_dir }}/test-hosts` using a named marker.
- **Run it twice:** with `--diff`, and confirm the second run shows `changed=0`.
- **Change and remove:** edit one line in the block and run again, then switch to `state: absent` and watch both markers vanish.

---

## 12. Key Takeaways

- blockinfile manages a group of lines between BEGIN and END marker lines and leaves the rest of the file alone.
- The marker is the block's identity, so give each block a unique, stable marker that contains {mark}.
- insertafter and insertbefore decide placement only the first time the block is added.
- Use validate, backup and --check --diff for risky files like sshd_config and sudoers.
- Prefer lineinfile for one line and template when you own the whole file.
- Next up is **replace**, which changes every match of a regex across a file, perfect for bulk edits that are not tied to one line or one block.
