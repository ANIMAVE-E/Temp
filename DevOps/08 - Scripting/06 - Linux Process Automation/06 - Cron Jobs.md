# Cron Jobs

*Scripting › Linux Process Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-cron-jobs

Parth was a DevOps engineer at an online grocery startup in Pune that delivered to about 18,000 homes a day. Every night a backup script dumped the PostgreSQL orders database, compressed it and copied it to an S3 bucket. Parth had written the script, run it by hand, watched the file land in S3 and added one line to the crontab.

Eleven days later a developer ran a migration against the wrong database and dropped the `order_items` table. Parth opened S3 to restore and froze. The newest backup was eleven days old. The cron job had been running every night, but it failed every night with `aws: command not found`, and nobody saw the error because it went nowhere. The team spent six hours rebuilding about 4,200 orders from payment gateway exports and support emails.

The script was fine. The place it ran in was not what Parth assumed. This topic covers how cron really works and how to write jobs that either succeed or loudly fail.

![Map of this topic. A black header node Cron Jobs points to six parts. The five fields, minute to day of week. Where crontabs live, user crontabs and /etc/cron.d. The cron environment, a tiny PATH and no profile. Cron safe scripts, with flock, logs and pings. Did it run, checked with syslog and journalctl. And interview questions, what they really ask.](../images/scripting-cron-jobs/1796027328386-970869941.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cron Actually Is

> 💡 **In one line**
> 
> Cron is a Linux daemon that wakes up every minute, checks a set of schedule files called crontabs, and runs any command whose time has come, as the user who owns that entry.

The daemon is called `cron` on Ubuntu and Debian and `crond` on RHEL, Rocky and Fedora, where it comes from the `cronie` package. Amazon Linux 2023 does not install cronie by default, so on that image you either run `sudo dnf install cronie` or use systemd timers instead.

```bash
systemctl status cron --no-pager | head -3
```

*On RHEL family systems the unit is called crond.*

```plaintext
● cron.service - Regular background program processing daemon
     Loaded: loaded (/usr/lib/systemd/system/cron.service; enabled; preset: enabled)
     Active: active (running) since Mon 2026-11-23 04:12:09 UTC; 1 week 0 days ago
```

#### Where schedules live

| Location | Who edits it | Has a user field? |
|---|---|---|
| User crontab, edited with crontab -e | Each user for their own jobs | No, jobs run as that user |
| /etc/crontab | root | Yes, sixth field names the user |
| /etc/cron.d/ | root or config management tools | Yes, sixth field names the user |
| /etc/cron.daily, weekly, monthly | Packages drop scripts here | No, scripts run as root |

User crontabs are stored under `/var/spool/cron/crontabs/` on Ubuntu and `/var/spool/cron/` on RHEL. Never edit those files directly; the `crontab` command checks the syntax for you.

```bash
crontab -e
crontab -l
sudo crontab -u deploy -l
```

*Edit your crontab, list it, and list another user's crontab as root.*

---

## 2. Reading the Five Fields

Every crontab line has five time fields followed by the command. Read them left to right as minute, hour, day of month, month and day of week.

```plaintext
# m   h   dom  mon  dow   command
  30  2   *    *    *     /opt/scripts/db-backup.sh
  */15 *  *    *    *     /opt/scripts/health-check.sh
  0   9   *    *    1-5   /opt/scripts/standup-report.sh
  0   0   1    *    *     /opt/scripts/monthly-invoice.sh
```

| Field | Allowed values | Example and meaning |
|---|---|---|
| Minute | 0 to 59 | */15 means every 15 minutes |
| Hour | 0 to 23 | 2 means 2 AM in the server's time zone |
| Day of month | 1 to 31 | 1 means the first of each month |
| Month | 1 to 12 or jan to dec | 1,4,7,10 means once a quarter |
| Day of week | 0 to 7 or sun to sat | 1-5 means Monday to Friday, 0 and 7 are both Sunday |

There are also shortcuts: `@reboot` runs once when the daemon starts, and `@hourly`, `@daily`, `@weekly` and `@monthly` are friendly names for common schedules. `@daily` is the same as `0 0 * * *`.

> **Note**
> 
> Two rules catch everyone once. First, if both day of month and day of week are restricted, the job runs when *either* matches, not both. `0 9 13 * 5` runs on every 13th and on every Friday. Second, a `%` inside the command becomes a newline, so `date +%F` must be written as `date +\%F` in a crontab.

The hour is in the server's time zone, and most cloud servers run in UTC. Run `timedatectl` before you schedule anything. A job meant for 3 AM IST on a UTC server needs the hour set to 21 of the previous day, because IST is UTC plus 5 hours 30 minutes.

---

## 3. How Cron Runs a Job, and the Environment Trap

When a line matches, cron starts a shell as that user. That shell is not your login shell, and that difference killed Parth's backup.

![How cron runs a job, top to bottom. The cron daemon wakes once every minute. It reads the crontabs from the spool folder, /etc/crontab and /etc/cron.d. A yellow decision asks whether the fields match this minute. If no, it sleeps in grey and checks again next minute. If yes, it starts /bin/sh as that user with a tiny PATH, shown in yellow. The final black node says the output goes to your log, to mail, or nowhere.](../images/scripting-cron-jobs/1796027329992-105591523.png)

*Cron does not open a terminal. It starts a bare shell with almost no environment.*

To see exactly what a cron job sees, schedule a one minute test that dumps its environment, wait a minute, then remove it.

```bash
( crontab -l 2>/dev/null; echo '* * * * * env > /tmp/cron-env.txt' ) | crontab -
sleep 65
cat /tmp/cron-env.txt
```

*This appends a test line to your crontab. Delete it again with crontab -e afterwards.*

On an Ubuntu 24.04 server the file looks something like this; your list may have a line or two more.

```plaintext
HOME=/home/parth
LOGNAME=parth
PATH=/usr/bin:/bin
SHELL=/bin/sh
PWD=/home/parth
```

- **PATH is tiny:** only `/usr/bin` and `/bin`. The AWS CLI installs to `/usr/local/bin/aws`, so under cron the command is simply not found. That was Parth's bug.
- **SHELL is /bin/sh:** on Ubuntu that is dash, not bash. Bash only syntax typed directly into a crontab line, like `[[ ]]`, fails.
- **No profile files:** `.bashrc` and `.profile` are not read.
- **Working directory is HOME:** a script that does `cd backups` or reads `./config.env` looks in the wrong place.

---

## 4. Writing a Cron Safe Script

Here is the backup script as Parth rewrote it. It sets its own PATH, stops on the first error, logs with timestamps and pings a monitoring URL only on success. Database credentials come from `~/.pgpass`, which works because cron still sets HOME.

```bash
#!/usr/bin/env bash
set -euo pipefail

export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

BACKUP_DIR=/var/backups/ordersdb
BUCKET=s3://grocery-db-backups/nightly
PING_URL=https://hc-ping.com/your-check-uuid
STAMP=$(date +%F-%H%M)
FILE="$BACKUP_DIR/ordersdb-$STAMP.sql.gz"

log() {
  printf '%s %s\n' "$(date '+%F %T')" "$*"
}

log "backup started"
pg_dump --no-owner ordersdb | gzip > "$FILE"
log "dump written: $(du -h "$FILE" | cut -f1)"
aws s3 cp "$FILE" "$BUCKET/" --only-show-errors
log "uploaded to $BUCKET"
find "$BACKUP_DIR" -name '*.sql.gz' -mtime +3 -delete
curl -fsS -m 10 --retry 3 "$PING_URL" > /dev/null
log "backup finished"
```

*/opt/scripts/db-backup.sh, checked with shellcheck. With pipefail, a failed pg_dump fails the whole pipeline even though gzip succeeded.*

The schedule goes in `/etc/cron.d`, so it lives in Git instead of one person's crontab.

```plaintext
SHELL=/bin/bash
MAILTO=""
30 21 * * * parth /usr/bin/flock -n /run/lock/db-backup.lock /opt/scripts/db-backup.sh >> /var/log/db-backup/backup.log 2>&1
```

*/etc/cron.d/db-backup. 21:30 UTC is 3:00 AM IST. The sixth field runs the job as the parth user.*

- **flock -n:** takes a lock file before the script starts. If last night's run is still going, the new run exits at once.
- **>> file 2>&1:** appends both normal output and errors to a log file the parth user can write to. Without it, errors are mailed to a local mailbox or thrown away.
- **The ping:** goes to a dead man's switch service such as Healthchecks.io. If no ping arrives in time, it alerts the team.

![A cron safe job in two rows. Top row, left to right: cron fires at 21:30 UTC daily, then flock -n in yellow skips the run if the last one is still going, then the script runs with set -euo pipefail. Bottom row: a log file with timestamped lines, then a yellow success ping sent only at the end, then a black node where a missed ping alerts a human.](../images/scripting-cron-jobs/1796027331212-780507343.png)

*Each piece answers one question: did it run, did it overlap, did it work, and will anyone notice.*

---

## 5. Checking That a Job Really Ran

Cron logs each command it starts. On Ubuntu it goes to the system log, and on RHEL family systems to `/var/log/cron`. The journal works on both.

```bash
journalctl -u cron --since today --no-pager | grep db-backup
tail -n 4 /var/log/db-backup/backup.log
```

*Use journalctl -u crond on RHEL, Rocky and Amazon Linux.*

On Parth's Ubuntu 24.04 server the output looks like this; your host name and process IDs will differ.

```plaintext
Nov 30 21:30:01 ip-10-0-2-15 CRON[48211]: (parth) CMD (/usr/bin/flock -n /run/lock/db-backup.lock /opt/scripts/db-backup.sh >> /var/log/db-backup/backup.log 2>&1)
2026-11-30 21:30:01 backup started
2026-11-30 21:31:47 dump written: 1.8G
2026-11-30 21:32:39 uploaded to s3://grocery-db-backups/nightly
2026-11-30 21:32:40 backup finished
```

The first line only proves cron *started* the command. The script's own log proves it *finished*. If you ever see `(CRON) info (No MTA installed, discarding output)` in the journal, a job printed something, most likely an error, and it was thrown away. That line had sat in Parth's journal for eleven nights.

---

## 6. Cron Compared With Other Schedulers

Cron is the default on a single server, but knowing when to switch is part of the job.

| Scheduler | Best for | Catches up after downtime? | Stops overlapping runs? |
|---|---|---|---|
| cron | Simple jobs on one server | No, missed runs are skipped | Only with flock |
| anacron | Laptops and servers that are often off | Yes, for daily, weekly and monthly jobs | Runs each job once per period |
| systemd timers | Jobs that need journald logs and dependencies | Yes, with Persistent=true | Yes, a running service is not started twice |
| Kubernetes CronJob | Jobs that run as containers in a cluster | Within startingDeadlineSeconds | Yes, with concurrencyPolicy: Forbid |
| Amazon EventBridge Scheduler | Triggering Lambda, ECS tasks and other AWS targets | Has retry settings | Depends on the target |

If the backup moved into a Kubernetes cluster, the same ideas carry over. The `timeZone` field means you no longer have to convert IST to UTC by hand.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: db-backup
spec:
  schedule: "0 3 * * *"
  timeZone: "Asia/Kolkata"
  concurrencyPolicy: Forbid
  startingDeadlineSeconds: 600
  successfulJobsHistoryLimit: 3
  failedJobsHistoryLimit: 5
  jobTemplate:
    spec:
      backoffLimit: 2
      template:
        spec:
          restartPolicy: OnFailure
          containers:
            - name: backup
              image: registry.example.com/ops/db-backup:1.4.0
              command: ["/opt/scripts/db-backup.sh"]
```

*Checked with kubeconform and yamllint.*

---

## 7. Parth's Backup, Done Properly

Parth fixed the job in under an hour. It has not missed a night since.

1. **Reproduce the failure:** run the script the way cron does with `env -i HOME=$HOME PATH=/usr/bin:/bin /bin/sh -c '/opt/scripts/db-backup.sh'` and see `aws: command not found` straight away.
2. **Make the script self contained:** export a full PATH, use absolute paths and add `set -euo pipefail`.
3. **Move the schedule to /etc/cron.d:** a file named `db-backup` with no dot in the name, owned by root, stored in Git.
4. **Fix the time:** confirm with `timedatectl` that the server is on UTC and set the hour to 21 for 3 AM IST.
5. **Capture output and prevent overlap:** wrap the command in `flock -n` and append everything to a log file.
6. **Turn silence into an alert:** add the success ping, so a missed night pages the on call engineer by 4 AM.

> 💡 **What changed**
> 
> The script logic barely changed. Parth stopped assuming the cron environment matched the terminal, and stopped treating no news as good news. A scheduled job is finished only when its failure is loud.

---

## 8. Common Myths

**✅ Pros**

- Reality: cron runs jobs with a minimal environment, so a script that works by hand can fail every time under cron.
- Reality: cron skips runs missed while the server was off; anacron or systemd timers can catch up.
- Reality: cron only proves a job started. Logs and a success ping prove it finished.
- Reality: cron uses the server's time zone, which on cloud servers is usually UTC.

**❌ Cons**

- Myth: if a script works in my terminal, it will work in cron.
- Myth: cron runs every missed job once the server comes back.
- Myth: no error emails means every job is succeeding.
- Myth: 0 2 * * * always means 2 AM in India.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Relying on your login PATH | command not found under cron | Export a full PATH in the script and use absolute paths |
| No output redirection | Errors are discarded or sit in an unread mailbox | Append stdout and stderr to a log file |
| Writing date +%F in a crontab | The % turns into a newline and the command breaks | Escape it as \% or move the logic into the script |
| A dot in an /etc/cron.d file name | Debian and Ubuntu cron silently ignore the file | Use names like db-backup, not db-backup.cron |
| Running crontab -r by accident | Your whole crontab is deleted with no prompt | Keep schedules in Git and use crontab -l before editing |
| Long jobs every few minutes | Runs overlap and fight for CPU, disk or locks | Wrap the command in flock -n |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Explain the five crontab fields | Minute, hour, day of month, month, day of week, plus the OR rule for the two day fields |
| A script works by hand but not in cron. Why? | Minimal PATH, /bin/sh, no profile, HOME as working directory, and how to test with env -i |
| How do you know a cron job failed? | Redirect output to a log, check journalctl or /var/log/cron, add a dead man's switch ping |
| How do you stop two runs overlapping? | flock -n on a lock file, or concurrencyPolicy: Forbid in Kubernetes |
| cron or systemd timer? | Timers give journald logs, Persistent=true catch up and dependencies; cron is simpler and everywhere |

#### A weak answer and a strong one

> Cron is used to schedule jobs. You write the time and the command with crontab -e and it runs automatically.

> Cron checks crontabs every minute and runs matching commands as that user with a minimal environment: PATH is only /usr/bin and /bin, the shell is /bin/sh and profiles are not loaded. So my scripts set their own PATH, use absolute paths, log to a file and use flock. In my last team a nightly backup failed silently because aws was in /usr/local/bin, so now every job sends a success ping that alerts us when it goes missing.

The strong answer explains the mechanism, names the exact trap and shows a real fix.

---

## 11. Try This Today

On any Linux machine, including WSL, a Multipass VM or a free tier cloud instance, spend 20 minutes on these.

- **See the cron environment:** add the one minute `env` test from section 3, read `/tmp/cron-env.txt`, then remove the line.
- **Break it, then fix it:** schedule a script that calls a tool from `/usr/local/bin` without setting PATH, find the error in `journalctl -u cron`, then add a PATH, a log redirect and `flock -n`.
- **Check your time zone:** run `timedatectl` and work out which cron hour gives you 9 AM IST.

---

## 12. Key Takeaways

- Cron wakes every minute and runs crontab entries whose five fields match, as the owning user.
- Jobs run with a tiny PATH, /bin/sh and no profile, so scripts must set their own PATH and use absolute paths.
- Escape % in crontab lines, remember the server is probably on UTC, and keep /etc/cron.d file names free of dots.
- Redirect output to a log, use flock to stop overlaps and add a success ping so silence becomes an alert.
- Use systemd timers or Kubernetes CronJobs when you need catch up, better logs or containers.
- Next up is **Log Parsing**, which shows how to pull real answers out of large log files with grep, awk and friends, the kind of work cron jobs often do every night.
