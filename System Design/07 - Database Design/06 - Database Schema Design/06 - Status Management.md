# Status Management

*Database Design › Database Schema Design*

Source: https://algorithmxlr8.io/database-design/status-management

An order is placed and then paid and packed and shipped and delivered. Loan applications and support tickets walk similar paths. The schema must answer two questions about such a row. Where is it now and how did it get there? Get it wrong and orders end up shipped and cancelled at once. Two staff ship the same parcel and nobody knows how long anything waits.

![Placed then paid then packed then shipped then delivered. An order unpaid after 48 hours is cancelled. Delivered and cancelled are terminal](../images/status-management/overview.png)

*Six states and five legal moves.*

This lesson compares flags with one status column and four ways to store it. Then come allowed moves and terminal states and guarded updates. Timestamps and history tables and a time in state report follow. A mirror workshop in Aranmula and a SQLite demo close it.

---

## 1. Understanding the Words

These words come up whenever a row has a life of its own.

| Term | Meaning |
|---|---|
| Status | The column that says where a row is in its life now |
| Lifecycle | Every status a row can pass through |
| State machine | A fixed list of states and the moves allowed between them |
| Transition | One allowed move such as packed to shipped |
| Terminal state | A state with no move out such as delivered |
| Guarded update | An UPDATE whose WHERE names the status it expects |
| Status history | One row per change with both statuses and the time |
| Time in state | How long a row stayed in one status |

> 💡 **Think of It Like This**
> 
> Think about a game of Ludo at home on a winter evening. Each token sits in one place only. It is in the yard or on the track or in the home lane or at home. Nobody keeps four ticks per token.
> 
> The rules decide every move. A token leaves the yard only on a six. A cut sends it back and that backward move is allowed. Once home it never moves again.
> 
> You plan to move your blue token from square 20. Before your turn your cousin cuts it so that move must fail. The board shows only where tokens are now. Who sat longest in the yard needs a written log of turns.
> 
> **The token's place is the status column and four ticks are flags. The rule card is the transitions table and home is a terminal state. Moving from 20 only if the token is still there is a guarded UPDATE. The board is the current status and the log is the history table.**

---

## 2. One Status Column Instead of Flags

A lifecycle often grows one boolean at a time. The first release has is_paid. Then is_shipped arrives and later is_cancelled.

```sql
CREATE TABLE orders (
  id           bigint  PRIMARY KEY,
  is_paid      boolean NOT NULL DEFAULT false,
  is_shipped   boolean NOT NULL DEFAULT false,
  is_cancelled boolean NOT NULL DEFAULT false
);
```

Three flags give eight combinations. Only four of them describe a real order and nothing stops the other four.

![Three flag columns. All zero means placed and paid plus shipped means on its way. All three set or shipped without paid are impossible](../images/status-management/flags.png)

*Two rows the business can never produce.*

- **Impossible rows.** Shipped and cancelled at once or shipped and never paid.
- **Every reader decodes.** A pending list needs `is_paid AND NOT is_shipped AND NOT is_cancelled` and one screen will forget a flag.
- **Every new state adds a flag.** Packed and delivered need two more and the combinations double each time.

One status column holds one value so a row has one state. Booleans still suit independent facts like a gift wrap. Two lifecycles that truly move apart such as an invoice and a delivery get a status column each.

> **Golden Rule**
> 
> Store a lifecycle in a single status column with a closed list of values. A set of booleans will one day disagree with itself.

---

## 3. Four Ways to Store a Status

The Check Constraints lesson picked between CHECK and ENUM and lookup tables by who changes the list. Here is what each one costs once the table is large and years old.

**Text with a CHECK.** It works the same in PostgreSQL and SQLite and in MySQL from 8.0.16. Values stay readable in every query and export.

```sql
status text NOT NULL DEFAULT 'placed'
  CONSTRAINT orders_status_valid
  CHECK (status IN ('placed', 'paid', 'packed', 'shipped', 'delivered', 'cancelled'))
```

