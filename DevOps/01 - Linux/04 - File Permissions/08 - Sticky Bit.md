# Sticky Bit

*Linux › File Permissions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-sticky-bit

Zara was a data engineer at a logistics analytics startup in Pune. The team shared one Ubuntu server where eight analysts dropped their daily CSV exports into a folder called `/srv/exports`. Months earlier someone had hit a permission error and fixed it the quick way with `chmod 777`. Everyone could write there, and nobody thought about it again.

One Friday at 6:40 PM an intern ran a small cleanup script meant to clear their own old files. The script ran `rm -f /srv/exports/*.csv`. It deleted 214 files, about 3.6 GB of reports from seven other people. Rebuilding them took 11 hours over the weekend, and a client dashboard for a ₹40 lakh account went out late on Monday. Zara was asked one question in the review: how do we let everyone write into a shared folder without letting anyone delete other people's files? The answer is one bit.

![Map of this topic. At the top is a black header node, Sticky Bit, pointing to a dashed box with six parts. What it does, only owners can delete. Reading the mode, t, T and 1777. Setting it, chmod plus t and octal. The /tmp example, why every server has it. Zara's shared folder, sticky plus setgid. And interview questions, what they really ask.](../images/linux-sticky-bit/1796020747718-305584510.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Sticky Bit Actually Is

> 💡 **In one line**
> 
> The sticky bit is a special permission on a directory that lets users delete or rename only the files they own, even when everyone has write permission on that directory.

Linux has three special bits on top of read, write and execute: **SUID**, **SGID** and the **sticky bit**. You met the first two in the last two topics. The sticky bit has octal value `1000`.

The name is historical. On old Unix systems, setting it on a program asked the kernel to keep the program's code "stuck" in swap so it started faster. Modern Linux ignores the sticky bit on regular files completely. Today it only matters on **directories**, and there it does one job: it protects files from being removed or renamed by people who do not own them.

---

## 2. Why Write on a Directory Means Delete

This is the part that surprises most beginners. Deleting a file does not need any permission on the file itself. A directory is just a list of names pointing to files, and removing a name from that list is a change to the directory. So the rule on Linux is simple: if you have write and execute permission on a directory, you can delete or rename any file inside it, even a file owned by someone else that you cannot read.

That is exactly what happened in Zara's team. The folder was `777`, so the intern could remove everyone's files. The sticky bit adds one extra check.

![Decision flow from top to bottom. Start, black node: rm or mv a file inside a directory. First check: write and execute on the directory? If no, grey node: refused, Permission denied. If yes, yellow check: sticky bit set on the directory? If no, the file is removed no matter who owns it. If yes, yellow check: owner of the file or the directory, or root? If yes, removed, allowed by ownership. If no, black node: blocked, Operation not permitted.](../images/linux-sticky-bit/1796020748467-839423923.png)

*The kernel only asks about ownership when the sticky bit is set on the directory.*

- **Without the sticky bit:** anyone with write and execute on the directory can remove or rename any entry in it.
- **With the sticky bit:** a user can remove or rename an entry only if they own the file, own the directory, or are root (more precisely, have the CAP_FOWNER capability).
- **What it does not change:** who can create files, and who can read or edit a file's contents. Those still follow the normal permission bits.

---

## 3. Spotting It in ls and stat

The sticky bit shows up in the last character of the permission string, where the execute bit for others normally sits. The outputs below are from an Ubuntu 24.04 server; dates and sizes will differ on yours.

```bash
ls -ld /tmp /var/tmp
stat -c '%a %A %U:%G %n' /tmp /var/tmp /dev/shm
```

*`ls -ld` shows the directory itself, not its contents. `stat -c` prints the octal mode, the symbolic mode, the owner and the name.*

```plaintext
drwxrwxrwt 14 root root 4096 Nov 30 10:12 /tmp
drwxrwxrwt  7 root root 4096 Nov 30 09:58 /var/tmp
1777 drwxrwxrwt root:root /tmp
1777 drwxrwxrwt root:root /var/tmp
1777 drwxrwxrwt root:root /dev/shm
```

A lowercase `t` means the sticky bit is set and others also have execute. A capital `T` means the sticky bit is set but others do not have execute. Both mean the protection is on.

| Octal mode | ls shows | What it means |
|---|---|---|
| 0777 | drwxrwxrwx | Everyone can write and everyone can delete anything. Dangerous for shared folders |
| 1777 | drwxrwxrwt | Everyone can write, but only owners can delete. This is /tmp |
| 1770 | drwxrwx--T | Owner and group can write, others have no access, sticky is on |
| 3770 | drwxrws--T | Same as 1770 plus SGID, so new files inherit the directory's group |
| 0755 | drwxr-xr-x | No sticky bit; only the owner can write, so it is not needed |

---

## 4. Setting and Removing the Sticky Bit

You set it with `chmod`, either in symbolic form or as the fourth, leading octal digit.

```bash
sudo chmod +t /srv/exports
sudo chmod -t /srv/exports
sudo chmod 1777 /srv/upload-tmp
sudo chmod 3770 /srv/exports
```

*`+t` adds the sticky bit and `-t` removes it, leaving the other bits alone. The octal forms set every bit at once.*

The leading octal digit is the sum of the special bits you want: **4** for SUID, **2** for SGID and **1** for sticky. So `1777` is sticky plus `rwxrwxrwx`, and `3770` is SGID plus sticky (2 + 1) plus `rwxrwx---`.

---

## 5. Seeing It Work With Two Users

Here is the accident replayed on a test server with users `ravi` and `zara`, first without the sticky bit.

```bash
sudo mkdir /srv/demo
sudo chmod 777 /srv/demo
sudo -u ravi touch /srv/demo/ravi-sales.csv
sudo -u zara rm -f /srv/demo/ravi-sales.csv
ls -l /srv/demo
```

*`sudo -u` runs one command as another user. Zara's `rm` succeeds on Ravi's file.*

```plaintext
total 0
```

The folder is empty. Zara removed Ravi's file and nothing complained. Now add the sticky bit and try again.

```bash
sudo chmod +t /srv/demo
sudo -u ravi touch /srv/demo/ravi-sales.csv
sudo -u zara rm -f /srv/demo/ravi-sales.csv
sudo -u zara mv /srv/demo/ravi-sales.csv /srv/demo/old.csv
sudo -u ravi rm /srv/demo/ravi-sales.csv
```

```plaintext
rm: cannot remove '/srv/demo/ravi-sales.csv': Operation not permitted
mv: cannot move '/srv/demo/ravi-sales.csv' to '/srv/demo/old.csv': Operation not permitted
```

Zara can no longer delete or rename Ravi's file, and the error is *Operation not permitted*, not *Permission denied*. That difference is a useful clue during debugging: it usually points at the sticky bit or another ownership rule, not at missing rwx bits. The last line, Ravi removing their own file, works and prints nothing.

---

## 6. The Sticky Bit Next to SUID and SGID

|  | SUID | SGID | Sticky bit |
|---|---|---|---|
| Octal value | 4000 | 2000 | 1000 |
| Where it shows in ls | user execute slot: s or S | group execute slot: s or S | others execute slot: t or T |
| Effect on a file | Program runs as the file's owner | Program runs with the file's group | Ignored on Linux |
| Effect on a directory | Ignored on Linux | New files inherit the directory's group | Only owners can delete or rename entries |
| Classic example | /usr/bin/passwd | Shared team project folders | /tmp and /var/tmp |
| Symbolic chmod | u+s | g+s | +t |

Notice that SGID and sticky work well together on a team folder. SGID keeps every new file in the team's group so the whole team can read it. Sticky stops team members from deleting each other's work.

---

## 7. Why /tmp Is the Classic Example

Every user and program may need scratch space, so `/tmp` must be writable by everyone. Without the sticky bit, any user or compromised service could delete or swap another program's temp files, lock files and sockets. That is why `/tmp`, `/var/tmp` and `/dev/shm` ship as `1777` on every mainstream distribution.

Linux adds more protection for sticky, world writable folders through kernel settings. With `fs.protected_symlinks` turned on, a user cannot be tricked into following another user's symlink in such a folder, which blocks a whole family of classic `/tmp` attacks.

```bash
sysctl fs.protected_symlinks fs.protected_hardlinks
```

```plaintext
fs.protected_symlinks = 1
fs.protected_hardlinks = 1
```

Security benchmarks such as the CIS benchmarks include a check that every world writable directory has the sticky bit. You can run the same audit yourself.

```bash
sudo find / -xdev -type d -perm -0002 ! -perm -1000 -print 2>/dev/null
```

*`-perm -0002` matches directories writable by others, `! -perm -1000` keeps only those without the sticky bit, and `-xdev` stays on one file system.*

```plaintext
/srv/exports_old
/opt/legacy/uploads
```

On a healthy server this command prints nothing.

---

## 8. Zara's Shared Folder, Fixed Properly

Zara did not just add `+t` to the old `777` folder. The team needed a folder only analysts could use, where everyone could read every report but delete only their own.

![Flow in two rows. Top row from left to right: group analysts with 8 members, then the folder /srv/exports with mode 3770, highlighted in yellow, then Ravi saves a file and its group is analysts. Bottom row from left to right: Zara's cleanup runs rm on every CSV, then the sticky check finds Zara is not the owner, highlighted in yellow, then the black outcome: Ravi's file stays and only Zara's files go.](../images/linux-sticky-bit/1796020749143-31463213.png)

*SGID keeps every report in the analysts group, and the sticky bit decides who may delete it.*

1. **Create a group** for the analysts and add each person to it.
2. **Give the folder to that group** with `chown root:analysts`, so the folder owner is root and not one analyst.
3. **Set mode 3770**: owner and group can work in it, others get nothing, SGID keeps the group, sticky protects files.
4. **Ask everyone to log in again**, because new group membership only applies to new sessions.
5. **Rewrite the cleanup script** so it only targets the caller's own files.

```bash
#!/usr/bin/env bash
set -euo pipefail

dir=/srv/exports
group=analysts

getent group "$group" >/dev/null || groupadd "$group"
for u in zara ravi meera arjun; do
  usermod -aG "$group" "$u"
done
mkdir -p "$dir"
chown root:"$group" "$dir"
chmod 3770 "$dir"
stat -c '%a %A %U:%G %n' "$dir"
```

*setup-exports.sh, run once with `sudo bash setup-exports.sh`. It checks with shellcheck without warnings.*

```plaintext
3770 drwxrws--T root:analysts /srv/exports
```

```bash
#!/usr/bin/env bash
set -euo pipefail

find /srv/exports -maxdepth 1 -type f -name '*.csv' -user "$USER" -mtime +7 -print -delete
```

*The new cleanup script deletes only CSV files owned by whoever runs it and older than 7 days.*

The next time someone ran a careless `rm -f /srv/exports/*.csv` by mistake, the shell printed a column of *Operation not permitted* lines and removed only that person's own files. Nobody rebuilt anything that weekend.

> 💡 **The real lesson**
> 
> Write permission on a folder is really permission to delete. Whenever a directory is shared by more than one user, ask who should be able to remove files, and use the sticky bit to answer "only the owner".

---

## 9. Common Myths and Mistakes

**✅ Pros**

- Reality: the sticky bit only blocks delete and rename; editing still follows the file's own rw bits.
- Reality: on Linux the sticky bit does nothing on regular files; it matters on directories.
- Reality: root and the directory owner can still delete anything in a sticky folder.
- Reality: capital T still means the sticky bit is active; it only says others lack execute.

**❌ Cons**

- Myth: the sticky bit makes every file in the folder read only for others.
- Myth: setting +t on an important file protects it from deletion.
- Myth: with the sticky bit on, nobody at all can delete your files.
- Myth: a capital T means the sticky bit is broken or not set.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Fixing errors with chmod 777 on a shared folder | Any user or service can wipe everyone's files | Use a group, mode 2770 or 3770, and the sticky bit |
| Leaving shared files at mode 666 | Others cannot delete them but can still change what is inside | Keep files at 644 or 640 and control the umask |
| Making one analyst the folder owner | The directory owner can delete everyone's files | Make root or a service account own the folder |
| Running chmod 777 on a sticky folder | A three digit octal mode clears the sticky bit | Use 1777, or add +t again after the change |
| Expecting +t on a file to protect it | Linux ignores it, so nothing changes | Set it on the parent directory |

---

## 10. Interview Questions on This Topic

The sticky bit usually comes up right after SUID and SGID, often as "explain the permissions on /tmp".

| Question | What a strong answer includes |
|---|---|
| What is the sticky bit? | A directory bit, octal 1000, that lets only the file owner, directory owner or root delete or rename entries |
| Why is /tmp 1777 and not 777? | Everyone needs to write there, but nobody should remove other users' or services' temp files |
| t versus T in ls output? | Both mean sticky is set; lowercase means others also have execute, uppercase means they do not |
| Does it work on files? | Linux ignores it on regular files; historically it kept program text in swap |
| How do you audit for missing sticky bits? | find with -type d -perm -0002 ! -perm -1000 across local file systems |

#### A weak answer and a strong one

> The sticky bit is a special permission that makes a file stick so other people cannot change it. It is used on /tmp.

> The sticky bit is octal 1000 and matters on directories. Normally, write on a directory lets you delete any file in it. With the sticky bit, only the file's owner, the directory's owner or root can delete or rename it, which is why /tmp is 1777. It does not stop editing, which still follows the file's own bits. On a shared reports folder I combined it with SGID as mode 3770 after a cleanup script wiped other people's files.

The strong answer explains why the bit is needed, states its limits and ends with a real setup.

---

## 11. Try This Today

This takes about 15 minutes on any Linux machine where you have sudo: WSL, a Multipass VM or a free tier cloud instance.

- **Look first:** run `stat -c '%a %A %n' /tmp /var/tmp /dev/shm` and confirm all three show 1777.
- **Create two users:** `sudo useradd -m alpha` and `sudo useradd -m beta`, then a folder `/srv/lab` with mode 777.
- **Break it:** create a file as alpha with `sudo -u alpha touch /srv/lab/a.txt` and delete it as beta. Watch it succeed.
- **Fix it:** run `sudo chmod +t /srv/lab`, repeat the test and read the error message.
- **Audit:** run the find command from section 7 and explain every folder it prints.
- **Clean up:** remove both users with `sudo userdel -r` and delete `/srv/lab`.

---

## 12. Key Takeaways

- Write and execute on a directory normally lets you delete or rename any file in it, whoever owns the file.
- The sticky bit (octal 1000, `chmod +t`) limits that to the file owner, the directory owner and root.
- It shows as `t` or `T` in the last position of the mode; both mean it is set.
- `/tmp`, `/var/tmp` and `/dev/shm` are 1777 for exactly this reason.
- For team folders, combine SGID and sticky as 3770 with a group owner instead of reaching for 777.
- Next up is **Access Control Lists (ACLs)**, which let you grant permissions to extra users and groups when one owner and one group are not enough.
