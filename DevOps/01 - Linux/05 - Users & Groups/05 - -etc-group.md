# /etc/group

*Linux › Users & Groups*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-etcgroup

Nitya was the only SRE on the platform team at a logistics startup in Pune. The company ran a delivery app used by about 9,000 riders, and every release went out through a Jenkins pipeline that logged in as a user called `deploy` and ran Docker on six application servers. One Tuesday morning a teammate wanted to take a former intern out of the `docker` group on all six machines. Instead of a proper tool, the teammate looped over the servers with `sudo sed -i '/intern/d' /etc/group`.

The command removed the intern's own group line. It also removed the whole `docker` line, because that line contained the word intern in its member list. Within minutes every deploy failed with *permission denied while trying to connect to the Docker daemon socket*. For 48 minutes no release could go out, and two bug fixes for the rider app sat in the queue. Nitya fixed it, but the real lesson was about one small text file that most people never open: `/etc/group`.

![Map of this topic. In the centre is /etc/group. Around it are six parts: the four fields, name, x, GID and members. Who gets listed, primary versus supplementary groups. How login uses it, through NSS, initgroups and the kernel. Changing groups safely with gpasswd, vigr and grpck. Nitya's fix for the docker group on six servers. And interview questions, what they really ask.](../images/linux-etcgroup/1796021177642-734433575.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What /etc/group Is

> 💡 **In one line**
> 
> /etc/group is the plain text file where Linux stores every local group: its name, its numeric group ID (GID) and the list of users who belong to it as an extra, supplementary group.

In the previous topics you saw that `/etc/passwd` holds users and `/etc/shadow` holds their password hashes. `/etc/group` is the matching file for groups. Each line describes one group. Tools like `ls -l`, `id` and `chgrp` read it to turn group names into GIDs and back.

The file is owned by root and is world readable, mode `644`. Anyone can read it, because programs run by normal users need to look up group names. Only root can change it. There are no passwords in it any more; those moved to `/etc/gshadow` long ago.

> The kernel never reads /etc/group. It only knows numbers. The file exists so that people and programs can use names.

---

## 2. The Four Fields

Every line has exactly four fields separated by colons. Here are the first lines and a few custom ones from an Ubuntu 24.04 server; the system groups at the top look the same on most Debian based machines.

```bash
head -5 /etc/group
grep -E '^(sudo|docker|devops):' /etc/group
```

*`head` shows the first lines. `grep -E` with `^name:` matches a group by its exact name at the start of the line.*

```plaintext
root:x:0:
daemon:x:1:
bin:x:2:
sys:x:3:
adm:x:4:syslog,ubuntu
sudo:x:27:ubuntu,nitya
docker:x:988:deploy,nitya
devops:x:2001:nitya,deploy,rahul
```

| Field | Example | Meaning |
|---|---|---|
| 1. Group name | docker | The name people type. Must be unique on the machine |
| 2. Password | x | Placeholder. A real group password, if any, lives in /etc/gshadow |
| 3. GID | 988 | The number the kernel actually uses for permission checks |
| 4. Member list | deploy,nitya | Comma separated users with this as a supplementary group. No spaces |

Notice the empty fourth field on `root:x:0:`. The trailing colon is still there. A line with three colons is valid; a line with two or with a space after a comma is broken, and tools may skip it or misread it.

GID ranges follow the same idea as UIDs. On Ubuntu and RHEL, groups created for normal people get GIDs from `1000` upward, and system groups created by packages, like `docker` above, get numbers below 1000. The limits live in `/etc/login.defs`.

```bash
grep -E '^GID_(MIN|MAX)' /etc/login.defs
```

```plaintext
GID_MIN                  1000
GID_MAX                 60000
```

---

## 3. Who Gets Listed and Who Does Not

This is the part that confuses most beginners. A user can belong to a group in two different ways, and only one of them shows up in `/etc/group`.

- **Primary group:** set by the GID field in the user's line in `/etc/passwd`. New files the user creates get this group. The user is usually *not* written in that group's member list.
- **Supplementary groups:** every group whose fourth field in `/etc/group` names the user. These add extra access, like `sudo` or `docker`.

```bash
grep '^deploy:' /etc/passwd
grep '^deploy:' /etc/group
id deploy
```

*The fourth field in passwd is 1001. The deploy group line has an empty member list, yet `id` still shows deploy in group 1001.*

```plaintext
deploy:x:1001:1001:Jenkins deploy user:/home/deploy:/bin/bash
deploy:x:1001:
uid=1001(deploy) gid=1001(deploy) groups=1001(deploy),988(docker),2001(devops)
```

So if you want the full answer to "who is in group devops?", you must check two places: the member list in `/etc/group`, and every user in `/etc/passwd` whose GID field is 2001. A quick `grep devops /etc/group` alone can miss people.

---

## 4. Reading Group Data the Right Way

Reading the file directly works on a simple server. In companies that use LDAP, FreeIPA or Active Directory through SSSD, many groups are not in the file at all. The safer habit is to ask through NSS, the same lookup system that every program uses.

```bash
getent group docker
getent group 2001
groups nitya
id -nG deploy
```

*`getent group` takes a name or a GID. `groups` and `id -nG` list every group a user belongs to, primary included.*

```plaintext
docker:x:988:deploy,nitya
devops:x:2001:nitya,deploy,rahul
nitya : nitya adm sudo docker devops
deploy docker devops
```

To list only human made groups with their members, filter on the GID field with `awk`. GID 65534 is `nogroup`, so it is left out.

```bash
awk -F: '$3 >= 1000 && $3 < 65534 {print $1, $3, $4}' /etc/group
```

```plaintext
ubuntu 1000 
deploy 1001 
nitya 1002 
devops 2001 nitya,deploy,rahul
```

| Command | Reads | Best for |
|---|---|---|
| cat or grep /etc/group | Only the local file | Quick look on a plain server |
| getent group NAME | Every NSS source: files, sss, ldap | The true answer on any machine |
| id USER | Database lookup for that user | UID, primary GID and all groups with numbers |
| id (no user) | The current shell's own process | What this session can actually use right now |
| groups USER | Database lookup for that user | A short list of group names |

---

## 5. How Linux Uses the File at Login

When a user logs in, or a service starts as some user, Linux builds that process's list of groups once. The login program calls `initgroups()`, which asks NSS for every group that names the user. On a default Ubuntu 24.04 server `/etc/nsswitch.conf` has the line `group: files systemd`, so the local file is read first.

![Flow from top to bottom: a new login or session, where deploy starts a shell. An NSS group lookup, where nsswitch.conf says files. /etc/group is scanned for every line listing deploy, highlighted in yellow. initgroups builds a list, GIDs 1001 and 988. The kernel stores the list on the process and it stays fixed, highlighted in yellow. Finally the access check, where docker.sock allows group 988 to read and write.](../images/linux-etcgroup/1796021178334-736340707.png)

*Group membership is read once at login, then the kernel keeps the numbers on the process.*

From then on the kernel never looks at the file again for that process. When the process opens `/var/run/docker.sock`, the kernel compares the socket's group number, 988, with the numbers stored on the process. That has two big effects.

- Adding a user to a group does nothing for shells and services that are already running. The user must log in again, or the service must restart.
- If a group line disappears, files keep their numeric GID. `ls -l` simply prints the number because there is no name to show.

```bash
ls -l /var/run/docker.sock
```

*Run after the docker line was deleted on Nitya's servers. The socket still belongs to GID 988, but there is no name for it.*

```plaintext
srw-rw---- 1 root 988 0 Nov 30 09:12 /var/run/docker.sock
```

> **Note**
> 
> To pick up a new group without logging out, run `newgrp docker`. It starts a new shell with that group added. For services, restart them with `systemctl restart` so the new process reads the groups again.

---

## 6. /etc/gshadow and the Backup Files

The `x` in field two points to `/etc/gshadow`. That file has its own line for each group with four fields: name, password hash, group administrators and members. Group passwords are almost never used today; a `!` or `*` there simply means no password.

```bash
ls -l /etc/group /etc/gshadow /etc/group-
sudo grep '^docker:' /etc/gshadow
```

*Taken on one of Nitya's servers the week before the incident, while the intern was still a member.*

```plaintext
-rw-r--r-- 1 root root   912 Nov 23 11:40 /etc/group
-rw-r--r-- 1 root root   905 Nov 16 15:02 /etc/group-
-rw-r----- 1 root shadow 765 Nov 23 11:40 /etc/gshadow
docker:!::deploy,intern,nitya
```

| File | Permissions on Ubuntu | What it holds |
|---|---|---|
| /etc/group | 644 root root | Name, x, GID, members |
| /etc/gshadow | 640 root shadow | Name, password hash, admins, members |
| /etc/group- | 644 root root | Copy of the previous version, written by shadow tools |
| /etc/gshadow- | 640 root shadow | Previous version of gshadow |
| /etc/login.defs | 644 root root | GID_MIN, GID_MAX and other defaults |

The member lists in `/etc/group` and `/etc/gshadow` must agree. Tools like `gpasswd` and `groupmod` update both together. A hand edit with `sed` changes only one, which is exactly how Nitya's servers ended up out of sync.

---

## 7. Changing Groups Safely, and Nitya's Fix

Never edit `/etc/group` with `sed`, `echo >>` or a normal editor. Use tools that lock the file, update gshadow too and write the backup copy.

```bash
sudo groupadd -g 2001 devops
sudo gpasswd -a deploy docker
sudo gpasswd -d intern docker
sudo gpasswd -M nitya,deploy,rahul devops
sudo grpck -r
```

*`groupadd -g` creates a group with a fixed GID. `gpasswd -a` adds one member, `-d` removes one, `-M` replaces the whole list. `grpck -r` checks both files without changing anything.*

```plaintext
Adding user deploy to group docker
Removing user intern from group docker
```

When a hand edit is truly needed, `sudo vigr` opens `/etc/group` in your editor with a lock held, and `sudo vigr -s` does the same for gshadow.

![Safe change flow in two rows. First row: need a change, add or remove a member. Use a tool, gpasswd or groupadd, highlighted in yellow. Files locked, both /etc/group and /etc/gshadow updated. Second row: verify with grpck -r and getent, highlighted in yellow. Fresh session, log in again or restart the service. Access works, id shows the group.](../images/linux-etcgroup/1796021179007-733810750.png)

*The tool updates both files; a fresh session makes the change real.*

#### Nitya's 48 minute outage, replayed properly

Here is how Nitya brought the docker group back on all six servers without guessing.

1. **Confirm the damage:** `sudo grpck -r` reported a gshadow line with no matching group line.
2. **Compare with the backup:** the last change made with a proper tool was a week old, so `/etc/group-` still had the missing lines.
3. **Restore under a lock:** `sudo vigr`, paste the two deleted lines back exactly, save.
4. **Do the original job correctly:** `sudo gpasswd -d intern docker`.
5. **Verify:** `grpck -r` prints nothing and `getent group docker` shows `deploy,nitya`.
6. **Refresh sessions:** restart the Jenkins agent so its process builds a new group list.

```bash
sudo grpck -r
sudo diff /etc/group- /etc/group
```

```plaintext
no matching group file entry in /etc/group
delete line 'docker:!::deploy,intern,nitya'? No
grpck: no changes
27d26
< docker:x:988:deploy,intern,nitya
31d29
< intern:x:1005:
```

To make sure all six servers matched after the fix, Nitya wrote a tiny check that the pipeline now runs before each deploy.

```bash
#!/usr/bin/env bash
set -euo pipefail

group="${1:?usage: check-group.sh GROUP USER...}"
shift

for user in "$@"; do
  if id -nG "$user" | tr ' ' '\n' | grep -qx "$group"; then
    echo "OK      $user is in $group"
  else
    echo "MISSING $user is not in $group"
  fi
done
```

*check-group.sh: run as `./check-group.sh docker deploy nitya`. It passes shellcheck.*

```plaintext
OK      deploy is in docker
OK      nitya is in docker
```

> 💡 **What changed**
> 
> The file and the servers were the same. What changed was the method: a locked tool instead of sed, a check with grpck, and a fresh session so the kernel saw the new list. The next release went out 6 minutes after the fix.

---

## 8. Common Myths

**✅ Pros**

- Reality: the kernel uses GIDs; the file only maps names to numbers.
- Reality: primary group members are usually not listed, so check /etc/passwd too.
- Reality: running shells and services keep their old group list until they restart.
- Reality: on LDAP or SSSD machines, getent shows groups the file never contains.

**❌ Cons**

- Myth: the kernel reads /etc/group on every file access.
- Myth: the member list shows everyone who is in the group.
- Myth: a group change works the moment you save it.
- Myth: if a group is not in /etc/group, it does not exist.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing with sed or echo | Wrong lines vanish and gshadow goes out of sync | Use gpasswd, groupmod or vigr |
| Spaces after commas in members | The user after the space is not matched | Write deploy,nitya with no spaces |
| usermod -G without -a | Every other supplementary group is removed | Use usermod -aG or gpasswd -a |
| Expecting instant access | Running shells still get permission denied | Log in again, newgrp, or restart the service |
| Different GIDs on each server | Shared NFS files show the wrong group | Create groups with a fixed GID using groupadd -g |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the fields in /etc/group? | Name, password placeholder x, GID, comma separated member list |
| Why is a user missing from a group's member list? | It is the primary group, set in /etc/passwd field four |
| User added to docker but still denied. Why? | Groups are read at login; re-login, newgrp or restart the service |
| What is /etc/gshadow? | Root only file with group password hash, admins and members |
| How do you check group files are consistent? | grpck, and getent group to see every NSS source |

#### A weak answer and a strong one

> /etc/group stores groups and the users in them. To add someone I just edit the file.

> /etc/group has four fields: name, x, GID and supplementary members. Primary membership comes from the GID in /etc/passwd, so the list is not the full picture; getent and id give the real answer. I change membership with gpasswd so gshadow stays in sync, verify with grpck, and remember the user needs a fresh session. I once restored a deleted docker line with vigr after a sed loop broke deploys on six servers.

The strong answer explains the fields, catches the primary group trap, names the safe tools and ends with a real incident.

---

## 11. Try This Today

Use a free Ubuntu VM, WSL or a free tier cloud instance. It takes about 15 minutes.

- **Read:** run `head /etc/group` and `getent group sudo`, and name all four fields out loud.
- **Create:** `sudo groupadd -g 2500 labteam`, then `sudo gpasswd -a $USER labteam`.
- **Observe:** run `id` and see labteam is missing, then `newgrp labteam` and run `id` again.
- **Check:** run `sudo grpck -r` and `sudo diff /etc/group- /etc/group` to see what the tool changed.
- **Clean up:** `sudo groupdel labteam`.

---

## 12. Key Takeaways

- /etc/group has four fields: name, x, GID and a comma separated member list.
- The member list holds supplementary members only; primary groups come from /etc/passwd.
- Use getent group and id for the real answer, especially on LDAP or SSSD machines.
- Change groups with gpasswd, groupadd or vigr, never sed, and verify with grpck.
- Group lists are built at login, so a fresh session is needed before new access works.
- Next up is **useradd**, which creates new user accounts with the right home folder, shell, primary group and supplementary groups in one command.
