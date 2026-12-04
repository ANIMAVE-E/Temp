# Disaster Recovery

*AI Engineer › AI Agent Development › Deploying AI Agents to Production* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-disaster-recovery

Some failures are bigger than a crashed copy. A whole cloud region can go down. A script can delete a table. A leaked key can let someone wipe storage. Retries and autoscaling do not help here. **Disaster recovery** is the plan for getting the agent back after such an event. It starts with two targets. The recovery point objective or RPO says how much recent data you can afford to lose. The recovery time objective or RTO says the longest outage you can accept. Backups and change logs are copied to another region and account. The whole system can be rebuilt from code and images. A written runbook guides people and regular drills prove it works.

![Set targets for RPO and RTO. Keep backups and logs of changes in another region. Rebuild from code and images. Follow a written runbook. Practise with regular drills](../images/aad-disaster-recovery/overview.png)

*Plan for the worst day before it comes.*

This lesson covers recovery targets and the tiers of disaster recovery. It also covers what an agent must be able to restore and how to test it. A Python example then picks a tier from targets and restores a deleted table from a backup and a change log.

---

## 1. Understanding Disaster Recovery

These words describe planning for large failures.

- **Disaster:** An event that takes out a whole system or region or dataset.
- **RPO:** The most recent data you can afford to lose measured in time.
- **RTO:** The longest time the service may stay down.
- **Point in time recovery:** Restoring data to any chosen moment from a backup plus logged changes.
- **Runbook:** Written steps people follow during recovery.
- **DR drill:** A planned practice of the recovery steps.

> 💡 **Think of It Like This**
> 
> Think of a pilgrim lodge office in Pathanamthitta that keeps its booking registers. After the floods of 2018 the manager made new rules. A copy of each day's register goes to a branch office in another town every evening. Every hour a clerk phones the new entries to the branch.
> 
> Twice a year the staff practise running the lodge from the branch for a morning.
> 
> **The evening copy is a backup in another region. The hourly calls are the change log. The practice morning is a DR drill.**

---

## 2. A Real Story: The Dropped Table

Pathanamthitta is a district in southern Kerala. Pilgrims pass through it on the way to Sabarimala and it was badly hit by the 2018 floods.

### 2.1 The Setup

A pilgrim services company in Pathanamthitta used an agent to book rooms and transport and answer questions during the pilgrim season. Director Suresh Pillai wanted the agent running every day of the season. Developer Aswathy Menon turned on nightly database backups in the same cloud account and region.

### 2.2 What Went Wrong

A cleanup script meant for staging ran against production and dropped the bookings table. The nightly backup was the only copy and the restore had never been tried. It took hours to work out the steps. Bookings made since the last backup were gone. The vector store of pilgrim guides had no backup at all and had to be rebuilt by hand.

The agent was down for two days in peak season and staff called guests one by one to rebuild bookings.

![A cleanup script dropped the bookings table. The backup was in the same account and region. The restore was never practised. It took two days to rebuild in pilgrim season](../images/aad-disaster-recovery/deleted.png)

*A backup that was never restored was not a plan.*

### 2.3 A Recovery Plan

Aswathy wrote a proper plan.

> 💡 **Step by Step**
> 
> - The team agreed on an RPO of fifteen minutes and an RTO of two hours.
> - Backups and logs of every change were copied to another region and a separate account.
> - The vector store and documents and prompts got their own backups.
> - All infrastructure was written as code so it could be rebuilt in any region.
> - A runbook listed each step with the commands and the owner.
> - Every quarter the team restored production data into a fresh environment.

---

## 3. Tiers of Disaster Recovery

Faster recovery costs more. Pick the cheapest tier that meets your targets.

| Tier | How It Works | Typical RTO |
|---|---|---|
| Backup and restore | Rebuild everything from backups | Hours to days |
| Backup plus change log | Restore and replay changes to a point in time | Hours |
| Pilot light | Data copied live and core parts ready but scaled to zero | Under an hour |
| Warm standby | A small copy runs all the time in another region | Minutes |
| Multi region live | Both regions serve users all the time | Seconds |

