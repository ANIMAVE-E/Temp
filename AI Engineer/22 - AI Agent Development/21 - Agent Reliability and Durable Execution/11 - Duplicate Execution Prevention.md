# Duplicate Execution Prevention

*AI Engineer › AI Agent Development › Agent Reliability and Durable Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-duplicate-execution-prevention

Idempotency keys protect one tool call. Whole tasks can also start twice. A bank may deliver the same webhook three times. A user may press submit twice. A nightly job may start while the last run is still going. A queue may hand a job to a second worker after a slow first worker missed its timeout. **Duplicate execution prevention** stops the same task from running its effects more than once. Event ids are recorded so repeated triggers are ignored. A lease with a rising token lets only one worker own a task and rejects writes from a stale owner. A unique key on each business action such as one payout per member per month is the last line of defence.

![A trigger arrives. Its event id is recorded. A lease with a token is taken. A unique key guards each business action. The task runs once and repeats are skipped](../images/aad-duplicate-execution-prevention/overview.png)

*Several layers so one miss is not a disaster.*

This lesson covers where duplicate runs come from and the layers that stop them. It also covers fencing tokens for stale workers. A Python example then runs a wage payout through repeated webhooks and an overlapping night job.

---

## 1. Understanding Duplicate Runs

These words describe stopping a task from running twice.

- **Duplicate execution:** The same task running its effects more than once.
- **Event id:** A unique id sent with a trigger such as a webhook.
- **Deduplication table:** A store of event ids already handled.
- **Lease:** Ownership of a task for a limited time.
- **Fencing token:** A number that rises with each new lease so old owners can be rejected.
- **Business key:** A unique rule on a real action such as a wage for a given month.

> 💡 **Think of It Like This**
> 
> Think of the office of a bamboo workers cooperative in Mamit on wage day. The bank sends three copies of the same credit slip. The clerk files the slip number and ignores the copies.
> 
> The wage register allows one line per worker per month. A clerk who took the register home overnight comes back and tries to write in it. The register now carries a newer page number so her old page is refused.
> 
> **Filing the slip number is the event id check. One line per worker per month is the business key. The page number is the fencing token.**

---

## 2. A Real Story: Paid Many Times

Mamit is a district in western Mizoram along the border with Tripura. Bamboo from its forests supports many small workshops.

### 2.1 The Setup

A bamboo workers cooperative in Mamit used an agent to pay monthly wages when a bank sent a funds received webhook. A night job also ran the payout in case the webhook was missed. Chairman Rohmingthanga Pachuau wanted wages paid the same day. Developer Lalhriatpuii Renthlei started a payout run for every trigger.

### 2.2 What Went Wrong

The bank did not get a quick enough reply so it sent the webhook three times. Three payout runs started. The night job then started a fourth while the others were still going.

Some workers got their wages three or four times. The cooperative's account ran dry and other bills bounced.

![The bank sent the webhook 3 times. Three payout runs started. A night job started a fourth. Workers were paid many times](../images/aad-duplicate-execution-prevention/three-runs.png)

*Every trigger started a new run.*

### 2.3 Layers Against Repeats

Lalhriatpuii added several layers.

> 💡 **Step by Step**
> 
> - Each webhook event id was stored in the same transaction as the payout rows and repeats were ignored.
> - A payout run took a lease on the month before starting.
> - Each new lease came with a higher token.
> - Writes from a worker with an old token were refused.
> - The payout table refused a second row for the same member and month.
> - The webhook got a fast reply and the work moved to the background.

---

## 3. Where Duplicates Come From

Many sources can start the same work twice.

![Webhook redelivery and double submit and scheduled job overlap and queue redelivery can all cause duplicate runs](../images/aad-duplicate-execution-prevention/sources.png)

*Expect every trigger to repeat.*

| Source | Example | Guard |
|---|---|---|
| Webhook redelivery | Bank resends after a slow reply | Store event ids |
| Double submit | User presses pay twice | Request key sent by the client |
| Scheduled overlap | Night job starts during a run | Lease on the task |
| Queue redelivery | Slow worker misses its timeout | Lease with fencing token |

