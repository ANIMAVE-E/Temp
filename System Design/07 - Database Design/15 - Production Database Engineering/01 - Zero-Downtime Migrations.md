# Zero-Downtime Migrations

*Database Design › Production Database Engineering*

Source: https://algorithmxlr8.io/database-design/zero-downtime-migrations

Most schema changes finish in milliseconds. The danger is the queue that forms while they wait for a lock.

![ALTER waits behind a long SELECT and new queries pile up behind the ALTER](../images/zero-downtime-migrations/overview.png)

*One waiting ALTER can freeze a busy table.*

You will learn why DDL causes downtime and how to prevent it. Schema Migration covered migration files and Schema Evolution covered expand and contract.

---

## 1. Understanding the Words

Three terms carry this lesson.

- **ACCESS EXCLUSIVE:** The strongest PostgreSQL lock. Even a plain SELECT must wait for it.
- **Lock queue:** Sessions waiting in line for a lock on one table.
- **lock_timeout:** How long a statement may wait for a lock before it fails.

> 💡 **Think of It Like This**
> 
> A road roller needs an empty road. It waits behind one slow lorry and every scooter stacks up behind it. A smart crew pulls aside after three minutes and returns at night.
> 
> **Lorry means long query. Roller means ALTER. Scooters mean new queries. Pulling aside means lock_timeout.**

---

## 2. Why the Table Freezes

Most forms of ALTER TABLE take an ACCESS EXCLUSIVE lock.

A report holds a shared lock for ten minutes and the ALTER waits. PostgreSQL grants locks in order so every new SELECT queues behind the waiting ALTER. A 5 millisecond change freezes the table for ten minutes.

```sql
SET lock_timeout = '3s';
ALTER TABLE orders ADD COLUMN coupon_code text;
```

![ALTER waits at most three seconds for its lock then fails and is retried later](../images/zero-downtime-migrations/timeout.png)

*Fail fast so traffic keeps moving.*

The runner catches the error and retries after a pause.

---

## 3. Safe and Unsafe Operations

Some changes are instant and others rewrite or scan the table under the lock.

| Change | What happens | Safe way |
|---|---|---|
| Add a nullable column | Catalog change only | Safe |
| Add a column with a constant default | No rewrite since PostgreSQL 11 | Safe |
| CREATE INDEX | Blocks writes during the build | CREATE INDEX CONCURRENTLY |
| Add a foreign key or CHECK | Scans every row under a heavy lock | NOT VALID then VALIDATE |
| Change a column type | Most types rewrite the table | Expand and contract |
| SET NOT NULL directly | Full scan under ACCESS EXCLUSIVE | Valid CHECK first |

```sql
CREATE INDEX CONCURRENTLY idx_orders_phone ON orders (phone);
ALTER TABLE orders ADD CONSTRAINT orders_store_fk
  FOREIGN KEY (store_id) REFERENCES stores (id) NOT VALID;
ALTER TABLE orders VALIDATE CONSTRAINT orders_store_fk;
ALTER TABLE orders ADD CONSTRAINT orders_phone_nn
  CHECK (phone IS NOT NULL) NOT VALID;
ALTER TABLE orders VALIDATE CONSTRAINT orders_phone_nn;
ALTER TABLE orders ALTER COLUMN phone SET NOT NULL;
ALTER TABLE orders DROP CONSTRAINT orders_phone_nn;
```

CONCURRENTLY cannot run in a transaction and a failed build leaves an invalid index to drop. VALIDATE allows reads and writes. Since PostgreSQL 12 a valid CHECK lets SET NOT NULL skip its scan.

![Add a CHECK as NOT VALID then validate it so SET NOT NULL can skip the scan](../images/zero-downtime-migrations/notnull.png)

*NOT NULL without a long scan.*

Large backfills run in batches of a few thousand rows with pauses so replicas keep up.

> **Golden Rule**
> 
> Golden Rule: every DDL in production runs with lock_timeout and a retry.

---

## 4. MySQL Has Its Own Tools

MySQL solves the same problem differently.

- **ALGORITHM=INSTANT:** Metadata only so adding a column is instant in MySQL 8.
- **ALGORITHM=INPLACE:** Rebuilds inside InnoDB and with LOCK=NONE keeps writes flowing.
- **gh-ost:** Copies into a shadow table and follows the binlog before a quick cut over.
- **pt-online-schema-change:** Copies into a shadow table using triggers and then renames it.

---

## 5. A Real Story: The Frozen Orders Table

A medicine delivery app in Bettiah has 6 crore orders.

