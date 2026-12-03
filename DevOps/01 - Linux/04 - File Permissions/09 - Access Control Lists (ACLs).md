# Access Control Lists (ACLs)

*Linux › File Permissions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-access-control-lists-acls

Neel was a platform engineer at a lending fintech in Gurugram. Every year an external audit firm sent three auditors who needed to read the loan reports on one Linux server: about 18,000 PDFs and 42 GB under `/srv/loan-reports`. The folder belonged to the `finance` group with mode `2770`, so only finance staff could get in. The audit window was 10 days.

Two quick fixes came up in the team chat. One was to add the auditors to the `finance` group, which would also give them write access and entry to the payroll folder next door. The other was `chmod -R 775`, which would let all 60 users on that server, including contractors, read borrowers' loan files. Last year someone had done exactly that and forgotten to revert it for five months. Neel wanted read only access for three people, for 10 days, and nothing else. Classic Linux permissions cannot say that. ACLs can.

![Map of this topic. At the top is a black header node, Access Control Lists (ACLs), pointing to a dashed box with six parts. What ACLs add, extra users and groups. getfacl and setfacl, read and change entries. The mask, the hidden ceiling. Default ACLs, inherited by new files. Neel's audit access, grant, check, revoke. And interview questions, what they really ask.](../images/linux-access-control-lists-acls/1796020917004-479722207.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an ACL Actually Is

> 💡 **In one line**
> 
> An Access Control List is a list of extra permission entries on a file or directory that lets you give specific users and groups their own rwx rights, beyond the single owner, single group and others of classic Linux permissions.

Classic permissions have exactly three slots: the owner, one group and everyone else. **POSIX ACLs** add named entries such as *user neel can read and write* or *group auditors can read*, as many as you need. The kernel stores them as extended attributes, and ext4 and XFS support them out of the box on current distributions.

You work with ACLs through two commands: `getfacl` to read them and `setfacl` to change them. Both come from the `acl` package. If they are missing, install it with `sudo apt install acl` on Ubuntu or `sudo dnf install acl` on RHEL family systems.

---

## 2. When Owner, Group and Other Are Not Enough

| Need | Classic permissions | With ACLs |
|---|---|---|
| Three auditors need read only access | New group plus chgrp, which pushes finance out | Add group:auditors:r-x |
| A deploy user needs to write one config file | Make deploy the owner or open the group | Add user:deploy:rw- |
| Two teams with different rights on one folder | Only one group slot exists | One named entry per team |
| New files must stay readable by a team | Depends on everyone's umask | Default ACL entries on the folder |
| Temporary access for a few days | chmod and hope someone reverts it | Add an entry, then remove only that entry |

The rule of thumb: if one owner and one group describe who needs access, stick with `chmod` and `chown`. Reach for ACLs when a second group or a single extra person needs different rights.

---

## 3. Reading ACLs With getfacl

The first hint that a file has an ACL is a `+` at the end of the permission string in `ls -l`. The outputs below are from an Ubuntu 24.04 server; names, sizes and dates will differ on yours.

```bash
ls -ld /srv/loan-reports
getfacl /srv/loan-reports
```

```plaintext
drwxrws---+ 2 root finance 4096 Nov 30 11:20 /srv/loan-reports
getfacl: Removing leading '/' from absolute path names
# file: srv/loan-reports
# owner: root
# group: finance
# flags: -s-
user::rwx
group::rwx
group:auditors:r-x
mask::rwx
other::---
default:user::rwx
default:group::rwx
default:group:auditors:r-x
default:mask::rwx
default:other::---
```

- **user:: and group:: and other:::** the same owner, group and others you already know, with empty names.
- **group:auditors:r-x:** a named entry. This is what the ACL adds.
- **mask::rwx:** the maximum rights any named entry or the owning group can get. Section 6 explains it.
- **default: lines:** a template copied onto new files and folders created inside. Only directories have them.
- **# flags: -s-:** the SGID bit is set on the directory.

The *Removing leading '/'* message is harmless; getfacl prints relative paths so the output can be restored elsewhere. Use `getfacl -p` to keep absolute paths and skip the message.

---

## 4. Granting and Removing Access With setfacl

```bash
sudo setfacl -m u:deploy:rw /srv/app/config.yaml
sudo setfacl -m g:auditors:rX /srv/loan-reports
sudo setfacl -R -m g:auditors:rX /srv/loan-reports
sudo setfacl -x u:deploy /srv/app/config.yaml
sudo setfacl -b /srv/app/config.yaml
```

*Add a user entry, add a group entry, add it recursively, remove one entry, then remove every ACL entry.*

| Option | What it does | Example |
|---|---|---|
| -m | Add or modify entries | setfacl -m u:neel:rw file |
| -x | Remove specific entries | setfacl -x g:auditors dir |
| -R | Apply to the folder and everything inside | setfacl -R -m g:qa:rX dir |
| -d | Work on the default ACL of a directory | setfacl -d -m g:qa:rX dir |
| -k | Remove the whole default ACL | setfacl -k dir |
| -b | Remove all extended entries | setfacl -b file |
| --restore | Apply a saved getfacl dump | setfacl --restore=acls.txt |

Notice the capital `X` in `rX`. It gives execute only to directories and to files that are already executable for someone. With a recursive grant this is what you almost always want: auditors can enter every folder, but PDFs do not suddenly become executable.

---

## 5. How Linux Decides Who Gets In

When a file has an ACL, the kernel walks the entries in a fixed order and stops at the first one that matches the process.

![Decision flow from top to bottom. A process opens a file and the kernel reads the ACL. First check: is it the file owner? If yes, use the user entry, and the mask does not apply. If no, yellow check: does a named user entry match the UID? If yes, use that entry, limited by the mask. If no, yellow check: does the owning group or a named group match? If yes, use the group entries, limited by the mask. If no, grey node: use the other entry as the last resort.](../images/linux-access-control-lists-acls/1796020917634-591459143.png)

*The first matching class wins. Named users and all group entries are capped by the mask.*

Two details trip people up. If a user matches a group entry that does not allow the request, the kernel does not fall back to `other::`; access is denied. And the owner is checked first, so an entry such as `u:neel:---` cannot lock out Neel if Neel owns the file.

---

## 6. The Mask: The Ceiling Nobody Notices

The mask is the most confusing part of ACLs, and the reason many teams give up on them. It caps every named user, every named group and the owning group. Whenever a file has an ACL, the group digit you see in `ls -l` is the mask, not the owning group's rights. That means a `chmod` on the group bits quietly changes the mask.

```bash
sudo setfacl -m u:deploy:rw /srv/app/config.yaml
ls -l /srv/app/config.yaml
sudo chmod 640 /srv/app/config.yaml
getfacl -p /srv/app/config.yaml
```

*Grant deploy read and write, then run a routine chmod that someone copied from an old runbook.*

```plaintext
-rw-rw----+ 1 root devs 812 Nov 30 11:05 /srv/app/config.yaml
# file: /srv/app/config.yaml
# owner: root
# group: devs
user::rw-
user:deploy:rw-			#effective:r--
group::r--
mask::r--
other::---
```

The entry still says `rw-`, but `#effective:r--` shows what deploy really gets. The next deployment fails with *Permission denied* and nobody understands why. Fix it by resetting the mask with `setfacl -m m::rw /srv/app/config.yaml`, and keep `chmod` away from files that carry ACLs.

---

## 7. Default ACLs for New Files

A normal ACL only covers files that exist today. The finance team saves new reports every day, so Neel also needed a **default ACL** on the folders. New files and subfolders inherit it.

```bash
sudo setfacl -d -m g:auditors:rX /srv/loan-reports
sudo -u priya touch /srv/loan-reports/q3-summary.pdf
getfacl -p /srv/loan-reports/q3-summary.pdf
```

```plaintext
# file: /srv/loan-reports/q3-summary.pdf
# owner: priya
# group: finance
user::rw-
group::rwx			#effective:rw-
group:auditors:r-x		#effective:r--
mask::rw-
other::---
```

![Flow in two rows. Top row from left to right: the report folder with a default ACL set for auditors, highlighted in yellow, then Priya saves a PDF and asks for mode 0666, then the default entries are copied and the umask is not used. Bottom row from left to right: the mask becomes rw- from the mode asked, highlighted in yellow, then the black outcome: auditors can read, with no chmod needed.](../images/linux-access-control-lists-acls/1796020918304-946865573.png)

*When a folder has a default ACL, it replaces the umask for new files.*

Two things happen here. The new file copies the default entries, and the mode the program asked for (0666 for `touch`) becomes the ceiling through the mask. So the auditors get `r--` on the PDF, exactly what they need, and the umask plays no part.

---

## 8. Neel's Audit, Done Properly

1. **Create a group** `auditors` and add the three audit accounts to it, so the ACL names one group, not three people.
2. **Grant read access** to every existing file and folder with `rX`.
3. **Add a default entry** on every directory so new reports stay readable.
4. **Check** with `getfacl` and by running `sudo -u` as one auditor.
5. **Revoke on day 10** by removing only the auditors entries; finance rights stay exactly as before.

```bash
#!/usr/bin/env bash
set -euo pipefail

dir=/srv/loan-reports
group=auditors
action=${1:-}

case "$action" in
  grant)
    setfacl -R -m "g:${group}:rX" "$dir"
    find "$dir" -type d -exec setfacl -d -m "g:${group}:rX" {} +
    ;;
  revoke)
    setfacl -R -x "g:${group}" "$dir"
    find "$dir" -type d -exec setfacl -x "d:g:${group}" {} +
    ;;
  *)
    echo "usage: $0 grant|revoke" >&2
    exit 1
    ;;
esac
getfacl -p "$dir"
```

*audit-access.sh, run as `sudo bash audit-access.sh grant` or `revoke`. Default ACLs only exist on directories, so find applies them folder by folder. It passes shellcheck.*

The auditors read every report they needed, contractors on the same server saw nothing, and finance never noticed a change. On day 10 Neel ran `revoke`, and a quick `sudo find /srv/loan-reports -type f | head -1 | xargs getfacl -p` showed no auditors entry left. Nobody forgot a `chmod` for five months this time.

> 💡 **Why this worked**
> 
> Neel changed who could read, not what the files were. ACLs let you add and remove one precise grant while the owner, group and mode everyone relies on stay untouched.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: ext4 and XFS support ACLs by default; you only need the acl tools.
- Reality: ACLs sit on top of normal permissions and the owner is always checked first.
- Reality: the group digit in ls -l shows the mask once an ACL exists.
- Reality: ACLs are copied only when the copy tool is told to keep them.

**❌ Cons**

- Myth: ACLs need a special file system or a kernel rebuild.
- Myth: an ACL entry can lock the owner out of their own file.
- Myth: ls -l always shows the owning group's real rights.
- Myth: ACLs always travel with a file when you back it up.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running chmod on a file with an ACL | The mask shrinks and named entries lose rights | Check getfacl for #effective and fix the mask with m:: |
| Using rx instead of rX recursively | Every data file becomes executable | Use capital X for recursive grants |
| Forgetting the default ACL | New files are invisible to the extra group | Add default entries with -d on each directory |
| Backing up with rsync -a or plain tar | ACLs are silently dropped on restore | Use rsync -aA, tar --acls, or save getfacl -R output |
| Naming many single users | Nobody can tell who has access a year later | Name a group and manage its members |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why use ACLs over chmod? | Classic bits allow one owner and one group; ACLs add named users and groups with their own rights |
| What does the + in ls -l mean? | The file has extended ACL entries; check them with getfacl |
| What is the ACL mask? | The upper limit for named entries and the owning group, shown as the group digit in ls |
| What is a default ACL? | A template on a directory that new files and folders inherit, replacing the umask |
| How do you keep ACLs in backups? | rsync -A, tar --acls, or getfacl -R with setfacl --restore |

#### A weak answer and a strong one

> ACLs are used to give more permissions to files. You use setfacl to set them and getfacl to see them.

> ACLs extend owner, group and other with named entries, so I can give one group read only access without changing ownership or opening the folder to everyone. setfacl -m adds entries, -x removes them, and -d sets defaults so new files inherit access. The mask caps named entries, so I check #effective in getfacl after any chmod. For an external audit I granted g:auditors:rX recursively with defaults and revoked just that entry after 10 days.

The strong answer explains the problem ACLs solve, names the options, mentions the mask trap and shows a real, temporary grant.

---

## 11. Try This Today

About 20 minutes on any Linux VM, WSL or free tier cloud instance where you have sudo.

- **Set up:** `sudo apt install acl`, create users `alpha` and `beta`, and a folder `/srv/acl-lab` owned by alpha with mode 700.
- **Grant:** `sudo setfacl -m u:beta:rX /srv/acl-lab`, then run `ls -ld` and look for the `+`.
- **Test:** as beta, list the folder with `sudo -u beta ls /srv/acl-lab`. It works without changing the mode.
- **Break the mask:** run `sudo chmod 700 /srv/acl-lab`, then `getfacl`, and find the `#effective` line.
- **Defaults:** add `-d -m u:beta:rX`, create a file as alpha, and check beta's entry on it.
- **Clean up:** `sudo setfacl -b` the folder, then remove the folder and both users.

---

## 12. Key Takeaways

- ACLs add named user and group entries when one owner and one group are not enough.
- `getfacl` reads them, `setfacl -m` adds, `-x` removes and `-b` wipes them; a `+` in ls means one exists.
- The mask caps named entries and the owning group, and chmod on group bits changes it.
- Default ACLs on directories make new files inherit access and replace the umask there.
- Grant to groups with `rX`, and keep ACLs in backups with rsync -A or tar --acls.
- Next up is **User Accounts**, which starts the Users and Groups module with what a Linux account really is and how the system tells one user from another.
