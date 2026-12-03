# shell

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-shell

Samar ran infrastructure for a direct to consumer skincare brand in Hyderabad. The shop had about 1.8 lakh orders in a PostgreSQL database, and an Ansible playbook took a backup every night at 1 AM. The key task was one line: `ansible.builtin.shell: pg_dump -h 10.0.2.15 -U backup shop | gzip > /backups/postgres/shop-$(date +%F).sql.gz`. Every morning the AWX job was green, and Samar never thought about it.

Then a security audit rotated the database passwords, and nobody updated the backup user's `.pgpass` file. From that night pg_dump failed on login, but gzip happily compressed the empty input and exited with 0. The pipe returned gzip's exit code, so Ansible reported **changed** and green for 11 nights in a row. On day 12 a bad migration deleted 3,200 orders. Samar opened the latest backup and found a 20 byte file. The restore came from a backup 12 days old, and the team spent 9 hours rebuilding orders from payment gateway exports. The shell module had done exactly what it was told. Samar had just never learned what that meant.

![Map of this topic. At the top is a black header node, shell, pointing to a dashed box with six parts. Runs through /bin/sh, so pipes, redirects, globs and double ampersand work, highlighted in yellow. Ad hoc one liners with -m shell -a. pipefail and bash, the silent pipe trap, highlighted in yellow. quote every variable, to stop shell injection. command or shell, picking the safer one. And Samar's empty backups, 11 nights of 20 bytes, in grey.](../images/ansible-shell/1796032358751-423990533.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the shell Module Actually Is

> 💡 **In one line**
> 
> `ansible.builtin.shell` hands your whole command string to `/bin/sh -c` on each managed host, so pipes, redirects, globs, variables and `&&` all work, and it returns the exit code and output just like `command`.

Under the hood, shell and command are the same Python code. The only difference is a flag that says "run this through a shell". That one flag gives you the full power of the shell, and with it every shell trap: silent pipes, word splitting and injection.

shell is part of ansible-core, so it is always available. On Windows hosts use `ansible.windows.win_shell`, which runs PowerShell by default. Like command, shell describes an action, not a state, so it reports **changed** every time it runs unless you tell it otherwise.

---

## 2. How shell Runs on the Host

The module is copied to the host and run with the host's Python, exactly like command. Instead of splitting your string into words, it passes the whole string to a shell, and the shell does the parsing.

![How the shell module runs, in two rows. First row, left to right: a black node, the task string with a pipe and a redirect. Then the module on the host, the same code as command. Then a yellow node, /bin/sh -c gets the whole string. Second row: a yellow node, the shell expands globs, variables and pipes. Then the exit code is returned, which is the last command in the pipe. Then a black node, the result goes back to Ansible with rc, stdout and stderr.](../images/ansible-shell/1796032359426-67419005.png)

*The shell decides the exit code. By default that is the exit code of the last command in a pipe.*

- **The shell:** is `/bin/sh` unless you set `executable`. On Ubuntu and Debian that is dash, on RHEL and Amazon Linux it is bash running in sh mode.
- **Non interactive:** your `.bashrc` and login profile are not read, so PATH changes made there do not apply. Use the `environment` task keyword instead.
- **Exit code:** a pipe returns the exit code of its last command. That is how Samar's broken pg_dump turned into a green run.

---

## 3. Ad Hoc One Liners

For quick questions across many servers, shell is the natural ad hoc tool, because real investigation needs pipes. You must name the module with `-m`, since the default is command.

```bash
ansible app -m ansible.builtin.shell -a 'du -sh /var/log/* 2>/dev/null | sort -h | tail -3' --limit app-01
ansible db -m shell -a 'ps aux | grep -c [p]ostgres'
```

*Single quotes on the outside stop your own laptop's shell from expanding `*` and `|` before Ansible sees them.*

On an Ubuntu 24.04 app server the first command prints something like this; your sizes will differ.

```plaintext
app-01 | CHANGED | rc=0 >>
212M	/var/log/nginx
1.4G	/var/log/journal
3.9G	/var/log/app
```

Notice the quoting: single quotes around the whole `-a` argument. With double quotes, your local shell could expand `$HOME` or a glob on your laptop before Ansible ever sends the command.

---

## 4. The Silent Pipe Trap and pipefail

This is the most important section of the lesson. Here is Samar's original task, run on the night the password was wrong.

```plaintext
TASK [Dump and compress the shop database] *************************************
changed: [db-backup-01]

PLAY RECAP *********************************************************************
db-backup-01               : ok=2    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

```bash
ls -l /backups/postgres | tail -3
```

```plaintext
-rw-r--r-- 1 backup backup 20 Nov 28 01:00 shop-2026-11-28.sql.gz
-rw-r--r-- 1 backup backup 20 Nov 29 01:00 shop-2026-11-29.sql.gz
-rw-r--r-- 1 backup backup 20 Nov 30 01:00 shop-2026-11-30.sql.gz
```

Twenty bytes is exactly what gzip produces from empty input. pg_dump wrote its error to stderr and exited with 1, gzip exited with 0, and the pipe reported gzip's 0. The fix is `set -o pipefail`, which makes a pipe fail if any command in it fails.

![What happens when pg_dump fails inside a pipe, top to bottom. A black node: pg_dump fails, gzip still exits 0. A yellow decision: is pipefail set? If no, the pipe returns 0 and the task shows changed, which leads to a grey node: a 20 byte backup found days later. If yes, a yellow node: the pipe returns 1, the task fails and an alert fires, which leads to a black node: fixed the same night and the backup taken again.](../images/ansible-shell/1796032360174-81338812.png)

*One line decides whether a failure is loud or silent.*

Do not rely on every `/bin/sh` understanding pipefail. dash, the sh on Ubuntu and Debian, has historically rejected it. Set `executable: /bin/bash` so the option always works.

```plaintext
TASK [Dump and compress the shop database] *************************************
fatal: [db-backup-01]: FAILED! => {"changed": true, "cmd": "set -o pipefail\npg_dump -h 10.0.2.15 -U backup shop | gzip > /backups/postgres/shop-2026-11-30.sql.gz\n", "delta": "0:00:00.061527", "msg": "The command exited with a non-zero return code.", "rc": 1, "stderr": "pg_dump: error: connection to server at \"10.0.2.15\", port 5432 failed: FATAL:  password authentication failed for user \"backup\"", "stdout": ""}
```

*The same night with pipefail, trimmed for width. Now the job fails and the error is right there.*

---

## 5. A Backup Task Written Properly

Here is the playbook Samar runs now. It uses bash, pipefail, the quote filter and a real check on the result.

```yaml
---
- name: Nightly database backup
  hosts: backup
  become: true
  become_user: backup
  vars:
    db_name: shop
    stamp: "{{ ansible_facts['date_time']['date'] }}"
    dump_file: "/backups/postgres/{{ db_name }}-{{ stamp }}.sql.gz"
  tasks:
    - name: Dump and compress the shop database
      ansible.builtin.shell:
        cmd: |
          set -o pipefail
          pg_dump -h 10.0.2.15 -U backup {{ db_name | quote }} | gzip > {{ dump_file | quote }}
        executable: /bin/bash

    - name: Look at today's backup file
      ansible.builtin.stat:
        path: "{{ dump_file }}"
      register: backup_file

    - name: Fail loudly if the backup is missing or tiny
      ansible.builtin.assert:
        that:
          - backup_file.stat.exists
          - backup_file.stat.size > 1048576
        fail_msg: "Backup is missing or under 1 MB"
```

*nightly-backup.yml*

- **cmd with |:** a YAML block scalar, so the script keeps its line breaks and reads like a real shell script.
- **executable:** the absolute path of the shell to use. `/bin/bash` gives you pipefail, `[[ ]]` and arrays.
- **quote filter:** wraps a value in safe single quotes, so a space or semicolon inside it cannot change the command.
- **stamp:** computed once from facts, so the shell and the stat task always agree on the file name, even close to midnight.
- **stat and assert:** a real module checks the result instead of trusting the exit code alone. A backup under 1 MB fails the job.

> 💡 **Exit codes are not the whole truth**
> 
> A zero exit code only means the last program in the chain was happy. For anything that matters, like backups, exports or migrations, check the actual result with a module such as `stat`, `uri` or `assert` after the shell task.

---

## 6. Shell Injection and the quote Filter

Because a shell parses your string, any variable you insert can become code. Imagine a support tool that runs `grep {{ pattern }} /var/log/app/*.log` and someone sets the pattern to `x; rm -rf /var/lib/app`. The shell sees two commands and runs both.

```yaml
---
- name: Search logs for a pattern
  hosts: app
  vars:
    pattern: "order 5521"
  tasks:
    - name: Count matching lines across today's logs
      ansible.builtin.shell:
        cmd: grep -h -- {{ pattern | quote }} /var/log/app/*.log | wc -l
        executable: /bin/bash
      register: hits
      changed_when: false

    - name: Print the count
      ansible.builtin.debug:
        msg: "{{ hits.stdout }} matching lines"

    - name: Use a PATH that the login profile would normally set
      ansible.builtin.shell:
        cmd: node --version
      environment:
        PATH: "/opt/node/bin:{{ ansible_facts['env']['PATH'] }}"
      changed_when: false
```

*log-search.yml*

With `| quote`, the value reaches the shell as `'order 5521'`, one argument, no matter what it contains. The `--` tells grep that what follows is a pattern even if it starts with a dash. `changed_when: false` keeps a read only search honest in the recap. The last task shows the `environment` keyword fixing PATH, since the profile is never loaded.

---

## 7. command or shell: How to Choose

| Need | command | shell | Better choice |
|---|---|---|---|
| Run one program with fixed arguments | Yes | Works, but riskier | command |
| Pipes, redirects, `&&`, globs | No | Yes | shell, or a module that does the job |
| Arguments from user input | Yes, with argv | Only with `\| quote` | command with argv |
| Append a line to a file | No | Yes | lineinfile module |
| Install a package or restart a service | Possible | Possible | apt, dnf or service module |
| Long multi line script | No | Possible but messy | script module or a template |

The order stays the same as in the last lesson: a real module first, command second, shell only when you truly need a shell feature. ansible-lint helps here. Its `command-instead-of-shell` rule flags shell tasks that use no shell features, and `risky-shell-pipe` flags pipes without pipefail.

---

## 8. Common Myths

**✅ Pros**

- Reality: a pipe reports the last command's exit code, so earlier failures vanish without pipefail.
- Reality: shell is non interactive and skips .bashrc, so set PATH with the environment keyword.
- Reality: /bin/sh may be dash; set executable: /bin/bash for bash features.
- Reality: changed only means the shell ran; add creates or changed_when to make it meaningful.

**❌ Cons**

- Myth: if a shell task is green, every command in it worked.
- Myth: shell tasks see the same PATH as your SSH session.
- Myth: shell always means bash.
- Myth: shell is smart enough to know when nothing changed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pipes without pipefail | Failures early in the pipe are hidden | `set -o pipefail` with `executable: /bin/bash` |
| Inserting variables raw | Spaces split values, semicolons inject commands | Use `{{ var \| quote }}` |
| Using shell for everything | No idempotence, no check mode, harder reviews | Use a module, then command, then shell |
| Trusting the exit code for backups | Empty or broken files look like success | Check the result with stat and assert |
| Relying on .bashrc PATH | Command not found, rc 127 | Use the `environment` keyword or full paths |
| Double quotes around ad hoc -a | Your laptop expands $vars and globs first | Wrap the whole argument in single quotes |

---

## 10. Interview Questions on This Topic

Interviewers often ask this right after command, to see if you know where the risks are.

| Question | What a strong answer includes |
|---|---|
| Difference between command and shell? | Same code, but shell runs the string through /bin/sh, so it supports pipes and redirects and allows injection |
| A shell task is green but the job did nothing. Why? | Pipe exit code is the last command's; use pipefail with bash |
| How do you pass a variable safely to shell? | The quote filter, or switch to command with argv |
| Why is a tool not found in a shell task? | Non interactive shell skips .bashrc; use environment or full paths |
| When is shell the right choice? | When you truly need a shell feature and no module fits |

#### A weak answer and a strong one

> shell is like command but it supports more things, so I use shell most of the time.

> shell runs the whole string through /bin/sh, so pipes and redirects work, but a pipe reports only the last command's exit code. I set pipefail with executable /bin/bash, quote every variable, and check important results with stat or assert. We once had 11 nights of 20 byte database backups that all showed green, and pipefail plus a size check would have caught it on the first night.

The strong answer names the mechanism, shows a habit for each risk and backs it with a real failure. That invites follow up questions the candidate can answer with confidence.

---

## 11. Try This Today

This takes about 15 minutes on your own laptop or a free tier Ubuntu VM, with ansible-core installed.

- **See the trap:** run `ansible localhost -c local -m shell -a 'false | cat'` and note rc=0.
- **Fix it:** run `ansible localhost -c local -m shell -a 'set -o pipefail; false | cat executable=/bin/bash'` and note the failure with rc=1.
- **Empty gzip:** run `printf '' | gzip | wc -c` in your terminal and see the 20 bytes for yourself.
- **Injection:** write a playbook that echoes `{{ msg }}` through shell, run it with `-e 'msg="hi; whoami"'`, then add `| quote` and run it again.

---

## 12. Key Takeaways

- `ansible.builtin.shell` runs your string through `/bin/sh -c`, so pipes, redirects, globs and variables work.
- A pipe returns the last command's exit code; use `set -o pipefail` with `executable: /bin/bash`.
- Quote every inserted variable with `| quote`, or use command with argv instead.
- Shell tasks are non interactive and skip .bashrc; set PATH with the `environment` keyword.
- Check important results with modules like stat and assert instead of trusting a green exit code.
- Next up is **copy**, which puts files from the control node onto managed hosts with the right owner and mode, and replaces many risky shell redirects.
