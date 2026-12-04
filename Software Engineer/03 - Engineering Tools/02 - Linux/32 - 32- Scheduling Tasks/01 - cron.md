# cron

*Linux › 32: Scheduling Tasks*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/cron

An earlier module covered writing crontabs. This one is about `cron` as a service and where scheduled work actually lives on a system.

---

## 1. Repeating Work

![cron repeating on a schedule against at running once](../images/cron/1785571019572-995961595.png)

`cron` is for anything that happens again and again. Backups, log rotation, certificate renewal, cache clearing.

```bash
systemctl status cron        # Debian and Ubuntu
systemctl status crond       # Red Hat
```

---

## 2. Where Jobs Live

| Location | Holds |
|---|---|
| crontab -e | One user's jobs |
| /etc/crontab | System jobs with a user column |
| /etc/cron.d/ | Package supplied jobs |
| /etc/cron.daily/ | Scripts run once a day |

```bash
ls /etc/cron.daily/
run-parts --test /etc/cron.daily
```

The directory based jobs are just scripts. Dropping an executable file in `cron.daily` is often simpler than editing a crontab.

---

## 3. A Real-Life Analogy

A standing weekly order.

Nobody places it again each week. It happens because it was arranged once and keeps happening until somebody cancels it.

---

## 4. The System Crontab Has an Extra Field

```bash
# /etc/crontab
0 2 * * * root /usr/local/bin/backup.sh
#          ^ user column
```

A user crontab has five time fields and a command. The system one has a user column in between. Copying a line from one to the other without adjusting is a common mistake.

---

## 5. The Environment Problem

```bash
* * * * * env > /tmp/cron-env.txt
```

Run that once and read the file. The environment is almost empty compared with your shell, which is why scripts that work interactively fail under cron.

Use absolute paths, or set `PATH` at the top of the crontab.

---

## 6. Preventing Overlap

```bash
*/5 * * * * flock -n /tmp/job.lock /usr/local/bin/job.sh
```

A job that occasionally takes longer than its interval will start again before the first finishes. `flock -n` makes the second attempt exit immediately rather than pile up.

---

## 7. systemd Timers

```bash
systemctl list-timers
systemctl cat logrotate.timer
```

Timers do the same job with logging through the journal, dependency handling and the ability to catch up a run missed while the machine was off.

Cron remains simpler for a quick job. Anything important on a modern system is increasingly a timer.

---

