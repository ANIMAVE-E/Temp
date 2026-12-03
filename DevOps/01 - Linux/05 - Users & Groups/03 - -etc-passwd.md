# /etc/passwd

*Linux › Users & Groups*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-etcpasswd

Kriti was the only DevOps engineer at a lending startup in Hyderabad with about 40 Linux servers on AWS. In March an external security auditor sent a short request: "List every account that can log in on every server, and confirm that only root has UID 0." The deadline was Friday. Kriti logged in to the first server, opened `/etc/passwd` and saw 34 lines of colon separated text that meant very little.

By Wednesday night Kriti had checked only 15 servers by hand, copying lines into a spreadsheet. On server 12 there was a surprise: an account called `tempadmin` with UID 0, the same power as root, created by a contractor two years earlier and never removed. The same account later turned up on two more servers. Kriti needed a faster and more reliable way to read this file, and a safe way to fix it.

![Map of this topic. At the top is /etc/passwd. Below it are six parts: what the file is, one line per account. The seven fields, from name to login shell. Users versus system accounts, UID ranges and nologin. Editing safely with usermod, vipw and pwck. Kriti's audit, UID 0 on 40 servers. And interview questions, what they really ask.](../images/linux-etcpasswd/1796020863188-30545043.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What /etc/passwd Is

> 💡 **In one line**
> 
> /etc/passwd is the plain text file where Linux keeps one line per local account, holding the username, UID, primary GID, comment, home directory and login shell, but not the password itself.

Every local account on the system, human or service, has a line here. Commands like `ls -l`, `ps` and `id` read this file to turn numbers into names. The login process reads it to find out which UID you get, where your home folder is and which shell to start.

The name is historical. Early Unix systems really did store password hashes in this file. Because almost every program needs to read it, the file has to be readable by everyone, so storing hashes here let any user copy them and try to crack them offline. Modern systems put an `x` in the password field and keep the real hash in `/etc/shadow`, which only root can read. That is the next topic.

```bash
ls -l /etc/passwd /etc/shadow
```

*Compare the permissions of the two files. The outputs are from an Ubuntu 24.04 server; sizes and dates will differ.*

```plaintext
-rw-r--r-- 1 root root   1936 Nov 30 09:41 /etc/passwd
-rw-r----- 1 root shadow 1102 Nov 30 09:41 /etc/shadow
```

---

## 2. The Seven Fields

Each line has exactly seven fields separated by colons. Empty fields are allowed, but the colons must still be there.

![Anatomy of one /etc/passwd line. The black header shows one passwd line, kriti:x:1001:1001:Kriti Rao:/home/kriti:/bin/bash. Below it are the seven fields in three dashed rows, in order. Field 1, username, kriti, in yellow. Field 2, password, x, with the hash in shadow. Field 3, UID 1001, the number the kernel checks, in yellow. Field 4, GID 1001, the primary group. Field 5, GECOS, Kriti Rao, a comment. Field 6, home, /home/kriti. Field 7, shell, /bin/bash started at login, in yellow.](../images/linux-etcpasswd/1796020863843-767203866.png)

*Seven fields, always in this order, always separated by colons.*

| Field | Example | What it means |
|---|---|---|
| 1. Username | kriti | The login name, unique on the system |
| 2. Password | x | x means the hash is in /etc/shadow; never put a hash here |
| 3. UID | 1001 | User ID number; the kernel only ever checks this number |
| 4. GID | 1001 | Primary group ID, looked up in /etc/group |
| 5. GECOS | Kriti Rao,,, | Free text comment: full name, room, phone, separated by commas |
| 6. Home directory | /home/kriti | Where the session starts and dotfiles live |
| 7. Login shell | /bin/bash | Program started at login; nologin blocks interactive login |

The `,,,` you often see in GECOS comes from Debian's `adduser`, which asks for a full name, room number and phones and leaves the unused parts empty. Nothing on the system depends on this field, but `finger` style tools and some audit reports display it.

---

## 3. Reading the File the Right Way

You can read the file directly, but tools that go through the system's name service are safer because they also see users from LDAP, SSSD or Active Directory.

```bash
head -5 /etc/passwd
```

*The first lines on any Ubuntu server are system accounts.*

```plaintext
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
bin:x:2:2:bin:/bin:/usr/sbin/nologin
sys:x:3:3:sys:/dev:/usr/sbin/nologin
sync:x:4:65534:sync:/bin:/bin/sync
```

```bash
getent passwd kriti
cut -d: -f1,3,7 /etc/passwd | tail -3
```

*`getent passwd` asks the name service. `cut -d: -f1,3,7` picks username, UID and shell.*

```plaintext
kriti:x:1001:1001:Kriti Rao,,,:/home/kriti:/bin/bash
ubuntu:1000:/bin/bash
kriti:1001:/bin/bash
deploybot:1002:/bin/bash
```

For real questions, `awk` is the best friend of this file because it splits on colons and compares fields as numbers:

```bash
awk -F: '$3 == 0 {print $1}' /etc/passwd
awk -F: '$3 >= 1000 && $3 < 65534 {print $1, $6}' /etc/passwd
```

*The first finds every UID 0 account. The second lists human users and their home folders, skipping nobody at 65534.*

```plaintext
root
tempadmin
ubuntu /home/ubuntu
kriti /home/kriti
deploybot /home/deploybot
```

---

## 4. Human Users and System Accounts

UID numbers tell you what kind of account you are looking at. The ranges come from `/etc/login.defs`, and these are the defaults on Ubuntu, Debian, RHEL and Amazon Linux.

| UID range | Kind of account | Typical shell |
|---|---|---|
| 0 | root, full control of the system | /bin/bash |
| 1 to 999 | System and service accounts: daemon, www-data, sshd, postgres | /usr/sbin/nologin or /bin/false |
| 1000 to 60000 | Regular human users created with useradd or adduser | /bin/bash or /bin/zsh |
| 65534 | nobody, an unprivileged placeholder account | /usr/sbin/nologin |

Service accounts exist so that nginx, PostgreSQL or your app can run as an unprivileged user. They should never get an interactive shell. On Ubuntu the shell for them is `/usr/sbin/nologin`, which prints "This account is currently not available." and exits. On RHEL it is `/sbin/nologin`, and both paths work on modern systems because `/sbin` points to `/usr/sbin`.

The list of shells that count as valid login shells lives in `/etc/shells`. Tools like `chsh` refuse a shell that is not listed there.

> **Note**
> 
> The kernel does not know about usernames at all. It sees UID 0 and grants full power. A second account with UID 0 is root under another name, whatever it is called.

---

## 5. How Linux Uses the File at Login

When Kriti runs `ssh kriti@10.0.4.17`, the SSH daemon needs to know who kriti is before it can check a key or password.

![Login flow from left to right then down. ssh kriti@server, sshd gets a username. An NSS lookup follows, where nsswitch.conf says to read files. The /etc/passwd line, highlighted in yellow, gives UID, GID, home and shell. Then the password or key check happens, with the hash living in /etc/shadow. Finally the session starts, bash in /home/kriti, shown in black.](../images/linux-etcpasswd/1796020864516-873600496.png)

*The passwd line decides who you become. Shadow and SSH keys decide whether you are allowed in.*

The lookup goes through NSS, the Name Service Switch. The order is set in `/etc/nsswitch.conf`:

```bash
grep '^passwd' /etc/nsswitch.conf
```

```plaintext
passwd:         files systemd
```

`files` means `/etc/passwd`. On servers joined to a directory you will see `sss` here too, which is why a user can log in without having a line in the local file. That is also why `getent passwd` is a better check than `grep`.

---

## 6. Changing Entries the Right Way

Almost every change has a command, and the commands lock the file and keep the related files in step. Use them first.

```bash
sudo usermod -s /usr/sbin/nologin deploybot
sudo usermod -c "Kriti Rao, Platform" kriti
sudo usermod -d /data/home/kriti -m kriti
chsh -s /bin/zsh
```

*Change a shell, the GECOS comment, and the home folder (`-m` moves the files). `chsh` lets users change their own shell.*

When you truly must edit the file by hand, use `vipw`. It locks `/etc/passwd` so no other tool writes at the same time, opens a temporary copy and checks it before saving. `vipw -s` does the same for `/etc/shadow`. Then run `pwck` to check for broken lines:

```bash
sudo pwck -r
```

*`-r` is read only: report problems, change nothing.*

```plaintext
user 'lp': directory '/var/spool/lpd' does not exist
user 'news': directory '/var/spool/news' does not exist
user 'uucp': directory '/var/spool/uucp' does not exist
pwck: no changes
```

Those three warnings are normal on a fresh Ubuntu server. A missing field, a duplicate name or a bad UID would show up here as an error.

---

## 7. Kriti's Audit, Done Properly

On Thursday morning Kriti stopped copying lines and automated the questions instead. This script answers the three things auditors ask most:

```bash
#!/usr/bin/env bash
set -euo pipefail

file="${1:-/etc/passwd}"

echo "UID 0 accounts:"
awk -F: '$3 == 0 {print "  " $1}' "$file"

echo "Accounts with a login shell:"
awk -F: '$7 !~ /(nologin|false|sync)$/ {print "  " $1, $3, $7}' "$file"

echo "Duplicate UIDs:"
cut -d: -f3 "$file" | sort -n | uniq -d | sed 's/^/  /'
```

*passwd-audit.sh: run it on a server, or pass a copied file as the first argument.*

```plaintext
UID 0 accounts:
  root
  tempadmin
Accounts with a login shell:
  root 0 /bin/bash
  ubuntu 1000 /bin/bash
  kriti 1001 /bin/bash
  deploybot 1002 /bin/bash
  tempadmin 0 /bin/bash
Duplicate UIDs:
  0
```

For all 40 servers at once, the same UID 0 check went into an Ansible playbook. The `getent` module reads the passwd database into a fact, and `assert` fails any host where someone besides root has UID 0:

```yaml
---
- name: Audit /etc/passwd on every server
  hosts: all
  become: false
  tasks:
    - name: Read the passwd database
      ansible.builtin.getent:
        database: passwd

    - name: Collect accounts with UID 0
      ansible.builtin.set_fact:
        uid_zero: "{{ getent_passwd | dict2items | selectattr('value.1', 'equalto', '0') | map(attribute='key') | list }}"

    - name: Fail if anyone other than root has UID 0
      ansible.builtin.assert:
        that: uid_zero == ['root']
        fail_msg: "Extra UID 0 accounts: {{ uid_zero }}"
        success_msg: "Only root has UID 0"
```

*In getent_passwd, each username maps to a list of the other six fields, so value.1 is the UID.*

The run took under two minutes and flagged exactly three hosts. Removing the account was the next lesson in itself. `userdel tempadmin` refused, because UID 0 matches every root process:

```plaintext
userdel: user tempadmin is currently used by process 1
```

1. **Lock it first:** `sudo usermod -L -s /usr/sbin/nologin tempadmin` so nobody can use it while you work.
2. **Check for open sessions:** `who` and `last tempadmin` to see recent logins.
3. **Remove the lines safely:** delete the tempadmin line with `sudo vipw`, then the shadow line with `sudo vipw -s`.
4. **Verify:** `sudo pwck -r` and run the audit script again.
5. **Clean up:** archive and remove `/home/tempadmin` and any SSH keys it held.

> 💡 **What changed**
> 
> Kriti sent the auditor a report covering all 40 servers on Thursday afternoon, a day early. The playbook now runs every night from a CI job, so a new UID 0 account would fail the job within hours instead of hiding for two years.

---

## 8. Common Myths

**✅ Pros**

- Reality: modern systems keep only an x in /etc/passwd; hashes live in /etc/shadow.
- Reality: any account with UID 0 is root, whatever its name is.
- Reality: the file must be world readable, or name lookups break for normal users.
- Reality: a user can exist only in LDAP or SSSD and still log in.

**❌ Cons**

- Myth: /etc/passwd holds everyone's passwords.
- Myth: only the account named root is dangerous.
- Myth: making /etc/passwd readable only by root makes the server safer.
- Myth: if a user is not in /etc/passwd, they cannot log in.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing with nano or vi directly | A typo or parallel write can lock everyone out | Use usermod, or vipw when you must edit |
| chmod 600 on /etc/passwd | ls shows numbers and many programs fail | Keep it 644, owned by root |
| Searching only for the name root | A second UID 0 account goes unnoticed | Check field 3 with awk -F: '$3 == 0' |
| Giving service accounts /bin/bash | A stolen app password becomes a shell | Use /usr/sbin/nologin for services |
| Using grep instead of getent | Directory users look missing | Use getent passwd NAME |
| Deleting a line and forgetting shadow | Leftover entries confuse tools and audits | Use userdel, or vipw then vipw -s and pwck |

---

## 10. Interview Questions on This Topic

This file is a favourite in Linux and security rounds because it tests basics and judgement together.

| Question | What a strong answer includes |
|---|---|
| What are the fields in /etc/passwd? | All seven in order, and that x points to /etc/shadow |
| Why are hashes not in /etc/passwd? | The file is world readable, so hashes moved to root only /etc/shadow |
| How do you find all root equivalent users? | awk -F: '$3 == 0' because the kernel checks the UID, not the name |
| How do you stop a service account logging in? | Set the shell to /usr/sbin/nologin and lock the password |
| How do you edit the file safely? | usermod and chsh first, vipw for manual edits, pwck to verify |

#### A weak answer and a strong one

> /etc/passwd is the file that stores usernames and passwords for Linux users.

> It has one line per local account with seven fields: username, an x for the password, UID, primary GID, GECOS, home and shell. The real hash moved to /etc/shadow because passwd must be world readable. In an audit I check field 3 for extra UID 0 accounts with awk, and I use getent so LDAP users are included. Last quarter that check found a forgotten tempadmin with UID 0 on three servers.

The weak answer repeats the old myth. The strong one lists the fields, explains why shadow exists and shows the candidate has used the file to find a real problem.

---

## 11. Try This Today

Use any Linux box: WSL, a Multipass VM or a free tier cloud instance. About 15 minutes.

- **Read it:** `cat /etc/passwd` and count the accounts with `wc -l /etc/passwd`.
- **Split it:** `awk -F: '{print $1, $3, $7}' /etc/passwd` and mark which accounts are human.
- **Hunt for root:** `awk -F: '$3 == 0' /etc/passwd`. You should see only root.
- **Make a test user:** `sudo useradd -m -s /usr/sbin/nologin testsvc`, then `getent passwd testsvc` and try `sudo su - testsvc`.
- **Check health:** run `sudo pwck -r` and read every warning. Then remove the test user with `sudo userdel -r testsvc`.

---

## 12. Key Takeaways

- /etc/passwd has one line per local account with seven colon separated fields.
- The x in field 2 means the real hash is in /etc/shadow; the file itself stays world readable.
- The kernel checks the UID, so any account with UID 0 is root.
- Service accounts use UIDs below 1000 and a nologin shell.
- Change entries with usermod and chsh, use vipw for manual edits and pwck to verify.
- Next up is **/etc/shadow**, which opens the root only file that holds password hashes, ageing rules and account locks.
