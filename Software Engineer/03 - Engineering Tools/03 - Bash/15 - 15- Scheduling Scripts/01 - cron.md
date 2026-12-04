# cron

*Bash › 15: Scheduling Scripts*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/cron

`cron` runs commands on a schedule. It has been doing this on Unix systems for decades and it still runs most of the world's nightly jobs.

---

## 1. A Daemon That Wakes Every Minute

![The cron daemon waking each minute and running what is due](../images/cron/1785574693441-189603521.png)

```bash
systemctl status cron          # Debian and Ubuntu
systemctl status crond         # RHEL and Fedora
```

It checks the schedules once a minute and starts whatever is due. That is why a minute is the finest granularity cron offers.

---

## 2. Where Schedules Live

| Location | Holds |
|---|---|
| crontab -e | Your personal jobs |
| /etc/crontab | System jobs with a user column |
| /etc/cron.d/ | One file per package or service |
| /etc/cron.daily/ | Scripts run once a day |

Dropping a file in `/etc/cron.d/` is the tidiest way to install a job with a package, since it can be removed cleanly.

---

## 3. A Real-Life Analogy

An alarm clock that never sleeps in.

It does not care whether you are ready or whether last night's job is still running. The time comes and it starts another one.

---

## 4. The Environment Is Almost Empty

```bash
* * * * * mybackup.sh            # command not found
* * * * * /usr/local/bin/mybackup.sh
```

Cron runs with a very short `PATH` and none of your shell configuration. This is the single most common reason a job that works in your terminal does nothing under cron.

```bash
PATH=/usr/local/bin:/usr/bin:/bin
0 2 * * * /usr/local/bin/backup.sh
```

Use absolute paths for everything, including the commands inside the script.

---

## 5. Capture the Output

```bash
0 2 * * * /usr/local/bin/backup.sh >> /var/log/backup.log 2>&1
```

Without a redirect, cron tries to email the output and usually cannot, so it disappears. A job with no log is a job you cannot debug.

---

## 6. Overlapping Runs

```bash
*/5 * * * * flock -n /tmp/job.lock /usr/local/bin/job.sh
```

If a job takes six minutes and runs every five, two copies overlap and eventually the machine falls over. `flock -n` makes the second one exit immediately.

---

## 7. Testing a Job

```bash
env -i /bin/sh -c '/usr/local/bin/backup.sh'        # empty environment
grep CRON /var/log/syslog
journalctl -u cron --since today
```

Running with `env -i` reproduces cron's bare environment. If it works there, it will work at two in the morning.

---

