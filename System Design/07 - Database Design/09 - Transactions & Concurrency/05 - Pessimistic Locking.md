# Pessimistic Locking

*Database Design › Transactions & Concurrency*

Source: https://algorithmxlr8.io/database-design/pessimistic-locking

Optimistic locking lets everyone edit and catches the clash at save time. Pessimistic locking takes the opposite bet. It locks the row first so nobody else can change it until you commit.

![Transaction A locks a row with SELECT FOR UPDATE while transaction B waits for that row until A commits and then reads fresh data](../images/pessimistic-locking/overview.png)

*Lock first and change second.*

You will learn row locks with their waiting options and when they beat a version check.

---

## 1. Understanding the Words

The lesson **Optimistic Locking** covered the version check. Here are the new terms.

- **Row lock:** A claim on one row that blocks other writers until the transaction ends.
- **FOR UPDATE:** A clause that locks every row the SELECT returns.
- **Contention:** Many transactions wanting the same row at once.

> 💡 **Think of It Like This**
> 
> A clothes shop has a few trial rooms. You step in and bolt the door while others wait outside. An impatient shopper leaves the moment the door is shut. A smart one just walks to the next free room.
> 
> **Bolting the door is FOR UPDATE and stepping out is the commit. Leaving at once is NOWAIT and walking to a free room is SKIP LOCKED.**

---

## 2. Lock the Row Then Change It

The lock only lives inside a transaction so always wrap it in BEGIN and COMMIT.

```sql
BEGIN;
SELECT balance FROM wallets WHERE id = 7 FOR UPDATE;
UPDATE wallets SET balance = balance - 500 WHERE id = 7;
COMMIT;
```

A second transaction that asks for row 7 with FOR UPDATE now blocks on its SELECT. It continues only after the first one commits or rolls back and then it sees the new balance. Plain reads are never blocked in PostgreSQL or InnoDB.

FOR SHARE is the softer lock. Many readers can hold it together but it blocks anyone who wants to change the row.

> **Golden Rule**
> 
> Keep the locked part short. Never wait on a user or an external API while you hold a row lock.

---

## 3. NOWAIT and SKIP LOCKED

Waiting is not always what you want.

| Option | What Happens on a Locked Row |
|---|---|
| FOR UPDATE | Waits until the lock is free |
| FOR UPDATE NOWAIT | Fails at once with an error |
| FOR UPDATE SKIP LOCKED | Leaves out locked rows and returns the rest |
| SET lock_timeout = '2s' | Waits at most two seconds then errors |

PostgreSQL reports a NOWAIT failure with this message:

```plaintext
ERROR:  could not obtain lock on row in relation "jobs"
```

SKIP LOCKED is the classic job queue. Each worker grabs the next free job and many workers never collide.

```sql
BEGIN;
SELECT id FROM jobs
WHERE  status = 'queued'
ORDER  BY id
LIMIT  1
FOR UPDATE SKIP LOCKED;
UPDATE jobs SET status = 'running' WHERE id = 101;
COMMIT;
```

![Three workers each run SKIP LOCKED on the same queue and each one locks a different job so nobody waits](../images/pessimistic-locking/queue.png)

*Every worker gets its own job.*

A lock_timeout is a good safety net so a stuck transaction cannot freeze the whole app. MySQL InnoDB supports FOR UPDATE and has supported NOWAIT and SKIP LOCKED since version 8.0. SQLite has no row locks at all. It locks the whole database for writing and BEGIN IMMEDIATE takes that lock up front.

---

## 4. Pessimistic or Optimistic

Pick by how often writers clash.

- **Pessimistic**: Hot rows and short transactions. Seat counters and wallet balances clash every second so waiting a few milliseconds beats endless retries.
- **Optimistic**: Rare clashes and long think time. A form open for ten minutes must never hold a lock so a version check fits better.

---

## 5. A Real Story: Gate Passes Printed Twice

A rice mill in Dhamtari prints gate passes for about 300 trucks a day. Owner Bhuneshwari Thakur found drivers holding duplicate passes.

