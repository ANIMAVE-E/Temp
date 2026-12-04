# Workflow Scheduling

*AI Engineer › AI Agent Development › Agentic Workflows and Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-workflow-scheduling

Many workflows run because the clock says so. A price advisory goes out at 6 every morning. Sales reports run every Monday. Reminders go to anyone whose bill is due tomorrow. **Workflow scheduling** starts these runs at the right time. It looks simple. A single cron line seems enough. Real schedules have to deal with time zones and servers that restart. More than one machine can try the same job. Some days should be treated differently.

![A scheduler decision. On each tick it asks whether the job is due and not yet handled for this day. Otherwise it skips. A due job is then checked against the 2 hour window. Too late means the run is marked missed and the team is alerted. Within the window it runs the advisory workflow and saves the run record](../images/aad-workflow-scheduling/overview.png)

*Every scheduled period becomes one recorded run. A late start is caught up or reported and never silently lost.*

This lesson treats each scheduled period as one run with its own record. You will learn how to set time zones correctly and how to stop two servers sending the same job. You will also see what to do with a missed run. A Python example then plays five mornings of a farmer advisory with a late start and a missed day and two servers and a holiday.

---

## 1. Understanding Scheduled Workflows

These words describe the parts of a schedule.

- **Schedule:** A rule that says when a workflow should start such as 6:00 every day.
- **Time zone:** The clock the schedule is written in. 6:00 in India is not 6:00 on a server set to UTC.
- **Period key:** A name for one scheduled period such as advisory on 5 November. Each period should run once.
- **Lock:** A claim on a period key so only one server runs that period.
- **Missed run:** A period whose run did not start in time because a server was down.
- **Catch up window:** How late a run may still start and be useful.
- **Backfill:** Running every missed period later in order. Useful for reports and harmful for alerts.
- **Run record:** A saved line for each period with its result and the server that handled it.

> 💡 **Think of It Like This**
> 
> Think of the milk collection van that visits a village near Jalgaon at 6 every morning. If it is thirty minutes late the farmers still wait with their cans. If it does not come at all the dairy calls the village head to explain.
> 
> The van never comes twice in one morning to collect the same milk. On a day the dairy is closed the farmers get a message the evening before.
> 
> **The 6 AM visit is the schedule. Waiting thirty minutes is the catch up window. One visit per morning is the lock on the period. The closed day message is the calendar.**

---

## 2. A Real Story: Prices at Half Past Eleven

Jalgaon district grows more bananas than almost any other district in India. Growers decide each morning whether to cut and sell based on the day's rates.

### 2.1 The Setup

A farmer producer company in Jalgaon sends a WhatsApp advisory to 8,000 banana growers every morning. An LLM step writes a short message from the day's market rates and the weather. Agronomist Sachin Patil asked for it to reach phones by 6 AM. A developer added one cron line to the server.

### 2.2 What Went Wrong

The server clock was set to UTC. For the first week the advisory arrived at 11:30 AM when most growers had already sold. After that was fixed a restart at 5:58 one morning skipped the whole day. Nobody noticed until growers called two days later.

Next the company added a second server and copied the cron line to it. Both servers sent the advisory. On one day the second server ran four minutes after the rates changed. Growers got two messages with different prices. On a market holiday the advisory repeated the previous day's rates as if they were fresh.

![Comparison of two designs. A cron line on each server sent messages at 11:30 AM and skipped a day after a restart and sent two messages with different prices from two servers and repeated old rates on a holiday. One scheduler with rules used 6:00 Asia/Kolkata time and caught up late starts within two hours and locked each day to one server and sent a closed notice on holidays](../images/aad-workflow-scheduling/cron-vs-scheduler.png)

*The advisory text was the same. Treating each morning as one recorded run made it arrive once and on time.*

### 2.3 Treating Each Morning as One Run

Developer Pooja Chaudhari rebuilt the schedule around a run record.

> 💡 **Step by Step**
> 
> - The schedule is stored as 6:00 in the Asia/Kolkata time zone and not as a cron line on a server.
> - Each morning has a period key such as advisory on 5 November.
> - A server must claim the key with a lock before running. Any second server finds it taken and skips.
> - Runs that start up to two hours late still go out with a note in the record. Later than that it is marked missed and the team is alerted.
> - A holiday calendar replaces the advisory with a short market closed notice.
> - Every period gets a run record so missed or doubled mornings are easy to spot.

---

## 3. Get the Time Zone Right

The most common scheduling bug is a schedule in the wrong clock.

![Two schedules. A cron line for 6 every day on a UTC server fires at 11:30 in India after the market. A schedule written as 06:00 Asia/Kolkata fires at 00:30 UTC which is 6 AM for the farmers](../images/aad-workflow-scheduling/time-zones.png)

