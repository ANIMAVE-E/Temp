# Become

*Ansible › Playbooks*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-become

Yuvan was a DevOps engineer at a logistics software company in Pune. Thirty Ubuntu servers ran the shipment tracking platform, and every Ansible playbook connected to them as `root`, using one SSH key that nine people shared. It was quick and nobody had ever complained.

Then a large bank signed up as a client and sent its security auditors. Their first finding was blunt: no direct root logins, every admin action tied to a named account, and sudo logs kept for a year. Over a weekend the team set `PermitRootLogin no` on all 30 servers. On Monday at 11 AM, the weekly release started and every playbook failed. Some tasks said *Permission denied*, others said *Missing sudo password*. The release sat blocked for three hours while people fixed files by hand. Yuvan had used `become: true` for months without knowing what it did. That Monday made it time to learn.

![Map of this topic. A black header node says Become and points to six parts. What become is, sudo for Ansible. Where to set it, at play, task or command line. Under the hood, SSH and then sudo. The deploy user, sudoers done right. Non root users, become_user and acl. And interview questions, what they really ask.](../images/ansible-become/1796031860388-518477153.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Become Is

> 💡 **In one line**
> 
> `become` is Ansible's privilege escalation: it logs in over SSH as a normal user, then runs a task as another user, root by default, through a method such as `sudo`, so you never need to log in as root directly.

On a Linux server you would type `sudo apt install chrony`. Ansible does the same thing for you. You connect as an ordinary account such as `deploy`, and only the tasks that need more power run through sudo. Everything else runs with the permissions of `deploy`.

This is what the auditors wanted. A root login tells you nothing about who did what. A sudo call is logged with the real account name, the time and the command. Combined with one SSH key per engineer, every change on the box becomes traceable.

---

## 2. Where You Can Set Become

Become is a set of keywords, command line flags and connection variables. You can switch it on at the play level, for a block, or for a single task.

| Setting | Where it goes | What it does |
|---|---|---|
| become: true | Play, block or task keyword | Turns escalation on for that scope |
| become_user | Play, block or task keyword | Target user, root by default |
| become_method | Play, block or task keyword | sudo by default; su and runas also ship with ansible-core |
| become_flags | Keyword or variable | Extra flags; sudo defaults to -H -S -n |
| -b, --become | ansible and ansible-playbook | Turns escalation on for the whole run |
| --become-user | Command line | Sets the target user for the run |
| -K, --ask-become-pass | Command line | Prompts for the sudo password once |
| ansible_become_password | Inventory or Vault variable | Sudo password per host or group |

A task keyword beats the play keyword, so a play with `become: true` can still switch one task back with `become: false`. Connection variables such as `ansible_become_user` set in inventory override both, which is handy when one odd group of hosts needs a different method. Methods like `doas`, `dzdo`, `pbrun` and `machinectl` come from the `community.general` collection.

---

## 3. What Happens Under the Hood

![How become works, top to bottom. The control node runs ansible-playbook with become. Ansible logs in over SSH as deploy, key based, with no root login. It then wraps the module command in sudo -H -S -n -u root, shown in yellow. The module runs as root, for example apt installs chrony. Finally a JSON result comes back, shown in black, and sudo has logged who did it.](../images/ansible-become/1796031864058-934700471.png)

*Ansible never logs in as root. It logs in as deploy and asks sudo for root, one task at a time.*

For each task with become, Ansible builds a command like `sudo -H -S -n -u root /bin/sh -c 'echo BECOME-SUCCESS-<random> ; /usr/bin/python3 ...'`. The random marker tells Ansible that sudo succeeded and the module has started. The flags matter:

- **-H:** sets `HOME` to the target user's home, so tools do not write into `/home/deploy`.
- **-S:** reads a password from standard input when one is needed.
- **-n:** non interactive: if a password is required and none was given, fail at once instead of hanging. Ansible drops this flag when you do supply a password.

This is also where Monday's *Missing sudo password* came from. The new `deploy` account needed a password for sudo, nobody passed `-K`, so sudo refused straight away.

```plaintext
TASK [Install system packages] *************************************************
[ERROR]: Task failed: Missing sudo password
fatal: [app-07]: FAILED! => {"changed": false, "msg": "Task failed: Missing sudo password"}
```

*Trimmed output from ansible-core 2.21 when sudo needs a password and none was provided.*

---

## 4. Seeing Become Work

The fastest proof is an ad hoc command that prints the effective user, with and without `-b`.

```bash
ansible app -i inventory.ini -m ansible.builtin.command -a "id -un"
ansible app -i inventory.ini -m ansible.builtin.command -a "id -un" -b
```

Against two Ubuntu 24.04 servers where the inventory sets `ansible_user=deploy`, the output looks like this; host names will differ.

```plaintext
app-01 | CHANGED | rc=0 >>
deploy
app-02 | CHANGED | rc=0 >>
deploy
app-01 | CHANGED | rc=0 >>
root
app-02 | CHANGED | rc=0 >>
root
```

In a playbook, Yuvan kept escalation as narrow as possible. Only the task that touches packages becomes root. The migration runs as the application's own user.

```yaml
- name: Deploy the tracker app
  hosts: app
  remote_user: deploy
  tasks:
    - name: Check free space under /opt
      ansible.builtin.command: df -h /opt
      changed_when: false

    - name: Install system packages
      ansible.builtin.apt:
        name:
          - chrony
          - acl
        state: present
      become: true

    - name: Run database migrations as the app user
      ansible.builtin.command:
        cmd: /opt/tracker/venv/bin/python manage.py migrate --noinput
        chdir: /opt/tracker/current
      become: true
      become_user: tracker
      register: migrate
      changed_when: "'No migrations to apply' not in migrate.stdout"
```

*deploy.yml. The first task needs no privileges, the second needs root, the third needs the tracker user.*

---

## 5. Preparing the deploy User and sudo

Become only works if the remote account is allowed to use sudo. Yuvan wrote one bootstrap playbook, run once per new server as the cloud image's default `ubuntu` user, which already has sudo.

```yaml
- name: Bootstrap the deploy user
  hosts: app
  remote_user: ubuntu
  become: true
  tasks:
    - name: Create the deploy user
      ansible.builtin.user:
        name: deploy
        shell: /bin/bash

    - name: Create the deploy SSH folder
      ansible.builtin.file:
        path: /home/deploy/.ssh
        state: directory
        owner: deploy
        group: deploy
        mode: "0700"

    - name: Install the team's public keys
      ansible.builtin.copy:
        src: files/deploy_authorized_keys
        dest: /home/deploy/.ssh/authorized_keys
        owner: deploy
        group: deploy
        mode: "0600"

    - name: Allow deploy to use sudo
      ansible.builtin.copy:
        dest: /etc/sudoers.d/deploy
        content: "deploy ALL=(ALL) NOPASSWD: ALL\n"
        owner: root
        group: root
        mode: "0440"
        validate: /usr/sbin/visudo -cf %s

    - name: Block direct root logins
      ansible.builtin.lineinfile:
        path: /etc/ssh/sshd_config
        regexp: "^#?PermitRootLogin"
        line: PermitRootLogin no
        validate: /usr/sbin/sshd -t -f %s
      notify: Reload ssh

  handlers:
    - name: Reload ssh
      ansible.builtin.service:
        name: ssh
        state: reloaded
```

*bootstrap.yml. The validate lines stop a broken sudoers or sshd_config from ever being written, which could lock everyone out.*

- **validate: visudo -cf %s:** checks the new sudoers file before it replaces anything. A bad sudoers file can break sudo for every user.
- **NOPASSWD:** fine for an automation account that logs in only with keys. Human accounts can keep passwords and use `-K`.
- **Mode 0440:** sudo ignores files in `/etc/sudoers.d` that other users can write to.

> 💡 **Why sudo cannot be narrowed for Ansible**
> 
> It is tempting to allow `deploy` only `/usr/bin/apt` and `/usr/bin/systemctl`. It does not work. Ansible runs every module as `/bin/sh -c 'echo BECOME-SUCCESS-<random> ; python3 ...'`, a different string each time, so command specific sudo rules never match. Control access with who holds the key instead.

---

## 6. Becoming a User Other Than Root

![Decision for choosing become, top to bottom. Start with what the task touches. A yellow decision asks whether it touches packages or root owned files. If yes, use become: true, root through sudo, shown in black. If no, a second yellow decision asks whether it touches another user's files or app. If yes, use become_user: tracker, which needs acl or pipelining. If no, use no become and run as deploy.](../images/ansible-become/1796031865292-940740776.png)

*Pick the smallest power that gets the task done.*

Going from `deploy` to `tracker` is harder than going to root. Ansible copies the module to a temporary file owned by `deploy`, and `tracker` must be able to read it. Ansible tries POSIX ACLs with `setfacl` first. If the `acl` package is missing, the task stops with this error:

```plaintext
TASK [Run database migrations as the app user] *********************************
[ERROR]: Task failed: Failed to set permissions on the temporary files Ansible needs to create when becoming an unprivileged user (rc: 1, err: ...). For information on working around this, see ...
fatal: [app-03]: FAILED! => {"changed": false, ...}
```

*Trimmed output. The err part depends on which fallback Ansible tried last.*

There are two clean fixes. Install `acl` on every server, which is why it sits in Yuvan's package list. Or turn on pipelining, which sends most modules to Python over standard input so no temporary file is needed.

```plaintext
[ssh_connection]
pipelining = True
```

*ansible.cfg. Pipelining also makes runs noticeably faster. It needs requiretty to be off in sudoers, which is the default on Ubuntu.*

> **Note**
> 
> become_user does nothing on its own. Without become: true on the same task or an outer scope, the task quietly runs as deploy.

---

## 7. Yuvan's Release, Replayed Properly

The next Monday, Yuvan ran the release again with the new setup. Here is the sequence that now runs every week.

1. **Bootstrap once:** `ansible-playbook -i inventory.ini bootstrap.yml` creates `deploy`, installs keys, validates sudoers and blocks root login on all 30 servers.
2. **Prove access:** `ansible app -i inventory.ini -m ansible.builtin.command -a "id -un" -b` prints `root` for every host.
3. **Release:** `ansible-playbook -i inventory.ini deploy.yml` runs as deploy, escalating only for apt and only to tracker for migrations.
4. **Show the auditors:** `sudo journalctl -t sudo --since today` lists each escalation under the deploy account with a timestamp.
5. **Rotate keys per person:** leaving engineers lose their line in `deploy_authorized_keys`, and the next bootstrap run removes them everywhere.

```plaintext
Nov 30 11:04:12 app-07 sudo[48211]:   deploy : PWD=/home/deploy ; USER=root ; COMMAND=/bin/sh -c 'echo BECOME-SUCCESS-xkqvbnjrtmwplzfhaydcueogis ; /usr/bin/python3'
```

*One trimmed line from journalctl on an Ubuntu 24.04 server with pipelining on; your marker and PID will differ.*

The release finished in six minutes across 30 servers. The bank's auditors closed the finding the same week.

---

## 8. Common Myths

**✅ Pros**

- Reality: become escalates per task; the SSH login stays a normal user.
- Reality: become_user only works when become is true for that task.
- Reality: sudo rules for specific commands do not match Ansible's wrapped commands.
- Reality: play level become can be turned off for single tasks with become: false.

**❌ Cons**

- Myth: become means Ansible logs in to the server as root.
- Myth: setting become_user alone switches the user for a task.
- Myth: you can safely limit the automation account to a few sudo commands.
- Myth: once a play uses become, every task must run as root.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| SSH as root with a shared key | No audit trail, fails security reviews | Named keys on a deploy user plus become |
| become: true on every play by habit | Files in user folders end up owned by root | Escalate only the tasks that need it |
| Editing sudoers without validate | One typo breaks sudo on every server | Use validate: /usr/sbin/visudo -cf %s |
| become_user without the acl package | Temporary file permission errors | Install acl or enable pipelining |
| Sudo password in plain inventory | Password sits in Git for anyone to read | Use -K or keep it in Ansible Vault |

---

## 10. Interview Questions on This Topic

Become questions test whether you understand Linux permissions, not just Ansible syntax.

| Question | What a strong answer includes |
|---|---|
| What does become do? | Escalates per task through sudo by default, login stays a normal user |
| Default become_user and method? | root and sudo; su and runas also built in |
| How do you pass a sudo password? | -K at run time, or ansible_become_password from Vault |
| Why fail when becoming a non root user? | Temporary file permissions; fix with acl or pipelining |
| Can you restrict sudo to some commands? | No, Ansible wraps modules in /bin/sh with a random marker |

#### A weak answer and a strong one

> become: true makes the task run as root, it is like sudo.

> Ansible logs in as a normal account such as deploy, and become wraps only the chosen tasks in sudo -u root, or another user with become_user. Every call lands in the sudo log under the real account. On our servers root login is off, the deploy sudoers file is pushed with a visudo validate, and the migration task uses become_user with acl installed so the temporary files are readable. I keep escalation at task level so nothing runs as root by accident.

The strong answer explains the mechanism, ties it to auditing, and mentions a real failure mode and its fix. That shows hands on time, not just reading.

---

## 11. Try This Today

Use a free Multipass VM on your laptop or a free tier Ubuntu instance. Cloud images already give the `ubuntu` user passwordless sudo.

- **Inventory:** create `inventory.ini` with one line such as `lab ansible_host=192.168.64.5 ansible_user=ubuntu`.
- **Without become:** run `ansible lab -i inventory.ini -m ansible.builtin.command -a "id -un"` and note the user.
- **With become:** add `-b` and confirm it prints `root`.
- **Another user:** add `--become-user nobody` and see whether it works, then install `acl` and compare.
- **Read the log:** on the VM run `sudo journalctl -t sudo | tail -5` and find your BECOME-SUCCESS lines.

---

## 12. Key Takeaways

- become runs a task as another user, root by default, through sudo by default, after a normal SSH login.
- Set it at play, block or task level, or for a run with -b; ask for a password with -K.
- Keep escalation narrow and switch tasks to become_user when they belong to an app account.
- Push sudoers files with visudo validation, and remember Ansible needs general sudo, not command lists.
- Becoming a non root user needs the acl package or pipelining.
- Next up is **Tags**, which shows how to run only the parts of a playbook you need, such as just the migration task from Yuvan's release.
