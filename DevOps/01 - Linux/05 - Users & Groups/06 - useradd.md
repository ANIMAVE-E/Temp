# useradd

*Linux › Users & Groups*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-useradd

Aryan joined a fast growing edtech company in Hyderabad as its second DevOps engineer. In the first week, 25 new contractors needed shell access to four bastion servers. The previous engineer had left a habit behind: log into each server and type `sudo useradd name`, then send the password on chat. Aryan followed the habit for the first batch, and by lunch the support channel was full.

Half the contractors got a strange `$` prompt with no tab completion, because the default shell was `/bin/sh`. Nobody had a home folder, so their SSH keys had nowhere to live. The same person had UID 1007 on one server and UID 1011 on another, which made files on the shared NFS export show the wrong owner. Fixing 100 accounts by hand took Aryan almost three hours. All of it came from not knowing what one command does by default: `useradd`.

![Map of this topic. In the centre is useradd. Around it are six parts: what it does, one account touching many files. Defaults and surprises, Ubuntu versus RHEL. The flags that matter, -m, -s, -u, -G and -r. Passwords and keys, because a new account is locked. Aryan's onboarding of 25 people on 4 servers. And interview questions, what they really ask.](../images/linux-useradd/1796021340412-646608478.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What useradd Does

> 💡 **In one line**
> 
> useradd is the low level Linux command that creates a new user account: it writes the user into /etc/passwd, /etc/shadow, /etc/group and /etc/gshadow, and optionally builds a home folder from /etc/skel.

You met those four files in the last few topics. `useradd` is the safe way to change them. It locks the files while it works, picks free ID numbers, keeps the files consistent, and refuses to create a duplicate. It comes from the **shadow** tool set, the same project that gives you `usermod`, `userdel`, `groupadd` and `gpasswd`.

It needs root, so you will always run it with `sudo`. On success it prints nothing at all. Silence means it worked; an error message means nothing was created.

> useradd does exactly what the flags and defaults say, nothing more. The surprises come from defaults you did not check.

---

## 2. Defaults, Surprises, and useradd vs adduser

Run `useradd` with only a name, and it fills everything else from two files: `/etc/login.defs` and `/etc/default/useradd`. You can print the second set with `-D`. This output is from an Ubuntu 24.04 server.

```bash
useradd -D
grep -E '^(CREATE_HOME|USERGROUPS_ENAB|UID_MIN|HOME_MODE)' /etc/login.defs
```

```plaintext
GROUP=100
HOME=/home
INACTIVE=-1
EXPIRE=
SHELL=/bin/sh
SKEL=/etc/skel
CREATE_MAIL_SPOOL=no
LOG_INIT=yes
UID_MIN                  1000
USERGROUPS_ENAB yes
HOME_MODE       0750
```

Two things stand out. The default shell is `/bin/sh`, which on Ubuntu is `dash`, a minimal shell. And there is no `CREATE_HOME` line, so no home folder is made unless you ask. That is exactly what hit Aryan's contractors.

```bash
sudo useradd kiran
getent passwd kiran
ls -d /home/kiran
```

```plaintext
kiran:x:1003:1003::/home/kiran:/bin/sh
ls: cannot access '/home/kiran': No such file or directory
```

The passwd line *says* the home is `/home/kiran`, but the folder does not exist. RHEL, Rocky and Amazon Linux behave differently, which is why commands copied between distributions confuse people.

| Behaviour | Ubuntu and Debian | RHEL, Rocky, Amazon Linux |
|---|---|---|
| Home folder with plain useradd | Not created; add -m | Created, CREATE_HOME yes in login.defs |
| Default shell | /bin/sh (dash) | /bin/bash |
| Group with the same name | Yes, USERGROUPS_ENAB yes | Yes |
| What adduser is | A friendly interactive script that asks questions | Just a symlink to useradd |
| Best for scripts | useradd with explicit flags | useradd with explicit flags |

On Ubuntu, `adduser` asks for a password and a full name and creates the home folder for you. It is fine for a quick manual account. For anything you script or repeat, use `useradd` and pass every important flag yourself, so the result is the same on every distribution.

---

## 3. The Flags You Will Actually Use

| Flag | Example | What it sets |
|---|---|---|
| -m | -m | Create the home folder and copy /etc/skel into it |
| -s | -s /bin/bash | Login shell |
| -c | -c "Ravi Kumar" | The comment, or GECOS field, usually the full name |
| -u | -u 2105 | A fixed UID, so it matches on every server |
| -g | -g devops | Primary group, if you do not want a new one |
| -G | -G devops,docker | Supplementary groups, comma separated, no spaces |
| -d | -d /data/ravi | A home path other than /home/NAME |
| -e | -e 2027-03-31 | Account expiry date, good for contractors |
| -r | -r | System account with a UID below 1000 |

Here is the command Aryan should have run for a contractor. Every important value is explicit.

```bash
sudo useradd -m -s /bin/bash -c "Ravi Kumar" -u 2105 -G devops,docker -e 2027-03-31 ravi
getent passwd ravi
id ravi
sudo chage -l ravi | grep 'Account expires'
```

```plaintext
ravi:x:2105:2105:Ravi Kumar:/home/ravi:/bin/bash
uid=2105(ravi) gid=2105(ravi) groups=2105(ravi),988(docker),2001(devops)
Account expires						: Mar 31, 2027
```

Because `USERGROUPS_ENAB` is on, useradd also created a private group called `ravi`, and gave it GID 2105 to match the UID because that number was free. The groups you list with `-G` must already exist; useradd will not create them.

```plaintext
useradd: group 'platform' does not exist
useradd: UID 2105 is not unique
useradd: user 'ravi' already exists
```

*Errors you will see when a group is missing, a UID is taken or the name exists. Nothing is created in any of these cases.*

---

## 4. What Changes on Disk

One `useradd` touches several files in a fixed order. Seeing the steps makes every later problem easier to debug.

![Flow of sudo useradd -m ravi in two rows under a black header. First row: read defaults from login.defs and the useradd defaults file. Pick UID and GID, the next free number from 1000, highlighted in yellow. Write account files: passwd, shadow and group. Second row: copy /etc/skel into /home/ravi. The account is locked, with an exclamation mark in /etc/shadow, highlighted in yellow. Ready for login, after a key or password is set.](../images/linux-useradd/1796021341057-776213980.png)

*useradd writes the account files first, then builds the home folder. The account starts locked.*

```bash
sudo ls -la /home/ravi
sudo grep '^ravi:' /etc/shadow
```

```plaintext
total 20
drwxr-x--- 2 ravi ravi 4096 Nov 30 10:14 .
drwxr-xr-x 6 root root 4096 Nov 30 10:14 ..
-rw-r--r-- 1 ravi ravi  220 Mar 31  2024 .bash_logout
-rw-r--r-- 1 ravi ravi 3771 Mar 31  2024 .bashrc
-rw-r--r-- 1 ravi ravi  807 Mar 31  2024 .profile
ravi:!:20787:0:99999:7::20908:
```

- **The dot files:** are copies of `/etc/skel`. Put a company `.bashrc` there and every new user gets it.
- **drwxr-x---:** comes from `HOME_MODE 0750`, so other users cannot browse Ravi's home.
- **The ! in shadow:** means no valid password yet. 20787 is the day the password was last changed, counted from 1 January 1970, and 20908 is the expiry date you set with `-e`.

---

## 5. Passwords, SSH Keys and the Locked Account

A fresh account cannot log in with a password. You have two clean options.

#### Option 1: a password, changed at first login

```bash
sudo passwd ravi
sudo chage -d 0 ravi
```

*`passwd` sets it interactively. `chage -d 0` forces a change at the next login, so the temporary password never stays in use.*

#### Option 2: an SSH key only, the normal choice for servers

```bash
sudo install -d -m 700 -o ravi -g ravi /home/ravi/.ssh
sudo install -m 600 -o ravi -g ravi ravi.pub /home/ravi/.ssh/authorized_keys
```

*`install -d` creates the folder with the right mode and owner in one step. sshd refuses keys if these permissions are too open.*

On Ubuntu, sshd runs with `UsePAM yes` by default, and key login works even while the password stays locked. That is a good state for servers: no password exists to guess or leak.

> **Note**
> 
> Avoid `useradd -p`. It expects an already hashed password, and a plain text value there is stored as is, so it shows up in shell history and process lists and still does not work as a password.

---

## 6. System Accounts for Services

Apps should never run as root or as a person's account. Give each service its own system account with no home, no password and no shell.

```bash
sudo useradd -r -M -d /opt/payments -s /usr/sbin/nologin payments
getent passwd payments
```

*`-r` takes a UID from the system range below 1000. `-M` skips the home folder. `nologin` refuses interactive logins.*

```plaintext
payments:x:987:987::/opt/payments:/usr/sbin/nologin
```

![Decision flow. A black header asks who the account is for. One branch is a person: useradd -m -s /bin/bash with -u for a fixed UID and -G for groups. The other branch, highlighted in yellow, is a service: useradd -r -M -s /usr/sbin/nologin. Both branches lead to a black verify step using getent passwd and id.](../images/linux-useradd/1796021341727-717110017.png)

*Pick the flags by who the account is for, then always verify.*

On RHEL family systems the nologin path is `/sbin/nologin`; both paths work there because `/sbin` points to `/usr/sbin`. A systemd unit then runs the app with `User=payments`.

---

## 7. Aryan's Onboarding, Done Properly

For the next batch, Aryan stopped typing commands server by server. The list of people, UIDs and keys went into Git, and an Ansible playbook created the accounts. The `ansible.builtin.user` module calls `useradd` underneath, with every flag spelled out.

```yaml
- name: Onboard engineers on bastion hosts
  hosts: bastions
  become: true
  vars:
    engineers:
      - name: ravi
        uid: 2105
        comment: Ravi Kumar
      - name: meera
        uid: 2106
        comment: Meera Iyer
  tasks:
    - name: Ensure the devops group exists
      ansible.builtin.group:
        name: devops
        gid: 2001
        state: present

    - name: Create each engineer account
      ansible.builtin.user:
        name: "{{ item.name }}"
        uid: "{{ item.uid }}"
        comment: "{{ item.comment }}"
        shell: /bin/bash
        groups: devops
        append: true
        create_home: true
        expires: 1806451200
      loop: "{{ engineers }}"

    - name: Create each .ssh folder
      ansible.builtin.file:
        path: "/home/{{ item.name }}/.ssh"
        state: directory
        owner: "{{ item.name }}"
        group: "{{ item.name }}"
        mode: "0700"
      loop: "{{ engineers }}"

    - name: Install each public key
      ansible.builtin.copy:
        src: "keys/{{ item.name }}.pub"
        dest: "/home/{{ item.name }}/.ssh/authorized_keys"
        owner: "{{ item.name }}"
        group: "{{ item.name }}"
        mode: "0600"
      loop: "{{ engineers }}"
```

*onboard.yml: passes `ansible-playbook --syntax-check`. `expires` takes epoch seconds; 1806451200 is 31 March 2027.*

1. **Agree on IDs:** keep a UID list in Git starting at 2100, so every server uses the same numbers.
2. **Create groups first:** fixed GIDs with `groupadd -g` or the group module.
3. **Create accounts:** `-m`, `-s /bin/bash`, `-u`, `-G`, `-e` for contractors.
4. **Add keys, not passwords:** leave the password locked.
5. **Verify:** `id NAME` and a test SSH login on one server.
6. **Run everywhere:** `ansible-playbook -i inventory.ini onboard.yml`.

> 💡 **What changed**
> 
> The same command did the work, but every default was replaced by an explicit choice kept in Git. The next 25 contractors were onboarded on all four servers in about 6 minutes, with identical UIDs and zero support messages.

---

## 8. Common Myths

**✅ Pros**

- Reality: on Ubuntu, plain useradd creates no home folder; pass -m.
- Reality: a new account is locked until you set a password or add a key.
- Reality: -G groups must already exist; useradd will not create them.
- Reality: adduser is a different program on Debian and only a symlink on RHEL.

**❌ Cons**

- Myth: useradd always creates a home folder.
- Myth: a new user can log in straight away.
- Myth: useradd -G creates any group it is given.
- Myth: useradd and adduser are the same everywhere.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Plain useradd on Ubuntu | No home folder and a /bin/sh shell | Always pass -m and -s /bin/bash |
| Letting UIDs auto assign | Same person, different UID on each server | Set -u from a shared list |
| Using -p with a plain password | Password leaks into history and does not work | Use passwd, chpasswd or SSH keys |
| Running services as a real user | One app bug can read a person's files | Create a system account with -r and nologin |
| Forgetting contractor expiry | Accounts stay open after people leave | Set -e with an end date |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does useradd change? | passwd, shadow, group, gshadow and optionally a home from /etc/skel |
| Why might a new user have no home folder? | Ubuntu has no CREATE_HOME default; use -m |
| useradd vs adduser? | Low level binary vs Debian's interactive script; RHEL symlinks them |
| How do you create a service account? | useradd -r -M -s /usr/sbin/nologin, run via systemd User= |
| Why fix UIDs across servers? | NFS and shared storage compare numbers, not names |

#### A weak answer and a strong one

> useradd creates a user. I run useradd name and then set a password.

> useradd writes the account into passwd, shadow and group, and with -m copies /etc/skel into a home folder. I never rely on defaults because Ubuntu skips the home and uses /bin/sh. For people I set -u from a shared UID list, -G for groups and -e for contractors, and add SSH keys instead of passwords. For apps I use -r with nologin. At my last job I moved onboarding into an Ansible playbook so four servers got identical accounts.

The strong answer shows the files, the distribution trap, real flags and a repeatable process.

---

## 11. Try This Today

Use a free Ubuntu VM, WSL or a free tier instance. It takes about 15 minutes.

- **Look at defaults:** run `useradd -D` and `grep CREATE_HOME /etc/login.defs`.
- **See the trap:** `sudo useradd test1`, then `getent passwd test1` and `ls -d /home/test1`.
- **Do it right:** `sudo useradd -m -s /bin/bash -u 2500 -c "Lab User" test2`, then `id test2` and `sudo ls -la /home/test2`.
- **Service account:** `sudo useradd -r -M -s /usr/sbin/nologin labsvc` and note its UID.
- **Clean up:** `sudo userdel test1`, `sudo userdel -r test2`, `sudo userdel labsvc`.

---

## 12. Key Takeaways

- useradd creates an account in passwd, shadow, group and gshadow, and prints nothing on success.
- Defaults come from /etc/login.defs and /etc/default/useradd; check them with useradd -D.
- On Ubuntu always pass -m and -s /bin/bash; RHEL creates the home by default.
- Set fixed UIDs with -u, groups with -G, and expiry with -e for contractors.
- New accounts are locked; prefer SSH keys, and use -r with nologin for services.
- Next up is **usermod**, which changes an existing account: its groups, shell, home folder, expiry and lock state, without recreating it.