*Write the schedule in the users' time zone. The scheduler converts it for the server.*

- **Name the zone:** Write schedules with the zone such as Asia/Kolkata. Never rely on the server's clock setting.
- **Store in UTC:** Save run times in UTC and show them in local time.
- **Users in many zones:** A 9 AM reminder for users in Dubai and Delhi is two schedules or one per user zone.
- **Daylight saving:** India has none but many countries use it. A named zone handles the shift for you. Watch the change days though. On the spring day a time such as 2:30 may not exist and on the autumn day it happens twice. Avoid scheduling jobs in that hour or decide what the scheduler should do.

Most schedulers now let you name the zone. Kubernetes CronJobs have a `timeZone` field. Amazon EventBridge Scheduler takes a time zone with each schedule. Some tools still read cron in UTC only. GitHub Actions schedules are one example. Check the docs of your tool before you write the line.

---

## 4. One Run per Period

Copying a schedule to two servers runs the job twice. Running two workers for safety is good. They just need a way to agree who runs each period.

- **Period key:** Build a key from the job name and the period such as advisory and the date.
- **Claim before running:** A server writes the key to a shared store with a lock. Only the first write wins. A database insert into a table with a unique key on the period does this. So does a Redis `SET` with the `NX` option and an expiry so a crashed server does not hold the lock forever.
- **Record the outcome:** Save sent or missed or holiday against the key.
- **Same key in every step:** Pass the period key down as the idempotency key so messages and payments also happen once.

> **Golden Rule**
> 
> Give every scheduled run a period key and claim it before doing any work. Two servers that share a schedule must share a lock too.

---

## 5. Missed Runs and Catch Up

Servers will be down at the scheduled time some day. Decide ahead of time how each job should respond.

| Policy | What Happens | Good For |
|---|---|---|
| Catch up within a window | Run late if still useful and record how late | Morning advisories and reminders |
| Skip and alert | Do not run and tell the team | Messages that are wrong once the moment passes |
| Backfill every period | Run each missed period in order later | Daily reports and data summaries |

The banana advisory uses a two hour window. A message at 7:40 is still useful before the cut. A message at 9:30 is not because the market is already trading.

---

## 6. Calendars and Costs

Some days need different behaviour. Scheduled LLM jobs also add up in cost because they run whether anyone needs them or not.

- **Holiday calendar:** Market holidays and festivals change what the job should send. Keep them as data.
- **Fresh data check:** Before writing the advisory check that today's rates exist. Never present old data as fresh.
- **Spread the load:** Hundreds of jobs set for exactly midnight will all hit the model provider at once. Add a few minutes of spread.
- **Cost per run:** Track model calls per scheduled run. A daily job that slowly grows its prompt can double its bill in a month.

---

## 7. Play Five Mornings in Python

This example first shows the time zone bug. It then plays scheduler checks across five mornings. One morning starts late but in the window. Another is too late and gets marked missed. On one morning two servers race. The last is a holiday.

### 7.1 The Full Code

The code needs Python 3.9 or newer for the zoneinfo module.

```python
from datetime import datetime, timedelta, timezone
from zoneinfo import ZoneInfo

IST = ZoneInfo("Asia/Kolkata")
RUN_AT = (6, 0)
CATCH_UP_WINDOW = timedelta(hours=2)
HOLIDAYS = {"2026-11-06"}
PRICES = {"2026-11-02": 1650, "2026-11-03": 1700, "2026-11-04": 1680, "2026-11-05": 1720}
RUNS = {}

TICKS = [
    ("2026-11-02", "A", "06:00"),
    ("2026-11-03", "A", "06:40"),
    ("2026-11-04", "A", "09:30"),
    ("2026-11-05", "A", "06:00"),
    ("2026-11-05", "B", "06:00"),
    ("2026-11-06", "A", "06:00"),
]


def llm_advisory(price):
    return f"Jalgaon banana rate today Rs {price} a quintal. Cut only mature bunches before the afternoon heat."


def tick(day, server, clock):
    now = datetime.fromisoformat(f"{day}T{clock}").replace(tzinfo=IST)
    due = now.replace(hour=RUN_AT[0], minute=RUN_AT[1])
    key = f"advisory:{day}"
    if now < due:
        return "not due yet"
    if key in RUNS:
        return f"skipped because {key} was already handled by server {RUNS[key]['by']}"
    late = now - due
    if late > CATCH_UP_WINDOW:
        RUNS[key] = {"by": server, "result": "missed"}
        return f"MISSED. {int(late.total_seconds() // 60)} min late is past the 2 hour window so the team is alerted"
    if day in HOLIDAYS:
        RUNS[key] = {"by": server, "result": "holiday"}
        return "market closed today so a short closed notice was sent instead of prices"
    RUNS[key] = {"by": server, "result": "sent"}
    note = "on time" if late == timedelta(0) else f"caught up {int(late.total_seconds() // 60)} min late"
    return f"sent {note}: {llm_advisory(PRICES[day])}"


utc_fire = datetime(2026, 11, 2, 6, 0, tzinfo=timezone.utc).astimezone(IST)
right = datetime(2026, 11, 2, 6, 0, tzinfo=IST).astimezone(timezone.utc)
print(f"cron 0 6 * * * on a UTC server fires at {utc_fire:%H:%M} in India")
print(f"6:00 Asia/Kolkata is {right:%H:%M} UTC")
print()
for day, server, clock in TICKS:
    print(f"{day} server {server} checks at {clock}")
    print(f"  {tick(day, server, clock)}")
print()
print("run record")
for key, r in RUNS.items():
    print(f"  {key}  {r['result']:<8} by server {r['by']}")
```