> **Golden Rule**
> 
> Set RPO and RTO with the business before choosing a tier. Without targets teams either overspend or find out on the bad day that recovery takes days.

---

## 4. What an Agent Must Recover

Agents have more state than a plain web app.

![What to recover includes the database and change logs and the vector store and documents and prompts and config and images and secrets and access rules](../images/aad-disaster-recovery/assets.png)

*More than the main database.*

- **Database:** Bookings and chats and job state.
- **Vector store:** A snapshot or the documents plus the exact embedding model and chunking code to rebuild it. Vectors made with a different embedding model will not match old queries.
- **Prompts and config:** In version control.
- **Images:** In a registry that is copied across regions.
- **Secrets:** Stored so a new region can read them.
- **Agent checkpoints:** Saved state of runs that were in progress such as a LangGraph checkpointer database. Without it every half finished task starts again from zero.
- **Model access:** A second model provider or region with tested keys. An outage at the provider is a disaster for the agent even when your own servers are fine.

Restoring state brings one danger that a plain web app rarely has. A restored job queue or checkpoint can make the agent repeat a tool call that already happened before the disaster. It may book the same room twice or send the same SMS again. Give every side effect an idempotency key and store it with the result. After a restore the tool layer sees the key and skips the repeat.

---

## 5. Drills and Protection

A plan is only real once it has been practised.

- **Restore drills:** Restore real backups into a fresh environment on a schedule.
- **Measure the drill:** Record actual RPO and RTO against targets.
- **Separate accounts:** So one leaked key cannot delete backups too.
- **Locked backups:** Retention rules that even admins cannot shorten.
- **Guard dangerous scripts:** Ask for confirmation before touching production.

---

## 6. Recovery in Python

This example first lists five recovery tiers with their RPO and RTO and monthly cost. It picks the cheapest tier that meets a fifteen minute RPO and a two hour RTO. It then runs a drill on a SQLite database. Bookings are made and a backup is taken at minute 200 while every change is logged. At minute 290 the table is dropped. The backup alone is restored and then the backup plus the logged changes.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Costs are made up figures and SQLite stands in for a managed database.

```python
import sqlite3

TIERS = [
    ("backup and restore", 24 * 60, 48 * 60, 2000),
    ("backup plus change log", 5, 8 * 60, 3500),
    ("pilot light", 5, 60, 9000),
    ("warm standby", 1, 15, 22000),
    ("multi region live", 0, 1, 45000),
]

RPO_TARGET = 15
RTO_TARGET = 120


def choose():
    print(f"Targets: lose at most {RPO_TARGET} min of data and be back within {RTO_TARGET} min")
    print(f"{'tier':<24}{'RPO min':>9}{'RTO min':>9}{'Rs/month':>10}  meets")
    best = None
    for name, rpo, rto, cost in TIERS:
        ok = rpo <= RPO_TARGET and rto <= RTO_TARGET
        print(f"{name:<24}{rpo:>9}{rto:>9}{cost:>10}  {'yes' if ok else 'no'}")
        if ok and (best is None or cost < best[3]):
            best = (name, rpo, rto, cost)
    print(f"Cheapest tier that meets both: {best[0]}")


def drill():
    prod = sqlite3.connect(":memory:")
    prod.execute("CREATE TABLE bookings (id INTEGER PRIMARY KEY, pilgrim TEXT, slot TEXT)")
    change_log = []

    def book(i, minute):
        sql = "INSERT INTO bookings VALUES (?, ?, ?)"
        args = (i, f"pilgrim-{i}", f"slot-{minute}")
        prod.execute(sql, args)
        change_log.append((minute, sql, args))

    for i in range(1, 201):
        book(i, i)
    backup = sqlite3.connect(":memory:")
    prod.commit()
    prod.backup(backup)
    backup_minute = 200
    for i in range(201, 291):
        book(i, i)
    prod.commit()
    print()
    print("Drill: at minute 290 a bad script deletes the bookings table")
    expected = prod.execute("SELECT COUNT(*) FROM bookings").fetchone()[0]
    prod.execute("DROP TABLE bookings")

    only_backup = sqlite3.connect(":memory:")
    backup.backup(only_backup)
    n1 = only_backup.execute("SELECT COUNT(*) FROM bookings").fetchone()[0]
    print(f"  restore nightly backup only            rows {n1}  lost {expected - n1}")

    restored = sqlite3.connect(":memory:")
    backup.backup(restored)
    replayed = 0
    for minute, sql, args in change_log:
        if minute > backup_minute:
            restored.execute(sql, args)
            replayed += 1
    n2 = restored.execute("SELECT COUNT(*) FROM bookings").fetchone()[0]
    print(f"  restore backup plus {replayed} logged changes  rows {n2}  lost {expected - n2}")
    last = restored.execute("SELECT pilgrim, slot FROM bookings ORDER BY id DESC LIMIT 1").fetchone()
    print(f"  check last booking {last}  matches before the delete: {n2 == expected}")


def main():
    choose()
    drill()


main()
```

