# Deadlocks

*Database Design › Transactions & Concurrency*

Source: https://algorithmxlr8.io/database-design/deadlocks

Pessimistic locking makes a transaction wait for a row. When two transactions wait on each other neither can ever finish. That frozen pair is a deadlock.

![Two transactions lock rows in opposite order and wait on each other until the database finds the cycle and rolls one back so the app can retry](../images/deadlocks/overview.png)

*From a frozen pair to a finished retry.*

You will learn how a deadlock forms and how databases break one and prevent it.

---

## 1. Understanding the Words

Three terms carry this lesson.

- **Deadlock:** Two or more transactions each hold a lock the other one needs.
- **Wait for graph:** A map where an arrow from T1 to T2 means T1 waits for a lock T2 holds.
- **Victim:** The transaction the database rolls back to break the cycle.

> 💡 **Think of It Like This**
> 
> Two cooks share a tiny kitchen. Cook one holds the only ladle and reaches for the big pot. Cook two holds the pot and reaches for the ladle. Both freeze until the head chef sends one cook out to start again.
> 
> **The cooks are transactions and the ladle and pot are rows. Standing still is the deadlock. The head chef is the detector and the cook sent out is the victim.**

---

## 2. How a Deadlock Forms

Picture two transfers between the same two accounts running at once.

```sql
-- T1
BEGIN;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;
UPDATE accounts SET balance = balance + 100 WHERE id = 2;

-- T2 at the same moment
BEGIN;
UPDATE accounts SET balance = balance - 50 WHERE id = 2;
UPDATE accounts SET balance = balance + 50 WHERE id = 1;
```

T1 locks row 1 and T2 locks row 2. Then T1 asks for row 2 and T2 asks for row 1. The wait for graph now has a loop.

![T1 holds row A and waits for row B while T2 holds row B and waits for row A which forms a cycle](../images/deadlocks/graph.png)

*A loop in the wait for graph is a deadlock.*

---

## 3. How the Database Breaks It

The database looks for cycles in its wait for graph and picks a victim.

| Database | What It Does |
|---|---|
| PostgreSQL | Checks for a cycle after waiting deadlock_timeout (1s by default) |
| PostgreSQL error | SQLSTATE 40P01 with the message deadlock detected |
| MySQL InnoDB | Detects the cycle at once and rolls back the smaller transaction |
| MySQL error | Error 1213 asking you to restart the transaction |

PostgreSQL waits first because most lock waits end on their own. The victim loses its work and the other transaction carries on.

---

## 4. Preventing Deadlocks

Most deadlocks come from opposite lock order.

1. **Lock in a consistent order.** Sort ids ascending and lock the lower id first in every code path.
2. **Keep transactions short.** Locks held briefly collide less.
3. **Take locks up front.** Lock every row you need at the start with one SELECT FOR UPDATE.
4. **Index foreign keys and filter columns.** Otherwise an update scans and locks extra rows.

```sql
BEGIN;
SELECT id FROM accounts WHERE id IN (1, 2) ORDER BY id FOR UPDATE;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;
UPDATE accounts SET balance = balance + 100 WHERE id = 2;
COMMIT;
```

![Both transactions sort ids first so T2 waits in line behind T1 and gets both rows after T1 commits](../images/deadlocks/ordered.png)

*Same order means a queue and never a loop.*

You still need a handler. Retry the whole transaction on 40P01 or 1213 using the same loop from the Isolation Levels lesson.

> **Golden Rule**
> 
> Golden Rule: lock rows in one agreed order everywhere and always retry a deadlock victim from BEGIN.

---

## 5. Seeing Who Blocks Whom

Row locks cover single rows while LOCK TABLE locks a whole table. PostgreSQL lists both in pg_locks and pg_stat_activity shows each query.

```sql
SELECT pid, pg_blocking_pids(pid) AS blocked_by, state, query
FROM   pg_stat_activity
WHERE  cardinality(pg_blocking_pids(pid)) > 0;
```

Each row shows a waiting session and the process ids that block it.

---

