# Event Sourcing

*Master High Level Design › Architectural Patterns*

Source: https://algorithmxlr8.io/hld/event-sourcing

Open your banking app and check your balance. It shows one number, say 42,300 rupees. One field, sitting in a row somewhere, updated in place every time money moves.

But that number isn't really what your bank stores. Behind it is a running list of every deposit, withdrawal, and transfer you've ever made, some going back years. The balance you see on screen is computed from that list, not stored directly.

That's the entire idea behind event sourcing: stop storing current state directly. Store the sequence of events that produced it instead, and derive the state whenever you need it.

![A traditional row holding just a current balance versus an append-only log of deposit and withdrawal events](../images/event-sourcing/1785396278356-943734212.png)

> Event sourcing: do not overwrite state. Append what happened, and derive state by replaying history.

> **Not a specific database**
> 
> Event sourcing is a modeling and storage pattern, not a product you install. You can build it on Postgres, Kafka, DynamoDB, or a purpose-built event store like EventStoreDB.

---

## 1. Introduction

In a normal CRUD system, an entity like a bank account is one row. An UPDATE overwrites it, and the old value is gone the instant the new one lands. Want history? You bolt it on separately with an audit log table, a set of timestamps, whatever you can fit in later.

Event sourcing flips this around. The events are the source of truth. The row with today's balance, if one even exists, is just a cache you could throw away and rebuild from scratch.

- Event: something that already happened. AccountOpened, MoneyDeposited, MoneyWithdrawn.
- Event log: an append-only, ordered list of those events for a given entity.
- Current state: whatever you get when you fold all the events together, in order.

> **Immutable by design**
> 
> Events are never edited or deleted once written. If a deposit got recorded wrong, you don't fix the old event, you append a correcting one. The log only ever grows.

---

## 2. Deriving state by replaying events

Replay just means: start from a blank state, and apply each event in order, exactly the same way every single time.

For a bank account, that means starting the balance at zero, then walking through every event: add on a deposit, subtract on a withdrawal. Whatever number falls out at the end is the current balance.

![An event log being replayed in order to derive the current state of an entity](../images/event-sourcing/1785396278356-460913035.png)

---

### 2.1 Replay from the very beginning

The naive approach reads every event an account has ever produced and folds them one by one. That's totally fine for a new account with ten events. It gets painful for a five-year-old account with forty thousand of them, replayed on every single read.

> **This cost is exactly why the rest of this doc exists**
> 
> Materialized read models and snapshots, both covered further down, exist specifically to avoid replaying the entire history every time someone just wants to know a balance.

---

## 3. Traditional storage versus the event log

Let's put the two models side by side using the same bank account, because the contrast is where event sourcing actually clicks.

---

### 3.1 The account row

A typical accounts table has an id, a balance column, and maybe an updated_at timestamp. Every deposit or withdrawal runs an UPDATE that overwrites balance in place. Fast to read, simple to query, and the moment it happened is gone the instant the write completes.

---

### 3.2 The append-only log

Instead of one row per account, you keep a table of events: account_id, event type, amount, and a timestamp. Nothing is ever updated. Every deposit and withdrawal is a new row, inserted and never touched again.

![A sequence of deposit and withdrawal events with actual amounts, each an independent immutable entry](../images/event-sourcing/1785396278357-676633258.png)

| Traditional row | Event log |
|---|---|
| Stores only the current balance | Stores every deposit and withdrawal ever made |
| A write overwrites the row | A write appends a new event |
| History is lost unless bolted on separately | History is built in, it is the primary data |
| Nothing to replay, the row is the answer | Current state comes from replaying events in order |

---

## 4. Why you would want this

None of this is worth the extra machinery unless it buys you something real. It buys you three things, and they're the reasons this pattern keeps showing up in audit-heavy systems.

---

### 4.1 A complete audit trail, for free

Since nothing is ever overwritten, you automatically have proof of every state change, including who did it and when, as long as you put that information on the event itself. For a compliance team, that's the whole pitch in one sentence.

![User actions flowing into an immutable event log, which produces an audit report without any extra bookkeeping](../images/event-sourcing/1785396278357-603027852.png)

---

### 4.2 Reconstructing state at any point in time

Because you have the full history, you can answer "what was the balance on March 3rd" by replaying only the events that happened up to that timestamp and ignoring everything after it.

![Replaying events only up to a chosen cut point to reconstruct state as it existed at a past moment](../images/event-sourcing/1785396278358-415003105.png)

---

### 4.3 New read projections, added later

