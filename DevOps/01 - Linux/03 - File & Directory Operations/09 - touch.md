# touch

*Linux › File & Directory Operations*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-touch

Ishaan looked after infrastructure at a lending startup in Hyderabad. Every night at 01:30 a cron job dumped the PostgreSQL orders database, about 18 GB holding 2.3 lakh customer records, and the last line of the script was `touch /var/backups/postgres/last-success`. A monitoring check read the age of that file. If it was fresh, the dashboard showed a green tick. For months, it was always green.

Then a developer dropped a table by mistake and asked for a restore. Ishaan opened the backup folder and found the newest real dump was eleven days old. The database password had been rotated, `pg_dump` had been failing every night, and the script had carried on and touched the marker anyway. Eleven days of green ticks, zero good backups. The team rebuilt the lost rows by hand from application logs, which took two engineers most of a weekend. The tool was not the problem. How it was used was.

![Map of this topic. A black header node labelled touch points to a dashed box with six parts. What touch does, create or update times. Marker files, success flags and heartbeats. Three timestamps, atime, mtime and ctime. Ishaan's backup check, a marker that tells the truth. Flags that matter, c, d, t, r, a and m. And interview questions, what they really ask.](../images/linux-touch/1796020853758-216714303.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What touch Actually Does

> 💡 **In one line**
> 
> `touch` sets a file's access and modification times to now, or to a time you choose, and creates an empty file if the name does not exist yet.

Most people meet `touch` as the command that makes empty files. That is a side effect. Its real job, and the reason it is called touch, is updating timestamps, as if you had just touched the file. It comes from GNU coreutils, so it is on every Linux server, and under the hood it calls the `utimensat()` system call.

Timestamps matter more in DevOps than they first appear. Cleanup jobs delete files by age, `make` rebuilds targets by comparing times, backup checks read the age of a marker, and log rotation looks at when a file last changed. touch is how you control all of that.

---

## 2. The Three Timestamps

Every file on a Linux file system such as ext4 or XFS carries several times. `stat` shows them all.

```bash
touch backup.done
stat backup.done
```

On an Ubuntu 24.04 server the output looks like this; your inode and times will differ.

```plaintext
  File: backup.done
  Size: 0         	Blocks: 0          IO Block: 4096   regular empty file
Device: 259,1	Inode: 524301      Links: 1
Access: (0644/-rw-r--r--)  Uid: ( 1000/  ubuntu)   Gid: ( 1000/  ubuntu)
Access: 2026-11-30 10:20:11.482915320 +0530
Modify: 2026-11-30 10:20:11.482915320 +0530
Change: 2026-11-30 10:20:11.482915320 +0530
 Birth: 2026-11-30 10:20:11.482915320 +0530
```

| Timestamp | Changes when | Can touch set it? | Seen with |
|---|---|---|---|
| atime (Access) | The file is read, subject to the relatime mount option | Yes, with -a | ls -lu, stat |
| mtime (Modify) | The file's contents change | Yes, with -m | ls -l, stat, find -mtime |
| ctime (Change) | Contents or metadata change, including permissions | No, it becomes now whenever touch runs | ls -lc, stat |
| Birth | The file is created, where the file system records it | No | stat |

Two details trip people up. First, ctime is not creation time; it is the last *change* to the inode. Second, most distributions mount disks with `relatime`, so reading a file updates atime only if the old atime is older than mtime or more than a day old. That saves a disk write on every read.

---

## 3. The Flags That Matter

| Flag | What it does | Example |
|---|---|---|
| -c or --no-create | Updates times only if the file exists, never creates it | touch -c app.pid |
| -a | Changes only the access time | touch -a data.csv |
| -m | Changes only the modification time | touch -m config.yaml |
| -d or --date | Uses a readable date string instead of now | touch -d "3 days ago" old.log |
| -t | Uses [[CC]YY]MMDDhhmm[.ss] format | touch -t 202611011030 x.log |
| -r or --reference | Copies times from another file | touch -r original.conf copy.conf |
| -h | Changes a symbolic link itself, not its target | touch -h current |

```bash
touch -d "40 days ago" app-2026-10-21.log
touch -t 202611011030 release.tag
touch -r nginx.conf nginx.conf.bak
ls -l --time-style=long-iso app-2026-10-21.log release.tag
```

*`-d` accepts phrases like *yesterday*, *3 days ago* or a full date. `-r` is handy after editing a backup copy you want to keep looking original.*

```plaintext
-rw-r--r-- 1 ubuntu ubuntu 0 2026-10-21 10:24 app-2026-10-21.log
-rw-r--r-- 1 ubuntu ubuntu 0 2026-11-01 10:30 release.tag
```

---

## 4. Creating Files, and When It Fails

touch takes many names at once, and brace expansion in bash makes it quick to build a test layout.

```bash
touch app.log error.log access.log
touch logs/day{1..3}.log
mkdir -p logs && touch logs/day{1..3}.log
ls logs
```

```plaintext
touch: cannot touch 'logs/day1.log': No such file or directory
touch: cannot touch 'logs/day2.log': No such file or directory
touch: cannot touch 'logs/day3.log': No such file or directory
day1.log  day2.log  day3.log
```

touch never creates folders, so the second line fails until `mkdir -p` makes `logs`. Other failures you will see on servers:

- **Permission denied:** you need write permission on the directory to create a file, and write permission on the file (or ownership) to change its times.
- **No space left on device:** even with free GBs, the disk may be out of **inodes**. Millions of tiny files, such as PHP sessions or mail queue entries, cause this. `df -i` shows IUse% at 100%.
- **Read-only file system:** the disk was remounted read only, often after file system errors. Check `dmesg`.

#### touch compared with other ways to make a file

| Command | If the file is new | If the file already has data |
|---|---|---|
| touch file | Creates an empty file | Keeps the data, updates times |
| > file | Creates an empty file | Wipes the contents |
| echo "" > file | Creates a file with one newline | Replaces the contents |
| truncate -s 0 file | Creates an empty file | Empties it, keeps the inode |

> **Note**
> 
> This is why touch is the safe choice in scripts. Running it twice never destroys data. Running `> config.yaml` by accident empties your config.

---

## 5. How touch Decides What to Do

![Decision flow from top to bottom. You run touch report.csv. A yellow box asks whether the file exists as the kernel looks up the name. If yes, the timestamps are updated, atime and mtime set to now, shown in black. If no, a second yellow box asks whether minus c, no create mode, was given. If yes, touch does nothing, with no file and no error, shown in grey. If no, an empty file is created with 0 bytes and times set to now, shown in black.](../images/linux-touch/1796020854334-620274851.png)

*touch never changes contents. It either updates times, creates an empty file, or with -c does nothing.*

This makes touch *idempotent*: running it once or a hundred times leaves the file in the same state apart from the time. That property is exactly what you want in Ansible tasks, Dockerfiles and scripts that may run again after a failure.

---

## 6. Marker Files in Real DevOps Work

A marker file is an empty file whose existence or age carries meaning. touch is how you set one.

- **Success markers:** a job touches `last-success` only after everything passed. Monitoring alerts when the file is too old.
- **Maintenance flags:** an nginx config can serve a maintenance page whenever `/var/www/maintenance.on` exists.
- **Testing age based cleanup:** `touch -d "40 days ago"` fakes old files so you can test a `find -mtime +30` rule without waiting a month.
- **Heartbeats:** a worker touches a file every 30 seconds, and a health check fails if the file goes stale.

Here is the heartbeat pattern as a Kubernetes liveness probe. If the worker hangs and stops touching `/tmp/heartbeat`, the kubelet restarts the container after three failed checks.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: invoice-worker
spec:
  containers:
    - name: worker
      image: busybox:1.36
      command: ["sh", "-c", "while true; do touch /tmp/heartbeat; sleep 30; done"]
      livenessProbe:
        exec:
          command: ["sh", "-c", "test -n \"$(find /tmp/heartbeat -mmin -2)\""]
        initialDelaySeconds: 60
        periodSeconds: 30
        failureThreshold: 3
```

*The probe passes only if the heartbeat file was modified in the last 2 minutes. This manifest passes kubeconform.*

> 💡 **The real lesson**
> 
> A marker file is only as honest as the code that touches it. Touch it as the very last step, and only when every step before it succeeded.

---

## 7. Ishaan's Backup Check, Done Properly

This was the old script. Without `set -e`, a failed `pg_dump` does not stop bash, so touch runs every night.

```bash
#!/usr/bin/env bash
pg_dump --format=custom --file=/var/backups/postgres/orders.dump orders
touch /var/backups/postgres/last-success
```

Ishaan rebuilt it so the marker is earned, not automatic.

![Backup flow in two rows. Top row from left to right: cron at 01:30 starts backup.sh. pg_dump writes the orders dump. pg_restore minus minus list proves the file reads. Bottom row: touch last-success only if all passed, in yellow. The monitor checks the age with find minus mmin minus 1500, in yellow. Alert if stale, older than 25 hours, shown in black.](../images/linux-touch/1796020855039-67335095.png)

*The marker is the last step, so its age tells the truth about the last good backup.*

```bash
#!/usr/bin/env bash
set -euo pipefail

BACKUP_DIR=/var/backups/postgres
MARKER="$BACKUP_DIR/last-success"
FILE="$BACKUP_DIR/orders-$(date +%F).dump"

pg_dump --format=custom --file="$FILE" orders
pg_restore --list "$FILE" > /dev/null
touch "$MARKER"
```

*backup.sh: any failure stops the script before touch. `pg_restore --list` reads the dump's table of contents, a quick proof the file is usable.*

```bash
#!/usr/bin/env bash
MARKER=/var/backups/postgres/last-success

if [[ -n "$(find "$MARKER" -mmin -1500 2>/dev/null)" ]]; then
  echo "OK: last backup finished $(stat -c %y "$MARKER")"
  exit 0
fi
echo "CRITICAL: no successful backup in the last 25 hours"
exit 2
```

*check-backup.sh: exit codes 0 and 2 follow the Nagios plugin convention that many monitoring tools understand. Both scripts pass ShellCheck.*

1. **Fix the job:** add `set -euo pipefail` so a failed dump stops the script.
2. **Prove the output:** read the dump back with `pg_restore --list`.
3. **Touch last:** the marker is the final line and runs only on success.
4. **Check the age:** `find -mmin -1500` allows 25 hours, one day plus slack.
5. **Test the alarm:** `touch -d "2 days ago" last-success` and confirm the check turns red.

Ishaan ran that last test on staging the same afternoon. This is what the check printed before and after faking an old marker.

```plaintext
OK: last backup finished 2026-11-30 01:34:52.118204913 +0530
CRITICAL: no successful backup in the last 25 hours
```

Two weeks later a disk filled up on the backup volume. pg_dump failed, the marker stayed old, and the alert fired at 02:55. The fix took ten minutes instead of a lost weekend.

---

## 8. Common Myths

**✅ Pros**

- Reality: touch exists to update timestamps; creating files is a side effect.
- Reality: ctime is the last inode change, and touch cannot set it to the past.
- Reality: touch on an existing file never changes its contents.
- Reality: running out of inodes stops touch even when df -h shows free space.

**❌ Cons**

- Myth: touch is just the command for making empty files.
- Myth: ctime means creation time, and touch -d can fake it.
- Myth: touch on an existing file empties it.
- Myth: if df -h shows free GBs, you can always create files.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Touching a success marker without set -e | The marker says success when the job failed | Use set -euo pipefail and touch last |
| Using > file to create a file | Wipes an existing file's contents | Use touch, which never changes data |
| touch dir/file before the folder exists | No such file or directory | mkdir -p dir first |
| Expecting touch -d to change ctime | Audits still show the real change time | Know that ctime always becomes now |
| Ignoring inode limits | No space left on device with free GBs | Check df -i and clean tiny files |
| Waiting days to test a cleanup rule | Bugs ship untested | Fake old files with touch -d |

---

## 10. Interview Questions on This Topic

touch looks trivial, so interviewers use it to check how well you understand file metadata.

| Question | What a strong answer includes |
|---|---|
| What does touch do to an existing file? | Updates atime and mtime, never changes contents |
| Difference between atime, mtime and ctime? | Read, content change, inode change; relatime; ctime is not creation |
| How do you set a file's time to last week? | touch -d "7 days ago", or -t with a timestamp |
| touch says No space left but df -h shows 40% used. Why? | Inodes are exhausted; check df -i |
| How would you monitor that a nightly job ran? | Touch a marker only on success and alert on its age |

#### A weak answer and a strong one

> touch creates a new empty file.

> touch sets a file's access and modification times, to now by default or to a time from -d, -t or -r, and creates an empty file only if it does not exist, unless -c is given. It cannot set ctime, which becomes now on any inode change. I use it for success markers: the backup touches last-success only after a verified dump, and monitoring alerts if the file is more than 25 hours old.

The strong answer separates timestamps from file creation, names the flags, and shows a real use that protects production.

---

## 11. Try This Today

Use WSL, a Multipass VM or a free tier Ubuntu instance. Everything below runs in a folder you can delete afterwards.

- **Watch the times:** `touch a.txt; stat a.txt`, wait a minute, `cat a.txt; touch -c a.txt; stat a.txt`, and see which lines change.
- **Fake old files:** `touch -d "40 days ago" old.log; touch new.log; find . -name '*.log' -mtime +30` should list only old.log.
- **Copy a time:** `touch -r old.log copy.log` and compare with `ls -l`.
- **Build a marker check:** write the check-backup.sh script above with your own marker path, then make it pass and fail with touch and `touch -d "2 days ago"`.

---

## 12. Key Takeaways

- touch updates atime and mtime, and creates an empty file only when the name is new.
- ctime is the inode change time, not creation time, and touch cannot backdate it.
- -d, -t and -r set chosen times; -c avoids creating files; -a and -m pick one timestamp.
- Marker files are powerful, but only if they are touched as the last step on success.
- touch -d lets you test age based cleanup and alerting in seconds instead of days.
- Next up is **find**, which searches the file system by name, size, age and owner, and acts on what it finds.