**A PostgreSQL ENUM.** The type lists the values in lifecycle order. Each value takes 4 bytes on disk and sorting follows the declared order.

```sql
CREATE TYPE order_status AS ENUM
  ('placed', 'paid', 'packed', 'shipped', 'delivered', 'cancelled');

status order_status NOT NULL DEFAULT 'placed'

ALTER TYPE order_status ADD VALUE 'on_hold' AFTER 'paid';
ALTER TYPE order_status RENAME VALUE 'packed' TO 'ready';
```

- **Adding is easy.** ADD VALUE is one quick statement. Before PostgreSQL 12 it could not run inside a transaction block. From 12 it can but the value is unusable until that transaction commits.
- **Renaming is one statement** since PostgreSQL 10. Any app still sending the old word fails from that moment.
- **Removing has no statement.** You build a new type and move the column to it. That rewrites the table under a lock that blocks reads and writes.

**A MySQL ENUM.** Each row stores the position of its value in 1 or 2 bytes.

```sql
status ENUM('placed', 'paid', 'packed', 'shipped', 'delivered', 'cancelled')
  NOT NULL DEFAULT 'placed'
```

- Adding at the end of the list can run instantly or in place while the storage size stays the same.
- Adding in the middle or removing copies the table. In strict mode removal fails while a row holds that value.
- A number is read as a position so `SET status = 3` stores packed.

**A lookup table.** Each status becomes a row that can carry a label and a sort order and a terminal flag. Use the readable code itself as the key so queries still say `status = 'packed'` without a join.

```sql
CREATE TABLE order_statuses (
  code        text    PRIMARY KEY,
  label       text    NOT NULL,
  sort_order  int     NOT NULL UNIQUE,
  is_terminal boolean NOT NULL
);

INSERT INTO order_statuses VALUES
  ('placed',    'Order placed',     1, false),
  ('paid',      'Payment received', 2, false),
  ('packed',    'Packed',           3, false),
  ('shipped',   'With the courier', 4, false),
  ('delivered', 'Delivered',        5, true),
  ('cancelled', 'Cancelled',        6, true);

ALTER TABLE orders
  ADD CONSTRAINT orders_status_fk
  FOREIGN KEY (status) REFERENCES order_statuses (code);
```

| Way | Changing the List | Fits When |
|---|---|---|
| Text with CHECK | Drop and add the constraint | The code drives each state on any database |
| PostgreSQL ENUM | Add is quick and removal needs a new type | The list only grows |
| MySQL ENUM | Add at the end is cheap | The list never shrinks |
| Lookup table | Insert a row or mark one unused | States carry labels or other tables point at them |

---

## 4. The Lifecycle Is a State Machine

A CHECK limits which values a row may hold. It never sees the old row so it cannot limit which value follows which. Module 3 pointed to a trigger for that gap.

Write the allowed moves down as data.

```sql
CREATE TABLE order_transitions (
  from_status text NOT NULL REFERENCES order_statuses (code),
  to_status   text NOT NULL REFERENCES order_statuses (code),
  PRIMARY KEY (from_status, to_status)
);

INSERT INTO order_transitions VALUES
  ('placed', 'paid'), ('placed', 'cancelled'),
  ('paid', 'packed'), ('packed', 'shipped'),
  ('shipped', 'delivered');
```

A trigger then refuses any move that is not in the table.

```sql
CREATE FUNCTION orders_check_move() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM order_transitions
    WHERE from_status = OLD.status AND to_status = NEW.status
  ) THEN
    RAISE EXCEPTION 'order % cannot move from % to %', OLD.id, OLD.status, NEW.status
      USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER orders_legal_move
BEFORE UPDATE OF status ON orders
FOR EACH ROW
WHEN (OLD.status IS DISTINCT FROM NEW.status)
EXECUTE FUNCTION orders_check_move();
```

