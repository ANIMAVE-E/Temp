# Deadlocks in Databases

*DBMS & SQL › Transactions & Concurrency*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/deadlocks-in-databases

The previous topic covered locking, the mechanism that keeps concurrent transactions safe. This final topic in the module covers deadlocks, a specific, real problem that can arise directly from that same locking mechanism.

A deadlock is when two or more transactions each hold a lock the other one needs, and neither can proceed, understanding it clearly is essential for writing reliable, concurrent database code.

![Transaction 1 holding a lock on Row A while wanting Row B, Transaction 2 holding a lock on Row B while wanting Row A, a deadlock](../images/deadlocks-in-databases/1786040072527-729883096.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Two bank transfer transactions run at the same time, one transferring money from account A to account B, the other transferring money from account B to account A. The first transaction locks account A and then tries to lock account B. At almost the exact same moment, the second transaction locks account B and then tries to lock account A. Neither transaction can proceed, each is waiting for a lock the other one is holding, and neither will ever release its own lock first, a genuine, frozen standstill.

### 1.2 The business problem

> 💡 **The business problem**
> 
> When two transactions lock resources in different orders, they can each end up waiting forever for a lock the other one holds, freezing both transactions completely unless something intervenes.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding how deadlocks form, and how databases detect and resolve them automatically, lets you write code that either avoids deadlocks entirely, or handles them gracefully when they do occur.

---

## 2. Core Concepts

### 2.1 What a deadlock is

A deadlock happens when two or more transactions each hold a lock that another one needs, forming a circular wait where none of them can ever proceed.

### 2.2 Circular wait

A circular wait is the specific pattern behind every deadlock, Transaction 1 waits for something Transaction 2 holds, while Transaction 2 waits for something Transaction 1 holds.

### 2.3 Automatic detection

Most relational databases actively detect deadlocks automatically, by tracking which transactions are waiting on which locks and spotting the circular pattern.

### 2.4 Resolution, picking a victim

Once a deadlock is detected, the database picks one of the involved transactions as the victim, rolling it back completely and releasing its locks, allowing the other transaction to proceed.

### 2.5 Preventing deadlocks

The most reliable way to prevent deadlocks is to always lock resources in the same, consistent order across every transaction, so a circular wait can never form in the first place.

| Concept | Meaning |
|---|---|
| Circular wait | Two or more transactions waiting on each other in a cycle |
| Deadlock detection | The database automatically finds this circular pattern |
| Victim | The transaction chosen to roll back, breaking the deadlock |
| Consistent lock ordering | The main practical way to prevent deadlocks entirely |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, a deadlock forming and getting resolved**
> 
> - Transaction 1 locks Row A, then tries to lock Row B.
> - Transaction 2 locks Row B, then tries to lock Row A.
> - Both transactions are now waiting on each other, a circular wait, a genuine deadlock.
> - The database detects this circular pattern automatically.
> - The database picks one transaction as the victim, rolling it back and releasing its locks, letting the other proceed.

![Transaction 1 waiting for Row B, held by Transaction 2, while Transaction 2 waits for Row A, held by Transaction 1, a circular wait](../images/deadlocks-in-databases/1786040074468-903354645.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Once a database detects a deadlock, it resolves it by picking one transaction as a victim, rolling it back completely and releasing its locks so the other transaction can finally proceed.

![A database detecting a circular wait, picking a victim transaction, rolling it back, and letting the other transaction proceed](../images/deadlocks-in-databases/1786040076075-938477001.png)

The most reliable prevention technique is enforcing a consistent lock order across every transaction, if every transaction always locks Row A before Row B, a circular wait can never actually form.

![Always locking Row A before Row B in every transaction, preventing a circular wait from ever forming](../images/deadlocks-in-databases/1786040077712-334151537.png)

Shorter transactions also reduce deadlock risk, simply because they hold their locks for less time, leaving a smaller window for a circular wait to form.

![A long transaction holding locks longer, increasing deadlock risk, a short transaction releasing locks quickly, reducing that risk](../images/deadlocks-in-databases/1786040079446-385192606.png)

---

## 5. Examples

### 5.1 A simple example

Two transactions transferring money between the same two accounts, but in opposite directions, is the classic, simplest deadlock scenario.

### 5.2 A slightly bigger example

An inventory system where one transaction updates products in order A then B, while another updates them in order B then A, risks a deadlock under concurrent load.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A banking platform once experienced periodic deadlocks during high traffic periods, traced back to two different code paths locking the same two account rows in different orders under specific conditions. Standardizing lock order, always locking the account with the smaller id first regardless of which direction the transfer was going, eliminated the deadlocks completely, a fix that required understanding the exact circular wait pattern behind them.

---

## 6. Code Implementation

A deadlock prone pattern, and the fix using consistent lock ordering.

```sql
-- Deadlock prone: two transactions locking rows in opposite order.
-- Transaction A:
BEGIN;
UPDATE accounts SET balance = balance - 100 WHERE id = 1; -- locks row 1
UPDATE accounts SET balance = balance + 100 WHERE id = 2; -- then wants row 2

-- Transaction B, running concurrently:
BEGIN;
UPDATE accounts SET balance = balance - 50 WHERE id = 2; -- locks row 2
UPDATE accounts SET balance = balance + 50 WHERE id = 1; -- then wants row 1
-- If both reach this point at the same time, a deadlock occurs.
```

```sql
-- Fixed: always lock the row with the smaller id first, consistently.
-- Both transactions now follow the same order, id 1 before id 2,
-- so a circular wait can never form between them.
BEGIN;
UPDATE accounts SET balance = balance - 100 WHERE id = 1; -- always first
UPDATE accounts SET balance = balance + 100 WHERE id = 2; -- always second
COMMIT;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both including automatic deadlock detection and resolution built in.
- Database logs, which typically record deadlock events in detail, useful for diagnosing the exact circular wait pattern.
- Application level retry logic, commonly used to automatically retry a transaction that was chosen as a deadlock victim.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Automatic deadlock detection means a database never actually freezes forever, one transaction is always rolled back to break the cycle.
- Consistent lock ordering is a simple, reliable, well understood prevention technique.
- Understanding deadlocks clearly makes debugging genuinely confusing production incidents much faster.

### 8.2 Limitations

- A transaction chosen as a deadlock victim still needs to be retried, adding real application complexity.
- Deadlocks can be genuinely hard to reproduce reliably, since they depend on precise timing.
- Consistent lock ordering requires discipline across the whole codebase, a single inconsistent code path can reintroduce the risk.

### 8.3 Alternatives to consider

For some workloads, optimistic locking, covered in the previous topic, avoids the deadlock risk entirely, since it never actually takes locks upfront in the first place.

---

## 9. Best Practices

- Always lock resources in a consistent, predictable order across every transaction that touches them.
- Keep transactions short, reducing the time window during which a deadlock could form.
- Implement automatic retry logic for transactions that fail due to being chosen as a deadlock victim.

---

## 10. Real Company Usage

Banking systems standardize lock ordering explicitly across their transfer logic to prevent exactly this class of deadlock.

Database administrators monitor deadlock logs actively, treating a rising deadlock rate as a signal worth investigating.

Well built production systems implement automatic retry for deadlock victims, so users rarely notice anything went wrong.

---

## 11. Hands-on Project

Practice creating, observing, and fixing a deadlock.

1. Create two accounts and open two separate database sessions.
2. In each session, lock the two accounts in opposite order, and observe the deadlock occur.
3. Note which transaction the database chose as the victim.
4. Fix the code to lock accounts in a consistent order, and confirm the deadlock no longer occurs.

---

## 12. Production Tips & Debugging

- Check database deadlock logs first when investigating a transaction that failed unexpectedly under concurrent load.
- Look specifically for code paths that lock the same resources in different orders across different features.
- Implement retry logic for deadlock victim errors, since they are an expected, normal part of concurrent database systems.

> **Common mistake**
> 
> Writing two different code paths that lock the same two resources in a different order from each other, without realizing this exact inconsistency is what creates the circular wait a deadlock needs to form.

---

## 13. Summary

A deadlock happens when two or more transactions form a circular wait, each holding a lock the other needs, and databases resolve this automatically by rolling back one transaction as the victim.

- Consistent lock ordering is the most reliable way to prevent deadlocks from forming at all.
- Keeping transactions short also reduces deadlock risk, by shrinking the window where a circular wait could form.
- This closes out the Transactions and Concurrency module. The next module covers indexing, how databases make queries fast at scale.

