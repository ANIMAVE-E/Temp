# Scheduled Jobs

*Linux › Cron & Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-scheduled-jobs

Vihaan ran infrastructure for a logistics company in Hyderabad that tracked about 30,000 parcel deliveries a day. A cron line at 01:00 dumped the 180 GB orders database, compressed it and copied it to S3. It had worked for two years, so nobody looked at it any more.

Then a developer ran a bad migration and dropped the `shipments` table. Vihaan went to restore last night's backup and found that the newest file in S3 was 19 days old. An access key had been rotated, the S3 upload had failed every night since, and cron had mailed the error to a mailbox that did not exist. The team rebuilt 19 days of data from courier partner reports, which took four people three days.

The same week, an hourly inventory sync took 70 minutes on a heavy day. Cron started a second copy at the next hour while the first was still running, and both wrote stock counts, so 1,100 items showed double stock. Neither job was badly written. They were just scheduled without any of the safety rails a production job needs.

![Map of this topic. A black header node reads Scheduled Jobs and points into a dashed box of six parts. Where jobs live, crontabs, cron.d and timers. No overlapping runs, flock in cron.d. systemd timers, a service plus a timer. Testing schedules with systemd-analyze calendar and list-timers. Never fail silently, OnFailure and heartbeats. And interview questions, what they really ask.](../images/linux-scheduled-jobs/1796022121382-972746824.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Production Scheduled Job Needs

> 💡 **In one line**
> 
> A scheduled job is any task the system starts on its own at set times, and a production ready one runs on a clear schedule, never overlaps itself, catches up after downtime, keeps its logs and tells someone when it fails.

In the earlier topics you wrote crontab lines and one off `at` jobs. This topic is about running recurring work for real. Linux gives you two main engines: **cron**, which reads crontab files, and **systemd timers**, which start a systemd service on a schedule. Both are fine. What matters is the checklist around them.

- **Right schedule:** it runs when you think it does, in the timezone you think it does.
- **No overlap:** a slow run does not collide with the next one.
- **Catch up:** a run missed during a reboot happens later instead of never.
- **Logs:** output lands somewhere you can read, not in local mail.
- **Alerts:** a failure, or a run that never happened, reaches a human.

---

## 2. Where Scheduled Jobs Live on a Server

When you join a team or inherit a server, first find every job that already runs. They hide in several places.

| Location | What is in it | How to read it |
|---|---|---|
| /var/spool/cron/crontabs/USER (Ubuntu), /var/spool/cron/USER (RHEL) | Per user crontabs | sudo crontab -l -u USER |
| /etc/crontab | System crontab with a user column | cat /etc/crontab |
| /etc/cron.d/ | Package and team job files, same format as /etc/crontab | ls -l /etc/cron.d |
| /etc/cron.hourly, daily, weekly, monthly | Plain scripts run by run-parts | ls /etc/cron.daily |
| systemd timer units | Timers paired with services | systemctl list-timers --all |

```bash
cut -d: -f1 /etc/passwd | while read -r u; do sudo crontab -l -u "$u" 2>/dev/null | sed "s/^/$u: /"; done
systemctl list-timers
```

*The loop prints every user crontab with the owner in front. The second command lists active timers.*

On an Ubuntu 24.04 server after Vihaan's fix, the timer list looks like this; your timers and times will differ.

```plaintext
NEXT                            LEFT LAST                              PASSED UNIT                    ACTIVATES
Tue 2026-12-01 00:00:00 IST      13h Mon 2026-11-30 00:00:00 IST      11h ago logrotate.timer         logrotate.service
Tue 2026-12-01 01:04:37 IST      14h Mon 2026-11-30 01:07:12 IST       9h ago db-backup.timer         db-backup.service
Tue 2026-12-01 06:41:52 IST      19h Mon 2026-11-30 06:18:03 IST       4h ago apt-daily-upgrade.timer apt-daily-upgrade.service

3 timers listed.
Pass --all to see loaded but inactive timers, too.
```

---

## 3. Safer Cron Jobs With cron.d and flock

For team jobs, a file in `/etc/cron.d` is better than someone's personal crontab. It lives in a known place, can be shipped by Ansible or a package, and names the user each line runs as.

```plaintext
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
MAILTO=""

0 * * * * inventory flock -n /run/lock/inventory-sync.lock /opt/scripts/inventory-sync.sh >> /var/log/inventory-sync.log 2>&1
```

*/etc/cron.d/inventory-sync. The sixth field, inventory, is the user. MAILTO="" stops mail because output already goes to a log.*

The key part is `flock -n`. It takes an exclusive lock on a file before starting the script. If the previous run still holds the lock, `-n` makes it give up at once with exit code 1 instead of waiting. The lock is released automatically when the script exits, even after a crash.

![How flock prevents overlap. Top row from left to right: the 10:00 run takes the lock and runs for 70 minutes. The 11:00 run starts because cron fires on time. flock -n finds the lock still held, highlighted in yellow. Bottom row: the second copy exits, so there is no double counting, highlighted in yellow. The 12:00 run gets the free lock, shown in black.](../images/linux-scheduled-jobs/1796022122562-553030088.png)

*With flock, a slow run makes the next one skip instead of colliding.*

> **Note**
> 
> cron is strict about `/etc/cron.d`. On Debian and Ubuntu, file names with a dot, such as `inventory.cron`, are silently ignored. Files must be owned by root, not writable by group or others, and end with a newline.

---

## 4. systemd Timers: A Service Plus a Timer

A systemd timer is two unit files. The `.service` says what to run and how. The `.timer` says when. Here is the backup job Vihaan moved off cron.

```plaintext
[Unit]
Description=Nightly orders database backup to S3
OnFailure=notify-failure@%n.service

[Service]
Type=oneshot
User=backup
ExecStart=/opt/scripts/db-backup.sh
TimeoutStartSec=3h
Nice=10
IOSchedulingClass=idle
```

*/etc/systemd/system/db-backup.service*

```plaintext
[Unit]
Description=Run db-backup every night at 01:00

[Timer]
OnCalendar=*-*-* 01:00:00
RandomizedDelaySec=10m
Persistent=true

[Install]
WantedBy=timers.target
```

*/etc/systemd/system/db-backup.timer. It starts the service with the same name by default.*

- **Type=oneshot:** the service is active while the script runs, then stops. If the timer fires while it is still running, systemd does not start a second copy.
- **TimeoutStartSec=3h:** a hung dump is killed after three hours and counted as a failure.
- **OnCalendar:** the schedule. `daily`, `Mon..Fri 09:00` and `*-*-* 01:00:00` are all valid.
- **Persistent=true:** if the server was off at 01:00, the job runs soon after the next boot.
- **RandomizedDelaySec:** spreads the start over 10 minutes, so 40 servers do not hit S3 at the same second.

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now db-backup.timer
```

*Enable the timer, not the service. The timer starts the service.*

---

## 5. Testing Schedules and Running a Job Now

Never wait until 01:00 to find out whether a schedule is right. `systemd-analyze calendar` shows the next run time.

```bash
systemd-analyze calendar '*-*-* 01:00:00'
```

```plaintext
  Original form: *-*-* 01:00:00
Normalized form: *-*-* 01:00:00
    Next elapse: Tue 2026-12-01 01:00:00 IST
       (in UTC): Mon 2026-11-30 19:30:00 UTC
       From now: 14h left
```

Then run the job by hand exactly the way the timer will, and read its logs from the journal.

```bash
sudo systemctl start db-backup.service
systemctl status db-backup.service --no-pager
journalctl -u db-backup.service --since today --no-pager
```

Because the service runs with the same user, environment and limits every time, a manual start is a true test. That is a big difference from cron, where a script that works in your terminal can fail at night because of a smaller PATH or a missing variable.

---

## 6. Never Fail Silently: Exit Codes, Alerts and Heartbeats

Vihaan's backup did not fail loudly because nothing was listening. There are two kinds of failure to catch: a run that fails, and a run that never happens at all.

![Alert flow for a timer job. db-backup.timer, with OnCalendar 01:00 and Persistent, highlighted in yellow, starts db-backup.service, where Type=oneshot runs the script. If the script exits 0, a heartbeat ping tells the monitor there was a fresh run. If it exits non zero, the OnFailure unit notify-failure@ starts, highlighted in yellow, and sends an alert in Slack with the last 20 log lines, shown in black.](../images/linux-scheduled-jobs/1796022122022-918238692.png)

*Failures trigger an alert. Success sends a heartbeat, so a missing run is noticed too.*

The script uses strict mode so that any failed step, including a failed command inside a pipe, gives a non zero exit code. The last line pings a heartbeat check only after everything worked. A service like Healthchecks.io alerts you when the ping does not arrive on time.

```bash
#!/usr/bin/env bash
set -euo pipefail

stamp="$(date +%F)"
file="/var/backups/mysql/orders-${stamp}.sql.gz"

mysqldump --single-transaction --routines --databases orders | gzip > "$file"
aws s3 cp "$file" s3://example-logistics-backups/mysql/ --only-show-errors
find /var/backups/mysql -name 'orders-*.sql.gz' -mtime +3 -delete
curl -fsS -m 10 --retry 3 "https://hc-ping.com/$(cat /etc/backup/hc-uuid)" > /dev/null
```

*/opt/scripts/db-backup.sh*

The failure alert is a small template unit. `%n` in `OnFailure` passes the failed unit's name in as `%i`.

```plaintext
[Unit]
Description=Send a failure alert for %i

[Service]
Type=oneshot
ExecStart=/opt/scripts/notify-failure.sh %i
```

*/etc/systemd/system/notify-failure@.service*

```bash
#!/usr/bin/env bash
set -euo pipefail

unit="$1"
logs="$(journalctl -u "$unit" -n 20 --no-pager -o cat)"
payload="$(jq -n --arg t "$(hostname): $unit failed" --arg l "$logs" '{text: ($t + "\n" + $l)}')"
curl -fsS -m 10 -H 'Content-Type: application/json' -d "$payload" "$(cat /etc/alerts/slack-webhook)"
```

*/opt/scripts/notify-failure.sh posts to a Slack incoming webhook kept in a root only file.*

> 💡 **Two alarms, not one**
> 
> A failure alert catches a job that runs and breaks. Only a heartbeat catches a job that never ran, because the timer was disabled or the server was gone. Production jobs need both.

---

## 7. Choosing a Scheduler

|  | cron | systemd timer | Kubernetes CronJob |
|---|---|---|---|
| Where it runs | One Linux host | One Linux host | A pod in a cluster |
| Overlap control | Add flock yourself | Built in for one service | concurrencyPolicy: Forbid |
| Missed runs | Skipped, unless anacron handles it | Persistent=true catches up | startingDeadlineSeconds |
| Logs | Whatever you redirect | systemd journal | Pod logs |
| Timezone | Server time | Server time, or a zone in OnCalendar | timeZone field |
| Best for | Simple jobs, every distro | Production jobs on systemd hosts | Jobs that belong to a cluster app |

If the job belongs to an app already running on Kubernetes, the same ideas carry over. This manifest runs the inventory sync hourly in IST and never lets two copies overlap.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: inventory-sync
spec:
  schedule: "0 * * * *"
  timeZone: "Asia/Kolkata"
  concurrencyPolicy: Forbid
  startingDeadlineSeconds: 600
  successfulJobsHistoryLimit: 3
  failedJobsHistoryLimit: 3
  jobTemplate:
    spec:
      backoffLimit: 2
      template:
        spec:
          restartPolicy: Never
          containers:
            - name: sync
              image: registry.example.com/inventory-sync:1.4.2
              args: ["--since", "1h"]
```

---

## 8. Vihaan's Jobs, Done Properly

1. **Inventory:** listed every crontab and timer on the three servers and found 14 jobs, two of them for services retired a year earlier.
2. **Overlap:** moved the inventory sync into `/etc/cron.d/inventory-sync` with `flock -n`.
3. **Backup:** replaced the cron line with `db-backup.service` and `db-backup.timer` using `Persistent=true`.
4. **Alerts:** added `OnFailure=notify-failure@%n.service` and a heartbeat with a 26 hour grace period.
5. **Test:** started the service by hand, then broke the S3 path on purpose and confirmed the Slack alert arrived within a minute.
6. **Restore drill:** restored last night's dump to a scratch server once a month, because a backup nobody restores is a guess.

Six weeks later an S3 bucket policy change broke uploads again. This time the alert reached Slack at 01:31 AM, Vihaan fixed the policy before breakfast, and the gap in backups was one night instead of 19.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: a job with no alert can fail for weeks without anyone knowing.
- Reality: cron happily starts a new run while the old one is still going.
- Reality: plain cron skips runs missed while the server was down.
- Reality: cron runs with a tiny environment, so test the job the way it really runs.

**❌ Cons**

- Myth: if a job worked once, it keeps working.
- Myth: cron waits for the previous run to finish.
- Myth: cron runs missed jobs after a reboot.
- Myth: if the script works in my terminal, it works in cron.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Relying on cron mail | Errors go to a mailbox nobody reads | Redirect to a log and add an alert |
| No lock on long jobs | Two copies write at once | flock -n, or a oneshot service |
| Dots in /etc/cron.d file names | cron silently ignores the file | Use names like inventory-sync |
| Enabling the service, not the timer | The job never runs on schedule | systemctl enable --now name.timer |
| Only alerting on failure | A job that never runs stays invisible | Add a heartbeat check too |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you stop a cron job overlapping itself? | flock -n on a lock file, or a oneshot systemd service |
| Why use systemd timers over cron? | Journal logs, Persistent catch up, OnFailure, resource limits |
| How do you find all scheduled jobs on a server? | User crontabs, /etc/crontab, /etc/cron.d, cron.daily, list-timers |
| How would you know a nightly job did not run? | Heartbeat or dead man's switch monitoring, not only failure alerts |
| What does Persistent=true do? | Runs a missed timer soon after the next boot |

#### A weak answer and a strong one

> I put the backup script in crontab at 1 AM and check it if something goes wrong.

> I run nightly backups as a oneshot systemd service with a timer using Persistent=true, so missed runs catch up and runs cannot overlap. The script uses set -euo pipefail, OnFailure sends the last log lines to Slack, and a heartbeat ping catches a run that never happened. Once a month we restore a dump to prove it works.

---

## 11. Try This Today

About 20 minutes on any systemd based VM, WSL with systemd enabled, or a free tier Ubuntu instance.

- **Write a service:** create `/etc/systemd/system/hello.service` with `Type=oneshot` and `ExecStart=/usr/bin/date`.
- **Write a timer:** create `hello.timer` with `OnCalendar=*:0/2`, which fires every two minutes, and `Persistent=true`.
- **Check it:** run `systemd-analyze calendar '*:0/2'`, then `sudo systemctl enable --now hello.timer` and `systemctl list-timers hello.timer`.
- **Read the result:** after a few minutes, `journalctl -u hello.service` shows one date per run.
- **Try flock:** in two terminals run `flock -n /tmp/demo.lock sleep 60` and see the second exit with code 1.

---

## 12. Key Takeaways

- Find every job first: user crontabs, /etc/crontab, /etc/cron.d, cron.daily and timers.
- Use `flock -n` in cron, or a oneshot service, so slow runs never overlap.
- systemd timers add journal logs, `Persistent=true` catch up and `OnFailure` alerts.
- Test schedules with `systemd-analyze calendar` and test jobs with `systemctl start`.
- Alert on failure and on silence, and test restores, not just backups.
- Next up is **Log Rotation (logrotate)**, which shows how to keep the logs these jobs write from filling the disk.