Three places can hold the rule.

| Where | Strength | Weakness |
|---|---|---|
| Transitions table and trigger | Every client obeys it including scripts and admin tools | Logic lives in the database and needs its own tests |
| Trigger with the moves in its code | No extra table | A new move means replacing the function |
| App code only | Easy to test and can add rules such as only a manager may cancel | A script or a second service can skip it |

Many teams keep the table and trigger as the floor and add role rules in the app. The same rows also decide which buttons an order screen shows.

---

## 5. Terminal States

A terminal state has no move out. Delivered and cancelled end an order's life.

- It never appears as from_status so the trigger refuses every move out.
- Mark it with is_terminal in the lookup table so reports never hard code the list.
- Reopening means a new row. A repeat purchase is a fresh order that points to the old one.

---

## 6. Guarded Updates Stop Races

Two people can act on the same row at the same moment. Both read packed and both press Ship.

```sql
UPDATE orders
SET status = 'shipped', shipped_at = now()
WHERE id = 104 AND status = 'packed';
```

The WHERE names the status the user saw. The first UPDATE changes 1 row. In PostgreSQL the second waits for the first to commit and then checks its WHERE again on the new row. It now finds shipped and changes 0 rows.

![Tablet 1 changes 1 row and books the courier. Tablet 2 sends the same statement later and changes 0 rows](../images/status-management/race.png)

*Only the first tablet wins the move.*

The app must read the count and act on it.

```js
const res = await pool.query(
  `UPDATE orders SET status = 'shipped', shipped_at = now()
   WHERE id = $1 AND status = 'packed'`,
  [orderId]
);
if (res.rowCount === 0) {
  return { ok: false, message: "This order has already moved. Refresh to see its status." };
}
await bookCourier(orderId);
```

Claim the move first and book the courier after. A plain `WHERE id = 104` changes 1 row both times. Module 9 extends this idea to any edit as optimistic locking.

---

## 7. Timestamps per State or a History Table

The status says where a row is now. Support and reports also ask when it got there.

```sql
ALTER TABLE orders
  ADD COLUMN paid_at    timestamptz,
  ADD COLUMN shipped_at timestamptz,
  ADD CONSTRAINT orders_paid_has_time
    CHECK (status IN ('placed', 'cancelled') OR paid_at IS NOT NULL),
  ADD CONSTRAINT orders_shipped_has_time
    CHECK (status NOT IN ('shipped', 'delivered') OR shipped_at IS NOT NULL);
```

These are the if then checks from Module 3. A shipped row can no longer lack a shipped time. A history table keeps every change instead.

```sql
CREATE TABLE order_status_history (
  id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id    bigint NOT NULL REFERENCES orders (id),
  from_status text,
  to_status   text NOT NULL,
  changed_at  timestamptz NOT NULL DEFAULT now(),
  changed_by  bigint
);

CREATE FUNCTION orders_log_move() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO order_status_history (order_id, from_status, to_status, changed_by)
  VALUES (NEW.id, OLD.status, NEW.status, NEW.updated_by);
  RETURN NULL;
END;
$$;

CREATE TRIGGER orders_history
AFTER UPDATE OF status ON orders
FOR EACH ROW
WHEN (OLD.status IS DISTINCT FROM NEW.status)
EXECUTE FUNCTION orders_log_move();
```

A matching AFTER INSERT trigger writes the first row with an empty from_status.

- **Timestamp Columns**: Fast to read and easy to print on an invoice. They hold only the latest time and each new state needs a column.
- **History Table**: Keeps every move with who made it and when. It grows by one row per change.

Most real schemas keep both. The columns serve busy screens and the history serves reports and support calls.

---

## 8. Time Spent in Each State

Every history row starts a state and the next row for the same order ends it.