> 💡 **Step by Step**
> 
> - Three print workers read the oldest queued pass and often picked the same one.
> - Developer Devraj Kosariya first tried FOR UPDATE but two workers sat idle waiting.
> - He switched to FOR UPDATE SKIP LOCKED so each worker took a different pass.
> - Duplicates stopped and the queue cleared faster.

---

## 6. A Lock Table in Plain JavaScript

SQLite cannot show row locks so this demo simulates a lock table.

The code needs Node.js 18 or newer. No packages are needed.

```js
const locks = new Map();
const log = (s) => console.log(s);

function forUpdate(tx, id, mode = "wait") {
  const owner = locks.get(id);
  if (!owner || owner === tx) {
    locks.set(id, tx);
    return "locked";
  }
  if (mode === "nowait") return `ERROR could not obtain lock on row ${id}`;
  return `waits for ${owner}`;
}

function commit(tx) {
  for (const [id, owner] of locks) if (owner === tx) locks.delete(id);
  log(`${tx} commits and releases its locks`);
}

log("FOR UPDATE on one row");
log(`T1 row 7: ${forUpdate("T1", 7)}`);
log(`T2 row 7: ${forUpdate("T2", 7)}`);
commit("T1");
log(`T2 row 7: ${forUpdate("T2", 7)}`);
commit("T2");

log("");
log("NOWAIT");
log(`T1 row 7: ${forUpdate("T1", 7)}`);
log(`T2 row 7: ${forUpdate("T2", 7, "nowait")}`);
commit("T1");

log("");
log("SKIP LOCKED job queue");
const jobs = [101, 102, 103, 104, 105];
function takeJob(worker) {
  const free = jobs.find((id) => !locks.has(id));
  if (free === undefined) return `${worker} finds nothing free`;
  locks.set(free, worker);
  return `${worker} takes job ${free}`;
}
for (const w of ["W1", "W2", "W3"]) log(takeJob(w));
commit("W2");
jobs.splice(jobs.indexOf(102), 1);
log(takeJob("W2"));
log(`locked now: ${[...locks].map(([id, w]) => `${id}=${w}`).join(" ")}`);
```

Save the file as pessimistic-locking.mjs and run `node pessimistic-locking.mjs` in a terminal.

```plaintext
FOR UPDATE on one row
T1 row 7: locked
T2 row 7: waits for T1
T1 commits and releases its locks
T2 row 7: locked
T2 commits and releases its locks

NOWAIT
T1 row 7: locked
T2 row 7: ERROR could not obtain lock on row 7
T1 commits and releases its locks

SKIP LOCKED job queue
W1 takes job 101
W2 takes job 102
W3 takes job 103
W2 commits and releases its locks
W2 takes job 104
locked now: 101=W1 103=W3 104=W2
```

Here is what each part of the code does.

1. **forUpdate** grants a free row and reports a wait or an error when another transaction owns it.
2. **commit** drops every lock the transaction holds.
3. **takeJob** picks the first job nobody holds just like SKIP LOCKED.

T2 gets row 7 only after T1 commits and workers never share a job.

Try these changes yourself.

1. Add a fourth worker and watch job 105 go to it.
2. Make takeJob wait on the first job instead of skipping.
3. Add a timeout mode that gives up after a fixed number of tries.

---

## 7. Interview Questions

These come up most.

| Question | Short Answer |
|---|---|
| What does SELECT FOR UPDATE do? | It locks the returned rows until commit so other writers wait. |
| Why use SKIP LOCKED for a job queue? | Each worker takes a different free row and no one waits. |
| When is pessimistic better than optimistic? | On hot rows with short transactions where retries would pile up. |

---

## 8. Quick Revision

The lesson in five lines.

- FOR UPDATE locks rows inside a transaction until commit.
- FOR SHARE lets readers share a lock but blocks writers.
- NOWAIT errors at once and SKIP LOCKED skips locked rows.
- Keep locked transactions short and set a lock_timeout.
- Hot rows favour pessimistic and long edits favour optimistic.

Two transactions that lock rows in different orders can end up waiting on each other forever. The next lesson **Deadlocks** shows how that happens and how to prevent it.
