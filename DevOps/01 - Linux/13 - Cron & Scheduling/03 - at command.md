# at command

*Linux › Cron & Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-at-command

Diya was the only DevOps engineer at an edtech company in Pune that sold online coding courses to about 62,000 learners. Every December the company ran a 48 hour sale. Prices had to drop at exactly 00:00 on 1 December and go back up at 00:00 on 3 December. The previous year Diya had stayed awake till midnight to run the price script by hand, and then set an alarm for the second midnight too.

This year Diya tried to be clever and added a crontab line that ran the sale script at midnight. The plan was to delete the line the next morning. A production issue ate the whole next day, the line stayed, and the script ran again on the second and third nights. Each run also sent the "Sale is live" email to every learner. Three emails in three nights cost about ₹14,000 extra on the email provider bill and brought in 900 unsubscribes.

The script was fine. The mistake was using a tool built for repeating work for something that should happen exactly once. Linux has a tool for that, and it is called `at`.

![Map of this topic. A black header node reads at command and points into a dashed box of six parts. What at does, run a command once, later. Installing atd, the daemon behind at. Time formats such as now plus 30 minutes and the -t flag. Managing jobs with atq, at -c and atrm. batch and choices, comparing at, cron and timers. And interview questions, what they really ask.](../images/linux-at-command/1796021954557-75260264.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the at Command Actually Does

> 💡 **In one line**
> 
> The `at` command queues a command or script to run exactly once at a future time, and a background daemon called `atd` runs it when that time arrives, then forgets about it.

Cron is for work that repeats: every night, every hour, every Monday. `at` is for one off work: restart this service at 2 AM, run this migration after the backup finishes, revert these prices on Thursday. Once an `at` job has run, it is gone. Nothing is left behind that can fire a second time.

- **at:** schedules a job for a specific time.
- **atq:** lists the jobs that are waiting. It is the same as `at -l`.
- **atrm:** removes a waiting job. It is the same as `at -r` or `at -d`.
- **batch:** schedules a job to run as soon as the system load is low enough.
- **atd:** the daemon that watches the queue and runs each job on time.

---

## 2. Installing at and Starting atd

Many cloud images do not ship `at`, so start by installing the `at` package.

```bash
sudo apt update && sudo apt install -y at
sudo systemctl enable --now atd
systemctl status atd --no-pager
```

*On Ubuntu or Debian. On RHEL, Rocky or Amazon Linux use `sudo dnf install -y at` and the same systemctl line.*

On an Ubuntu 24.04 server with the timezone set to Asia/Kolkata, the status output looks like this; your PID and memory numbers will differ.

```plaintext
● atd.service - Deferred execution scheduler
     Loaded: loaded (/usr/lib/systemd/system/atd.service; enabled; preset: enabled)
     Active: active (running) since Mon 2026-11-30 10:12:44 IST; 8s ago
       Docs: man:atd(8)
   Main PID: 2841 (atd)
      Tasks: 1 (limit: 4596)
     Memory: 324.0K (peak: 1.1M)
        CPU: 4ms
     CGroup: /system.slice/atd.service
             └─2841 /usr/sbin/atd -f
```

If `atd` is not running, `at` still accepts jobs and saves them, but nothing executes them. Jobs whose time has passed run as soon as `atd` starts again.

> **Note**
> 
> `at` uses the server's local time. Many cloud servers run in UTC, which is 5 hours 30 minutes behind IST. Run `timedatectl` before scheduling anything important, so that "midnight" means the midnight you have in mind.

---

## 3. Scheduling Your First Job

There are three common ways to hand a job to `at`.

#### Interactive

Type `at 00:00 Dec 1` and press Enter. You get an `at>` prompt. Type one command per line, then press **Ctrl+D** on an empty line to save the job.

#### Piping a command in

```bash
echo "/opt/scripts/apply-sale-prices.sh >> /var/log/sale.log 2>&1" | at 00:00 Dec 1
```

*The command line goes in on standard input. The redirect sends all output to a log file you can check later.*

`at` confirms on standard error with the job number and the exact time it understood. On Ubuntu 24.04 it looks like this:

```plaintext
warning: commands will be executed using /bin/sh
job 7 at Tue Dec  1 00:00:00 2026
```

Always read that second line. If the day or hour is wrong, remove the job and try again.

#### From a file with -f

```bash
at -f /opt/scripts/revert-sale-prices.sh 00:00 Dec 3
```

*`-f` reads the commands from a file instead of the keyboard.*

```plaintext
warning: commands will be executed using /bin/sh
job 8 at Thu Dec  3 00:00:00 2026
```

Here is the script Diya scheduled. It logs with timestamps and stops on the first error.

```bash
#!/usr/bin/env bash
set -euo pipefail

log() { echo "$(date '+%F %T') $*"; }

log "applying sale prices"
psql -d pricing -v ON_ERROR_STOP=1 -c "UPDATE courses SET price_inr = sale_price_inr WHERE sale_id = 'DEC26';"
log "sale prices applied"
```

*/opt/scripts/apply-sale-prices.sh. It runs as the user who scheduled it, so that user needs database access.*

---

## 4. Time Formats at Understands

The time part of the command is called a timespec, and it is surprisingly friendly. These all work with the `at` shipped on current Ubuntu and RHEL.

| You type | When it runs | Good for |
|---|---|---|
| at now + 30 minutes | 30 minutes from now | Quick delayed restarts or checks |
| at now + 2 hours | 2 hours from now | Waiting out a backup window |
| at 21:30 | Today at 9:30 PM, or tomorrow if that time has passed | Evening maintenance |
| at 9:30 PM tomorrow | Tomorrow at 9:30 PM | Readable one off jobs |
| at midnight | The next 00:00 | Day boundary tasks |
| at 00:00 Dec 1 | 00:00 on 1 December | Launches and sales |
| at -t 202612010000 | 00:00 on 1 Dec 2026, in [[CC]YY]MMDDhhmm form | Scripts that build the time string |

If you give a bare time that has already passed today, `at` schedules it for tomorrow. In scripts, prefer `-t` with a full timestamp.

---

## 5. Managing Jobs: atq, at -c and atrm

Every job becomes a small file in a spool directory. On Ubuntu and Debian that is `/var/spool/cron/atjobs`; on RHEL family systems it is `/var/spool/at`.

![Lifecycle of an at job. Top row from left to right: you run at, for example at 00:00 Dec 1. at saves a job file with the commands, the environment and the working directory. The file goes into the spool directory /var/spool/cron/atjobs, highlighted in yellow. Bottom row: atd wakes up when the job time has arrived, highlighted in yellow, and the job runs once and then the file is deleted, shown in black.](../images/linux-at-command/1796021955215-823898085.png)

*A job lives as a file until atd runs it once and removes it.*

#### See what is waiting

```bash
atq
```

```plaintext
7	Tue Dec  1 00:00:00 2026 a diya
8	Thu Dec  3 00:00:00 2026 a diya
```

The columns are the job number, the run time, the queue letter and the owner. Queue `a` is the default for `at` and `b` is used by `batch`. A job that is running right now shows the queue as `=`. Normal users see only their own jobs; root sees everyone's.

#### Check exactly what a job will run

```bash
at -c 7 | head -3
at -c 7 | tail -4
```

```plaintext
#!/bin/sh
# atrun uid=1001 gid=1001
# mail     diya 0
${SHELL:-/bin/sh} << 'marcinDELIMITER1c9e4a7b'
/opt/scripts/apply-sale-prices.sh >> /var/log/sale.log 2>&1

marcinDELIMITER1c9e4a7b
```

`at -c` prints the whole job file. Between those two parts sit a `umask` line, an `export` line for every environment variable you had when you scheduled the job, and a `cd` into the directory you were in. That is why jobs from `at` behave more like your terminal than cron jobs do.

#### Remove a job

```bash
atrm 8
atq
```

```plaintext
7	Tue Dec  1 00:00:00 2026 a diya
```

---

## 6. Output, Environment and Who Is Allowed

- **Output goes to local mail:** anything the job prints is mailed to the owner through the local mail system. Most cloud servers have no mail agent, so the output disappears. Always redirect to a log file.
- **The environment is copied:** your current variables, working directory and umask are saved into the job. A secret exported in your shell therefore ends up inside the spool file, so keep secrets in files the script reads.
- **The shell is /bin/sh:** the warning line says it. On Ubuntu that is dash, not bash. Put bash features inside a script with a bash shebang, as Diya did.

Access is controlled by two files. If `/etc/at.allow` exists, only users listed in it may use `at`. If it does not exist, everyone may use it except users listed in `/etc/at.deny`. Root can always use `at`. Ubuntu ships an `at.deny` that lists system accounts, so normal users can schedule jobs out of the box.

```bash
echo diya | sudo tee -a /etc/at.allow
sudo chmod 640 /etc/at.allow
```

*On shared servers an allow list is the safer default.*

---

## 7. batch and Choosing the Right Tool

`batch` takes the same commands as `at` but no time. It queues the job and `atd` starts it when the load average falls below a limit, 1.5 by default on most builds. This suits heavy one off work like rebuilding a search index on a busy server.

```bash
echo "/opt/scripts/rebuild-search-index.sh >> /var/log/reindex.log 2>&1" | batch
```

```plaintext
warning: commands will be executed using /bin/sh
job 9 at Mon Nov 30 14:05:00 2026
```

On systemd machines, `systemd-run --on-active=30m /opt/scripts/check.sh` creates a temporary timer with logs in the journal, but it vanishes on reboot.

|  | at | cron | systemd-run timer |
|---|---|---|---|
| Runs | Once | Repeatedly on a schedule | Once, or on a calendar |
| Survives a reboot | Yes, the job is a file | Yes | No, it is transient |
| Environment | Copied from your shell | Very small, set by cron | Clean service environment |
| Output | Local mail unless redirected | Local mail unless redirected | systemd journal |
| See pending work | atq | crontab -l | systemctl list-timers |
| Cancel | atrm N | Edit the crontab | systemctl stop the timer unit |

![Decision flow for picking a scheduler. A yellow question asks: will the task repeat, every day, week or month? If yes, use cron or a systemd timer for a recurring schedule. If no, only once, a second yellow question asks: is the exact time important, like a 00:00 sale start? If yes, use at, for example at 00:00 Dec 1. If no and it can run when the server is quiet, use batch, which starts when load drops.](../images/linux-at-command/1796021955826-37277195.png)

*Repeat means cron or a timer. Once at a set time means at. Once whenever it is quiet means batch.*

---

## 8. Diya's Sale Night, Done Properly

This December Diya scheduled the whole sale in ten minutes on 30 November and went home on time.

1. **Check the clock:** `timedatectl` showed the server on Asia/Kolkata, so midnight meant IST midnight.
2. **Test both scripts** against the staging database and confirm the email step ran only once per script.
3. **Schedule the start:** `at -f /opt/scripts/apply-sale-prices.sh -t 202612010000` returned job 7.
4. **Schedule the end:** `at -f /opt/scripts/revert-sale-prices.sh -t 202612030000` returned job 8.
5. **Verify:** `atq` showed both jobs, and `at -c 7 | tail -4` showed the right script.
6. **Check the morning after:** `/var/log/sale.log` had one start line and one finish line, and `atq` showed only job 8.

Prices dropped at 00:00:01 on 1 December and the email went out once. On 3 December the prices went back and job 8 left the queue. No crontab line was left to forget.

> 💡 **What changed**
> 
> Diya used the same script and the same server. The difference was matching the tool to the shape of the work: a job that should happen once now lived in a queue that runs things once.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: at is still shipped and maintained, and it is the simplest tool for one off jobs.
- Reality: at jobs are files in a spool directory, so they survive a reboot.
- Reality: at copies your environment, so jobs behave much like your terminal.
- Reality: a one off cron line can fire again if you forget to remove it.

**❌ Cons**

- Myth: at is an old tool nobody uses any more.
- Myth: scheduled at jobs are lost if the server restarts.
- Myth: at jobs run with the same tiny environment as cron.
- Myth: a cron line is fine for one off work if you remember to delete it.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Not redirecting output | Errors go to local mail that nobody reads | Append >> file.log 2>&1 to every job |
| Assuming the server is on IST | The job runs 5 hours 30 minutes off | Check timedatectl before scheduling |
| Using bash syntax in the job | /bin/sh is dash on Ubuntu, so it fails | Put the logic in a bash script and run that |
| Forgetting to start atd | Jobs queue up but never run | systemctl enable --now atd |
| Not reading the confirmation line | A job lands on the wrong day | Check the job time, or use -t |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between at and cron? | at runs once and the job is removed; cron repeats on a schedule |
| How do you list and cancel at jobs? | atq or at -l to list, atrm N to remove, at -c N to inspect |
| Where does output from an at job go? | Mailed to the owner locally, so redirect to a log file |
| What does batch do? | Runs a job when the load average drops below the atd limit |
| How do you stop a user using at? | /etc/at.allow takes priority, otherwise /etc/at.deny |

#### A weak answer and a strong one

> at is like cron but for one time. You give it a time and it runs the command.

> at queues a command to run once at a set time, and atd runs it and removes the job. I check pending work with atq, inspect a job with at -c and cancel with atrm. I always redirect output to a log because the default is local mail. For our last sale I scheduled the price change and the revert as two at jobs, so nothing could fire twice.

The strong answer covers the daemon, the management commands, the output trap and a real use.

---

## 11. Try This Today

About 15 minutes on WSL, a Multipass VM or a free tier Ubuntu instance.

- **Install:** `sudo apt install -y at` and `sudo systemctl enable --now atd`.
- **Schedule:** `echo 'date >> /tmp/at-test.log' | at now + 2 minutes` and note the job number.
- **Inspect:** run `atq`, then `at -c N | tail -4` with your job number.
- **Cancel one:** schedule a second job for tomorrow and remove it with `atrm`.
- **Confirm:** after two minutes, `cat /tmp/at-test.log` shows one line and `atq` is empty.

---

## 12. Key Takeaways

- `at` runs a command once at a future time; `atd` executes it and deletes the job.
- Use `atq` to list, `at -c` to inspect and `atrm` to cancel.
- Always redirect output to a log file and check the server timezone first.
- `batch` runs one off heavy work when the load is low.
- Repeating work belongs in cron or a timer; one off work belongs in `at`.
- Next up is **Scheduled Jobs**, which covers running recurring work reliably with systemd timers, locks and alerts so it never fails silently.