```sql
SELECT to_status AS status,
       round(avg(extract(epoch FROM left_at - changed_at))::numeric / 3600, 1) AS avg_hours
FROM (
  SELECT to_status, changed_at,
         lead(changed_at) OVER (PARTITION BY order_id ORDER BY changed_at, id) AS left_at
  FROM order_status_history
) moves
WHERE left_at IS NOT NULL
GROUP BY to_status;
```

![Order 104 moved from placed to paid after half an hour. It spent 48 hours in paid and 4.5 hours in packed](../images/status-management/history.png)

*The gap between two rows is the time in a state.*

LEAD came up in Module 5. Rows with no next move are still in their state so the query skips them.

Screens like show all paid orders filter on status and Module 7 shows how a partial index on the open states keeps them fast.

---

## 9. A Real Story: Shipped and Cancelled at Once

Aranmula is a temple village on the banks of the Pampa in Pathanamthitta district of Kerala. Its families make mirrors from polished metal instead of glass.

One family workshop sells about 600 mirrors a month online and three times that before Onam. Owner Sreelekha Panicker prices them from ₹3,500 to ₹18,000. Buyers pay by a UPI link and a nightly job cancels orders unpaid after 48 hours.

The orders table had is_paid and is_shipped and is_cancelled. In August 2026 the Onam rush brought three problems at once.

- A packing screen change dropped the paid filter and 23 unpaid orders shipped. The nightly job then cancelled them. Buyers held a mirror the app called cancelled.
- Two packers tapped Ship on the same order and two courier pickups were booked. It happened 11 times in two weeks.
- Sreelekha asked how long paid orders waited for packing. A flag has no time so nobody knew.

Developer Anoop Thampi rebuilt the lifecycle over two weekends.

> 💡 **Step by Step**
> 
> - He added a status column with six values filled from the flags. The 23 broken rows were matched to courier records.
> - A lookup table held labels and is_terminal. A transitions table listed five legal moves and a trigger refused the rest.
> - Every button became a guarded UPDATE. Zero rows meant a message and no courier booking.
> - The cancel job now ran `WHERE status = 'placed'` so it could never touch a shipped order.
> - paid_at and shipped_at stayed for invoices with checks tying them to the status.
> - A trigger logged every move and a weekly report showed hours in each state.

![A guarded UPDATE first and then the transitions check. Legal moves write a history row for the weekly report](../images/status-management/after.png)

*Every move now passes the same gates.*

The first report showed paid orders waiting 36 hours for packing. Sreelekha moved one polisher to packing on rush days and the wait fell to 9 hours. No order has been shipped and cancelled since.

---

## 10. Watch the Lifecycle Rules Work in SQLite

This demo replays the story on five orders with fixed times.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec("PRAGMA foreign_keys = ON");

const attempt = (label, fn) => {
  try {
    const changes = fn();
    console.log(`  ${label}: saved (${changes} row)`);
  } catch (e) {
    console.log(`  ${label}: refused (${e.message})`);
  }
};

console.log("1. Three flags allow impossible rows");
db.exec(`
  CREATE TABLE orders_flags (
    id           INTEGER PRIMARY KEY,
    is_paid      INTEGER NOT NULL CHECK (is_paid IN (0, 1)),
    is_shipped   INTEGER NOT NULL CHECK (is_shipped IN (0, 1)),
    is_cancelled INTEGER NOT NULL CHECK (is_cancelled IN (0, 1))
  );
`);
const flagRow = db.prepare("INSERT INTO orders_flags VALUES (?, ?, ?, ?)");
attempt("order 1 shipped and cancelled", () => flagRow.run(1, 1, 1, 1).changes);
attempt("order 2 shipped and never paid", () => flagRow.run(2, 0, 1, 0).changes);
console.log("  8 combinations of three flags and only 4 are real states");
console.log("");

