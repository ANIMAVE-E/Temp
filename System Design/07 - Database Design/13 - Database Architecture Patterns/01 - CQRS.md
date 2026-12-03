# CQRS

*Database Design › Database Architecture Patterns*

Source: https://algorithmxlr8.io/database-design/cqrs

The tables that keep writes correct are rarely the shape a busy screen wants. CQRS stops forcing one model to serve both jobs.

![Commands go through a validated write model that appends events and a projector turns them into a read model for queries](../images/cqrs/overview.png)

*Writes and reads travel on separate paths.*

You will see how the two sides differ and why reads lag. You will also see when the split pays off and how event sourcing rebuilds state.

---

## 1. Understanding the Words

Five terms carry this lesson.

- **CQRS:** Command Query Responsibility Segregation. Separate models for changes and reads.
- **Command:** A validated request to change data such as PlaceOrder.
- **Read model:** A denormalized view built for one screen such as order totals per customer.
- **Projector:** Code that reads new events and keeps the read model current.
- **Event sourcing:** Storing every event as the source of truth instead of only the latest row.

> 💡 **Think of It Like This**
> 
> On counting day officers check each ballot and mark it on tally sheets. Outside a volunteer updates the results board after every round so it is one round old. If the board is disputed the officers add up every tally sheet again.
> 
> **Checking ballots is the write model. Tally sheets are the event log. The volunteer is the projector and the board is the read model. Adding the sheets again is replay.**

---

## 2. Two Models With Different Jobs

Each side is designed for its own work.

|  | Write model | Read model |
|---|---|---|
| Handles | Commands | Queries |
| Shape | Normalized tables with constraints | Denormalized rows shaped for a screen |
| Goal | Correct and validated changes | One fast lookup per screen |

Both sides can live in one database as tables and a view. They can also sit in separate stores such as PostgreSQL for writes and a cache or search engine for reads. The Denormalization lesson pointed here since a read model is planned denormalization.

The read side is updated from events or a change feed after the write commits. That gap is eventual consistency from the CAP Theorem lesson.

> **Golden Rule**
> 
> Golden Rule: validate on the write side and never write directly to a read model.

- **CQRS fits**: Read heavy screens shaped unlike the write tables and big reports.
- **CQRS is overkill**: Simple CRUD where the screen matches the table. The lag buys nothing.

---

## 3. Event Sourcing in Brief

Event sourcing keeps the history instead of overwriting it.

Each change is stored as an event like OrderCancelled. Replaying the events in order gives current state. You get a full audit trail and can build new read models from old history.

![A snapshot stores state at one event so a rebuild only replays newer events instead of all of them](../images/cqrs/replay.png)

*Snapshots keep replay short.*

The costs are real. A wrong event needs a correcting event since events are never edited. Formats need versioning and simple questions need a projection.

With database per service each service owns its data alone. So cross service screens need CQRS style read models and cross service writes need sagas.

---

## 4. A Real Story: The Ginger Cooperative

A ginger and turmeric cooperative in Tura sells online to 40,000 customers.

> 💡 **Step by Step**
> 
> - Head Salseng Marak saw the customer totals dashboard take 6 seconds joining five tables.
> - Developer Rikman Sangma kept the order tables as the write model.
> - He added a projector that keeps one totals row per customer.
> - The dashboard now reads one row in 40 ms.

---

## 5. CQRS and Replay in Plain JavaScript

A write model accepts commands and appends events. A projector builds order totals per customer.

The code needs Node.js 18 or newer. No packages are needed.

