# User Accounts

*Linux › Users & Groups*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-user-accounts

Esha joined a food delivery startup in Hyderabad as its first SRE. The company ran 30 Ubuntu servers on AWS, and all 14 engineers logged in to every one of them as the same user, `ubuntu`, with one SSH private key that had been shared in a Slack channel two years earlier. It was convenient, and nobody had ever questioned it.

In Esha's second week, someone stopped the Redis service on the cache server at 1:15 AM while testing a config change. Orders failed for 9 minutes, about 2,300 of them, worth roughly ₹11 lakh. The logs said only that `ubuntu` had run the command. Fourteen people could have been `ubuntu`. And when an engineer had left the month before, nobody could cut off their access without changing the key for everyone. Esha realised the real bug was not Redis. It was the idea of a user account itself.

![Map of this topic. At the top is a black header node, User Accounts, pointing to a dashed box with six parts. What an account is, name, UID, home and shell. Three kinds of users, root, system and regular. How a login works, from SSH to shell. Who am I, whoami, id and getent. Esha's shared login, one ubuntu for all. And interview questions, what they really ask.](../images/linux-user-accounts/1796021079611-567268431.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a User Account Actually Is

> 💡 **In one line**
> 
> A Linux user account is an identity, a username mapped to a numeric user ID (UID), that the kernel attaches to every process and file, and that decides what that person or program is allowed to do.

Linux is a multi user system from the ground up. Many people and many programs share one machine at the same time, and the kernel keeps them apart by identity. Every running process carries a UID and group IDs, and every file records an owning UID and GID. The permission rules you learned in Module 4 compare those numbers.

The username is only for humans. The kernel never looks at the name `esha`; it only sees `1001`. Tools such as `ls` and `ps` translate the number back to a name when they print output.

---

## 2. What an Account Is Made Of

![Parts of one account, top to bottom. A black node: username esha, the name people type. It maps to a yellow node: UID 1001, the number the kernel uses. From the UID three white nodes follow: primary group GID 1001, home directory /home/esha, and login shell /bin/bash. All three lead to a yellow node: every process and file is tagged with the UID and GID.](../images/linux-user-accounts/1796021080233-490583493.png)

*The name is for people. The UID is what the kernel enforces.*

- **Username:** the login name, such as `esha`. Lowercase letters, digits, dashes and underscores are the safe choice.
- **UID:** the user ID number. Two names with the same UID are the same user as far as the kernel is concerned.
- **Primary group (GID):** the group that new files get by default. On Ubuntu and RHEL each new user gets a private group with the same name.
- **Home directory:** personal space, usually `/home/esha`; root's home is `/root`.
- **Login shell:** the program started at login, such as `/bin/bash`. Service accounts use `/usr/sbin/nologin` so nobody can log in as them.
- **Comment (GECOS):** a free text field, usually the person's full name.

These fields live in `/etc/passwd`, and the password hash lives separately in `/etc/shadow`. Both files get their own topics later in this module.

---

## 3. Who Am I? Checking Identity

These commands answer the first question on any unfamiliar server. The outputs are from an Ubuntu 24.04 server; your names and numbers will differ.

```bash
whoami
id
getent passwd esha
```

*`whoami` prints your username, `id` shows your UID, primary group and all groups, and `getent passwd` shows the full account record.*

```plaintext
esha
uid=1001(esha) gid=1001(esha) groups=1001(esha),27(sudo),1005(sre)
esha:x:1001:1001:Esha Rao:/home/esha:/bin/bash
```

The `getent` line has seven fields separated by colons: name, password placeholder `x`, UID, GID, comment, home and shell. Prefer `getent` over reading `/etc/passwd` directly, because it also finds accounts from LDAP, FreeIPA or Active Directory when a server is joined to one.

#### Who else is here?

```bash
who
last -n 3
```

*`who` lists users logged in right now. `last` shows recent logins from the login history.*

```plaintext
esha     pts/0        2026-11-30 10:42 (10.0.4.17)
ravi     pts/1        2026-11-30 10:51 (10.0.4.23)
ravi     pts/1        10.0.4.23        Mon Nov 30 10:51   still logged in
esha     pts/0        10.0.4.17        Mon Nov 30 10:42   still logged in
meera    pts/0        10.0.4.31        Sun Nov 29 18:05 - 19:40  (01:35)

wtmp begins Mon Nov  2 09:14:03 2026
```

#### Which user runs each process?

```bash
ps -o user,pid,comm -C sshd,redis-server,nginx
```

*`-C` selects processes by command name, and `-o` picks the columns.*

```plaintext
USER         PID COMMAND
root         812 sshd
redis        874 redis-server
root        1198 nginx
www-data    1203 nginx
www-data    1204 nginx
esha        4405 sshd
```

The nginx master runs as root so it can open port 80, while the workers that handle requests run as `www-data`. Redis has its own `redis` account, and the sshd process serving Esha's session already runs as `esha`.

---

## 4. Three Kinds of Users

| Kind | Typical UID | Examples | Login shell | Used for |
|---|---|---|---|---|
| Root (superuser) | 0 | root | /bin/bash | Full control; the kernel skips most permission checks |
| System or service accounts | 1 to 999 | www-data, redis, sshd, systemd-network | /usr/sbin/nologin | Running daemons with only the access they need |
| Regular users | 1000 and above | esha, ravi, ubuntu | /bin/bash | People who log in and work |
| nobody | 65534 | nobody | /usr/sbin/nologin | Lowest privilege identity for untrusted work |

The ranges come from `/etc/login.defs`, which `useradd` reads when it picks the next free UID.

```bash
grep -E '^(UID_MIN|UID_MAX)' /etc/login.defs
getent passwd www-data redis
```

```plaintext
UID_MIN			 1000
UID_MAX			60000
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
redis:x:110:111::/var/lib/redis:/usr/sbin/nologin
```

Service accounts are the quiet heroes of Linux security. If nginx runs as `www-data` and gets hacked, the attacker gets `www-data`'s rights, not root's. Each daemon gets its own account for exactly this reason.

> **Note**
> 
> The ubuntu user on Ubuntu cloud images, ec2-user on Amazon Linux and the admin user you name when creating an Azure VM are ordinary regular accounts created at first boot with sudo rights. They are meant for the first login, not for a whole team to share forever.

---

## 5. How a Login Becomes a Process

When Esha connects over SSH, the account is the thread that ties every step together.

![Flow in two rows. Top row from left to right: ssh esha@server from Esha's laptop, then the account lookup maps the name to UID 1001, highlighted in yellow, then sshd checks the key in /home/esha/.ssh. Bottom row from left to right: the shell starts running as UID 1001, highlighted in yellow, then the black outcome: every action is logged under the name esha.](../images/linux-user-accounts/1796021080778-316934316.png)

*From the moment the shell starts, everything Esha does carries UID 1001.*

1. **sshd receives the connection** and looks up the account `esha` through the system's account database.
2. **It checks the public key** in `/home/esha/.ssh/authorized_keys` against Esha's private key.
3. **It switches identity** to UID 1001 and Esha's groups, then starts the login shell from the account record.
4. **Every child process inherits** that UID, so files Esha creates are owned by `esha`.
5. **Logs record the name**: sshd logs the login, and sudo logs each elevated command with the real user.

---

## 6. Shared Logins Versus Personal Accounts

|  | One shared account | One account per person |
|---|---|---|
| Who ran a command | Unknown; logs show only the shared name | Logged with the real username |
| Someone leaves | Rotate the key for everyone | Remove one account |
| Different access levels | Impossible; everyone is the same user | Groups and sudo rules per person |
| Audits and compliance | Fails most security reviews | Each action traces to a person |
| Shell history and dotfiles | Everyone shares one history and one set of dotfiles | Each person has their own |

---

## 7. Esha's Fix, Rolled Out to 30 Servers

Esha did not create 14 accounts by hand on 30 machines. That would be 420 manual steps and a guaranteed typo. The team already used Ansible, so the accounts became code.

```yaml
- name: Personal and service accounts
  hosts: all
  become: true
  vars:
    engineers:
      - { name: esha, comment: "Esha Rao" }
      - { name: ravi, comment: "Ravi Kumar" }
      - { name: meera, comment: "Meera Iyer" }
  tasks:
    - name: Create one account per engineer
      ansible.builtin.user:
        name: "{{ item.name }}"
        comment: "{{ item.comment }}"
        shell: /bin/bash
        groups: sudo
        append: true
        create_home: true
      loop: "{{ engineers }}"

    - name: Create a service account for the order API
      ansible.builtin.user:
        name: orders-api
        comment: "Order API service"
        system: true
        shell: /usr/sbin/nologin
        create_home: false

    - name: Remove an engineer who has left
      ansible.builtin.user:
        name: arjun
        state: absent
        remove: true
```

*accounts.yml. `system: true` gives a UID below 1000, `append: true` adds groups without removing existing ones, and `remove: true` deletes the home directory. It passes `ansible-playbook --syntax-check`.*

Each engineer then added their own public key, the shared key was deleted from the `ubuntu` user's `authorized_keys`, and the order API was moved to run as `orders-api` instead of `ubuntu`. A short script lets anyone list the human accounts on a box.

```bash
#!/usr/bin/env bash
set -euo pipefail

getent passwd | awk -F: '$3 >= 1000 && $3 < 65534 {print $1, $3, $7}'
```

*list-humans.sh. It skips system accounts and nobody. It passes shellcheck.*

```plaintext
ubuntu 1000 /bin/bash
esha 1001 /bin/bash
ravi 1002 /bin/bash
meera 1003 /bin/bash
```

Three weeks later, a Redis restart happened again at night. This time Esha ran one command and had the answer in seconds.

```bash
sudo journalctl _COMM=sudo --since today | grep redis
```

```plaintext
Nov 30 23:48:07 ip-10-0-1-23 sudo[48211]:     ravi : TTY=pts/1 ; PWD=/home/ravi ; USER=root ; COMMAND=/usr/bin/systemctl restart redis-server
```

Ravi had restarted Redis on purpose after a planned config change, the outage lasted 4 seconds, and the conversation took two minutes instead of a blame filled morning.

> 💡 **The real lesson**
> 
> An account is not just a way to log in. It is how Linux answers "who did this?" and "what are they allowed to do?". Shared accounts throw both answers away.

---

## 8. Common Myths

**✅ Pros**

- Reality: the kernel only uses the UID; the name is a label for people.
- Reality: most accounts on a server are service accounts that never log in.
- Reality: a cloud default user like ubuntu is a normal account with sudo rights.
- Reality: personal accounts are cheap to create and remove with automation.

**❌ Cons**

- Myth: Linux tracks users by their username.
- Myth: every account in /etc/passwd belongs to a person.
- Myth: the ubuntu or ec2-user account is a special system user.
- Myth: per person accounts are too much work for a small team.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sharing one login and key across a team | No audit trail and painful offboarding | One account and one key per person |
| Running apps as root or as the login user | A bug in the app becomes full server access | Create a service account with a nologin shell |
| Giving two users the same UID | The kernel treats them as one user | Let useradd pick unique UIDs |
| Reading /etc/passwd to find a user | Misses LDAP or directory accounts | Use getent passwd name |
| Different UIDs for one person across servers | Files on shared NFS storage show the wrong owner | Manage accounts centrally or with Ansible |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a UID and why does it matter? | The number the kernel uses for identity; names are only labels |
| System account vs regular account? | UID ranges from login.defs, nologin shell, used to isolate daemons |
| How do you check your identity and groups? | whoami, id, and getent passwd for the full record |
| Why not share one admin account? | No accountability, no per person access, hard offboarding |
| What is UID 0? | root; any account with UID 0 has full root powers whatever its name |

#### A weak answer and a strong one

> A user account is a username and password that lets you log in to Linux.

> A user account is an identity: a name mapped to a UID, with a primary group, home directory and login shell. The kernel enforces permissions on the UID, and every process and file carries it. Root is UID 0, service accounts sit below 1000 with a nologin shell, and people get 1000 and up. At my last job we replaced a shared ubuntu login with per person accounts through Ansible, so sudo logs showed who ran what.

The weak answer describes a login screen. The strong one explains identity as the kernel sees it, covers the account types and ends with a real change.

---

## 11. Try This Today

This takes about 15 minutes on WSL, a Multipass VM or a free tier cloud instance.

- **Know yourself:** run `whoami`, `id` and `getent passwd $USER`, and name each of the seven fields.
- **Count accounts:** run `getent passwd | wc -l`, then the awk line from section 7 to see how few are humans.
- **Find the daemons:** run `ps -eo user,comm --sort=user` and list which services run under their own accounts.
- **Create and remove:** `sudo useradd -m -s /bin/bash lab1`, check it with `id lab1`, then `sudo userdel -r lab1`.

---

## 12. Key Takeaways

- A user account maps a username to a UID, plus a primary group, home directory and login shell.
- The kernel only sees numbers; every process and file is tagged with a UID and GID.
- Root is UID 0, service accounts usually sit below 1000 with a nologin shell, and people start at 1000.
- whoami, id, getent passwd, who and last answer identity questions on any server.
- One account per person and per service gives you audit trails and clean offboarding.
- Next up is **Group Accounts**, which shows how groups bundle users together so you can grant access once instead of person by person.