### 6.2 What You Will See

Save the file as disaster_recovery.py and run `python disaster_recovery.py`.

```text
Targets: lose at most 15 min of data and be back within 120 min
tier                      RPO min  RTO min  Rs/month  meets
backup and restore           1440     2880      2000  no
backup plus change log          5      480      3500  no
pilot light                     5       60      9000  yes
warm standby                    1       15     22000  yes
multi region live               0        1     45000  yes
Cheapest tier that meets both: pilot light

Drill: at minute 290 a bad script deletes the bookings table
  restore nightly backup only            rows 200  lost 90
  restore backup plus 90 logged changes  rows 290  lost 0
  check last booking ('pilgrim-290', 'slot-290')  matches before the delete: True
```

### 6.3 How the Code Works

1. **TIERS.** Each tier with its RPO and RTO in minutes and monthly cost.
2. **choose.** Prints the tiers and picks the cheapest that meets both targets.
3. **book.** Inserts a booking and records the change in a log.
4. **prod.backup.** Copies the whole database at minute 200.
5. **drill.** Drops the table and restores two ways and checks the result.

Look at the tiers. Backup and restore was cheapest but missed both targets so pilot light was chosen. In the drill the nightly backup alone lost 90 bookings. Replaying the change log on top restored all 290 and the last booking matched.

The change log here is written by the application to keep the example small. Real databases keep this log themselves. PostgreSQL archives its write ahead log and MySQL keeps a binary log. Managed services such as Amazon RDS and Cloud SQL use these logs for point in time recovery. You switch the feature on and set how many days of logs to keep.

### 6.4 Try These Changes Yourself

1. Set the RTO target to 20 minutes and see which tier wins.
2. Restore only up to minute 250 to undo a bad batch of changes.
3. Time the restore and print it as the measured RTO.

---

## 7. Common Mistakes

These mistakes are found only during a real disaster.

### 7.1 Mistakes Teams Make

- Backups in the same account and region.
- Restores that are never tested.
- No agreed RPO or RTO.
- Forgetting the vector store and prompts.
- Infrastructure built by hand that nobody can recreate.
- No runbook so people guess under stress.
- Replaying restored jobs without idempotency keys so tools run twice.

> **Golden Rule**
> 
> Restore from backup on a schedule and time it. The drill result is your real RTO whatever the plan says.

---

## 8. Interview Questions

These questions check whether you understand disaster recovery.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is RPO? | How much recent data you can afford to lose. |
| What is RTO? | How long the service may be down. |
| Why keep backups in another account? | So one leaked key cannot delete them too. |
| What does a change log add to backups? | Recovery to any point in time. |
| What agent state is easy to forget? | The vector store and prompts. |
| How do you prove a DR plan works? | Regular restore drills. |
| Why do agent tools need idempotency keys for DR? | So replayed jobs after a restore do not repeat bookings or messages. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Agree on RPO and RTO first.
- Copy backups and logs to another region and account.
- Back up every kind of agent state.
- Rebuild from code and keep a runbook.
- Drill restores on a schedule.

### 9.2 What Comes Next

All these pieces come together before launch. The last lesson of this part **Production Readiness Checklist** brings them into one list.

