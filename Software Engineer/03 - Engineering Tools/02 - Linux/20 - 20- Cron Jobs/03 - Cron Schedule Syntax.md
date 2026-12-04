# Cron Schedule Syntax

*Linux › 20: Cron Jobs*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/cron-schedule-syntax

The five fields at the start of a cron line decide when a job runs. Reading them fluently takes about ten minutes and saves a lot of guessing.

---

## 1. The Five Fields

![The five time fields of a cron entry](../images/cron-schedule-syntax/1785570110155-394008204.png)

```bash
*  *  *  *  *  command
│  │  │  │  │
│  │  │  │  └── day of week (0-7, both 0 and 7 are Sunday)
│  │  │  └───── month (1-12)
│  │  └──────── day of month (1-31)
│  └─────────── hour (0-23)
└────────────── minute (0-59)
```

An asterisk means every value. Five asterisks means every minute of every day.

---

## 2. Examples Worth Knowing

| Schedule | Runs |
|---|---|
| 0 2 * * * | Every day at 02:00 |
| */15 * * * * | Every fifteen minutes |
| 0 * * * * | Every hour on the hour |
| 0 9 * * 1-5 | 09:00 on weekdays |
| 0 0 1 * * | Midnight on the first of each month |
| 30 3 * * 0 | 03:30 every Sunday |

```bash
*/15 * * * * /usr/local/bin/check.sh
0 9 * * 1-5 /home/asha/report.sh
```

---

## 3. The Notations

- ***** every value.
- ***/n** every n, so `*/10` in minutes means every ten minutes.
- **a-b** a range, so `1-5` in day of week means Monday to Friday.
- **a,b,c** a list, so `0,30` in minutes means on the hour and on the half hour.

---

## 4. A Real-Life Analogy

A recurring calendar entry.

Every weekday at nine is the same idea written differently. The fields are just a compact way to say which repeats you mean.

---

## 5. The Day Fields Are an Or

```bash
0 0 13 * 5     # the 13th of any month, AND every Friday
```

This surprises everyone. When both day of month and day of week are set, cron runs the job if either matches, not both.

To get Friday the 13th only, you have to test the date inside the script.

---

## 6. Shorthand

```bash
@reboot   /home/asha/startup.sh
@daily    /home/asha/backup.sh
@hourly   /home/asha/check.sh
@weekly   /home/asha/report.sh
```

`@reboot` is the useful one. It runs once when the machine boots, which is a simple way to start something without writing a systemd unit.

---

## 7. Check Before Trusting It

```bash
# Every minute is almost never what you meant
* * * * * /home/asha/heavy-job.sh
```

A job that takes two minutes on an every minute schedule builds up overlapping copies until the machine falls over.

Write the schedule, read it back in words, and use a flock lock if a run could ever overlap the next one.

```bash
*/5 * * * * flock -n /tmp/job.lock /home/asha/job.sh
```

---