db.exec(`
  CREATE TABLE orders (
    id        INTEGER PRIMARY KEY,
    city      TEXT NOT NULL,
    status    TEXT NOT NULL
              CONSTRAINT orders_status_valid
              CHECK (status IN ('placed', 'paid', 'packed', 'shipped', 'delivered', 'cancelled')),
    status_at TEXT NOT NULL,
    label     TEXT
  );

  CREATE TABLE order_transitions (
    from_status TEXT NOT NULL,
    to_status   TEXT NOT NULL,
    PRIMARY KEY (from_status, to_status)
  );

  INSERT INTO order_transitions VALUES
    ('placed', 'paid'), ('placed', 'cancelled'), ('paid', 'packed'),
    ('packed', 'shipped'), ('shipped', 'delivered');

  CREATE TRIGGER orders_legal_move
  BEFORE UPDATE OF status ON orders
  FOR EACH ROW
  WHEN NEW.status <> OLD.status AND NOT EXISTS (
    SELECT 1 FROM order_transitions
    WHERE from_status = OLD.status AND to_status = NEW.status
  )
  BEGIN
    SELECT RAISE(ABORT, 'illegal status move');
  END;

  CREATE TABLE order_status_history (
    id          INTEGER PRIMARY KEY,
    order_id    INTEGER NOT NULL REFERENCES orders (id),
    from_status TEXT,
    to_status   TEXT NOT NULL,
    changed_at  TEXT NOT NULL
  );

  CREATE TRIGGER orders_history_insert
  AFTER INSERT ON orders
  FOR EACH ROW
  BEGIN
    INSERT INTO order_status_history (order_id, from_status, to_status, changed_at)
    VALUES (NEW.id, NULL, NEW.status, NEW.status_at);
  END;

  CREATE TRIGGER orders_history_update
  AFTER UPDATE OF status ON orders
  FOR EACH ROW
  WHEN NEW.status <> OLD.status
  BEGIN
    INSERT INTO order_status_history (order_id, from_status, to_status, changed_at)
    VALUES (NEW.id, OLD.status, NEW.status, NEW.status_at);
  END;
`);

const place = db.prepare("INSERT INTO orders (id, city, status, status_at) VALUES (?, ?, ?, ?)");
const move = db.prepare("UPDATE orders SET status = ?, status_at = ? WHERE id = ? AND status = ?");
const step = (id, from, to, at) => move.run(to, at, id, from).changes;

console.log("2. One status column with a CHECK");
attempt("order 100 as dispatched", () => place.run(100, "Kochi", "dispatched", "2026-08-10 08:00").changes);
attempt("order 100 as Shipped with a capital S", () => place.run(100, "Kochi", "Shipped", "2026-08-10 08:00").changes);
attempt("order 101 as placed", () => place.run(101, "Kochi", "placed", "2026-08-10 09:00").changes);
console.log("");

place.run(102, "Chennai", "placed", "2026-08-10 10:00");
place.run(103, "Pune", "placed", "2026-08-11 08:00");
place.run(104, "Bengaluru", "placed", "2026-08-11 12:00");
place.run(105, "Mumbai", "placed", "2026-08-12 09:00");

step(101, "placed", "paid", "2026-08-10 09:20");
step(101, "paid", "packed", "2026-08-11 15:20");
step(101, "packed", "shipped", "2026-08-12 11:20");
step(101, "shipped", "delivered", "2026-08-14 17:20");
step(102, "placed", "paid", "2026-08-10 22:00");
step(102, "paid", "packed", "2026-08-12 10:00");
step(102, "packed", "shipped", "2026-08-12 18:00");
step(102, "shipped", "delivered", "2026-08-15 12:00");
step(103, "placed", "cancelled", "2026-08-13 08:00");
step(104, "placed", "paid", "2026-08-11 12:30");
step(104, "paid", "packed", "2026-08-13 12:30");

