# Cron Syntax

*Linux › Cron & Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-cron-syntax

Aarav worked on the platform team of a B2B invoicing SaaS in Jaipur that served about 1,800 merchants. Finance wanted a settlement report emailed to every merchant at 2 AM IST, before shops opened. Aarav added one line to the crontab on the reporting server: `* 2 * * *`. It looked right. Hour 2, every day.

The next morning the support inbox exploded. The job had run 60 times, once every minute from 2:00 to 2:59, and it had run at 7:30 AM IST, not 2 AM, because the server clock was in UTC. That was 1,08,000 emails through Amazon SES in an hour. The account hit its daily sending quota, so password reset and invoice emails stopped for the rest of the morning too. One misplaced star and one forgotten time zone cost the team half a day and a lot of apologies. Aarav spent the weekend learning what each of those five fields really means.

![Map of this topic. A black header node, Cron Syntax, points to six parts. The five fields, minute to day of week. The day OR rule, the classic surprise. Operators, star, comma, range and step. Time zones, UTC servers and IST users. Special strings, @reboot, @daily and @weekly. Interview questions, what they really ask.](../images/linux-cron-syntax/1796022173688-277523202.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cron Syntax Actually Is

> 💡 **In one line**
> 
> Cron syntax is a compact five field pattern (minute, hour, day of month, month, day of week) that cron compares with the clock every minute, running the command whenever every field matches.

cron does not compute a next run time in a calendar. Each minute it asks a simple question: does the current minute, hour, day, month and weekday fit this pattern? If yes, run. That mental model explains almost every surprise in this lesson, including Aarav's 60 emails. A star in the minute field means *every* minute fits.

The same pattern shows up far beyond Linux crontabs: Kubernetes CronJobs, GitHub Actions schedules, Jenkins triggers and many cloud schedulers. Learn it once and you can read schedules everywhere.

---

## 2. The Five Fields

![The five cron fields in order, in two rows. First row: minute, 0 to 59, highlighted in yellow. Hour, 0 to 23, highlighted in yellow. Day of month, 1 to 31. Second row: month, 1 to 12 or jan to dec. Day of week, 0 to 7, where Sunday is 0 or 7. Then the command, shown in black, which runs when all fields match.](../images/linux-cron-syntax/1796022174360-722922810.png)

*Read a cron line left to right: minute first, then hour. Most mistakes come from reading it the other way round.*

| Field | Allowed values | Notes |
|---|---|---|
| Minute | 0 to 59 | Almost always a fixed number, rarely a star |
| Hour | 0 to 23 | 24 hour clock in the server's time zone |
| Day of month | 1 to 31 | A job on 31 simply skips shorter months |
| Month | 1 to 12 or jan to dec | Names are not case sensitive |
| Day of week | 0 to 7 or sun to sat | 0 and 7 are both Sunday, 1 is Monday |

So Aarav's line, `* 2 * * *`, reads as: every minute, during hour 2, every day. The intended schedule was `0 2 * * *`: minute 0 of hour 2. One character, sixty times the email.

---

## 3. Operators: Star, Comma, Range and Step

- *** (star):** every allowed value of that field.
- **, (comma):** a list, so `10,40` in the minute field means minute 10 and minute 40.
- **- (range):** an inclusive range, so `1-5` in the weekday field means Monday to Friday.
- **/ (step):** every Nth value, so `*/15` means 0, 15, 30, 45 and `0-30/10` means 0, 10, 20, 30.

| Expression | Meaning |
|---|---|
| */5 * * * * | Every 5 minutes |
| 0 * * * * | At the start of every hour |
| 0 */6 * * * | At 00:00, 06:00, 12:00 and 18:00 |
| 15 10,22 * * * | At 10:15 and 22:15 every day |
| 0 9 * * 1-5 | At 9:00 on weekdays |
| 0 3 * * 0 | At 3:00 every Sunday |
| 0 0 1 * * | At midnight on the 1st of every month |
| 30 20 * * * | At 20:30 server time, which is 2:00 AM IST on a UTC server |

> **Note**
> 
> Steps restart at the top of each range. `*/7` in the minute field gives 0, 7, 14 up to 56, then 0 again at the next hour, so the gap between 56 and 0 is only 4 minutes. If you need a true fixed interval that does not divide 60 evenly, cron is the wrong tool; use a systemd timer with OnUnitActiveSec instead.

---

## 4. Special Strings

Most cron implementations, including the ones on Ubuntu and RHEL, accept shortcuts in place of the five fields.

| String | Same as | Runs |
|---|---|---|
| @reboot | no equivalent | Once, when the cron daemon starts after boot |
| @hourly | 0 * * * * | At minute 0 of every hour |
| @daily or @midnight | 0 0 * * * | At midnight server time |
| @weekly | 0 0 * * 0 | At midnight on Sunday |
| @monthly | 0 0 1 * * | At midnight on the 1st |
| @yearly or @annually | 0 0 1 1 * | At midnight on 1 January |

They read nicely, but they hide the exact time, and they all fire at midnight. On a busy server, dozens of `@daily` jobs starting at the same second can spike CPU and disk. Explicit times like `17 3 * * *` spread the load.

---

## 5. The Day of Month and Day of Week Surprise

This rule catches experienced engineers. When *both* day fields are restricted (neither is a star), cron runs the job when *either* one matches, not both.

![Decision for the two day fields. A black header node says minute, hour and month match. A yellow question asks whether both day fields are restricted, meaning neither is a star. If no, because one is a star, only the other counts, for example 0 9 * * 1 means Mondays. If yes, either may match, highlighted in yellow, so 0 9 1 * 1 means the 1st of the month or any Monday.](../images/linux-cron-syntax/1796022174905-620014235.png)

*Both day fields set means OR, not AND.*

```plaintext
0 9 1 * 1   /opt/scripts/payout.sh
0 9 1-7 * 1 /opt/scripts/payout.sh
```

*The first runs on the 1st and on every Monday. The second does not mean first Monday; it runs on days 1 to 7 and on every Monday.*

To get *the first Monday of the month*, schedule for every Monday and let a small shell test check the date. The same trick gives you the last day of the month, which cron cannot express directly.

```plaintext
0 9 * * 1 [ "$(date +\%d)" -le 7 ] && /opt/scripts/payout.sh
55 23 28-31 * * [ "$(date -d tomorrow +\%d)" = "01" ] && /opt/scripts/month-end.sh
```

*Percent signs are escaped because cron treats an unescaped % as a newline. `date -d` is GNU date, present on all mainstream Linux distributions.*

---

## 6. Time Zones

Classic cron uses the server's time zone, and almost every cloud image ships in UTC. Check before you write a single line. This is from an Ubuntu 24.04 EC2 instance; yours will show your own date.

```bash
timedatectl
```

```plaintext
               Local time: Sat 2026-11-28 09:12:44 UTC
           Universal time: Sat 2026-11-28 09:12:44 UTC
                 RTC time: Sat 2026-11-28 09:12:44
                Time zone: Etc/UTC (UTC, +0000)
System clock synchronized: yes
              NTP service: active
          RTC in local TZ: no
```

IST is UTC plus 5 hours 30 minutes, and India has no daylight saving, so the conversion is fixed: subtract 5:30. 2:00 AM IST is 20:30 UTC on the previous day, which is why Aarav's fixed line is `30 20 * * *`.

| Scheduler | Syntax | Time zone |
|---|---|---|
| cron on Ubuntu and Debian | 5 fields | Server time zone only |
| cronie on RHEL family | 5 fields | Server time zone, or a CRON_TZ line per crontab |
| Kubernetes CronJob | 5 fields | Controller time zone, or spec.timeZone |
| GitHub Actions schedule | 5 fields | UTC by default; runs can start late when busy |
| AWS EventBridge Scheduler | 6 fields with year, cron(...) | Set per schedule; one day field must be ? |
| systemd timer | OnCalendar=*-*-* 02:00:00 | Server time zone, or a zone name at the end |

In Kubernetes you can avoid the conversion entirely and state the zone. Here is the same report as a CronJob.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: settlement-report
spec:
  schedule: "0 2 * * *"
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
          restartPolicy: OnFailure
          containers:
            - name: report
              image: registry.example.com/settlement-report:1.4.2
              args: ["--date", "yesterday"]
```

*`timeZone` takes an IANA name, and `concurrencyPolicy: Forbid` skips a run if the previous one is still going.*

And as a GitHub Actions schedule, where the expression is read in UTC.

```yaml
name: nightly-report
on:
  schedule:
    - cron: "30 20 * * *"
  workflow_dispatch:
jobs:
  report:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: ./scripts/report.sh
```

*`workflow_dispatch` adds a manual run button, which is handy for testing a schedule without waiting.*

---

## 7. Aarav's Schedule, Fixed Properly

After the incident Aarav changed the process, not just the line.

1. Ran `timedatectl` and confirmed the server was in UTC.
2. Converted 2:00 AM IST to 20:30 UTC and wrote `30 20 * * *`.
3. Pasted the expression into a cron explainer and read it back in plain words before saving.
4. Tested with a temporary `*/2 * * * *` line that sent the report to Aarav's own address only, then removed it.
5. Wrapped the job in `flock -n` and made the script exit early if today's report was already sent.
6. Moved the job into the team's Kubernetes cluster later, with `timeZone: "Asia/Kolkata"` so nobody has to convert again.

The report has gone out at 2:00 AM IST, once a night, every night since. The SES quota graph is flat again.

> 💡 **What changed**
> 
> Aarav stopped trusting how a schedule looks and started reading it field by field, in the server's time zone. Minute first, hour second, and the job runs on every minute the pattern allows.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: a star in the minute field means every minute of the matching hours.
- Reality: if both day fields are set, cron runs when either one matches.
- Reality: cron uses the server clock, which is UTC on most cloud images.
- Reality: @daily fires at midnight server time, not at a random quiet hour.

**❌ Cons**

- Myth: * 2 * * * runs once at 2 AM.
- Myth: setting both day fields means both must match.
- Myth: cron automatically uses your local time zone.
- Myth: @daily picks a sensible low traffic time.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Star in the minute field | Job runs 60 times in that hour | Always set a fixed minute |
| Reading fields hour first | Job runs at a totally different time | Read left to right, minute then hour |
| Assuming IST on a cloud server | Job runs 5:30 hours off | Check timedatectl and convert, or set a time zone |
| Both day fields set for first Monday | Runs on days 1 to 7 and every Monday | Use weekday only plus a date test |
| Every job at 0 0 * * * | Load spike at midnight | Spread jobs across odd minutes |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Explain the five cron fields. | Minute, hour, day of month, month, day of week, with ranges and 0 or 7 as Sunday |
| What does * 2 * * * do? | Runs every minute from 2:00 to 2:59, so 60 times |
| What happens with 0 9 1 * 1? | Runs on the 1st and on every Monday, because both day fields mean OR |
| How do you run a job on the last day of the month? | Run on 28 to 31 and test that tomorrow is the 1st |
| How do you handle time zones? | Check server zone, convert, or use CRON_TZ, Kubernetes timeZone or scheduler settings |

#### A weak answer and a strong one

> Cron has five stars for minute, hour, day, month and week. You put numbers in them to schedule jobs.

> The five fields are minute, hour, day of month, month and day of week, read left to right. cron checks them every minute, so a star in the minute field means every minute. If both day fields are set it is an OR. It also uses the server's time zone, so on a UTC box 2 AM IST is 30 20 * * *. I once saw * 2 * * * send a report 60 times, so I always fix the minute and read the expression back before saving.

The strong answer shows the mental model, the two classic traps and a real lesson learned, which tells the interviewer the candidate has actually run schedules in production.

---

## 10. Try This Today

Use any Linux VM, WSL or a free tier instance, plus your browser.

- **Read first:** write what you think `*/15 9-17 * * 1-5`, `0 0 1,15 * *` and `0 9 1 * 1` mean, then check each on a free cron explainer site such as crontab.guru.
- **Watch it fire:** add `*/2 * * * * date >> /tmp/cron-tick.log` with crontab -e, wait six minutes, and count the lines.
- **Time zone check:** run `timedatectl` and write the UTC line for 9:00 AM IST.
- **Clean up:** remove the test line with crontab -e, not crontab -r.

---

## 11. Key Takeaways

- Five fields, read left to right: minute, hour, day of month, month, day of week.
- cron checks the pattern every minute, so a star in the minute field means every minute.
- Star, comma, range and step cover almost every schedule; steps restart at each range.
- Both day fields restricted means OR; use a shell date test for first Monday or last day.
- Classic cron uses the server time zone, usually UTC; 2:00 AM IST is 30 20 * * * there.
- Next up is **at command**, which schedules a job to run just once at a future time instead of on a repeating pattern.
