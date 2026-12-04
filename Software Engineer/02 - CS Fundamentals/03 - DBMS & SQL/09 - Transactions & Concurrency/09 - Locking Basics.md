# Locking Basics

*DBMS & SQL › Transactions & Concurrency*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/locking-basics

The previous topic covered isolation levels, which control what a transaction is allowed to see. This topic covers locking, the actual mechanism many databases use underneath to enforce that isolation and protect against concurrent writes.

Understanding locking clearly also directly sets up the very next topic, deadlocks, which happen specifically because of how locks work.

![A transaction locking a row, and a second transaction wanting the same row having to wait until the lock is released](../images/locking-basics/1786040010985-743001326.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Two customers try to book the very last seat on a flight at nearly the same moment. Without any locking, both transactions could read that one seat as available at the same time, and both could then proceed to book it, resulting in the same seat sold twice. With proper locking, the first transaction to reach that row locks it, and the second transaction is made to wait until the first one finishes, at which point it sees the seat is already booked and correctly fails instead of double booking it.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without locking, two concurrent transactions can both read and act on the same data before either one commits, leading to exactly the lost update problem covered earlier in this module.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Locking gives the database a concrete mechanism to make one transaction wait for another when they touch the same data, which is what actually protects against lost updates and other concurrency problems in practice.

---

## 2. Core Concepts

### 2.1 Shared locks

A shared lock is taken for reading, and multiple transactions can hold a shared lock on the same row at the same time, since reading together is safe.

### 2.2 Exclusive locks

An exclusive lock is taken for writing, and only one transaction can hold an exclusive lock on a row at a time, blocking any other transaction from reading or writing it until released.

### 2.3 Row level versus table level locks

A row level lock affects just one specific row, allowing other rows to still be accessed freely. A table level lock affects the entire table, which is far more restrictive and used less often for regular operations.

### 2.4 Pessimistic locking

Pessimistic locking takes a lock upfront, before even reading the data, assuming a conflict is likely and preventing it proactively.

### 2.5 Optimistic locking

Optimistic locking does not take a lock upfront, instead it checks for a conflict only at write time, often using a version number, assuming conflicts are rare.

### 2.6 When to use each approach

Pessimistic locking suits situations with frequent conflicts, like the flight seat example. Optimistic locking suits situations where conflicts are rare, avoiding the overhead of locking upfront for the common, conflict free case.

| Lock Type | Purpose |
|---|---|
| Shared lock | Allows multiple readers at once |
| Exclusive lock | Allows exactly one writer, blocking others |
| Row level lock | Locks one specific row |
| Table level lock | Locks the entire table |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, pessimistic locking in action**
> 
> - Transaction 1 requests an exclusive lock on a specific row before updating it.
> - The database grants the lock, since no one else currently holds it.
> - Transaction 2 requests a lock on the same row, and has to wait.
> - Transaction 1 finishes and commits, releasing its lock.
> - Transaction 2 now proceeds, seeing the fully updated, committed data.

![A shared lock for reading, held by many transactions at once, an exclusive lock for writing, held by only one transaction at a time](../images/locking-basics/1786040013047-887422020.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Row level locking affects just the specific row involved, letting other rows in the same table stay fully accessible, while table level locking is far more restrictive, blocking access to the entire table.

![A row level lock affecting just one specific row, a table level lock affecting the entire table](../images/locking-basics/1786040014728-254809154.png)

Pessimistic locking takes a lock upfront before reading, while optimistic locking only checks for a conflict at write time, each suited to a different level of expected contention.

![Pessimistic locking taking a lock upfront, optimistic locking checking for conflict only when writing](../images/locking-basics/1786040016338-261343703.png)

Optimistic locking typically works by reading a row along with a version number, and checking during the update that the version has not changed, retrying on conflict.

![Reading a row with a version number, then updating while checking the version has not changed, retrying on conflict, succeeding if unchanged](../images/locking-basics/1786040017946-695448601.png)

---

## 5. Examples

### 5.1 A simple example

A ticket booking system using pessimistic locking on the specific seat row being booked, preventing a genuine double booking.

### 5.2 A slightly bigger example

A content management system using optimistic locking with a version column, since two editors rarely edit the exact same document at the exact same moment.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> E-commerce platforms commonly use pessimistic, row level locking on inventory rows during checkout, specifically for high demand, limited stock items, where conflicts are genuinely likely. For less contested data, like a user updating their own profile, optimistic locking is often preferred instead, since the overhead of locking upfront is simply not worth it when conflicts are rare.

---

## 6. Code Implementation

Pessimistic locking using SELECT FOR UPDATE, and optimistic locking using a version column.

```sql
-- Pessimistic locking: lock the row before updating it.
BEGIN;
SELECT * FROM seats WHERE id = 42 FOR UPDATE; -- locks this row
UPDATE seats SET booked = true WHERE id = 42;
COMMIT;
```

```sql
-- Optimistic locking: check the version has not changed on update.
UPDATE documents
SET content = 'updated text', version = version + 1
WHERE id = 1 AND version = 5;
-- If another transaction already updated this row, version no
-- longer equals 5, this update affects zero rows, a conflict
-- the application should detect and retry.
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both supporting SELECT FOR UPDATE for pessimistic row level locking.
- ORMs, like Hibernate or Sequelize, often provide built in support for optimistic locking through a version column.
- Database monitoring tools, useful for observing lock waits and contention in a production system.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Locking directly prevents lost updates and similar concurrency problems by controlling concurrent access explicitly.
- Row level locking allows high concurrency, since unrelated rows remain fully accessible.
- Optimistic locking avoids locking overhead entirely for the common, conflict free case.

### 8.2 Limitations

- Pessimistic locking can reduce concurrency, since waiting transactions are genuinely blocked.
- Optimistic locking requires handling conflicts and retries explicitly in application code.
- Locking, if not managed carefully, can lead to deadlocks, covered in detail in the next topic.

### 8.3 Alternatives to consider

For read heavy workloads with very rare writes, relying on the database default isolation level alone, without any explicit locking, is often simpler and sufficient.

---

## 9. Best Practices

- Use pessimistic locking for high contention scenarios, like limited stock or seat booking.
- Use optimistic locking for low contention scenarios, avoiding unnecessary locking overhead.
- Keep locked transactions as short as possible, to minimize how long other transactions have to wait.

---

## 10. Real Company Usage

Ticket and flight booking systems rely on pessimistic locking for the specific seat or ticket being booked.

Content management and collaboration tools commonly use optimistic locking with a version field to handle rare edit conflicts.

E-commerce platforms mix both approaches, pessimistic for high demand checkout flows, optimistic for lower contention updates.

---

## 11. Hands-on Project

Practice implementing both pessimistic and optimistic locking.

1. Create a seats table and implement a booking flow using SELECT FOR UPDATE.
2. Test two concurrent booking attempts on the same seat and confirm only one succeeds.
3. Create a documents table with a version column and implement optimistic locking on update.
4. Test two concurrent edits and confirm the second one detects the conflict correctly.

---

## 12. Production Tips & Debugging

- If transactions seem to be waiting unexpectedly, check for lock contention on a specific, frequently updated row.
- For optimistic locking, ensure your application code actually handles the zero rows affected case and retries appropriately.
- Keep pessimistic locks held for as short a time as possible, releasing them promptly after the update completes.

> **Common mistake**
> 
> Using pessimistic locking everywhere by default, even for low contention data, unnecessarily reducing concurrency and creating lock contention where a simpler optimistic approach would have worked just as well.

---

## 13. Summary

Locking is the mechanism that actually enforces safe concurrent access, using shared locks for reading, exclusive locks for writing, and either a pessimistic or optimistic strategy depending on expected contention.

- Pessimistic locking suits high contention scenarios, optimistic locking suits low contention ones.
- Locking directly connects back to the isolation levels covered in the previous topic.
- The next and final topic in this module covers deadlocks, a specific problem that can arise from locking itself.