> **Golden Rule**
> 
> Store the event id of every trigger and ignore repeats. Webhook senders retry by design so the same event will arrive more than once.

Real senders give you the id to store. Every Stripe event carries an id that starts with evt_ and GitHub puts a delivery id in the `X-GitHub-Delivery` header. Both may deliver the same event again after a slow or failed reply.

Store the id in the right place. If the id is saved first and the worker crashes before paying then the next delivery is ignored and the wages are never paid. Save the event id in the same database transaction as the work it starts. If the work runs outside the database keep a status such as received then done and let a stale received row be picked up again.

---

## 4. Leases and Fencing Tokens

A lease alone is not enough when a worker can pause for a long time.

- **Lease:** Only one worker may run the task until the lease expires.
- **Long pause:** A frozen worker may wake after its lease has passed to another.
- **Fencing token:** Each new lease gets a higher number.
- **Reject old tokens:** Storage refuses writes with a token lower than the latest.

The check has to happen in the storage and not in the worker. A frozen worker does not know its lease has gone so it cannot be trusted to stop itself. In the example below the store compares each write with the token of the last write. A stricter store compares it with the current lease token so even a first write from a stale owner is refused. Clocks do not help here because the paused worker still believes it holds the lease when it wakes.

---

## 5. Business Keys as the Last Guard

Even when other layers fail a unique rule in the database still holds.

- **One payout per member per month:** A unique constraint on member and month.
- **One order per cart:** A unique constraint on cart id.
- **Same step as the effect:** Insert the row in the same transaction as the payment record.
- **Handle the clash:** A refused insert means the work was already done.

---

## 6. Prevent Duplicates in Python

This example uses an in memory SQLite database. A bank webhook for the same event arrives three times. Without checks each delivery starts a payout to three members. With an event id table and a unique payout key only one run pays. An overlapping run with only the unique key pays nobody twice. Last a lease with a fencing token rejects a write from a worker that paused past its lease.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library including sqlite3. Time is simulated in seconds.

```python
import sqlite3


def make_db():
    db = sqlite3.connect(":memory:")
    db.execute("create table events (event_id text primary key)")
    db.execute("create table payouts (member text, month text, amount integer, unique (member, month))")
    db.execute("create table payouts_loose (member text, month text, amount integer)")
    db.execute("create table leases (job text primary key, owner text, token integer, expires integer)")
    db.execute("create table results (job text primary key, written_by text, token integer)")
    return db


MEMBERS = ["Lalbiakzuala", "Zothanpuii", "Ramdinmawia"]


def run_payout(db, month, guard):
    table = "payouts" if guard else "payouts_loose"
    paid = 0
    for m in MEMBERS:
        cur = db.execute(f"insert or ignore into {table} values (?, ?, 3600)", (m, month))
        paid += cur.rowcount
    return paid


def webhook_demo(guard):
    db = make_db()
    runs = 0
    total = 0
    for delivery in range(3):
        if guard:
            fresh = db.execute("insert or ignore into events values ('bank-evt-7781')").rowcount
            if not fresh:
                continue
        runs += 1
        total += run_payout(db, "2026-11", guard)
    return runs, total


def take_lease(db, job, owner, now, ttl=30):
    row = db.execute("select owner, token, expires from leases where job = ?", (job,)).fetchone()
    if row and row[2] > now and row[0] != owner:
        return None
    token = (row[1] if row else 0) + 1
    db.execute("insert or replace into leases values (?, ?, ?, ?)", (job, owner, token, now + ttl))
    return token


def write_result(db, job, owner, token):
    row = db.execute("select token from results where job = ?", (job,)).fetchone()
    if row and row[0] >= token:
        return f"{owner} rejected  token {token} is older than {row[0]}"
    db.execute("insert or replace into results values (?, ?, ?)", (job, owner, token))
    return f"{owner} wrote the result with token {token}"


def lease_demo():
    db = make_db()
    job = "payout-2026-11"
    a = take_lease(db, job, "worker A", now=0)
    print(f"  t=0   worker A takes the lease  token {a}")
    print(f"  t=10  worker B tries  {'refused' if take_lease(db, job, 'worker B', now=10) is None else 'got it'}")
    print("  t=10  worker A freezes for a long pause")
    b = take_lease(db, job, "worker B", now=45)
    print(f"  t=45  lease expired so worker B takes it  token {b}")
    print(f"  t=50  {write_result(db, job, 'worker B', b)}")
    print(f"  t=60  {write_result(db, job, 'worker A', a)}")


def unique_only_demo():
    db = make_db()
    first = run_payout(db, "2026-11", True)
    second = run_payout(db, "2026-11", True)
    print("Night job overlaps a webhook run with only the unique payout key")
    print(f"  first run paid {first}  overlapping run paid {second}")
    print()


def main():
    for guard in (False, True):
        runs, total = webhook_demo(guard)
        label = "With event id and unique payout key" if guard else "No duplicate checks"
        print(label)
        print(f"  bank webhook delivered 3 times  payout runs {runs}  payments made {total}")
        print()
    unique_only_demo()
    print("Lease with a fencing token")
    lease_demo()


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as no_duplicates.py and run `python no_duplicates.py`.

```text
No duplicate checks
  bank webhook delivered 3 times  payout runs 3  payments made 9