### 7.2 What You Will See

Save the file as `advisory_schedule.py` and run `python advisory_schedule.py`.

```text
cron 0 6 * * * on a UTC server fires at 11:30 in India
6:00 Asia/Kolkata is 00:30 UTC

2026-11-02 server A checks at 06:00
  sent on time: Jalgaon banana rate today Rs 1650 a quintal. Cut only mature bunches before the afternoon heat.
2026-11-03 server A checks at 06:40
  sent caught up 40 min late: Jalgaon banana rate today Rs 1700 a quintal. Cut only mature bunches before the afternoon heat.
2026-11-04 server A checks at 09:30
  MISSED. 210 min late is past the 2 hour window so the team is alerted
2026-11-05 server A checks at 06:00
  sent on time: Jalgaon banana rate today Rs 1720 a quintal. Cut only mature bunches before the afternoon heat.
2026-11-05 server B checks at 06:00
  skipped because advisory:2026-11-05 was already handled by server A
2026-11-06 server A checks at 06:00
  market closed today so a short closed notice was sent instead of prices

run record
  advisory:2026-11-02  sent     by server A
  advisory:2026-11-03  sent     by server A
  advisory:2026-11-04  missed   by server A
  advisory:2026-11-05  sent     by server A
  advisory:2026-11-06  holiday  by server A
```

### 7.3 How the Code Works

1. **IST and RUN_AT.** The schedule is 6:00 in Asia/Kolkata time.
2. **TICKS.** The moments when a server's scheduler checks for due work after a start or a restart.
3. **tick.** Builds the period key for the day and skips it when a record already exists.
4. **CATCH_UP_WINDOW.** A start up to two hours late still sends. Anything later is marked missed.
5. **HOLIDAYS.** On a listed date a closed notice replaces the advisory.
6. **RUNS.** The run record. In production it would live in a shared database so the lock works across servers.

Look at 5 November. Server B checked at the same minute as server A and found the period already handled. Growers got one message.

### 7.4 Try These Changes Yourself

1. Change the catch up window to 4 hours and see what happens on 4 November.
2. Add a fresh data check that marks a morning missed when its price is not in `PRICES`.
3. Add a weekly summary job with its own period key for each Monday.

---

## 8. Common Mistakes

Scheduling bugs often show up weeks after launch.

### 8.1 Mistakes Teams Make

- Writing a schedule without naming the time zone.
- Copying the same cron line to every server.
- Losing a missed run with no alert and no record.
- Backfilling messages that are useless once their moment has passed.
- Sending yesterday's data when today's has not arrived.
- Starting hundreds of scheduled LLM jobs at the same second.

> **Golden Rule**
> 
> Keep a run record for every scheduled period. The first question after any complaint is whether that period ran and who ran it.

---

## 9. Interview Questions

These questions check whether you can run scheduled workflows reliably.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why name the time zone in a schedule? | Server clocks often run on UTC so 6:00 means a different hour. |
| How do two servers avoid running the same job? | Both claim a period key with a lock and only the first runs. |
| What is a catch up window? | How late a run may start and still be useful. |
| When is backfill right? | For reports and summaries. Not for messages tied to a moment. |
| What should happen on a holiday? | The calendar changes the job such as a closed notice instead of prices. |
| What is a run record? | A saved result for each period with the server that handled it. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Write schedules in the users' time zone and store times in UTC.
- Give every period a key and claim it with a lock before running.
- Choose catch up or skip or backfill for each job ahead of time.
- Use a calendar for holidays and check that data is fresh.
- Keep a run record so missed and doubled periods are easy to find.

### 10.2 What Comes Next

The last lesson of this module brings every pattern together. **Designing Complex Agent Pipelines** shows how to combine them into one system that is safe to run.

