# Dirty Reads

*DBMS & SQL › Transactions & Concurrency*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/dirty-reads

The previous topic introduced concurrency problems at a high level. This topic goes deep into the first and most severe one, dirty reads, reading data that another transaction has changed but not yet committed.

A dirty read is genuinely dangerous because the data you read might never actually become real, if the other transaction ends up rolling back.

![Transaction 2 reading an uncommitted change from Transaction 1, which then rolls back, leaving Transaction 2 using data that never really existed](../images/dirty-reads/1786039778698-8160173.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A transaction begins updating an account balance from one thousand to two thousand, but has not committed yet. A second, concurrent transaction reads that balance and sees two thousand, and acts on it, perhaps approving a loan based on that number. Then the first transaction hits an error and rolls back completely, the balance reverts to one thousand, as if the update never happened. The second transaction approved a loan based on a balance that, in the end, never actually existed.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Acting on data that might still be rolled back can lead to decisions based on information that turns out to have never been real, which is a genuinely serious correctness problem.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding dirty reads clearly, and knowing that a Read Committed isolation level or stricter prevents them, helps you make a genuinely informed choice about isolation for anything sensitive.

---

## 2. Core Concepts

### 2.1 What a dirty read is

A dirty read happens when a transaction reads data written by another transaction that has not yet committed, and might still be rolled back.

### 2.2 Why it is considered the most severe problem

A dirty read is considered the most severe of the concurrency problems because the data read might turn out to have never existed at all, not just briefly stale, but genuinely never real.

### 2.3 Which isolation level allows it

Only the Read Uncommitted isolation level, the lowest and loosest one, allows dirty reads to happen at all, covered in more depth in the isolation levels topic next in this module.

### 2.4 How it is prevented

Read Committed isolation, or any stricter level, prevents dirty reads entirely, by only ever letting a transaction read data that has actually been committed.

### 2.5 Real risk in practice

Because Read Uncommitted is rarely used deliberately in serious production systems, dirty reads are less common in practice than the other concurrency problems, but understanding them is still essential.

| Isolation Level | Allows Dirty Reads |
|---|---|
| Read Uncommitted | Yes, the only level that allows this |
| Read Committed or stricter | No, prevented completely |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, how a dirty read actually happens**
> 
> - Transaction 1 updates a value, but has not committed yet.
> - Transaction 2, running under Read Uncommitted isolation, reads that same value.
> - Transaction 2 sees the new, uncommitted value and may act on it.
> - Transaction 1 hits an error and rolls back, reverting the value.
> - Transaction 2 has now acted on data that never actually became real.

![Transaction 1 updating a balance without committing, Transaction 2 reading it, then Transaction 1 rolling back, leaving Transaction 2 with unreal data](../images/dirty-reads/1786039781239-703506547.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Only the Read Uncommitted isolation level, the lowest level available, actually allows dirty reads to happen at all.

![Read Uncommitted, the lowest isolation level, being the only one that allows dirty reads to happen](../images/dirty-reads/1786039784557-938792982.png)

Using Read Committed isolation, or anything stricter, guarantees a transaction only ever reads data that has genuinely been committed, preventing dirty reads completely.

![Read Committed isolation, or stricter, ensuring a transaction only ever reads committed, confirmed data](../images/dirty-reads/1786039782834-83671050.png)

---

## 5. Examples

### 5.1 A simple example

A report reading a stock count while another transaction is mid-update, under Read Uncommitted, could show a count that never actually became real.

### 5.2 A slightly bigger example

A loan approval system reading an account balance while a deposit transaction is still uncommitted, risking approval based on a balance that could still roll back.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Serious financial systems almost never use Read Uncommitted isolation for anything involving money, precisely because a dirty read could mean approving a transaction based on a balance that later turns out to have never genuinely existed. Read Committed or a stricter level is treated as the practical minimum standard for anything sensitive.

---

## 6. Code Implementation

Setting isolation level explicitly to prevent dirty reads.

```sql
-- Explicitly setting a safe isolation level, preventing dirty reads.
BEGIN;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

SELECT balance FROM accounts WHERE id = 1;
-- This will only ever see genuinely committed data, never an
-- uncommitted, possibly-to-be-rolled-back value from another transaction.

COMMIT;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL, which does not actually support Read Uncommitted in practice, treating it the same as Read Committed.
- MySQL with InnoDB, which does support all four standard isolation levels, including Read Uncommitted.
- Database documentation on isolation levels, a good reference for exactly what your specific system guarantees.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Understanding dirty reads clearly helps you avoid Read Uncommitted for anything genuinely sensitive.
- Read Committed, which prevents dirty reads, is widely supported and often the default isolation level.
- Preventing dirty reads has a relatively low performance cost compared to preventing every concurrency problem.

### 8.2 Limitations

- Read Uncommitted, when actually used, can offer a small performance benefit for very specific, tolerant use cases.
- Some database systems, like PostgreSQL, do not even offer true Read Uncommitted behavior.
- Preventing dirty reads alone does not protect against the other concurrency problems covered in this module.

### 8.3 Alternatives to consider

Read Uncommitted is occasionally used for rough, approximate monitoring queries where a possibly-inaccurate read is genuinely acceptable, never for anything correctness sensitive.

---

## 9. Best Practices

- Avoid Read Uncommitted isolation for anything involving money, stock, or other correctness sensitive data.
- Default to Read Committed or stricter unless you have a clear, deliberate reason not to.
- Understand your specific database default isolation level, do not assume it without checking.

---

## 10. Real Company Usage

Banking and payment systems avoid Read Uncommitted entirely, treating dirty reads as an unacceptable risk.

Most production applications run at Read Committed by default, which already prevents dirty reads.

Database administrators specifically flag any code that explicitly requests Read Uncommitted for review.

---

## 11. Hands-on Project

Practice observing isolation levels preventing dirty reads.

1. Open two separate database sessions against the same table.
2. In one session, update a row without committing yet.
3. In the second session, under Read Committed, try reading that row and confirm you see only the old, committed value.
4. Roll back the first session and confirm the data never actually changed from the second session point of view.

---

## 12. Production Tips & Debugging

- Check your database and ORM default isolation level explicitly, do not assume it silently.
- Search your codebase for any explicit Read Uncommitted setting, and review why it is there.
- If data appears to have briefly shown a value that later reverted, dirty reads are worth investigating as a cause.

> **Common mistake**
> 
> Using Read Uncommitted isolation for a performance boost on a query involving genuinely sensitive data, without realizing it can return data that was never actually committed and could be entirely reverted moments later.

---

## 13. Summary

A dirty read means reading data from another transaction that has not yet committed, and might still be rolled back, making it the most severe of the concurrency problems.

- Only Read Uncommitted isolation allows dirty reads, every stricter level prevents them.
- Serious, correctness sensitive systems avoid Read Uncommitted entirely.
- The next topic covers non-repeatable reads, a different, somewhat less severe concurrency problem.

