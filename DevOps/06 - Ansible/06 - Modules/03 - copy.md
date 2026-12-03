# copy

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-copy

Vanya was a DevOps engineer at a bus ticketing company in Jaipur. Thirty app servers ran the booking service, and its settings lived in one file, `application.properties`. The team pushed changes with a small bash loop: `for h in $(cat hosts); do scp application.properties $h:/opt/booking/conf/; done`, followed by a restart on each server. It was quick, and it had always worked.

Two days before a big Diwali sale, the payment gateway moved customers to a new endpoint. Vanya ran the loop late at night. Three servers were in the middle of a disk resize, scp timed out on them, and the error lines scrolled past among 27 successful copies. Those 3 servers kept the old gateway URL. For 2 hours on the first morning of the sale, about 1 in 10 bookings failed at payment, roughly 1,400 tickets in total. Nothing in the loop had said "3 servers did not get the file". After the post mortem, Vanya replaced the loop with Ansible's `copy` module and learned what it actually does on each host.

![Map of this topic. At the top is a black header node, copy, pointing to a dashed box with six parts. src or content, what gets written, highlighted in yellow. owner, group and mode, always quote 0640. backup and validate, for safe config pushes. Checksum compare, why reruns stay ok, highlighted in yellow. copy vs template, picking the right one. And Vanya's sale night, 3 servers missed, in grey.](../images/ansible-copy/1796032558107-415562548.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the copy Module Actually Is

> 💡 **In one line**
> 
> `ansible.builtin.copy` makes sure a file on each managed host has exactly the content you give it, either from a file on the control node or from inline text, with the owner, group and permissions you ask for.

Unlike command and shell, copy describes a *state*: this file, with this content, owned by this user. Ansible compares that state with what is on the host and changes only the difference. Run it twice and the second run reports **ok**. That is the idempotence the last two lessons had to fake with `creates` and `changed_when`.

copy is part of ansible-core. On Windows hosts the equivalent is `ansible.windows.win_copy`. To pull files the other way, from hosts back to the control node, use `fetch`.

---

## 2. How copy Decides What to Do

copy never blindly overwrites. It compares SHA1 checksums of the source and the destination, and only transfers when they differ.

![How the copy module works, top to bottom. A black node: the task reaches the host with src, dest, owner and mode. Next, compare SHA1 checksums of the local file and the destination. A yellow decision: same content? If yes, skip the transfer and fix owner and mode only. If no, upload to a temp file on the host. Then a yellow decision: validate passes? If yes, a black node: atomic move into dest and report changed. If no, a grey node: the task fails and dest is left untouched.](../images/ansible-copy/1796032558861-535197960.png)

*The new file is written to a temp path and moved into place in one step, so readers never see half a file.*

- **Checksum first:** if content already matches, nothing is uploaded. Pushing to 30 servers where 27 are already correct only transfers 3 files.
- **Temp file then move:** the new content lands in a temporary file and is renamed over the old one. An app reading the file sees either the old or the new version, never a half written one.
- **Attributes too:** when you set them, owner, group and mode are checked on every run, even when content matches. A file someone ran `chmod 777` on gets fixed.

---

## 3. Your First copy Tasks

Here is the playbook that replaced Vanya's loop. The file sits in a `files/` folder next to the playbook, and copy looks there automatically, so `src: application.properties` would also work.

```yaml
---
- name: Push booking app config
  hosts: booking
  become: true
  tasks:
    - name: Copy application.properties
      ansible.builtin.copy:
        src: files/application.properties
        dest: /opt/booking/conf/application.properties
        owner: booking
        group: booking
        mode: "0640"
        backup: true
      notify: Restart booking

    - name: Write the feature flag file
      ansible.builtin.copy:
        content: |
          {
            "new_seat_map": true,
            "upi_autopay": false
          }
        dest: /opt/booking/conf/flags.json
        owner: booking
        group: booking
        mode: "0644"
        validate: python3 -m json.tool %s
      notify: Restart booking

  handlers:
    - name: Restart booking
      ansible.builtin.service:
        name: booking
        state: restarted
```

*push-config.yml*

- **src:** a path on the control node. Relative paths are searched in `files/` of the role or playbook.
- **content:** inline text instead of a file. Good for short, fixed files. If it needs variables, use template instead.
- **dest:** the absolute path on the host. For a single file, the parent folder must already exist or the task fails.
- **owner, group, mode:** who owns the file and its permissions. Always set mode explicitly, as a quoted string.
- **backup:** keeps the previous version next to the file with a timestamp, such as `application.properties.12345.2026-11-30@01:12:44~`.
- **notify:** restarts the service through a handler only when the file actually changed.

Running it with `--diff` shows exactly what changed on each host. On Vanya's servers it looked like this; your paths will differ.

```bash
ansible-playbook -i inventory.ini push-config.yml --diff
```

```plaintext
TASK [Copy application.properties] *********************************************
--- before: /opt/booking/conf/application.properties
+++ after: /home/vanya/booking-ops/files/application.properties
@@ -3,4 +3,4 @@
 server.port=8080
 spring.datasource.url=jdbc:postgresql://10.0.4.20:5432/booking
-payment.gateway.url=https://pg-old.example.in/v2/charge
+payment.gateway.url=https://pg.example.in/v3/charge
 payment.timeout.ms=8000

changed: [bk-app-07]
...
PLAY RECAP *********************************************************************
bk-app-07                  : ok=4    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
bk-app-29                  : ok=0    changed=0    unreachable=1    failed=0    skipped=0    rescued=0    ignored=0
```

That last line is what the scp loop never gave Vanya: a clear **unreachable=1** for the one host that did not get the file, at the end of the run where nobody can miss it.

#### Modes: the quoting trap

File modes are octal numbers. YAML reads an unquoted `644` as the decimal number six hundred and forty four, which is `0o1204` in octal. Ansible then sets exactly that.

| You write | Ansible receives | Resulting permissions |
|---|---|---|
| `mode: "0644"` | The string 0644 | `-rw-r--r--`, as intended |
| `mode: 0644` | Octal 644 (leading zero) | `-rw-r--r--`, works but easy to get wrong |
| `mode: 644` | Decimal 644, octal 1204 | `--w----r-T`, almost certainly broken |
| `mode: u=rw,g=r,o=` | A symbolic mode | `-rw-r-----` |
| `mode: preserve` | Keep the source file's mode | Same as the file in `files/` |

The safe habit is to always quote: `mode: "0640"`. ansible-lint's `risky-octal` rule catches the unquoted form. Also note that if you leave mode out, a new file gets the host's umask default, which may be more open than you want for config files holding passwords.

---

## 4. Safer Pushes With validate and backup

`validate` runs a command against the temp file *before* it replaces the real one. `%s` is replaced with the temp file's path, and if the command exits with anything other than 0, the task fails and the live file is untouched. Here is what Vanya saw when a teammate left out a comma in `flags.json`:

```plaintext
TASK [Write the feature flag file] *********************************************
fatal: [bk-app-01]: FAILED! => {"changed": false, "exit_status": 1, "msg": "failed to validate", "stderr": "Expecting ',' delimiter: line 3 column 3 (char 27)\n", "stdout": ""}
```

*Trimmed for width. The live flags.json on the host is still the old, valid one.*

| File type | A validate command that works |
|---|---|
| sudoers drop in | `/usr/sbin/visudo -csf %s` |
| JSON | `python3 -m json.tool %s` |
| sshd_config | `/usr/sbin/sshd -t -f %s` |
| HAProxy config | `haproxy -c -f %s` |

Not every tool can check a single file on its own. An nginx snippet in `conf.d` cannot be tested alone, because `nginx -t` needs the full config. For those, copy the file and run `nginx -t` in the handler before reloading.

> 💡 **ok is information too**
> 
> Once a playbook is idempotent, a run that reports **ok** everywhere is proof that every host matches what is in Git. Running `--check --diff` on a schedule turns copy into a drift detector: any changed line means somebody edited a file by hand.

---

## 5. Directories, remote_src and force

copy can also push whole folders, copy files that already live on the host, and leave existing files alone.

```yaml
---
- name: Directory copies and copies on the host
  hosts: booking
  become: true
  tasks:
    - name: Copy nginx snippets, contents only
      ansible.builtin.copy:
        src: files/nginx-snippets/
        dest: /etc/nginx/snippets/
        owner: root
        group: root
        mode: "0644"
        directory_mode: "0755"

    - name: Keep a known good copy on the host
      ansible.builtin.copy:
        src: /opt/booking/conf/application.properties
        dest: /opt/booking/conf/application.properties.good
        remote_src: true
        mode: preserve

    - name: Place a file only if it is not there yet
      ansible.builtin.copy:
        src: files/local-overrides.properties
        dest: /opt/booking/conf/local-overrides.properties
        owner: booking
        group: booking
        mode: "0640"
        force: false
```

*more-copies.yml*

The trailing slash on a directory `src` works like rsync, and it catches almost everyone once.

![How a directory src behaves, top to bottom. A black node: copy with a directory src and dest /etc/nginx/snippets/. With a trailing slash, a yellow node: src files/nginx-snippets/ copies only the files inside, which gives a black node: /etc/nginx/snippets/gzip.conf, what you usually want. Without a trailing slash, a white node: src files/nginx-snippets copies the folder itself, which gives a grey node: /etc/nginx/snippets/nginx-snippets/gzip.conf.](../images/ansible-copy/1796032559781-247295243.png)

*One character decides whether you get your files or a nested folder.*

- **directory_mode:** permissions for folders that copy creates. Existing folders keep theirs.
- **remote_src: true:** src is a path on the managed host, not the control node. Useful for keeping a known good copy before an upgrade.
- **force: false:** only create the file if it does not exist. Later edits on the host are left alone, which suits per host override files.

> **Note**
> 
> copy compares files one by one, so it gets slow with hundreds of files. For large trees use `ansible.posix.synchronize`, and for build artifacts, download them on the host with `get_url` or `unarchive`.

---

## 6. copy Compared With Its Neighbours

| Module | Direction | Variables inside the file? | Use it for |
|---|---|---|---|
| `copy` | Control node to host, or host to host | No | Fixed files, certificates, small folders |
| `template` | Control node to host | Yes, Jinja2 | Configs that differ per host or environment |
| `fetch` | Host to control node | No | Pulling logs or reports back |
| `synchronize` | Either way, uses rsync | No | Large trees with many files |
| `lineinfile` | Edits a file in place | Yes | Changing one line in a file you do not own |

A good rule: if every host gets the same bytes, use copy. The moment a value differs per host, like a hostname or a port, switch to template. Putting `{{ }}` inside `content` works for one line, but the module's own documentation warns that it gives unpredictable results for anything bigger.

---

## 7. Vanya's Rollout, Done Properly

Here is how Vanya changed the gateway URL the next time, a month later, across all 30 servers.

1. **Change in Git:** edit `files/application.properties` and open a pull request so a teammate reviews the one changed line.
2. **Preview:** run `ansible-playbook push-config.yml --check --diff` and confirm the diff shows one line on all 30 hosts.
3. **Roll out in batches:** add `serial: 10` to the play so 10 servers update and restart at a time.
4. **Read the recap:** every host must show ok or changed. Any **unreachable** host gets fixed and the play is rerun.
5. **Rerun to prove it:** a second run reports changed=0 everywhere, proving all 30 servers match Git.
6. **Roll back if needed:** the `backup: true` copy sits next to each file, and Git has the old version too.

The whole change took 4 minutes. One host was unreachable because of a stopped instance, and the recap said so in red. Vanya started it, reran the play for that one host with `--limit bk-app-29`, and the sale weekend ran without a single payment failure caused by config.

---

## 8. Common Myths

**✅ Pros**

- Reality: copy compares checksums and transfers only files whose content differs.
- Reality: copy also enforces owner, group and mode on every run.
- Reality: with validate, a broken file never replaces the live one.
- Reality: for per host values, template is the right module, not copy with variables.

**❌ Cons**

- Myth: copy uploads every file on every run, so it is slow and noisy.
- Myth: copy only cares about content, not permissions.
- Myth: a typo in a pushed config always breaks the service.
- Myth: copy with content and a few variables is as good as template.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Unquoted `mode: 644` | File gets `--w----r-T` permissions | Always write `mode: "0644"` |
| No mode at all | Secrets files get umask defaults, often world readable | Set mode, owner and group every time |
| Wrong trailing slash on a folder src | Nested folder like snippets/nginx-snippets | End src with / to copy only the contents |
| Restarting the service in a normal task | Service restarts on every run | Use notify and a handler |
| Pushing configs with no validate | A typo goes live and the service fails on restart | Add validate with the tool's check command |
| Copying hundreds of files with copy | Runs take many minutes | Use synchronize or unarchive |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How is copy idempotent? | SHA1 checksum compare, transfer only on difference, attributes enforced every run |
| copy vs template? | copy for identical bytes, template renders Jinja2 for per host values |
| How do you avoid pushing a broken config? | validate with %s runs on the temp file first; backup keeps the old file |
| Why quote the mode? | Unquoted 644 is read as decimal and becomes octal 1204 |
| What does remote_src do? | Treats src as a path on the managed host instead of the control node |

#### A weak answer and a strong one

> copy copies a file from my machine to the servers. I use it to send config files.

> copy compares the SHA1 of the source and the destination, uploads only when they differ, and moves the new file into place atomically, so a rerun reports ok. I always set owner, group and a quoted mode, add validate with the tool's own syntax check and use a handler for restarts. We moved off an scp loop after 3 of 30 servers silently missed a payment URL change, and the recap now shows any unreachable host straight away.

The strong answer covers the mechanism, the safety options and a real failure. An interviewer will likely ask next about template, which the candidate can now contrast cleanly.

---

## 11. Try This Today

About 20 minutes on your laptop with ansible-core, using `hosts: localhost` and `connection: local`. It is free.

- **First copy:** write a task that copies a small file to `/tmp/lab/app.conf` with `mode: "0640"`. Run it twice and compare changed with ok.
- **See the diff:** edit one line of the source file and run with `--check --diff`.
- **The mode trap:** change to `mode: 644` without quotes, run it, and look at `ls -l /tmp/lab`.
- **validate:** write a JSON file with `content` and `validate: python3 -m json.tool %s`, then remove a comma and watch it fail safely.
- **Trailing slash:** copy a folder with and without a trailing slash on src and compare the results.

---

## 12. Key Takeaways

- `ansible.builtin.copy` makes a file on each host match your source exactly, with the owner, group and mode you set.
- It compares SHA1 checksums and writes through a temp file, so reruns report ok and readers never see half a file.
- Always quote modes like `"0640"`; unquoted 644 turns into broken permissions.
- Use `validate`, `backup` and handlers for safe config pushes, and `--check --diff` to find drift.
- Same bytes everywhere means copy; values that differ per host mean template.
- Next up is **file**, which manages the structure around content: directories, symlinks, ownership and removing paths.
