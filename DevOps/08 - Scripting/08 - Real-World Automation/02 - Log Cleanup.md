# Log Cleanup

*Scripting › Real-World Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-log-cleanup

Arjun was one of three SREs at a bus ticket booking company in Jaipur. The booking API ran on 6 EC2 servers, each with a 50 GB disk. On the Saturday before Diwali, traffic was three times a normal weekend, and so were the logs. At 7:40 PM the first server hit 100% disk. The Java app could not write its log or its temp files, and bookings on that server started failing with HTTP 500. Within 20 minutes four of the six servers were in the same state.

A teammate logged in and deleted the biggest file they could find, the 9 GB live `app.log`. The disk stayed at 100%. Arjun eventually found 29 GB of old renamed logs left behind by a years old cron job that renamed `app.log` every night but never compressed or deleted anything. By the time space was freed and the app restarted, about 1,900 bookings had failed during the busiest evening of the year.

This lesson is the cleanup Arjun built in the week after: how to find what is eating the disk, why deleting a live log does nothing, and how to keep logs under control with find, gzip, logrotate and a small, safe script.

![Map of this topic. In the centre is Log Cleanup. Around it are six parts: find the space, with df, du and lsof +L1. find and gzip, compress and then delete. logrotate, rotate, compress and keep 14. journald and Docker, size limits and vacuum. A safe script, Arjun's Diwali weekend. And interview questions, what they really ask.](../images/scripting-log-cleanup/1796039729483-617808407.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Log Cleanup Really Means

> 💡 **In one line**
> 
> Log cleanup is the routine of rotating live logs, compressing old ones and deleting the oldest on a schedule, so logs never fill the disk and the app never loses the file it is writing to.

Logs grow forever unless something stops them. A busy service can write a few GB a day, and a single debug flag left on can write that in an hour. Cleanup is not one command. It is a policy with three parts:

- **Rotate:** close off the current file at a fixed time or size and start a fresh one.
- **Compress:** gzip old files. Text logs usually shrink to a tenth of their size or smaller.
- **Expire:** delete compressed files older than your retention period, such as 14 days on the server, with longer history shipped to S3 or a log platform.

Done well, the disk use of `/var/log` stays almost flat, and nobody ever needs to log in and run `rm` during an incident.

---

## 2. Finding What Is Using the Space

Always start with facts. These were the first commands Arjun ran on the broken server, an Ubuntu 24.04 EC2 instance; your sizes will differ.

```bash
df -h /
sudo du -sh /var/log/* 2>/dev/null | sort -h | tail -4
```

*`df` shows how full the file system is. `du` shows which directories hold the data, and `sort -h` understands sizes like 2.1G.*

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/root        48G   48G     0 100% /
96M	/var/log/syslog
1.2G	/var/log/journal
38G	/var/log/booking
```

```bash
sudo find /var/log/booking -xdev -type f -size +500M -printf '%s\t%TY-%Tm-%Td\t%p\n' | sort -n | tail -3
```

*`-size +500M` lists only big files, and `-printf` prints size in bytes, modification date and path. `-xdev` keeps find on this one file system.*

```plaintext
1503238553	2026-11-27	/var/log/booking/app.log-20261127
1610612736	2026-11-28	/var/log/booking/app.log-20261128
9663676416	2026-11-29	/var/log/booking/app.log
```

---

## 3. The Deleted but Still Open File Trap

When a process opens a file, it holds a reference to the file itself, not to its name. `rm` only removes the name. The data stays on disk until the last process closes the file. That is why deleting the live `app.log` freed nothing: the Java process still had it open and kept writing to it.

```bash
sudo lsof -nP +L1
```

*`+L1` lists open files with a link count below 1, which means deleted files that are still open.*

```plaintext
COMMAND  PID    USER   FD   TYPE DEVICE   SIZE/OFF NLINK   NODE NAME
java    2314 booking    7w   REG  259,1 9663676416     0 524301 /var/log/booking/app.log (deleted)
```

You have two ways out. Restart the process so it closes the file, or empty the file in place through the process's file descriptor, using the PID and FD number from the lsof output:

```bash
sudo truncate -s 0 /proc/2314/fd/7
df -h /
```

*This frees the 9 GB immediately without a restart. The app keeps writing to the same, now empty, file.*

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/root        48G   39G  9.1G  82% /
```

> **Note**
> 
> If you must empty a live log, never use rm. Use `truncate -s 0 file` or `: > file`, which keep the same file and only throw away its contents.

---

## 4. Compressing and Deleting with find

For old files that nothing has open, `find` plus `gzip` is the workhorse. Always run the test version with `-print` first, read the list, and only then switch to the action.

```bash
find /var/log/booking -xdev -type f -name 'app.log-*' ! -name '*.gz' -mtime +1 -print
find /var/log/booking -xdev -type f -name 'app.log-*' ! -name '*.gz' -mtime +1 -exec nice -n 19 ionice -c3 gzip {} +
```

*Compress rotated files at least 2 days old. `nice` and `ionice -c3` give gzip the lowest CPU and disk priority, so live traffic is not slowed.*

```bash
find /var/log/booking -xdev -type f -name '*.gz' -mtime +14 -print
find /var/log/booking -xdev -type f -name '*.gz' -mtime +14 -delete
```

*Delete compressed files older than the retention period.*

- **-mtime +14:** find counts age in whole days and drops the fraction, so +14 matches files at least 15 full days old. Use `-mmin` when you need precision.
- **Order matters:** find reads the expression left to right. `find /var/log -delete -name '*.gz'` deletes everything, because -delete runs before the name test. Put -delete last.
- **gzip keeps the time:** the .gz file keeps the original file's modification time, so age rules still work after compression.
- **{} + versus {} \;:** the plus form passes many files to one gzip, which is much faster than starting gzip once per file.

![Decision flow for each file in /var/log/booking. Is it still open by the app, like app.log? If yes, leave it to logrotate with copytruncate and never rm it. If no, is it already a .gz file? If no, gzip it after 1 day with nice and ionice. If yes, delete it after 14 days with find -delete.](../images/scripting-log-cleanup/1796039730104-730078995.png)

*Live files belong to logrotate. Old files get compressed, then expire.*

---

## 5. logrotate: The Standard Tool

Most Linux distributions already ship `logrotate`. On Ubuntu 24.04 a systemd timer, `logrotate.timer`, runs it once a day for every config file in `/etc/logrotate.d/`. Arjun added one for the booking app:

```bash
sudo tee /etc/logrotate.d/booking > /dev/null <<'EOF'
/var/log/booking/app.log {
    daily
    maxsize 2G
    rotate 14
    dateext
    compress
    delaycompress
    missingok
    notifempty
    copytruncate
}
EOF
sudo logrotate -d /etc/logrotate.d/booking
```

*Create the rule, then run it in debug mode. `-d` prints what it would do and changes nothing.*

| Directive | What it does |
|---|---|
| daily | Rotate once a day |
| maxsize 2G | Also rotate early if the file passes 2 GB, checked whenever logrotate runs |
| rotate 14 | Keep 14 old files, then remove the oldest |
| dateext | Name rotated files app.log-20261130 instead of app.log.1 |
| compress / delaycompress | gzip old files, but leave the newest rotated one plain for a day |
| missingok / notifempty | No error if the log is missing, and skip empty files |
| copytruncate | Copy the live file, then truncate it in place, for apps that cannot reopen logs |

`copytruncate` suits apps like this Java service that keep one file open forever. Its small cost is that lines written between the copy and the truncate can be lost. If the app can reopen its log on a signal, nginx being the classic case, use the default `create` mode with a `postrotate` script that sends that signal instead.

A few days later, the directory looked like this:

```bash
ls -lh /var/log/booking
```

```plaintext
total 2.0G
-rw-r--r-- 1 booking booking 412M Nov 30 18:40 app.log
-rw-r--r-- 1 booking booking 1.4G Nov 30 00:01 app.log-20261130
-rw-r--r-- 1 booking booking  96M Nov 29 00:01 app.log-20261129.gz
-rw-r--r-- 1 booking booking  91M Nov 28 00:01 app.log-20261128.gz
```

![Lifecycle of one log file under logrotate, in two rows. First row: app.log is the live file. At midnight rotation it is copied and then truncated, and the copy app.log-20261130 is kept plain for a day. Second row: the next night it is gzipped to app.log-20261130.gz, and after 14 rotations the oldest file is removed.](../images/scripting-log-cleanup/1796039730770-754174339.png)

*With delaycompress, yesterday's log stays readable with plain tools for one more day.*

---

## 6. journald and Docker Logs

Application logs are not the only thing that grows. Two other places fill disks regularly.

```bash
journalctl --disk-usage
sudo journalctl --vacuum-time=7d
```

*Check the systemd journal, then delete archived journal files older than 7 days.*

```plaintext
Archived and active journals take up 1.2G in the file system.
Vacuuming done, freed 904.0M of archived journals from /var/log/journal/3f2a9c41d0b84e6c9e1f2d7a5b6c8e90.
```

```bash
sudo mkdir -p /etc/systemd/journald.conf.d
printf '[Journal]\nSystemMaxUse=1G\n' | sudo tee /etc/systemd/journald.conf.d/size.conf
sudo systemctl restart systemd-journald
```

*A permanent cap, so the journal never uses more than 1 GB.*

Docker's default `json-file` log driver keeps each container's stdout in `/var/lib/docker/containers/<id>/<id>-json.log` with no size limit. Set limits in `/etc/docker/daemon.json` and restart Docker. They apply only to containers created after the change, so recreate existing ones.

```json
{
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "100m",
    "max-file": "5"
  }
}
```

*Each container keeps at most 5 files of 100 MB.*

| What grows | Where | Tool | Key setting |
|---|---|---|---|
| App logs | /var/log/booking | logrotate | rotate, maxsize, compress |
| Old rotated files | /var/log/booking | find + gzip | -mtime, -delete |
| systemd journal | /var/log/journal | journald | SystemMaxUse, --vacuum-time |
| Container stdout | /var/lib/docker/containers | Docker daemon | max-size, max-file |
| Kubernetes pod logs | /var/log/pods on each node | kubelet | containerLogMaxSize, containerLogMaxFiles |

---

## 7. A Safe Cleanup Script

logrotate handles files it knows about. Arjun still wanted a safety net for everything else in the directory, including the 29 GB of old renamed files. The script below uses everything from this module: strict mode, a lock, a dry run, logging and a clear exit code.

```bash
#!/usr/bin/env bash
set -euo pipefail

LOG_DIR="${LOG_DIR:-/var/log/booking}"
COMPRESS_AFTER_DAYS="${COMPRESS_AFTER_DAYS:-1}"
DELETE_AFTER_DAYS="${DELETE_AFTER_DAYS:-14}"
MAX_USE_PCT="${MAX_USE_PCT:-80}"
DRY_RUN="${DRY_RUN:-0}"

exec 9>/run/lock/log-cleanup.lock
flock -n 9 || { echo "another cleanup is running" >&2; exit 0; }

log() { echo "$(date '+%F %T') log-cleanup: $*"; }
usage() { df --output=pcent "$LOG_DIR" | tail -1 | tr -dc '0-9'; }

log "start, ${LOG_DIR} at $(usage)% used"

if [[ "$DRY_RUN" == "1" ]]; then
  find "$LOG_DIR" -xdev -type f -name '*.log-*' ! -name '*.gz' -mtime +"$COMPRESS_AFTER_DAYS" -print | sed 's/^/would compress /'
  find "$LOG_DIR" -xdev -type f -name '*.gz' -mtime +"$DELETE_AFTER_DAYS" -print | sed 's/^/would delete /'
  exit 0
fi

find "$LOG_DIR" -xdev -type f -name '*.log-*' ! -name '*.gz' -mtime +"$COMPRESS_AFTER_DAYS" \
  -exec nice -n 19 ionice -c3 gzip {} +
deleted=$(find "$LOG_DIR" -xdev -type f -name '*.gz' -mtime +"$DELETE_AFTER_DAYS" -print -delete | wc -l)
log "deleted ${deleted} old archives"

if (( $(usage) > MAX_USE_PCT )); then
  log "WARNING still at $(usage)% used after cleanup" >&2
  exit 1
fi
log "done, ${LOG_DIR} at $(usage)% used"
```

*`/usr/local/bin/log-cleanup.sh`*

- **flock:** if a slow run is still going when the next one starts, the second exits quietly instead of fighting the first.
- **DRY_RUN=1:** prints what would be compressed and deleted, and touches nothing.
- **Exit 1 above 80%:** if cleanup could not bring the disk below the limit, cron mail or your monitoring should hear about it.

```bash
sudo DRY_RUN=1 /usr/local/bin/log-cleanup.sh | head -4
```

```plaintext
2026-11-30 11:02:15 log-cleanup: start, /var/log/booking at 62% used
would compress /var/log/booking/app.log-20261004
would compress /var/log/booking/app.log-20261005
would compress /var/log/booking/app.log-20261006
```

Arjun scheduled it with a file in `/etc/cron.d`, which takes a user field, at 3:15 AM when traffic is lowest:

```bash
echo '15 3 * * * root /usr/local/bin/log-cleanup.sh >> /var/log/log-cleanup.log 2>&1' | sudo tee /etc/cron.d/log-cleanup
```

```plaintext
2026-12-01 03:15:01 log-cleanup: start, /var/log/booking at 31% used
2026-12-01 03:15:09 log-cleanup: deleted 1 old archives
2026-12-01 03:15:09 log-cleanup: done, /var/log/booking at 29% used
```

> 💡 **Cleanup is not a fix for noise**
> 
> If a service writes 10 GB of logs a day, cleanup only hides the symptom. Check log levels, drop repeated stack traces and ship logs to a central platform. Cleanup should handle normal growth, not a bug.

---

## 8. Arjun's Weekend, Fixed Properly

The week after Diwali, Arjun rolled out the fix to all 6 servers in this order:

1. **Measure:** `du` and `find -size` on every server to see what each one held.
2. **Free the trapped space:** `lsof +L1` on each server, then `truncate` through `/proc` where needed.
3. **Remove the old cron job** that renamed logs without ever compressing or deleting them.
4. **Add logrotate** with daily, maxsize 2G, rotate 14 and copytruncate, tested with `logrotate -d`.
5. **Add the safety net script** with a dry run first, then the 3:15 AM cron entry.
6. **Cap journald** at 1 GB and ship logs older than 14 days to S3 for the audit team.
7. **Alert early:** a disk alert at 75% so a person hears about it long before 100%.

By the next long weekend, traffic peaked at four times normal. Disk use on every booking server stayed between 28% and 34%, and nobody had to log in to delete anything.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: deleting a file that a process still has open frees nothing until it is closed.
- Reality: -mtime +14 matches files at least 15 full days old, because find drops fractions.
- Reality: logrotate is already installed and scheduled on most distributions.
- Reality: Docker log limits apply only to containers created after the change.

**❌ Cons**

- Myth: rm on the biggest log is the fastest way to free disk space.
- Myth: -mtime +14 means anything 14 days old or more.
- Myth: you need a custom script for every log file on the server.
- Myth: editing daemon.json instantly limits every running container.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| rm on a live log | Space is not freed and the app writes to a ghost file | truncate -s 0, or logrotate with copytruncate |
| -delete before the name test | Everything under the path is deleted | Put -delete last and run with -print first |
| Cleanup path from an empty variable | find scans the wrong place or the whole disk | Use ${LOG_DIR:?} or set -u, and -xdev |
| Compressing at peak time | CPU and disk spikes slow live traffic | Run at night with nice and ionice -c3 |
| Deleting without compressing first | History needed for audits is gone | gzip first, ship to S3, then expire |

---

## 10. Interview Questions on This Topic

Disk full incidents are a favourite on call scenario in SRE and DevOps interviews.

| Question | What a strong answer includes |
|---|---|
| The disk is full. What do you do first? | df -h, then du and find -size to locate the space, before deleting anything |
| df says full but du adds up to less. Why? | Deleted files still held open; find them with lsof +L1, then restart or truncate |
| copytruncate versus create in logrotate? | copytruncate for apps that cannot reopen logs, at the cost of a few lost lines |
| How do you delete logs older than 14 days safely? | find with -type f, -name, -mtime, -xdev, a -print dry run, -delete last |
| What else fills /var besides app logs? | journald and Docker json-file logs, with SystemMaxUse and max-size limits |

#### A weak answer and a strong one

> I would delete the old logs with rm -rf to free space.

> First df -h and du to see what is using space. If df and du disagree, I check lsof +L1 for deleted files still open and truncate them through /proc or restart the process. Then I fix it for good with logrotate, using copytruncate for apps that keep the file open, plus a find based script that compresses, then deletes after 14 days, with a dry run, and limits on journald and Docker logs.

The strong answer measures before acting, knows the open file trap and moves from the firefight to a lasting fix.

---

## 11. Try This Today

About 20 minutes on any Linux machine, WSL, or a free tier cloud instance. Work in a test folder, never in a real `/var/log`.

- **Step 1:** create old looking files: `mkdir -p ~/lab/logs && cd ~/lab/logs`, then `for d in 1 3 10 20; do head -c 5M /dev/urandom | base64 > app.log-day$d; touch -d "$d days ago" app.log-day$d; done`.
- **Step 2:** run the compress `find` from section 4 with `-print`, then with gzip, and compare sizes with `ls -lh`.
- **Step 3:** run the delete `find` with `-mtime +14` and check that only the 20 day file goes.
- **Step 4:** in one terminal run `python3 -c "import time; f=open('live.log','a'); time.sleep(600)"`, delete `live.log` in another, and find it with `lsof +L1`.
- **Step 5:** copy the cleanup script, point `LOG_DIR` at your lab folder and run it with `DRY_RUN=1`.

---

## 12. Key Takeaways

- Log cleanup is a policy: rotate live files, compress old ones, expire the oldest.
- Measure first with df, du and find -size before deleting anything.
- rm on a file that is still open frees nothing; use lsof +L1, then truncate or restart.
- find with -type f, -name, -mtime and -xdev, a -print dry run and -delete last keeps cleanup safe.
- logrotate with daily, maxsize, rotate, compress and copytruncate handles most app logs.
- Cap journald and Docker logs too, and alert on disk use long before 100%.
- Next up is **Health Check Script**, which checks that a service is up and answering correctly, and raises an alert when it is not.
