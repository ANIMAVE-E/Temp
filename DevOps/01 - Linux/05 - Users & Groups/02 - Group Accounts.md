# Group Accounts

*Linux › Users & Groups*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-group-accounts

Om joined a logistics software company in Pune as its second DevOps engineer. The product ran on four Ubuntu servers, and nine engineers could SSH into them. On day three Om noticed something odd: the release folder `/srv/app/releases` had permissions `drwxrwxrwx`. Someone had run `chmod -R 777` two years earlier to stop "permission denied" complaints.

Two weeks later a support engineer ran an rsync cleanup script from the wrong folder. Because every user on the box could write there, the script deleted the current release and the app went down for 35 minutes. Around 3,000 warehouse staff could not scan parcels during the morning shift. Then a security audit arrived with one line in red: "world writable application directories on production". Om had to fix it without blocking the six people who really needed to deploy. The tool for that job is the Linux group.

![Map of this topic. At the top is Group Accounts. Below it are six parts: what a group is, a named list of users. Two kinds of group, primary and supplementary. Group commands, groupadd and groupdel. Managing members with usermod -aG and gpasswd. Shared team folders with setgid and mode 2775. And interview questions, what they really ask.](../images/linux-group-accounts/1796020657428-900086451.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Group Account Is

> 💡 **In one line**
> 
> A group account is a named list of users with its own numeric ID, the GID, so you can give file and command permissions to a whole team at once instead of to each person.

Every file on Linux has one owner and one **group**. Its permission bits come in three sets: owner, group and others. If you only had owners and others, the only way to let six people edit a folder would be to open it to everyone, which is exactly what went wrong at Om's company.

A group fixes this. You create a group called `deployers`, put the six engineers in it, make the folder belong to that group and give the group write access. Everyone else gets read only. When someone joins or leaves the team, you change the group membership, not the files.

Like users, groups are really numbers. The kernel stores and checks the GID; the name `deployers` is only a friendly label kept in `/etc/group`. On most distributions, groups for real people start at GID 1000, and groups below that are system groups such as `sudo`, `adm` or `www-data`. The exact ranges come from `GID_MIN` and `SYS_GID_MAX` in `/etc/login.defs`.

---

## 2. Primary and Supplementary Groups

Each user has exactly one **primary group** and can be in many **supplementary groups**.

- **Primary group:** stored as the GID field in `/etc/passwd`. New files you create get this group by default. On Ubuntu, RHEL and most modern distributions, `useradd` creates a private group with the same name as the user, so user om gets primary group om.
- **Supplementary groups:** listed in `/etc/group`. They give extra access, such as `sudo` for admin rights or `deployers` for the release folder, but they do not change the group on new files.

|  | Primary group | Supplementary group |
|---|---|---|
| How many per user | Exactly one | Zero or many |
| Where it is stored | Fourth field of /etc/passwd | Last field of the group's line in /etc/group |
| Used for new files | Yes, by default | No, unless the directory has setgid |
| Changed with | usermod -g | usermod -aG or gpasswd -a |
| Typical example | om (private group) | sudo, docker, deployers |

---

## 3. Reading Group Information

Before changing anything, Om checked who was in which group. These three commands answer almost every question. The outputs are from an Ubuntu 24.04 server on AWS; your names and numbers will differ.

```bash
id
id om
groups om
```

*`id` shows your UID, primary GID and every group. `groups` prints just the group names for a user.*

```plaintext
uid=1000(ubuntu) gid=1000(ubuntu) groups=1000(ubuntu),4(adm),24(cdrom),27(sudo),30(dip),105(lxd)
uid=1002(om) gid=1002(om) groups=1002(om)
om : om
```

```bash
getent group sudo
getent group 27
```

*`getent group` looks up a group by name or GID. It also works when groups come from LDAP or SSSD, not just local files.*

```plaintext
sudo:x:27:ubuntu
sudo:x:27:ubuntu
```

Each line has four fields separated by colons: group name, a password placeholder (`x`), the GID, and a comma separated list of supplementary members. Users whose *primary* group this is are not listed here; they are linked through `/etc/passwd` instead. You will read this file field by field in a later topic.

---

## 4. Creating, Changing and Deleting Groups

Three commands manage the groups themselves. All of them need root, so run them with `sudo`.

```bash
sudo groupadd -g 2001 deployers
sudo groupadd -r backupsvc
getent group deployers backupsvc
```

*`-g` picks a fixed GID. `-r` creates a system group with a GID from the system range.*

```plaintext
deployers:x:2001:
backupsvc:x:989:
```

Om chose GID 2001 on purpose. With four servers and an NFS share between them, the same group name must have the same number everywhere, because files on disk store the number, not the name. If `deployers` were 1005 on one box and 1007 on another, the shared files would show the wrong group on half the fleet.

```bash
sudo groupmod -n release-team deployers
sudo groupmod -g 2101 release-team
sudo groupdel backupsvc
```

*`groupmod -n` renames, `groupmod -g` changes the GID, `groupdel` removes a group.*

Two things to know. First, `groupmod -g` does not change files on disk; files that had the old GID now show a bare number, so you fix them with `find / -gid 2001 -exec chgrp release-team {} +`. Second, you cannot delete a group that is still somebody's primary group:

```plaintext
groupdel: cannot remove the primary group of user 'om'
```

> **Note**
> 
> On Debian and Ubuntu you will also see `addgroup` and `adduser om deployers`. These are friendly wrappers around the same tools. Scripts and automation usually use `groupadd` and `usermod` because they behave the same on every distribution.

---

## 5. Adding and Removing Members

This is where most real mistakes happen. The command to add a user to a supplementary group is:

```bash
sudo usermod -aG deployers riya
id riya
```

*`-G` sets supplementary groups and `-a` means append. Always use them together.*

```plaintext
uid=1003(riya) gid=1003(riya) groups=1003(riya),27(sudo),2001(deployers)
```

Without `-a`, `usermod -G deployers riya` *replaces* all of Riya's supplementary groups with just deployers. Riya silently loses `sudo`, and you find out when Riya cannot run an urgent fix at midnight.

The `gpasswd` tool is a safer choice for adding and removing one member at a time, because it only ever touches the group you name:

```bash
sudo gpasswd -a arjun deployers
sudo gpasswd -d sameer deployers
```

```plaintext
Adding user arjun to group deployers
Removing user sameer from group deployers
```

#### The re-login gotcha

Group membership is read when a session starts. If Riya is already logged in when you add the group, Riya's shell still has the old list and gets "Permission denied". The fix is to log out and back in, or start a new shell with the group using `newgrp deployers`. Long running services are the same: a process started before the change keeps its old groups until it restarts.

![Flow of a group change from left to right then down: usermod -aG adds riya to deployers. The file /etc/group is updated and now reads deployers:x:2001:om,riya. The old session still has the old groups, shown in grey. A new login reads the groups again, highlighted in yellow. Finally access works and id shows deployers.](../images/linux-group-accounts/1796020659221-172844941.png)

*Changing a group edits a file. Sessions only see it after a fresh login.*

---

## 6. How the Kernel Uses Groups

When a process opens a file, the kernel compares the process's IDs with the file's owner and group, and picks exactly one set of permission bits.

![Decision flow of a permission check from top to bottom. A process wants to write and runs as riya with group deployers. Check 1 asks whether riya is the file owner. If yes, the owner bits are used. If no, check 2, highlighted in yellow, asks whether the file group is in riya's groups. If yes, the group bits rwx for deployers are used and the final black box says write allowed, the kernel says yes. If no, the other bits r-x for everyone else are used, shown in grey.](../images/linux-group-accounts/1796020658548-749375153.png)

*The kernel checks owner first, then group, then others, and stops at the first match.*

The order matters. If the owner bits deny write, the owner cannot write even if the group bits allow it, because the kernel never reaches the group check. Root skips these checks, which is why testing as root hides permission problems.

| Command | What it does | Needs root |
|---|---|---|
| id, groups | Show a user's groups | No |
| getent group NAME | Show one group line, including LDAP groups | No |
| groupadd -g GID NAME | Create a group with a fixed GID | Yes |
| groupmod -n NEW OLD | Rename a group | Yes |
| groupdel NAME | Delete a group | Yes |
| usermod -aG NAME USER | Add a user to a supplementary group | Yes |
| gpasswd -d USER NAME | Remove one user from a group | Yes |
| newgrp NAME | Start a shell with that group active | No, if you are a member |
| chgrp NAME FILE | Change a file's group | Owner or root |

---

## 7. Om's Fix: A Shared Team Folder

Here is how Om replaced the 777 folder. The whole change took about 20 minutes per server, and then about 5 once it was automated.

1. **Create the group with a fixed GID:** `groupadd -g 2001 deployers` on every server.
2. **Add only the six deploy engineers:** `usermod -aG deployers` for each of them.
3. **Give the folder to the group:** `chown root:deployers /srv/app/releases`.
4. **Set mode 2775:** group can write, others can only read, and the leading 2 is the setgid bit.
5. **Fix existing files:** `chgrp -R deployers` and `chmod -R g+w,o-w` on the old contents.
6. **Ask the team to log in again** and check with `id`.

The setgid bit on a directory is the clever part. Without it, a file Riya creates gets Riya's primary group, `riya`, and Arjun cannot edit it. With setgid, every new file and folder inside inherits the directory's group, `deployers`.

```bash
#!/usr/bin/env bash
set -euo pipefail

group="deployers"
dir="/srv/app/releases"

if ! getent group "$group" >/dev/null; then
  groupadd -g 2001 "$group"
fi

for u in om riya arjun; do
  usermod -aG "$group" "$u"
done

mkdir -p "$dir"
chown root:"$group" "$dir"
chmod 2775 "$dir"
ls -ld "$dir"
```

*Run as root. It is safe to run twice: the group is only created if it does not exist.*

```plaintext
drwxrwsr-x 2 root deployers 4096 Nov 30 10:12 /srv/app/releases
```

The `s` in the group position, `rws`, shows setgid is on. For four servers Om did not want to SSH into each one, so the same change went into an Ansible playbook:

```yaml
---
- name: Shared release directory for the deploy team
  hosts: all
  become: true
  tasks:
    - name: Create the deployers group with a fixed GID
      ansible.builtin.group:
        name: deployers
        gid: 2001
        state: present

    - name: Add team members to deployers
      ansible.builtin.user:
        name: "{{ item }}"
        groups: deployers
        append: true
      loop:
        - om
        - riya
        - arjun

    - name: Create the release directory with setgid
      ansible.builtin.file:
        path: /srv/app/releases
        state: directory
        owner: root
        group: deployers
        mode: "2775"
```

*`append: true` is the Ansible version of `-a`. Leave it out and Ansible replaces the user's other groups.*

> 💡 **What changed**
> 
> The support engineer's rsync script now fails with Permission denied instead of deleting a release. The six deployers work as before. When an engineer left the team the next month, Om ran one gpasswd -d on each server through Ansible, and the audit line turned green.

---

## 8. Common Myths

**✅ Pros**

- Reality: group changes reach a session only after a new login or newgrp.
- Reality: the docker group is effectively root, so add people to it with care.
- Reality: files store the GID number, so the same name needs the same GID on every server.
- Reality: a group with clear members is safer and easier than chmod 777.

**❌ Cons**

- Myth: once you run usermod, the user's open terminal gets the new group straight away.
- Myth: the docker group is a harmless convenience group.
- Myth: the group name is what gets saved on disk.
- Myth: opening a folder to everyone is fine on a private server.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| usermod -G without -a | The user loses sudo and other groups | Always use usermod -aG, or gpasswd -a |
| Testing right after adding a group | Still Permission denied, so you add more permissions | Log in again or use newgrp, then check id |
| Different GIDs on each server | Shared and NFS files show the wrong group | Pick a fixed GID with groupadd -g |
| Shared folder without setgid | New files get the creator's private group | Use chmod 2775 on the directory |
| Ignoring umask | New files are not group writable | Check umask shows 0002 for the team or set it in the deploy script |
| Adding everyone to docker or sudo | Every account becomes a root path | Keep powerful groups small and reviewed |

---

## 10. Interview Questions on This Topic

Groups come up whenever an interviewer moves from "what is chmod" to real access control.

| Question | What a strong answer includes |
|---|---|
| Primary vs supplementary group? | One primary in /etc/passwd used for new files, many supplementary in /etc/group for extra access |
| How do you add a user to a group? | usermod -aG or gpasswd -a, and why -a matters |
| User added but still denied. Why? | Old session keeps old groups; log in again, newgrp, or restart the service |
| How do you share a folder with a team? | Group ownership, mode 2775, setgid so new files inherit the group |
| Why keep GIDs the same across servers? | Files store numbers; NFS and shared disks need matching GIDs |

#### A weak answer and a strong one

> To give a team access I would make the folder 777 so everyone can write, or add them all to sudo.

> I would create a group with a fixed GID like 2001 on every server, add the engineers with usermod -aG, set the folder to root:deployers with mode 2775 so setgid keeps new files in the group, and ask them to log in again. I manage it in Ansible with append true so nobody loses other groups. I did exactly this to replace a 777 release folder after an outage.

The strong answer names exact flags, explains setgid and fixed GIDs and ends with a real fix.

---

## 11. Try This Today

You need any Linux box where you have sudo: WSL, a Multipass VM or a free tier cloud instance. It takes about 15 minutes.

- **Create two users:** `sudo useradd -m alice` and `sudo useradd -m bob`.
- **Create a team group:** `sudo groupadd -g 2001 devteam`, then `sudo usermod -aG devteam alice` and `sudo gpasswd -a bob devteam`.
- **Make a shared folder:** `sudo mkdir /srv/shared`, `sudo chown root:devteam /srv/shared`, `sudo chmod 2775 /srv/shared`.
- **Test it:** `sudo -u alice touch /srv/shared/a.txt`, then `ls -l /srv/shared` and confirm the file group is devteam.
- **Break it on purpose:** run `sudo usermod -G devteam alice` on a user that has other groups, check `id`, and see what disappeared.

---

## 12. Key Takeaways

- A group is a named list of users with a GID, used to give a whole team the same access.
- Every user has one primary group for new files and any number of supplementary groups.
- Use usermod -aG or gpasswd -a; plain -G replaces every other group.
- Group changes apply after a new login, newgrp or a service restart.
- For shared folders, use group ownership, mode 2775 and the setgid bit, never 777.
- Next up is **/etc/passwd**, which shows the file where every user account, its UID, primary group, home folder and shell are stored.