> 💡 **Step by Step**
> 
> - Developer Pranshu Mishra ran an ALTER during a 12 minute finance report.
> - Checkout froze and owner Saanvika Jha watched orders fail.
> - The next release used a 3 second lock_timeout and passed on its second attempt.

---

## 6. Simulating the Lock Queue

The demo replays the freeze with fixed times and then with a timeout of 3 units.

The code needs Node.js 18 or newer. No packages are needed.

```js
const LONG_SELECT_END = 10;
const ALTER_ARRIVES = 1;
const ALTER_TAKES = 1;
const RETRY_AT = 12;
const selects = [2, 3, 4, 5, 6, 7, 8, 9];

function simulate(lockTimeout) {
  console.log(lockTimeout ? `With lock_timeout = ${lockTimeout}` : "Without lock_timeout");
  console.log(`t=0  long SELECT takes a shared lock until t=${LONG_SELECT_END}`);
  console.log(`t=${ALTER_ARRIVES}  ALTER asks for an exclusive lock and waits`);
  const giveUpAt = lockTimeout ? ALTER_ARRIVES + lockTimeout : Infinity;
  let queueOpensAt;
  if (LONG_SELECT_END <= giveUpAt) {
    queueOpensAt = LONG_SELECT_END + ALTER_TAKES;
    console.log(`t=${LONG_SELECT_END} ALTER gets the lock and finishes at t=${queueOpensAt}`);
  } else {
    queueOpensAt = giveUpAt;
    console.log(`t=${giveUpAt}  ALTER gives up and leaves the queue`);
  }
  let blocked = 0;
  let worst = 0;
  for (const t of selects) {
    const wait = Math.max(0, queueOpensAt - t);
    if (wait > 0) blocked++;
    worst = Math.max(worst, wait);
  }
  console.log(`new SELECTs blocked: ${blocked} of ${selects.length}, longest wait: ${worst} units`);
  if (lockTimeout && queueOpensAt === giveUpAt) {
    const start = Math.max(RETRY_AT, LONG_SELECT_END);
    console.log(`t=${RETRY_AT} ALTER retried, lock free, done at t=${start + ALTER_TAKES}`);
  }
  console.log("");
}

simulate(0);
simulate(3);
```

Save the file as zero-downtime-migrations.mjs and run `node zero-downtime-migrations.mjs` in a terminal.

```plaintext
Without lock_timeout
t=0  long SELECT takes a shared lock until t=10
t=1  ALTER asks for an exclusive lock and waits
t=10 ALTER gets the lock and finishes at t=11
new SELECTs blocked: 8 of 8, longest wait: 9 units

With lock_timeout = 3
t=0  long SELECT takes a shared lock until t=10
t=1  ALTER asks for an exclusive lock and waits
t=4  ALTER gives up and leaves the queue
new SELECTs blocked: 2 of 8, longest wait: 2 units
t=12 ALTER retried, lock free, done at t=13
```

Here is what each part of the code does.

1. The long SELECT runs from time 0 to 10.
2. The ALTER arrives at time 1 and later SELECTs queue behind it.
3. Without a timeout the queue opens at time 11.
4. With the timeout the ALTER leaves at time 4 and the retry at 12 succeeds.

Notice that blocked queries drop from 8 to 2.

Try these changes yourself.

1. Raise the timeout to 10 and watch the freeze come back.
2. Make the long SELECT end at time 15.
3. Retry at time 8 and see it fail.

---

## 7. Before You Run It in Production

Check these every time.

- Know the lock each statement takes and whether it rewrites or scans.
- Use lock_timeout with a retry loop.
- Check pg_stat_activity for long queries.
- Time it on a copy with production size data.
- Batch backfills and watch replica lag.

---

## 8. Interview Questions

These come up most.

| Question | Short Answer |
|---|---|
| Why can a fast ALTER cause an outage? | New queries queue behind it while it waits. |
| How do you add an index without blocking writes? | CREATE INDEX CONCURRENTLY outside a transaction. |
| How do you add NOT NULL to a huge table? | Validate a NOT VALID CHECK first and then SET NOT NULL. |

---

## 9. Quick Revision

The lesson in five lines.

- ALTER TABLE takes ACCESS EXCLUSIVE and a waiting ALTER blocks new queries.
- lock_timeout with retries turns a freeze into a short failure.
- Nullable columns and constant defaults are fast since PostgreSQL 11.
- Build indexes CONCURRENTLY and add constraints unvalidated first.
- Type changes rewrite tables and backfills run in batches.

This completes Module 15 and the Database Design course. You can now design a schema and change it live without downtime.