console.log("3. A transitions table and a trigger");
attempt("105 placed to shipped", () => step(105, "placed", "shipped", "2026-08-12 09:05"));
attempt("101 delivered back to packed", () => step(101, "delivered", "packed", "2026-08-15 10:00"));
attempt("103 cancelled to packed", () => step(103, "cancelled", "packed", "2026-08-15 10:00"));
attempt("105 placed to paid", () => step(105, "placed", "paid", "2026-08-12 09:10"));
const terminal = db.prepare(`
  SELECT group_concat(s, ', ') AS list FROM (
    SELECT DISTINCT to_status AS s FROM order_transitions
    WHERE to_status NOT IN (SELECT from_status FROM order_transitions)
    ORDER BY s
  )
`).get().list;
console.log(`  terminal states with no move out: ${terminal}`);
console.log("");

step(105, "paid", "packed", "2026-08-13 16:00");

console.log("4. Two tablets ship the same packed order");
const blind = db.prepare("UPDATE orders SET status = 'shipped', status_at = ?, label = ? WHERE id = ?");
const first = blind.run("2026-08-13 17:30", "LBL-7701", 105).changes;
const second = blind.run("2026-08-13 17:30", "LBL-7702", 105).changes;
console.log(`  without a guard on 105: tablet 1 changed ${first} row and tablet 2 changed ${second} row`);
console.log(`  order 105 now holds ${db.prepare("SELECT label FROM orders WHERE id = 105").get().label} and label LBL-7701 is lost`);
const guarded = db.prepare("UPDATE orders SET status = 'shipped', status_at = ?, label = ? WHERE id = ? AND status = 'packed'");
const g1 = guarded.run("2026-08-13 17:00", "LBL-7703", 104).changes;
const g2 = guarded.run("2026-08-13 17:00", "LBL-7704", 104).changes;
console.log(`  with the guard on 104: tablet 1 changed ${g1} row and tablet 2 changed ${g2} rows`);
console.log(`  tablet 2 shows Already shipped and order 104 keeps ${db.prepare("SELECT label FROM orders WHERE id = 104").get().label}`);
console.log("");

console.log("5. History rows written by the trigger for order 104");
for (const h of db.prepare("SELECT from_status, to_status, changed_at FROM order_status_history WHERE order_id = 104 ORDER BY id").all()) {
  console.log(`  ${h.changed_at}  ${(h.from_status ?? "none").padEnd(7)} to ${h.to_status}`);
}
const total = db.prepare("SELECT count(*) AS n FROM order_status_history").get().n;
console.log(`  ${total} history rows for 5 orders and the refused moves left none`);
console.log("");

console.log("6. Average hours spent in each state");
const report = db.prepare(`
  WITH moves AS (
    SELECT to_status AS status, changed_at,
           LEAD(changed_at) OVER (PARTITION BY order_id ORDER BY id) AS left_at
    FROM order_status_history
  )
  SELECT status, count(*) AS orders,
         printf('%.1f', avg((julianday(left_at) - julianday(changed_at)) * 24)) AS hours
  FROM moves
  WHERE left_at IS NOT NULL
  GROUP BY status
  ORDER BY CASE status WHEN 'placed' THEN 1 WHEN 'paid' THEN 2 WHEN 'packed' THEN 3 ELSE 4 END
`).all();
for (const r of report) console.log(`  ${r.status.padEnd(8)} ${String(r.hours).padStart(5)} hours across ${r.orders} orders`);
const open = db.prepare("SELECT group_concat(id || ' ' || status, ', ') AS list FROM orders WHERE status NOT IN ('delivered', 'cancelled')").get().list;
console.log(`  still open: ${open}`);
```

Save the file as status_management.mjs and run `node status_management.mjs` in a terminal.

```plaintext
1. Three flags allow impossible rows
  order 1 shipped and cancelled: saved (1 row)
  order 2 shipped and never paid: saved (1 row)
  8 combinations of three flags and only 4 are real states