## 6. A Real Story: Stock Transfers That Froze

A hardware wholesaler in Rayagada moves stock between two warehouses about 400 times a day.

> 💡 **Step by Step**
> 
> - Owner Pramila Majhi saw transfers fail every evening with deadlock detected.
> - Developer Ashutosh Sabar found two code paths locking the warehouses in opposite order.
> - He locked the lower warehouse id first everywhere and added a retry on 40P01.
> - The failures dropped to zero.

---

## 7. A Tiny Lock Manager in Plain JavaScript

This demo checks the wait for graph on every wait.

The code needs Node.js 18 or newer. No packages are needed.

```js
const log = (s) => console.log(s);

function run(title, plan) {
  const owner = new Map();
  const waitsFor = new Map();
  log(title);
  for (const [tx, row] of plan) {
    if (row === "commit") {
      for (const [r, t] of owner) if (t === tx) owner.delete(r);
      log(`  ${tx} commits`);
      for (const [w, r] of waitsFor) if (!owner.has(r)) {
        owner.set(r, w);
        waitsFor.delete(w);
        log(`  ${w} gets ${r}`);
      }
      continue;
    }
    const holder = owner.get(row);
    if (!holder) {
      owner.set(row, tx);
      log(`  ${tx} locks ${row}`);
      continue;
    }
    waitsFor.set(tx, row);
    log(`  ${tx} wants ${row} held by ${holder}`);
    const path = [tx];
    let next = holder;
    while (next && !path.includes(next)) {
      path.push(next);
      next = owner.get(waitsFor.get(next));
    }
    if (next === tx) {
      const victim = [...path].sort().at(-1);
      log(`  cycle found: ${[...path, tx].join(" waits for ")}`);
      log(`  ${victim} is the victim and rolls back`);
      return;
    }
  }
  log("  no cycle and both transactions finish");
}

run("Opposite order", [
  ["T1", "row 1"], ["T2", "row 2"], ["T1", "row 2"], ["T2", "row 1"],
]);
log("");
run("Ascending order", [
  ["T1", "row 1"], ["T2", "row 1"], ["T1", "row 2"], ["T1", "commit"],
  ["T2", "row 2"], ["T2", "commit"],
]);
```

Save the file as deadlocks.mjs and run `node deadlocks.mjs` in a terminal.

```plaintext
Opposite order
  T1 locks row 1
  T2 locks row 2
  T1 wants row 2 held by T2
  T2 wants row 1 held by T1
  cycle found: T2 waits for T1 waits for T2
  T2 is the victim and rolls back

Ascending order
  T1 locks row 1
  T2 wants row 1 held by T1
  T1 locks row 2
  T1 commits
  T2 gets row 1
  T2 locks row 2
  T2 commits
  no cycle and both transactions finish
```

Here is what each part of the code does.

1. **owner** maps each row to the transaction holding it and **waitsFor** maps a waiting transaction to the row it wants.
2. Each wait walks from holder to holder. Coming back to the start means a cycle.
3. The highest name becomes the victim and a commit hands rows to waiters.

Try these changes yourself.

1. Add a T3 that makes a cycle of three.
2. Pick the victim holding the fewest locks.
3. Retry the victim after its rollback.

---

## 8. Interview Questions

These come up most.

| Question | Short Answer |
|---|---|
| What is a deadlock? | Two transactions each hold a lock the other needs so neither can finish. |
| How does a database detect one? | It finds a cycle in the wait for graph and rolls back a victim. |
| How do you prevent deadlocks? | Lock in a consistent order and keep transactions short with indexed filters. |

---

## 9. Quick Revision

The lesson in five lines.

- A deadlock is a cycle of transactions waiting on each other.
- PostgreSQL checks after deadlock_timeout and raises 40P01.
- InnoDB detects at once and raises error 1213.
- Consistent lock order and short transactions prevent most deadlocks.
- Retry the victim and use pg_blocking_pids to find blockers.

This completes Module 9. The next lesson **Database Replication** starts Module 10 by copying data to more servers.
