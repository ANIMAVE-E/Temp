# Permission Errors

*Ansible › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-permission-errors

Harsh ran releases for a fashion e commerce company in Gurugram. The orders service lived on 18 Ubuntu servers, and every release went out through one Ansible playbook in about 9 minutes. The Diwali sale was due to open at 7 PM on a Friday, with a new offer engine that marketing had promoted for two weeks.

At 6:05 PM Harsh started the release. Every one of the 18 servers failed on the first task with `Missing sudo password`. That made no sense, because the `deploy` user had no password at all; it logged in with a key. Harsh tried `-K` with a personal password, removed `become` from a few tasks, and then a teammate edited sudoers by hand on three servers and left a typo that broke sudo completely on one of them. The sale opened at 9:15 PM. Marketing estimated about ₹3 lakh of lost orders in those two hours.

The cause was a security change from the previous week, and the clue was sitting in one command nobody ran. This lesson covers what permission errors in Ansible really mean and how to fix them without weakening the servers.

![Map of this topic. A black header node reads Permission Errors and points to six parts. Logged in, not allowed: FAILED, not unreachable. How become works: sudo wraps modules. Owners and modes: files a task leaves. Read the msg: six common texts. Harsh's sale night: 18 servers, one rule. Interview questions: what they really ask.](../images/ansible-permission-errors/1796032595445-681157697.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Permission Error Is

> 💡 **In one line**
> 
> An Ansible permission error is a task failure where the SSH login worked but the user running the module was not allowed to do what the task asked, either because privilege escalation was missing, sudo refused it, or the files involved belong to someone else.

In the previous topic the host was `UNREACHABLE`: no task ever ran. Here the connection is fine, the module starts, and the operating system says no. Ansible reports the host as `FAILED` with a message that comes from the module, from sudo, or from Ansible itself.

The most common case is simply forgetting `become`. Here is a template task writing into `/etc` as the normal `deploy` user, run against an Ubuntu 24.04 server.

```plaintext
TASK [Render the orders config] ************************************************
fatal: [web03]: FAILED! => {"changed": false, "checksum": "9f2c1e6b0d4a7c3e8b5f1a2d6c9e0b7a4f3d2c1e", "msg": "Destination /etc/orders not writable"}
```

Only root can write there, so the fix is to run that task with `become: true`. The interesting failures start when `become` is already there and still does not work.

---

## 2. How become Turns a Login Into Root

Ansible never logs in as root. It logs in as a normal user and, for tasks with `become`, wraps the module command in sudo. Each step in this chain can refuse.

![How become works in two rows. First row from left to right: the SSH login works as the deploy user. Then Ansible runs sudo -H -S -n -u root wrapping /bin/sh -c, in yellow. Then sudo checks sudoers to see whether this user is allowed, also in yellow. Second row: the BECOME-SUCCESS marker shows sudo let it through, and then the module runs as root, writing to /etc and restarting units, shown in black.](../images/ansible-permission-errors/1796032597179-323241033.png)

*become is sudo around a shell around Python. sudo sees /bin/sh, not apt or systemctl.*

With `-vvv` you can see the wrapped command. The important part, trimmed, looks like this on an Ubuntu 24.04 target; your marker and paths will differ.

```plaintext
sudo -H -S -n  -u root /bin/sh -c 'echo BECOME-SUCCESS-qjxlzrwnvkfbtpmyhcdgaesuoi ; /usr/bin/python3 /home/deploy/.ansible/tmp/ansible-tmp-1764508812.41-48211-91873465102/AnsiballZ_template.py'
```

- **-n:** non interactive. If sudo wants a password and none was given, it fails at once instead of hanging, and Ansible reports Missing sudo password.
- **-S:** read a password from standard input when you do supply one with `-K` or `ansible_become_password`.
- **/bin/sh -c:** this is the command sudo has to allow. Not apt, not systemctl. That one detail caused Harsh's whole evening.

| Setting | What it does | Typical value |
|---|---|---|
| become | Turns on privilege escalation for a play or task | true on tasks that touch the system |
| become_user | The user to switch to | root by default; postgres, www-data and so on |
| become_method | How to switch | sudo by default; su or doas exist |
| ansible_become_password | Password sudo will be given | Stored in Ansible Vault, never in plain text |
| -K or --ask-become-pass | Prompts for that password when the run starts | For humans running a play by hand |

---

## 3. Read the msg Before Changing Anything

Permission errors look alike at a glance, but the text tells you which layer refused. Sort them before you touch a single file.

![Decision flow. A black node says task is FAILED, read the msg text. It branches into three white nodes. Not writable or Permission denied leads to the yellow step add become: true on that task. Missing or incorrect sudo password leads to the yellow step run sudo -l -U user, then fix sudoers or use -K. Temporary files when becoming a user leads to the yellow step install acl or turn on pipelining.](../images/ansible-permission-errors/1796032598431-504015861.png)

*Three common families, three different first moves.*

| Text in msg | What it really means | Fix |
|---|---|---|
| Destination ... not writable, or (13: Permission denied) | The task ran as the login user without become | Add become: true to that task |
| Missing sudo password | sudo wanted a password and -n stopped it | Check sudo -l; add NOPASSWD for /bin/sh or pass the password |
| Incorrect sudo password | A password was sent and sudo rejected it | Use the target user's sudo password, kept in Vault |
| is not allowed to execute '/bin/sh -c ...' | sudoers allows only listed commands | Allow the automation user to run ALL, or use a different user |
| Failed to set permissions on the temporary files | become_user is a normal user and the acl tools are missing | Install the acl package or enable pipelining |
| Timeout waiting for privilege escalation prompt | sudo printed an unexpected prompt or hung | Test sudo by hand on that host; check PAM and sudoers |

---

## 4. When sudo Itself Says No

Harsh's error was `Missing sudo password` even though `deploy` had no password. The one command that explains it is `sudo -l`, which lists exactly what a user may run. Run it on the target as an admin.

```bash
sudo -l -U deploy
```

*Shows the sudo rules that apply to the deploy user on this host.*

```plaintext
Matching Defaults entries for deploy on web03:
    env_reset, mail_badpass, secure_path=/usr/local/sbin\:/usr/local/bin\:/usr/sbin\:/usr/bin\:/sbin\:/bin\:/snap/bin, use_pty

User deploy may run the following commands on web03:
    (root) NOPASSWD: /usr/bin/systemctl, /usr/bin/apt-get
```

The audit had narrowed `deploy` to two commands. Ansible asks sudo to run `/bin/sh -c ...`, which matches neither rule, so sudo fell back to asking for a password, and `-n` turned that into an immediate failure. Depending on the rules, the same cause can also show up as *not allowed to execute '/bin/sh -c ...'*. Command specific sudo rules and Ansible simply do not mix.

#### Supplying a password the right way

If your policy requires a sudo password, give it to Ansible properly instead of removing `become`.

```bash
ansible-playbook release.yml -K
ansible-playbook release.yml --ask-vault-pass -e @vault/become.yml
```

*`-K` prompts once per run. The second line reads `ansible_become_password` from a Vault encrypted file, which suits CI.*

> **Note**
> 
> Never hand edit `/etc/sudoers` or a drop-in with a plain editor during an incident. A single syntax error makes sudo refuse to run at all, with *sudo: parse error in /etc/sudoers.d/deploy near line 1*, and you may lose your only way to become root.

---

## 5. Becoming Unprivileged Users and Leaving the Right Owners

#### become_user that is not root

Tasks like database migrations run as `postgres`, not root. Ansible copies the module to a temp folder owned by `deploy`, and then `postgres` must be allowed to read it. Ansible uses `setfacl` for that, and on minimal images the tool is missing.

```plaintext
fatal: [db01]: FAILED! => {"msg": "Failed to set permissions on the temporary files Ansible needs to create when becoming an unprivileged user (rc: 1, err: chmod: invalid mode: 'A+user:postgres:rx:allow'\nTry 'chmod --help' for more information.\n}). For information on working around this issue, see https://docs.ansible.com/..."}
```

Install the `acl` package on the targets, which provides `setfacl`. Turning on `pipelining = True` in `ansible.cfg` also avoids the problem for most modules, because the module is sent over standard input instead of a temp file.

#### Files the task creates

A quieter permission bug is a file Ansible writes with the wrong owner or mode. The task is green, then the app fails at startup with its own *Permission denied*. Always set `owner`, `group` and `mode` on files an app must read, and quote the mode so YAML keeps the leading zero.

```yaml
- name: Release the orders service
  hosts: app_servers
  tasks:
    - name: Install the Java runtime
      ansible.builtin.apt:
        name: openjdk-21-jre-headless
        state: present
        update_cache: true
      become: true

    - name: Render the orders config
      ansible.builtin.template:
        src: orders.conf.j2
        dest: /etc/orders/orders.conf
        owner: root
        group: orders
        mode: "0640"
      become: true

    - name: Run the database migration as postgres
      ansible.builtin.command: psql -d orders -f /opt/orders/migrate.sql
      become: true
      become_user: postgres
      changed_when: true
```

*release.yml. become sits on the tasks that need it, the config is readable by the orders group only, and the migration runs as postgres.*

On RHEL family servers with SELinux enforcing, a file can have perfect owner and mode and still be denied because its SELinux label is wrong. If `ls -l` looks right, check `ls -Z` and the audit log before changing modes to 777.

---

## 6. Harsh's Release, Replayed Properly

After the sale, Harsh sat down with the security team and agreed on a setup that is both safe and workable. The next release took 11 minutes.

1. **Read the msg:** all 18 hosts say Missing sudo password, so this is sudo, not the playbook.
2. **Check the rules:** `sudo -l -U deploy` shows only systemctl and apt-get, which can never match /bin/sh.
3. **Separate humans and automation:** create a dedicated `ansible` user that logs in only with a key, only from the control node's IP.
4. **Grant sudo safely:** push a sudoers drop-in through Ansible with `validate`, so a typo is rejected before it lands.
5. **Fix the helpers:** install `acl` so the postgres migration task works.
6. **Release:** run release.yml with become only on the tasks that need root.

```yaml
- name: Set up sudo for the automation user
  hosts: app_servers
  become: true
  tasks:
    - name: Install acl for unprivileged become
      ansible.builtin.apt:
        name: acl
        state: present

    - name: Add a validated sudoers drop-in
      ansible.builtin.copy:
        content: "ansible ALL=(ALL) NOPASSWD: ALL\n"
        dest: /etc/sudoers.d/ansible
        owner: root
        group: root
        mode: "0440"
        validate: /usr/sbin/visudo -cf %s
```

*sudo-setup.yml. Run it once by an admin with -K. visudo checks the new file first, and copy refuses to install it if the check fails.*

> 💡 **What changed**
> 
> The fix was not giving up on become or switching off security. Harsh read the message, asked sudo what it allowed, and moved access control to the right place: who holds the automation key and where it can log in from, with every sudo call still written to the system log.

---

## 7. Common Myths

**✅ Pros**

- Reality: a permission error means the login worked; the fix is in become, sudoers or file ownership.
- Reality: sudo sees /bin/sh -c for every Ansible task, so command lists never match.
- Reality: setting become: true on the whole play is not the only option; set it per task.
- Reality: chmod 777 hides the real owner problem and opens the file to everyone.

**❌ Cons**

- Myth: a permission error means SSH is broken.
- Myth: you can limit Ansible to apt and systemctl in sudoers.
- Myth: every task in a playbook must run as root.
- Myth: if an app cannot read a file, make it 777.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Removing become to get past a sudo error | The next task fails with not writable | Fix sudo, then keep become where it is needed |
| Hand editing sudoers during an incident | A typo breaks sudo for everyone on the host | Use copy with validate: /usr/sbin/visudo -cf %s |
| Writing mode: 0640 without quotes | YAML may read it as a decimal number | Quote it as "0640" |
| Putting the become password in plain vars | The password lands in Git and CI logs | Keep ansible_become_password in Vault |
| Sharing one deploy user for humans and Ansible | Audit rules for people break automation | Use a dedicated key only automation user |

---

## 9. Interview Questions on This Topic

This topic usually comes up as a scenario: the play connects, then fails on a sudo or file error.

| Question | What a strong answer includes |
|---|---|
| How is a permission error different from an SSH error? | The host is FAILED, not UNREACHABLE; login worked and the task lacked privilege |
| What does become do under the hood? | Wraps the module in sudo -H -S -n -u root /bin/sh -c with a BECOME-SUCCESS marker |
| Why does Missing sudo password appear for a NOPASSWD user? | The sudo rule does not match /bin/sh, so sudo asks for a password and -n fails it |
| How do you manage sudoers safely with Ansible? | A drop-in in /etc/sudoers.d with mode 0440 and validate with visudo -cf |
| become_user postgres fails on temp files. Why? | Unprivileged become needs setfacl from the acl package, or pipelining |

#### A weak answer and a strong one

> When I get permission denied I just add become: true to the whole playbook.

> First I check whether the host is FAILED or UNREACHABLE. If it is FAILED with not writable, the task needs become. If it says Missing sudo password, I run sudo -l -U for that user, because a rule limited to specific commands never matches the /bin/sh that Ansible runs. I fix it with a validated sudoers drop-in for a dedicated automation user, keep become only on tasks that need root, and install acl for tasks that become postgres.

The strong answer reads the message, explains the mechanism and fixes the cause without weakening security.

---

## 10. Try This Today

Use a free Multipass VM or a free tier Ubuntu instance. About 30 minutes.

- **Prepare:** create a user `deploy` with your SSH key and give it a drop-in that allows only `/usr/bin/systemctl` with NOPASSWD.
- **See the failure:** run `ansible all -m ansible.builtin.apt -a 'name=tree state=present' -b -u deploy` and read the message.
- **Explain it:** run `sudo -l -U deploy` on the VM and match the rule against the wrapped command from `-vvv`.
- **Fix it properly:** push a NOPASSWD ALL drop-in with the copy module and `validate`, then rerun.
- **Try become_user:** run a `whoami` command task with `become_user: nobody`, first without and then with the acl package installed.

---

## 11. Key Takeaways

- A permission error means SSH worked and the task lacked privilege; the host shows FAILED, not UNREACHABLE.
- become wraps every module in sudo running /bin/sh, so sudo rules limited to specific commands never match.
- sudo -l -U user explains most Missing sudo password surprises in seconds.
- Manage sudoers through Ansible with a drop-in, mode 0440 and validate with visudo -cf.
- Set owner, group and a quoted mode on files apps must read, and install acl for unprivileged become.
- Next up is **YAML Errors**, which covers the indentation, quoting and syntax mistakes that stop a playbook before it even starts.