2. One status column with a CHECK
  order 100 as dispatched: refused (CHECK constraint failed: orders_status_valid)
  order 100 as Shipped with a capital S: refused (CHECK constraint failed: orders_status_valid)
  order 101 as placed: saved (1 row)

3. A transitions table and a trigger
  105 placed to shipped: refused (illegal status move)
  101 delivered back to packed: refused (illegal status move)
  103 cancelled to packed: refused (illegal status move)
  105 placed to paid: saved (1 row)
  terminal states with no move out: cancelled, delivered

4. Two tablets ship the same packed order
  without a guard on 105: tablet 1 changed 1 row and tablet 2 changed 1 row
  order 105 now holds LBL-7702 and label LBL-7701 is lost
  with the guard on 104: tablet 1 changed 1 row and tablet 2 changed 0 rows
  tablet 2 shows Already shipped and order 104 keeps LBL-7703

5. History rows written by the trigger for order 104
  2026-08-11 12:00  none    to placed
  2026-08-11 12:30  placed  to paid
  2026-08-13 12:30  paid    to packed
  2026-08-13 17:00  packed  to shipped
  20 history rows for 5 orders and the refused moves left none

6. Average hours spent in each state
  placed    12.2 hours across 5 orders
  paid      36.2 hours across 4 orders
  packed     8.5 hours across 4 orders
  shipped   60.0 hours across 2 orders
  still open: 104 shipped, 105 shipped
```

Here is what each part of the code does.

1. **orders_flags.** Three flag columns that accept any mix.
2. **orders.** A status column with a named CHECK and the time of the last move.
3. **The transitions trigger.** Aborts any change not listed as a row.
4. **step.** A guarded UPDATE that returns the rows changed.
5. **The two tablets.** Both read packed before either writes.
6. **The history triggers.** Log the first status and every real change.
7. **The report.** LEAD finds when each state ended.

Shipped with a capital S was refused because CHECK compares exact text. Order 105 lost its first label silently while 104 kept its own. The cancelled order's 48 hours pull the placed average up to 12.2.

Try these changes yourself.

1. Give orders paid_at and shipped_at columns and fill them from the history trigger.
2. Add an on_hold state between paid and packed with two new transitions and replay order 105.
3. Add an updated_by column to orders and copy it into each history row.

---

## 11. Common Mistakes

These show up in most schemas where rows move through states.

- A new boolean for every new state.
- A status column with no closed list so typos get in.
- Checking moves in one screen while scripts write freely.
- An UPDATE by id alone that ignores the rows affected.
- Moving a terminal row back instead of creating a new one.
- Keeping no history and then being asked how long orders wait.

---

## 12. Interview Questions

These come up in schema design and backend rounds.

| Question | Short Answer |
|---|---|
| Why not several boolean flags? | They allow combinations that cannot happen. |
| CHECK or ENUM or lookup table? | CHECK for a list the code drives. ENUM for a list that only grows. A lookup table when states carry data. |
| How do you drop a PostgreSQL ENUM value? | Build a new type and move the column to it. The table is rewritten. |
| How do you stop illegal moves? | A transitions table checked by a BEFORE UPDATE trigger. |
| How do you stop two users shipping one order? | Name the old status in the WHERE and treat 0 rows as already moved. |
| What is a terminal state? | A state with no move out. |
| Timestamp columns or a history table? | Columns for the latest time and a history table for every change. |
| How do you report time in each state? | LEAD over the history and average the gaps. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- A lifecycle belongs in one status column and not in flags.
- CHECK and ENUM and lookup tables differ most in how the list changes.
- A transitions table and a trigger refuse illegal moves.
- Terminal states have no move out.
- A guarded UPDATE with a rows affected check stops races.
- Timestamp columns give the latest time and a history table gives every change.
- LEAD over the history shows how long rows wait in each state.

The next lesson **Schema Migration** shows how to ship changes such as a new status value to a live database safely.