Say six months into the project, product asks for a monthly spending summary view that never existed before. With plain CRUD, the historical detail needed to build that might already be gone, overwritten long ago. With event sourcing, you replay the entire log through a brand new projection and the summary exists retroactively, for every month you have events for.

> **This is the feature people underestimate**
> 
> Adding a new read model later, and having it work correctly for all of history instead of just from today onward, is the single biggest reason teams reach for event sourcing.

---

## 5. Reads in practice: pairing with CQRS

Replaying the full event history on every single read would fall over fast for a busy account with thousands of events. Nobody actually does that in a real production system.

---

### 5.1 Why you do not replay on every read

Every read turning into a full replay means every read gets slower as history grows. A dashboard showing a hundred accounts would mean a hundred replays, on every page load. That does not scale.

---

### 5.2 Materialized read models

The usual fix is CQRS: separate the write side from the read side. Writes append events to the log. A separate process, often called a projector, listens for new events and updates a read-optimized table or view as they arrive. Reads just query that table directly, no replay involved.

![Commands appending to an event store, a projector updating a read model, and queries reading from that model directly](../images/event-sourcing/1785396278359-732270514.png)

> **This is where eventual consistency sneaks in**
> 
> The projector runs asynchronously, so the read model lags the event log by however long that processing takes. It's usually milliseconds, but it's never exactly zero. More on this in the costs section below.

---

## 6. Snapshots as an optimization

Replaying forty thousand events every time you need a balance is wasteful even with a read model handling most queries, since the read model itself still has to be built from somewhere. Snapshots fix this.

---

### 6.1 What a snapshot buys you

Periodically, either every N events or on a timer, you save the computed state alongside the event number it was computed at. Next time you need the current state, you load the snapshot and only replay whatever events came after it.

![A snapshot taken after four hundred events, letting a rebuild replay only the twenty events after it instead of all four hundred and twenty](../images/event-sourcing/1785396278359-512940564.png)

**javascript**

```javascript
function rebuildBalance(snapshot, eventsSinceSnapshot) {
  let balance = snapshot ? snapshot.balance : 0;

  for (const event of eventsSinceSnapshot) {
    if (event.type === 'MoneyDeposited') balance += event.amount;
    if (event.type === 'MoneyWithdrawn') balance -= event.amount;
  }

  return balance; // same answer as a full replay, far fewer events touched
}
```

> **A snapshot is a cache, not the truth**
> 
> Snapshots are derived data. You can delete every snapshot you have and rebuild them all from the event log, and nothing is lost. The moment a snapshot becomes the thing you trust instead of the events, you have quietly stopped doing event sourcing.

---

## 7. The real costs

None of this is free, and it's worth being honest about what you're signing up for.

---

### 7.1 A harder mental model

Everyone on the team needs to think in events instead of rows. Debugging "what is the current balance" means tracing a chain of events instead of reading one column, and that's a real shift for engineers used to plain CRUD.

---

### 7.2 Schema evolution is genuinely hard

Event shapes change as the system grows. A MoneyDeposited event from three years ago might not have a currency field that today's code expects. You cannot just migrate old rows in place, because the whole point of the log is that it stays immutable.

![An old event shape being transformed by an upcaster into the newer shape the current application expects](../images/event-sourcing/1785396278360-416070142.png)

- Upcasters: small functions that transform an old event shape into the current shape at read time, so old and new events can be replayed through the same code.
- Versioned handlers: keep the old event type recognized alongside the new one, and branch on version inside the fold logic.

---

### 7.3 Eventual consistency

Read models lag slightly behind the event log because the projector updates them asynchronously. A user can deposit money and, for a brief moment, still see their old balance on a dashboard that reads from the lagging read model.

> **Not a free lunch**
> 
> Event sourcing trades a simple mental model and instant consistency for auditability and flexibility. That trade is worth it for some systems and genuinely wrong for others.

| Pros | Cons |
|---|---|
| Complete audit trail comes built in, not bolted on | Team has to think in events instead of familiar rows |
| Can reconstruct state as of any past moment | Schema evolution on old events is a real engineering problem |
| New read projections can be built retroactively | Read models lag the event log, eventual not immediate consistency |
| Events are immutable, easy to reason about what happened | More moving pieces, event store, projectors, snapshots, to operate |

---

## 8. Where this shows up in the real world

This isn't a niche academic idea. Some of the oldest and most trusted systems around already work this way.

---

### 8.1 Banking and ledgers

Double entry bookkeeping is event sourcing that predates computers by centuries. Nobody erases a ledger entry, they post a reversing entry instead. The ledger is the event log, and the account balance is just a running total over it.

