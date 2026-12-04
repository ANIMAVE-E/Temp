# ACID Deep Dive

*DBMS & SQL › Transactions & Concurrency*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/acid-deep-dive

The first module introduced ACID properties at a conceptual level. Now that this module has covered what a transaction actually is, this topic goes deeper into ACID, looking specifically at the real mechanisms a database uses to deliver each of these four guarantees.

Understanding the actual mechanism behind each ACID property, not just its definition, makes the rest of this module, isolation levels, locking, and deadlocks, much easier to follow.

![Atomicity, consistency, isolation, and durability, the four guarantees a transaction provides](../images/acid-deep-dive/1786039601444-204731208.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer once asked how a database could possibly undo a change after it had already been written to disk, if the server crashed right in the middle. The real answer is an undo log, the database records enough information about the change before applying it, so that if a rollback or crash recovery is needed, it can reverse the change exactly, even after a genuine crash. Understanding this mechanism turned what felt like magic into something clear and explainable.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Treating ACID as an abstract promise, without understanding the mechanism behind it, makes it hard to reason confidently about what a database can and cannot guarantee during a real failure.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Knowing the actual mechanisms, undo logs, constraint checks, locks or snapshots, and the write ahead log, gives you a genuine, working mental model of how a database keeps its ACID promises.

---

## 2. Core Concepts

### 2.1 Atomicity, mechanism

Atomicity is delivered through an undo log, the database records enough detail about each change to reverse it completely if the transaction rolls back or a crash occurs before commit.

### 2.2 Consistency, mechanism

Consistency is delivered through constraint checks, primary keys, foreign keys, and rules like NOT NULL or CHECK, all covered in earlier modules, are verified before a transaction is allowed to commit.

### 2.3 Isolation, mechanism

Isolation is delivered through locking or snapshot based techniques, covered in much more depth later in this module, that keep concurrent transactions from seeing each other half finished work.

### 2.4 Durability, mechanism

Durability is delivered through the write ahead log, covered in the database architecture topic, every change is recorded there before being confirmed, so it can be recovered even after an immediate crash.

### 2.5 These four mechanisms work together

A single COMMIT statement actually triggers all four mechanisms together, the undo log is no longer needed for that transaction, constraints have already passed, isolation is released, and durability is guaranteed through the write ahead log.

| Property | Underlying Mechanism |
|---|---|
| Atomicity | Undo log, reverses changes on rollback or crash |
| Consistency | Constraint checks, run before allowing commit |
| Isolation | Locking or snapshots, covered later in this module |
| Durability | Write ahead log, replayed on crash recovery |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, ACID mechanisms during a transaction**
> 
> - A transaction begins, and every change is recorded in an undo log as it happens.
> - Isolation mechanisms, locks or snapshots, keep this transaction changes hidden from other concurrent transactions.
> - Before commit, every constraint is checked, ensuring consistency.
> - On commit, the write ahead log confirms durability, and the changes become visible to others.
> - If anything fails before commit, the undo log reverses every change made so far.

![An undo log tracking every change during a transaction, keeping changes on commit or reversing them on rollback](../images/acid-deep-dive/1786039603449-873262474.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Before a transaction is allowed to commit, every constraint, primary keys, foreign keys, and check constraints, is verified, and a commit is rejected automatically if any constraint fails.

![Every constraint checked before commit, allowing it if they all pass, rejecting and rolling back if any fail](../images/acid-deep-dive/1786039605029-60209142.png)

Isolation relies on locks or snapshots to give each concurrent transaction a consistent, isolated view of the data, regardless of what other transactions are doing at the same time.

![Two concurrent transactions each seeing a consistent, isolated view through locks or snapshots](../images/acid-deep-dive/1786039606730-687780068.png)

Durability relies on the write ahead log, every confirmed write is recorded there first, which is what allows a database to recover correctly even after an immediate crash.

![A confirmed write recorded in the write ahead log first, surviving a crash and being replayed correctly on restart](../images/acid-deep-dive/1786039608302-112685280.png)

---

## 5. Examples

### 5.1 A simple example

Inserting a row that violates a UNIQUE constraint fails the consistency check, and the transaction is automatically rolled back using the undo log.

### 5.2 A slightly bigger example

Two transactions updating different rows at the same time run isolated from each other, each seeing its own consistent view, thanks to the isolation mechanism.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> When a database server crashes unexpectedly mid transaction, it relies entirely on its write ahead log during restart to recover correctly, replaying confirmed changes and discarding anything that was never actually committed. This recovery process, built directly on the durability and atomicity mechanisms covered in this topic, is exactly what lets production databases survive real, unplanned crashes without losing confirmed data.

---

## 6. Code Implementation

Observing consistency and atomicity mechanisms in action.

```sql
-- A constraint violation triggers an automatic rollback of the whole transaction.
BEGIN;

INSERT INTO accounts (id, balance) VALUES (1, 1000);
-- This violates a CHECK constraint, balance cannot be negative.
INSERT INTO accounts (id, balance) VALUES (2, -50);

-- The entire transaction fails here, both inserts are undone
-- automatically, using the undo log, atomicity in action.
COMMIT;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL, whose write ahead log is documented in detail as the WAL.
- MySQL with InnoDB, using its own redo log and undo log for durability and atomicity respectively.
- Database crash recovery documentation, a genuinely good way to see these mechanisms explained concretely for a specific system.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Understanding these mechanisms builds real confidence in what a database can and cannot guarantee.
- It makes debugging crash recovery or consistency issues far more approachable.
- It directly sets up the isolation levels and locking topics covered next in this module.

### 8.2 Limitations

- These mechanisms add real overhead, undo logs, constraint checks, and write ahead logging all cost some performance.
- You generally cannot control these mechanisms directly, only tune settings around them.
- Different database systems implement these mechanisms with different specific names and details.

### 8.3 Alternatives to consider

Some systems offer a relaxed durability mode, delaying the write ahead log flush for higher throughput, a deliberate tradeoff some high volume, less critical workloads choose to accept.

---

## 9. Best Practices

- Trust the database ACID mechanisms rather than trying to replicate them manually in application code.
- Keep transactions short, since the undo log and locks it holds add overhead the longer it runs.
- Understand your specific database write ahead log behavior before tuning durability related settings.

---

## 10. Real Company Usage

Database administrators at large companies monitor write ahead log activity as a core part of production health monitoring.

Financial systems rely completely on these ACID mechanisms working correctly, with zero tolerance for a broken guarantee.

Platform teams tune durability settings carefully, balancing performance against the real risk of data loss.

---

## 11. Hands-on Project

Practice observing ACID mechanisms directly.

1. Create a table with a CHECK constraint, like balance cannot go negative.
2. Run a transaction that violates the constraint and observe the automatic rollback.
3. Run two transactions concurrently against the same table and observe isolation in action.
4. Look up how your specific database exposes its write ahead log or redo log settings.

---

## 12. Production Tips & Debugging

- If a transaction unexpectedly rolls back, check which specific constraint was violated first.
- Monitor write ahead log size and activity, unusual growth can signal a real, underlying problem.
- Never manually bypass or disable these mechanisms in production without fully understanding the risk.

> **Common mistake**
> 
> Assuming ACID guarantees are automatic and unconditional, without understanding that things like consistency still depend entirely on the constraints you actually defined on your tables.

---

## 13. Summary

Each ACID property is delivered through a specific, real mechanism, an undo log for atomicity, constraint checks for consistency, locks or snapshots for isolation, and a write ahead log for durability.

- These mechanisms work together every time a transaction commits or rolls back.
- Understanding them builds a genuine, working mental model of database reliability.
- The next topic covers the transaction lifecycle, the states a transaction moves through from start to finish.