```js
const events = [];
const readModel = new Map();
let projected = 0;

function handle(cmd) {
  const placed = events.find((e) => e.type === "OrderPlaced" && e.orderId === cmd.orderId);
  if (cmd.type === "PlaceOrder") {
    if (cmd.amount <= 0 || placed) return console.log(`rejected ${cmd.orderId}`);
    events.push({ seq: events.length + 1, ...cmd, type: "OrderPlaced" });
  }
  if (cmd.type === "CancelOrder") {
    const cancelled = events.some((e) => e.type === "OrderCancelled" && e.orderId === cmd.orderId);
    if (!placed || cancelled) return console.log(`rejected cancel ${cmd.orderId}`);
    events.push({ seq: events.length + 1, type: "OrderCancelled", orderId: cmd.orderId, customer: placed.customer, amount: placed.amount });
  }
}

function apply(view, e) {
  const row = view.get(e.customer) ?? { orders: 0, total: 0 };
  const sign = e.type === "OrderPlaced" ? 1 : -1;
  view.set(e.customer, { orders: row.orders + sign, total: row.total + sign * e.amount });
}

function project() {
  for (const e of events.slice(projected)) apply(readModel, e);
  projected = events.length;
}

const show = (label, view) => console.log(label.padEnd(22), JSON.stringify(Object.fromEntries(view)));

handle({ type: "PlaceOrder", orderId: "o1", customer: "C1", amount: 1200 });
handle({ type: "PlaceOrder", orderId: "o2", customer: "C1", amount: 800 });
handle({ type: "PlaceOrder", orderId: "o3", customer: "C2", amount: 500 });
project();
show("after projector", readModel);
handle({ type: "PlaceOrder", orderId: "o4", customer: "C2", amount: 700 });
handle({ type: "CancelOrder", orderId: "o2" });
handle({ type: "PlaceOrder", orderId: "o5", customer: "C1", amount: 0 });
console.log(`events ${events.length} projected ${projected}`);
show("read model lagging", readModel);
project();
show("after projector", readModel);
const rebuilt = new Map();
for (const e of events) apply(rebuilt, e);
show("rebuilt by replay", rebuilt);
const snapshot = new Map();
for (const e of events.slice(0, 3)) apply(snapshot, e);
for (const e of events.slice(3)) apply(snapshot, e);
show("snapshot plus tail", snapshot);
```

Save the file as cqrs.mjs and run `node cqrs.mjs` in a terminal.

```plaintext
after projector        {"C1":{"orders":2,"total":2000},"C2":{"orders":1,"total":500}}
rejected o5
events 5 projected 3
read model lagging     {"C1":{"orders":2,"total":2000},"C2":{"orders":1,"total":500}}
after projector        {"C1":{"orders":1,"total":1200},"C2":{"orders":2,"total":1200}}
rebuilt by replay      {"C1":{"orders":1,"total":1200},"C2":{"orders":2,"total":1200}}
snapshot plus tail     {"C1":{"orders":1,"total":1200},"C2":{"orders":2,"total":1200}}
```

Here is what each part of the code does.

1. **handle** validates each command and rejects a zero amount or a double cancel.
2. Accepted commands only append events and never touch the read model.
3. **project** applies events after the last projected position.
4. Replay folds every event into a fresh map and the snapshot run starts from event 3.

![The read model shows one order for C2 until the projector runs again and then shows two orders](../images/cqrs/result.png)

*The board lags until the next projector run.*

Notice that replay and the snapshot give the same totals as the projector.

Try these changes yourself.

1. Add a second read model that counts orders per day from the same events.
2. Cancel order o4 and run the projector again.
3. Store a snapshot every 2 events and replay only the tail.

---

## 6. Interview Questions

These come up most.

| Question | Short Answer |
|---|---|
| Why split reads from writes? | Each side gets a shape and store suited to its job. |
| Why is the read model stale? | It is updated after the write from events so it is eventually consistent. |
| When is event sourcing a bad fit? | Simple CRUD with no audit need. |

---

## 7. Quick Revision

The lesson in five lines.

- Commands go to a validated normalized write model.
- Queries read denormalized views shaped for each screen.
- Projectors update read models from events so reads lag.
- Use CQRS for heavy and varied reads and skip it for simple CRUD.
- Event sourcing replays events into state and snapshots keep replay short.

The next lesson **Change Data Capture (CDC)** streams committed changes out of a database to feed read models like these.