---

### 8.2 Version control systems

Git is event sourcing for your code. Every commit is an immutable event. Your working directory is just the replayed result of applying every commit from the first one onward. git log is your audit trail, and checking out an old commit is time travel.

![A sequence of immutable commits being replayed to produce the current working directory](../images/event-sourcing/1785396291693-753990057.png)

---

### 8.3 Audit-heavy domains

Healthcare records, financial trading systems, and insurance claims all lean on this pattern for the same reason: a regulator can show up years later and ask exactly what happened and when, and you need to be able to answer with certainty, not a best guess.

---

## 9. Worked example: rebuilding a bank account

Let's make all of this concrete with real numbers on one account.

---

### 9.1 The sequence of events

An account is opened, then six events happen over time: a deposit of 1000, a deposit of 500, a withdrawal of 200, a deposit of 300, and a withdrawal of 150. Folding those in order: 0, then 1000, 1500, 1300, 1600, and finally 1450.

![A bank account rebuilt step by step from opening balance through five deposit and withdrawal events, ending at 1450](../images/event-sourcing/1785396291696-38682269.png)

---

### 9.2 Replaying the events in code

Here is the fold logic, written plainly. Each event carries just enough to compute its effect on the balance.

**javascript**

```javascript
const events = [
  { type: 'AccountOpened' },
  { type: 'MoneyDeposited', amount: 1000 },
  { type: 'MoneyDeposited', amount: 500 },
  { type: 'MoneyWithdrawn', amount: 200 },
  { type: 'MoneyDeposited', amount: 300 },
  { type: 'MoneyWithdrawn', amount: 150 }
];

function replay(events) {
  return events.reduce((balance, event) => {
    if (event.type === 'MoneyDeposited') return balance + event.amount;
    if (event.type === 'MoneyWithdrawn') return balance - event.amount;
    return balance; // AccountOpened and anything else leaves balance unchanged
  }, 0);
}

console.log(replay(events)); // 1450
```

> 🧪 **Result**
> 
> Replaying all six events from a zero starting balance produces 1450, matching the running total worked out by hand above.

---

### 9.3 Adding a snapshot

Say a snapshot gets taken right after the withdrawal of 200, the fourth event, recording a balance of 1300 at event number 4. Rebuilding the balance now only needs the two events after that point.

**javascript**

```javascript
const snapshot = { atEvent: 4, balance: 1300 };
const eventsSinceSnapshot = [
  { type: 'MoneyDeposited', amount: 300 },
  { type: 'MoneyWithdrawn', amount: 150 }
];

function rebuildFromSnapshot(snapshot, eventsSinceSnapshot) {
  return eventsSinceSnapshot.reduce((balance, event) => {
    if (event.type === 'MoneyDeposited') return balance + event.amount;
    if (event.type === 'MoneyWithdrawn') return balance - event.amount;
    return balance;
  }, snapshot.balance);
}

console.log(rebuildFromSnapshot(snapshot, eventsSinceSnapshot)); // 1450
```

> **Same answer, less work**
> 
> 1300 plus 300 minus 150 is 1450, the exact same result as folding all six events from zero. The snapshot just let us skip the first four.

---

## 10. The interview angle

In a system design interview, event sourcing is a strong answer when the prompt has a real audit or history requirement. Reached for as a default, it reads as complexity for its own sake.

---

### 10.1 When it is the right call

Bring it up when you hear signals like "we need a full audit trail," "users must be able to dispute a past transaction," "compliance requires reconstructing state as of any date," or "we want new analytics without re-collecting historical data."

---

### 10.2 When it is overkill

For a typical CRUD-shaped feature, a user's profile settings or a to-do list, event sourcing adds real complexity for no real benefit. Interviewers want to see you recognize that too, not just reach for the fanciest pattern you know.

![A decision point: a genuine audit trail or time travel requirement favors event sourcing, otherwise plain CRUD is simpler](../images/event-sourcing/1785396291697-702744660.png)

> **Mention CQRS in the same breath**
> 
> If you bring up event sourcing, say out loud that you'd pair it with a materialized read model for queries. Interviewers notice when a candidate mentions the write side but forgets that reads need a separate plan.

- Store events, not just current state, when history itself is a requirement.
- Pair with CQRS so reads stay fast instead of replaying on every request.
- Use snapshots once replay time actually becomes a problem, not before.
- Expect schema evolution and eventual consistency to be real, ongoing work, not one-time setup costs.