With event id and unique payout key
  bank webhook delivered 3 times  payout runs 1  payments made 3

Night job overlaps a webhook run with only the unique payout key
  first run paid 3  overlapping run paid 0

Lease with a fencing token
  t=0   worker A takes the lease  token 1
  t=10  worker B tries  refused
  t=10  worker A freezes for a long pause
  t=45  lease expired so worker B takes it  token 2
  t=50  worker B wrote the result with token 2
  t=60  worker A rejected  token 1 is older than 2
```

### 6.3 How the Code Works

1. **make_db.** Creates event and payout and lease and result tables.
2. **run_payout.** Pays each member with or without the unique member and month rule.
3. **webhook_demo.** Delivers the same event three times and counts runs and payments.
4. **take_lease.** Gives the task to one owner and raises the token each time.
5. **write_result.** Refuses a write whose token is older than the latest.

Look at the first result. Three deliveries led to three runs and nine payments. With the event id and unique key only one run happened with three payments. The overlapping run paid nobody again. In the lease part worker A woke after its lease had passed to B and its stale write with token 1 was refused.

### 6.4 Try These Changes Yourself

1. Remove the event id check but keep the unique key and rerun.
2. Let worker A write before worker B and see that this store accepts it. Then change write_result to compare with the token in the leases table.
3. Add a fourth member and pay a second month.

---

## 7. Common Mistakes

These mistakes let the same work run many times.

### 7.1 Mistakes Teams Make

- Starting a run for every trigger.
- Not storing webhook event ids.
- Leases with no fencing token.
- No unique rule on business actions.
- Slow webhook replies that cause resends.
- Relying on a single layer of protection.

> **Golden Rule**
> 
> Put a unique rule on each business action in the database. It still holds when every other check has been missed.

---

## 8. Interview Questions

These questions check whether you can prevent duplicate runs.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Where do duplicate runs come from? | Redelivered webhooks and double submits and overlaps. |
| How are repeated webhooks handled? | Store event ids and ignore repeats. |
| What is a lease? | Ownership of a task for a limited time. |
| What is a fencing token for? | Rejecting writes from a stale owner. |
| What is a business key? | A database rule that blocks a second copy of a real action. |
| Why use several layers? | Each one catches what another misses. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Record event ids for every trigger.
- Take a lease before running a task.
- Use fencing tokens against stale owners.
- Add unique business keys.
- Reply to webhooks quickly.

### 9.2 What Comes Next

Some services fail again and again. The next lesson **Circuit Breakers** covers when to pause calls to them.

