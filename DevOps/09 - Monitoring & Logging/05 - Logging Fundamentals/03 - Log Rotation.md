# Log Rotation

*Monitoring & Logging › Logging Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-log-rotation

Aditya worked as an SRE at a logistics and delivery startup in Pune. Nine days before the Diwali sale, the team moved the order API off Docker and onto plain systemd services on six Ubuntu 24.04 servers on AWS, each with a 60 GB disk. Gunicorn wrote its access and error logs to `/var/log/orderapi/`, about 4 GB a day per server. Docker used to cap log size for them. Nobody noticed that the new setup had no limit at all.

On sale night, traffic tripled. At 9:40 PM all six disks hit 100% within a few minutes of each other, and the API started failing every write. Aditya ran `rm /var/log/orderapi/access.log` on the first server and checked again. Still 100%. It took 22 minutes, and a full restart of the service, to bring orders back. About 3,100 orders failed, worth roughly ₹6.8 lakh. The fix that would have prevented all of it was a 15 line file called a logrotate config.

![Map of this topic. A black header node labelled Log Rotation points to a dashed box with six parts. Yellow: what rotation is, rename, compress, delete. Yellow: rename or copytruncate, how the app lets go of the file. White: how logrotate runs, timer, config and state file. White: Aditya's sale night, six full disks. White: writing a config, size, count and age. Grey: interview questions, what they really ask.](../images/monitoring-logging-log-rotation/1796023717373-438099181.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Log Rotation Actually Is

> 💡 **In one line**
> 
> Log rotation is the routine of closing off the current log file once it gets too old or too big, starting a fresh one, compressing the older copies and deleting the oldest, so logs stay useful without ever filling the disk.

A log file only ever grows. Every request, error and debug line is appended to the end. Rotation turns one endless file into a neat series: `access.log` is the live file, `access.log.1` is the previous one, `access.log.2.gz` is older and compressed, and so on until a limit you choose.

On Linux servers the standard tool is **logrotate**. Docker, the kubelet and logging libraries have their own versions, but the ideas are the same everywhere: a *trigger* (time or size), a *retention* limit (count or age) and a way to make the app *let go* of the old file.

> Every log file needs an owner, a size limit and an expiry date. If it has none of them, it is a future incident.

---

## 2. Why Logs Need Rotating

- **Disk space:** a full root disk stops databases, package installs, SSH logins and your app at the same time.
- **Speed of search:** running `grep` on a 40 GB file takes minutes. Searching one hour's 200 MB file takes a second.
- **Cost:** text logs compress around 8 to 15 times with gzip, so compressed old files cost far less disk.
- **Retention rules:** many teams must keep logs for a fixed time, for example 90 days for audits,, and must not keep personal data forever.

Rotation on the server is a safety net, not an archive. Real setups also ship logs to a central system, which the next topics cover.

---

## 3. How logrotate Runs on a Modern Server

logrotate is not a daemon. It is a short program that runs, checks every configured log, rotates what needs rotating and exits. On Ubuntu 24.04, Debian 12 and RHEL 9 a systemd timer starts it once a day.

```bash
systemctl list-timers logrotate.timer
ls /etc/logrotate.d/
```

*See when logrotate runs next, and which packages have dropped their own rules in the include folder.*

```plaintext
NEXT                        LEFT     LAST                        PASSED  UNIT             ACTIVATES
Mon 2026-12-01 00:00:00 UTC 2h 41min Sun 2026-11-30 00:00:04 UTC 21h ago logrotate.timer  logrotate.service

1 timers listed.
apport  apt  btmp  cloud-init  dpkg  nginx  rsyslog  ubuntu-pro-client  unattended-upgrades  wtmp
```

The output above is from an Ubuntu 24.04 server; your list will differ. The main file `/etc/logrotate.conf` sets defaults and includes every file in `/etc/logrotate.d/`. logrotate remembers when it last rotated each log in a **state file**, `/var/lib/logrotate/status` on Ubuntu and Debian, so a daily rule really means once a day even if logrotate runs every hour.

![Flow of one logrotate run in two rows. Top row: logrotate.timer fires every hour, logrotate reads logrotate.conf and the logrotate.d folder, then checks each log against the state file, its size and age, highlighted in yellow. Bottom row: rotate, access.log becomes access.log.1. Then the postrotate script sends USR1 to Gunicorn, highlighted in yellow. Finally compress and prune, where old files are gzipped or deleted, in black.](../images/monitoring-logging-log-rotation/1796023718063-424127585.png)

*One logrotate run: check, rotate, tell the app, then clean up.*

---

## 4. Writing a logrotate Config

Here is the rule Aditya now ships on every order API server, saved as `/etc/logrotate.d/orderapi`.

```plaintext
/var/log/orderapi/*.log {
    su orderapi adm
    daily
    maxsize 1G
    rotate 40
    maxage 7
    compress
    delaycompress
    missingok
    notifempty
    create 0640 orderapi adm
    sharedscripts
    postrotate
        if [ -f /run/orderapi/gunicorn.pid ]; then kill -USR1 "$(cat /run/orderapi/gunicorn.pid)"; fi
    endscript
}
```

*A logrotate rule for every .log file in the order API folder.*

| Directive | What it does |
|---|---|
| daily / weekly / monthly | Rotate once per period, tracked in the state file |
| maxsize 1G | Also rotate early if the file is over 1 GB when logrotate runs |
| size 100M | Rotate only by size and ignore the time period |
| rotate 40 | Keep at most 40 old files; this counts files, not days |
| maxage 7 | Delete rotated files older than 7 days |
| compress / delaycompress | gzip old files, but leave the newest one (.1) plain for one cycle |
| missingok / notifempty | No error if the log is missing; skip empty logs |
| create 0640 orderapi adm | Create the new empty file with this mode and owner |
| su orderapi adm | Rotate as this user; needed when the folder is not owned by root |
| sharedscripts | Run postrotate once for the whole pattern, not once per file |
| copytruncate | Copy then empty the file in place, for apps that cannot reopen |

Notice the two limits working together. `rotate 40` alone is not a time limit. With 1 GB files and rotations several times a day, 40 files might be only five days of logs, or fifty. `maxage 7` makes the age promise explicit.

#### Run it hourly so maxsize can act

`maxsize` is only checked when logrotate runs. Once a day is too slow for a busy service, so Aditya changes the timer with `sudo systemctl edit logrotate.timer` and adds this drop in.

```plaintext
[Timer]
OnCalendar=
OnCalendar=hourly
```

*The empty OnCalendar line clears the packaged daily schedule before setting the new one.*

#### Test before you trust it

```bash
sudo logrotate -d /etc/logrotate.d/orderapi
sudo logrotate -v -f /etc/logrotate.d/orderapi
ls -lh /var/log/orderapi/
```

*-d is a dry run that changes nothing. -f forces a real rotation now, and -v prints what happens.*

```plaintext
rotating pattern: /var/log/orderapi/*.log  forced from command line (40 rotations)
empty log files are not rotated, old logs are removed
considering log /var/log/orderapi/access.log
  log needs rotating
considering log /var/log/orderapi/error.log
  log needs rotating
rotating log /var/log/orderapi/access.log, log->rotateCount is 40
renaming /var/log/orderapi/access.log to /var/log/orderapi/access.log.1
creating new /var/log/orderapi/access.log mode = 0640 uid = 998 gid = 4
running postrotate script

total 1.3G
-rw-r----- 1 orderapi adm  96K Nov 30 21:05 access.log
-rw-r----- 1 orderapi adm 1.1G Nov 30 21:05 access.log.1
-rw-r----- 1 orderapi adm 4.0K Nov 30 21:05 error.log
-rw-r----- 1 orderapi adm 182M Nov 30 21:05 error.log.1
```

This is trimmed verbose output from an Ubuntu 24.04 server; wording varies a little between logrotate versions.

---

## 5. Rename or copytruncate: How the App Lets Go

This is the part most people miss. A running process does not hold a file *name*, it holds an open *file descriptor* pointing at an inode. When logrotate renames `access.log` to `access.log.1`, the app keeps writing into `access.log.1` until someone tells it to reopen the path.

![Two side by side paths. Left path: copytruncate copies access.log to access.log.1, then truncates the original file to size 0 in place, ending in a grey node, small gap, lines written in between can vanish. Right path: create, the default, highlighted in yellow, renames access.log to access.log.1, then sends a signal so the app reopens access.log, ending in a black node, no lines lost, but it needs app support.](../images/monitoring-logging-log-rotation/1796023718816-150169161.png)

*The default rename needs the app to reopen its file. copytruncate works with any app but can drop a few lines.*

|  | create with a signal (default) | copytruncate |
|---|---|---|
| How it works | Rename the file, then signal the app to reopen | Copy the file, then empty the original |
| Lost lines | None | Lines written between copy and truncate |
| Disk during rotation | No extra space | Briefly needs double the file size |
| App support needed | Yes, a reopen signal or reload | No |
| Examples | nginx and Gunicorn reopen on USR1, rsyslog on HUP | Old apps or scripts with no reopen signal |

The same inode idea explains Aditya's failed `rm`. Deleting a name does not free space while a process still holds the file open.

```bash
sudo lsof +L1 | grep orderapi
```

*lsof +L1 lists open files with zero links, which means deleted but still held open.*

```plaintext
gunicorn 2817 orderapi    5w   REG  259,1 41873498112     0 262401 /var/log/orderapi/access.log (deleted)
```

The output above is what Aditya would have seen on sale night. The 39 GB file is gone from the folder but still open as file descriptor 5 of process 2817. Empty it through the process instead of restarting anything.

```bash
sudo truncate -s 0 /proc/2817/fd/5
df -h /
```

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/root        58G   19G   39G  33% /
```

Better still, never `rm` a live log. Use `truncate -s 0` on the path, and let rotation handle the rest.

---

## 6. Rotation Beyond logrotate

Containers and modern runtimes rotate their own logs, and each one has its own knobs.

| Where logs live | Who rotates | Setting |
|---|---|---|
| Files in /var/log on a VM | logrotate | /etc/logrotate.d/ rules |
| systemd journal | journald itself | SystemMaxUse= in /etc/systemd/journald.conf |
| Docker containers | The log driver | max-size and max-file in /etc/docker/daemon.json |
| Kubernetes pods | The kubelet | containerLogMaxSize (default 10Mi) and containerLogMaxFiles (default 5) |
| Inside the app | The logging library | Python RotatingFileHandler, Logback or Log4j2 rolling policies |

Docker's default `json-file` driver does not rotate at all unless you set limits. That was the hidden safety net Aditya's team lost. A daemon wide setting looks like this, and applies to containers created after a Docker restart.

```json
{
  "log-driver": "local",
  "log-opts": {
    "max-size": "50m",
    "max-file": "5"
  }
}
```

*/etc/docker/daemon.json using the local driver, which rotates and compresses by default.*

For the systemd journal, check and trim usage directly.

```bash
journalctl --disk-usage
sudo journalctl --vacuum-size=500M
```

```plaintext
Archived and active journals take up 3.8G in the file system.
Vacuuming done, freed 3.3G of archived journals from /var/log/journal/2b6f0c1e8a5d4f7c9e3a1b2c4d6e8f0a.
```

> 💡 **Pick one rotator per file**
> 
> Never let two tools rotate the same file. If an app rotates its own log with RotatingFileHandler and logrotate also touches it, you get renamed files on top of renamed files and missing lines. Decide who owns rotation, then configure only that.

---

## 7. Aditya's Sale Night, Replayed Properly

After the review, Aditya rolled out a proper setup to all six servers through the team's Ansible role. Here is what changed.

1. **Find what is growing:** `sudo du -sh /var/log/* | sort -h | tail -5` on each server showed `/var/log/orderapi` as the only big folder.
2. **Add the rule:** the `/etc/logrotate.d/orderapi` file from section 4, with `maxsize 1G`, `rotate 40` and `maxage 7`.
3. **Run hourly:** the timer drop in, so a burst of traffic is caught within the hour.
4. **Prove it works:** `logrotate -d`, then a forced run, then a check that Gunicorn writes to the new file.
5. **Cap the journal:** `SystemMaxUse=2G` in journald.conf.
6. **Alert early:** a disk alert at 80% used, so a missed rule pages someone hours before the disk is full.

On the next sale, traffic was even higher than Diwali. Each server kept about 6 GB of logs at most: roughly 30 compressed files of about 100 MB, one plain `.1` file and the live file. The disk alert never fired, and Aditya watched the order graph instead of a terminal.

---

## 8. Common Myths

**✅ Pros**

- Reality: Ubuntu's default rules cover system logs only; your app folder needs its own rule.
- Reality: rotate counts files, so add maxage when you care about days.
- Reality: deleting an open file frees nothing until the process lets go.
- Reality: local rotation is a safety net; logs still need shipping to a central store.

**❌ Cons**

- Myth: logrotate is installed, so every log is already rotated.
- Myth: rotate 7 always means seven days of logs.
- Myth: rm on a big log file frees the space straight away.
- Myth: with good rotation you never need central logging.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No postrotate signal with the default mode | The app keeps writing to the renamed .1 file | Send the app's reopen signal, or use copytruncate |
| Using maxsize with a daily timer | The size limit is only checked once a day | Run the logrotate timer hourly |
| Two tools rotating one file | Duplicate renames and lost lines | Let exactly one tool own each file |
| Folder writable by a non root user | logrotate skips it with an insecure permissions error | Add the su directive with the right user and group |
| Never testing the rule | A typo silently skips the whole block | Run logrotate -d, then a forced run, after every change |

---

## 10. Interview Questions on This Topic

This comes up in Linux and SRE rounds, often inside a disk full scenario.

| Question | What a strong answer includes |
|---|---|
| What is log rotation and why do we need it? | Trigger by time or size, retention by count or age, compression, disk safety |
| How does logrotate run? | systemd timer or cron, /etc/logrotate.conf and logrotate.d, the state file |
| copytruncate vs create? | Reopen signal versus copy and empty, the small window of lost lines |
| You deleted a log but df still shows 100%. Why? | Open file descriptor, lsof +L1, truncate through /proc or restart |
| How are container logs rotated? | Docker log driver max-size and max-file, kubelet containerLogMaxSize |

#### A weak answer and a strong one

> Log rotation means deleting old logs so the disk does not fill. We use logrotate for that.

> Log rotation closes the current file on a time or size trigger, compresses older copies and deletes past a count or age. With logrotate I set daily with maxsize, rotate plus maxage, and a postrotate signal so the app reopens its file. If the app cannot reopen I use copytruncate and accept a tiny gap. I once had a disk stuck at 100% after an rm, found the deleted open file with lsof +L1 and truncated it through /proc.

The second answer covers triggers, retention, the reopen problem and a real debugging story.

---

## 11. Try This Today

You can practise safely as a normal user, with your own state file, on WSL, a Multipass VM or a free tier Ubuntu instance.

- **Install:** `sudo apt install logrotate` if it is missing, then `mkdir -p ~/lab/logs`.
- **Make some logs:** `for i in $(seq 1 200); do echo "$(date +%T) order $i placed" >> ~/lab/logs/app.log; done`
- **Write a rule:** create `~/lab/lab.conf` for `~/lab/logs/*.log` with `size 1k`, `rotate 3`, `compress` and `delaycompress`, using full paths.
- **Run it:** `logrotate -v -s ~/lab/state ~/lab/lab.conf`, add more lines, run it again three times and watch `ls -l ~/lab/logs` change.
- **Break it:** open the file with `tail -f` in another terminal, delete it with `rm`, then find it with `lsof +L1`.

---

## 12. Key Takeaways

- Log rotation needs a trigger (time or size), a retention limit (count and age) and a way for the app to let go of the old file.
- logrotate runs from a systemd timer, reads /etc/logrotate.conf and /etc/logrotate.d, and remembers past runs in a state file.
- The default mode renames the file and needs a reopen signal; copytruncate works with any app but can lose a few lines.
- Deleting an open log frees nothing; use lsof +L1 and truncate instead.
- Docker, the kubelet and journald rotate their own logs with their own settings.
- Next up is **Log Aggregation**, which shows how to collect logs from many servers into one place so you can search them together.
