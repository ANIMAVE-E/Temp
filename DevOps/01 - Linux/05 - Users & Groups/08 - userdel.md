# userdel

*Linux › Users & Groups*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-userdel

Harsh worked as the only DevOps engineer at an edtech startup in Jaipur. The platform ran on 23 Ubuntu servers, and every engineer who had ever joined got a Linux account on them. In March the company went through an ISO 27001 audit. The auditor ran one command on a random server and found 9 accounts belonging to people who had left, some of them more than a year ago. Three of those accounts still had working SSH keys in `~/.ssh/authorized_keys`. One belonged to a contractor who now worked for a competitor.

Harsh had two days to clean it up. The first attempt went badly. Harsh ran `userdel -r` on an old account on the reporting server, and that night the 1 AM database export did not run. The ex employee had owned the crontab that ran it. Two days later a new intern got the same numeric UID, and suddenly owned 4.2 GB of old files in `/data/exports`. Deleting a user turned out to be more than one command. This lesson is how Harsh learned to do it properly.

![Map of this topic. At the top is userdel. Below it are six parts: what userdel does, it removes an account. Flags that matter, -r, -f and deluser. What it leaves behind, files, cron and sudoers. Safe offboarding, lock, archive, delete. Orphan files, find -nouser and UID reuse. And interview questions, what they really ask.](../images/linux-userdel/1796021175053-130318506.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What userdel Actually Does

> 💡 **In one line**
> 
> userdel is the low level command that removes a user account from the Linux account database, and with `-r` it also deletes that user's home directory and mail spool.

Every Linux account lives as a line in a few plain text files. `/etc/passwd` holds the username, UID, primary group, home and shell. `/etc/shadow` holds the password hash and expiry dates. `/etc/group` and `/etc/gshadow` hold group membership. `userdel` edits all of these safely, with file locking, so you never have to open them by hand.

It ships with the `shadow-utils` package on RHEL, Rocky and Amazon Linux, and the `passwd` package on Debian and Ubuntu. It needs root, so in practice you run it with `sudo`. It is the mirror image of `useradd`, which you met two topics ago.

---

## 2. The Basic Command and Its Flags

The simplest form removes the account lines but keeps the home directory on disk.

```bash
sudo userdel harsh
id harsh
ls -ld /home/harsh
```

*Without `-r` the account is gone but `/home/harsh` stays.*

On an Ubuntu 24.04 server the output looks like this. The folder is still there, but the owner now shows as a bare number because no name maps to UID 1004 any more.

```plaintext
id: 'harsh': no such user
drwxr-x--- 5 1004 1004 4096 Mar 11 09:42 /home/harsh
```

The flag you will use most is `-r`, which also deletes the home directory and the mail spool.

```bash
sudo userdel -r rohit
```

*Remove the account, `/home/rohit` and `/var/mail/rohit`.*

```plaintext
userdel: rohit mail spool (/var/mail/rohit) not found
```

That message is a warning, not a failure. Most servers never create a mail spool, so Ubuntu prints it almost every time. The home directory is still removed and the exit code is 0.

| Flag | What it does | When to use it |
|---|---|---|
| (none) | Removes account lines, keeps home | You want to inspect files before deleting them |
| -r, --remove | Also deletes home directory and mail spool | Normal offboarding after you archive what matters |
| -f, --force | Deletes even if the user is logged in, and can remove a group that is another user's primary group | Almost never; end sessions properly instead |
| -R, --root DIR | Works inside a chroot such as a mounted disk image | Fixing an offline system or building images |
| -Z, --selinuxuser | Removes the SELinux user mapping too | RHEL family servers with SELinux user mappings |

---

## 3. When userdel Refuses

If the user has any running process, userdel stops with a clear error and exit code 8.

```bash
sudo userdel -r priya
echo $?
```

```plaintext
userdel: user priya is currently used by process 21877
8
```

Many beginners reach for `-f` at this point. Do not. The process keeps running under a UID that no longer has a name, and any file it writes becomes an orphan. Find out what the process is first.

```bash
ps -u priya -o pid,etime,cmd
sudo pkill -KILL -u priya
```

*`ps -u` lists the user's processes. `pkill -u` ends them all.*

```plaintext
    PID     ELAPSED CMD
  21877 41-03:12:55 tmux new -s reports
  21880 41-03:12:55 -bash
  21945 41-03:11:02 python3 sync_reports.py
```

This one is common. Someone left a `tmux` session running for 41 days with a script inside it. If that script is doing real work, move it to a proper service account before you kill it.

| Exit code | Meaning |
|---|---|
| 0 | Success |
| 1 | Could not update the password file |
| 2 | Invalid command syntax |
| 6 | The user does not exist |
| 8 | The user is currently logged in or has running processes |
| 10 | Could not update the group file |
| 12 | Could not remove the home directory |

---

## 4. What userdel Leaves Behind

This is the part that hurt Harsh. `userdel -r` cleans up a known list of places and nothing else.

![What userdel -r harsh touches, run as root. Inside a dashed box are six places. Yellow, removed: passwd and shadow, the account lines are removed. /home/harsh, removed only with -r. White, removed: group and gshadow, the private group is gone. /var/mail/harsh, the mail spool, removed only with -r. Grey, not handled: files elsewhere are left behind and their owner shows as a UID. Cron and sudoers files, you must check these yourself.](../images/linux-userdel/1796021175933-83588092.png)

*userdel cleans the account files and the home folder. Everything else is your job.*

- **Files outside home:** anything in `/data`, `/opt`, `/srv` or `/tmp` stays, owned by the old numeric UID.
- **Cron jobs:** do not rely on userdel to remove them. Check `crontab -l -u NAME` before you delete.
- **sudo rules:** a file like `/etc/sudoers.d/harsh` stays forever unless you delete it. If someone later creates an account with the same name, it gets those rights.
- **Group membership elsewhere:** the user is removed from supplementary groups in `/etc/group`, but LDAP, SSSD or cloud IAM accounts are managed elsewhere.
- **SSH keys:** `~/.ssh/authorized_keys` goes with the home folder only when you use `-r`.

> **Note**
> 
> The private group (for example group `harsh`) is removed only if no other user still has it as their primary group. On Ubuntu and RHEL this follows `USERGROUPS_ENAB yes` in `/etc/login.defs`.

---

## 5. Orphan Files and UID Reuse

After a user is deleted, their leftover files belong to a number, not a name. Linux stores ownership as a UID inside each inode, and `ls` only looks up the name when it prints.

```bash
sudo find / -xdev -nouser -printf '%u %p\n' 2>/dev/null | head -5
```

*`-nouser` finds files whose UID has no matching account. `-xdev` stays on one file system.*

```plaintext
1004 /data/exports/2025-11-30.csv.gz
1004 /data/exports/2025-12-01.csv.gz
1004 /data/exports/daily_export.sh
1004 /opt/reports/config.ini
1004 /tmp/report_cache
```

Here is the trap. `useradd` normally picks the next free UID above the highest one in use. If the deleted user had the highest UID, the next new account gets exactly the same number, and instantly owns every orphan file. That is how Harsh's intern ended up owning 4.2 GB of export data.

| Situation | Risk | Fix |
|---|---|---|
| Orphan files with no owner name | Nobody notices them, disk fills slowly | find -nouser, then chown to a service account or delete |
| New user gets the old UID | New person inherits old files and access | Clean orphans before creating new accounts |
| Same username recreated later | Old sudoers file applies to the new person | Delete /etc/sudoers.d/NAME during offboarding |
| NFS share used by many servers | UID means different people on different boxes | Use central identity (LDAP, SSSD) or fixed UIDs |

---

## 6. userdel or deluser?

On Debian and Ubuntu you will also see `deluser`. It is a friendlier Perl wrapper from the `adduser` package that calls the same account functions underneath.

|  | userdel | deluser (Debian, Ubuntu) |
|---|---|---|
| Available on | Every Linux distribution | Debian family only |
| Remove home | -r | --remove-home |
| Remove every file the user owns | Not supported | --remove-all-files |
| Archive before removing | Not supported | --backup with --backup-to DIR |
| Remove user from one group | Not its job (use gpasswd -d) | deluser NAME GROUP |
| Best for | Scripts that must run on any distro | Interactive work on Ubuntu |

For automation and Ansible roles, stick to `userdel` or the Ansible `user` module with `state: absent` and `remove: true`, because they behave the same everywhere.

---

## 7. Harsh's Offboarding, Done Properly

After the export incident, Harsh wrote down the order and never skipped a step again.

![Safe offboarding in six steps across two rows. Row one: 1, lock and expire with usermod -L -e 1. 2, end sessions with pkill -KILL -u. 3, check jobs, crontab and sudoers.d, highlighted in yellow. Row two: 4, archive home by taring the folder. 5, delete with userdel -r, highlighted in yellow. 6, find orphans with find -uid 1004, the final outcome in black.](../images/linux-userdel/1796021176605-491880093.png)

*Lock first, delete last. The account stops working long before any data is gone.*

1. **Lock and expire:** `usermod -L` locks the password, and `-e 1` sets the expiry date in the past. The expiry part matters, because a locked password alone does not stop SSH key logins.
2. **End sessions:** `pkill -KILL -u NAME` stops shells, tmux sessions and leftover scripts.
3. **Check jobs and rights:** save the crontab, move real jobs to a service account, and delete `/etc/sudoers.d/NAME`.
4. **Archive the home folder:** a compressed copy in a restricted folder answers the "where did that script go" question next month.
5. **Delete:** `userdel -r NAME`.
6. **Find orphans:** search by the old UID and hand those files to a service account.

Here is the script Harsh now runs, one server at a time first, then through Ansible. It passes `shellcheck` cleanly.

```bash
#!/usr/bin/env bash
set -euo pipefail

user="${1:?usage: offboard.sh <username>}"
archive_dir="/srv/offboarded"

if ! getent passwd "$user" > /dev/null; then
  echo "no such user: $user"
  exit 1
fi

uid="$(id -u "$user")"
home="$(getent passwd "$user" | cut -d: -f6)"

usermod -L -e 1 "$user"
pkill -KILL -u "$user" || true
crontab -l -u "$user" > "$archive_dir/$user.crontab" 2>/dev/null || true
crontab -r -u "$user" 2>/dev/null || true
rm -f "/etc/sudoers.d/$user"

tar -czf "$archive_dir/$user-home.tar.gz" -C "$(dirname "$home")" "$(basename "$home")"
userdel -r "$user"

find / -xdev -uid "$uid" -print 2>/dev/null > "$archive_dir/$user-orphans.txt" || true
echo "removed $user (uid $uid), orphan list in $archive_dir/$user-orphans.txt"
```

*offboard.sh: run as root with the username as the only argument.*

```bash
sudo ./offboard.sh vikas
```

```plaintext
userdel: vikas mail spool (/var/mail/vikas) not found
removed vikas (uid 1007), orphan list in /srv/offboarded/vikas-orphans.txt
```

> 💡 **What changed**
> 
> The tool did not change. Harsh still used userdel. What changed was the order: make the account useless first, look for everything it touched, keep a copy, and only then delete. A deleted account cannot be undeleted, but a locked one can be unlocked in a second.

---

## 8. Common Myths

**✅ Pros**

- Reality: userdel -r removes home and mail spool only; files elsewhere stay.
- Reality: a locked password does not block SSH keys; expire the account too.
- Reality: -f hides a problem; find and stop the processes instead.
- Reality: UIDs get reused, so orphan files can land on a brand new user.

**❌ Cons**

- Myth: userdel -r wipes every trace of the user from the server.
- Myth: passwd -l alone fully disables an account.
- Myth: userdel -f is the normal way to delete a busy user.
- Myth: once the name is gone, the old files are harmless.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting before checking cron | Scheduled jobs silently stop | Run crontab -l -u NAME first and move real jobs |
| Using -f on a busy account | Processes keep running under a nameless UID | ps -u NAME, then pkill -u NAME |
| Forgetting /etc/sudoers.d | A future user with the same name gets sudo | Delete the user's sudoers file in the same change |
| Deleting service accounts like www-data | Packages and services break | Only delete human accounts you created |
| Skipping the orphan search | Next new user inherits old files | find / -xdev -nouser after every removal |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between userdel and userdel -r? | -r also deletes home and mail spool; plain userdel keeps them |
| userdel says the user is used by a process. What now? | Exit code 8, ps -u to see it, stop or migrate it, avoid -f |
| What does userdel not clean up? | Files outside home, cron, sudoers.d, central identity, cloud IAM |
| Why are there files owned by a number? | Owner UID has no account; risk of UID reuse; find -nouser |
| How do you offboard an engineer from 50 servers? | Lock and expire first, automate with Ansible, archive, delete, audit |

#### A weak answer and a strong one

> I run userdel -r with the username and the user is deleted from the server.

> First I lock and expire the account with usermod -L -e 1 so SSH keys stop working, and end any sessions. I check the crontab and sudoers.d, archive the home folder, then run userdel -r. Afterwards I run find with -nouser, because files outside home stay and a new account could reuse the UID. Across a fleet I do this through an Ansible role, and in the cloud I remove the IAM access too.

The strong answer shows the candidate knows userdel is the last step, not the whole job, and names the real risks: SSH keys, cron, sudo and UID reuse.

---

## 11. Try This Today

Practise on a throwaway VM, WSL or a free tier instance, never on a shared server.

- **Create:** `sudo useradd -m testuser` and note its UID with `id testuser`.
- **Leave traces:** `sudo -u testuser touch /tmp/leftover.txt` and add a crontab line with `sudo crontab -e -u testuser`.
- **Make it busy:** in a second terminal run `sudo -u testuser sleep 600`, then try `sudo userdel -r testuser` and read the error.
- **Clean up properly:** stop the process with `sudo pkill -u testuser`, check the crontab, then run `sudo userdel -r testuser`.
- **Audit:** `ls -l /tmp/leftover.txt` and `sudo find / -xdev -nouser 2>/dev/null`, and see the orphan for yourself.

---

## 12. Key Takeaways

Harsh finished the audit fix on all 23 servers in one afternoon with an Ansible role built around the same six steps. The 1 AM export now runs under a `reports` service account, and the next audit found zero stale accounts.

- userdel removes the account from passwd, shadow, group and gshadow; -r also removes home and mail spool.
- Exit code 8 means the user still has processes; stop them instead of using -f.
- Files outside home, cron jobs and sudoers.d files are not cleaned up for you.
- Lock and expire first, archive, then delete; a locked password alone does not stop SSH keys.
- Search for orphans with find -nouser because UIDs get reused.
- Next up is **groups**, which shows how to see exactly which groups a user or a running process belongs to, and why a fresh group change sometimes does not apply yet.
