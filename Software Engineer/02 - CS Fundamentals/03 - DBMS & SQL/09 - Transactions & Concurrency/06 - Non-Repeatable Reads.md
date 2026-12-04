# Non-Repeatable Reads

*DBMS & SQL › Transactions & Concurrency*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/non-repeatable-reads

The previous topic covered dirty reads, reading uncommitted data. This topic covers a different, somewhat less severe problem, non-repeatable reads, where a transaction reads the same row twice and gets two different, genuinely committed values.

Unlike a dirty read, the data involved here was properly committed both times, the problem is simply that it changed in between the two reads within the same transaction.

![A transaction reading a row, another transaction updating and committing it, and the first transaction reading a different value the second time](../images/non-repeatable-reads/1786039835062-307148479.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A report generation transaction reads a product price at the start, seeing one hundred rupees, planning to use that value in a calculation later in the same report. Partway through, a completely separate, unrelated transaction updates that same product price to one hundred twenty rupees and commits successfully. When the report transaction reads the price again, later in the same run, it now sees one hundred twenty, a genuinely different, committed value from the same row, within a single logical operation.

### 1.2 The business problem

> 💡 **The business problem**
> 
> When a single transaction reads the same row more than once and gets different results each time, any calculation or logic depending on that value staying consistent throughout the transaction can produce genuinely wrong results.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding non-repeatable reads, and knowing Repeatable Read isolation or stricter prevents them, helps you choose the right isolation level for any transaction that reads the same data more than once.

---

## 2. Core Concepts

### 2.1 What a non-repeatable read is

A non-repeatable read happens when a transaction reads a row, another transaction updates and commits a change to that same row, and then the first transaction reads it again and sees the new, different value.

### 2.2 How it differs from a dirty read

A dirty read involves reading uncommitted data that might never become real. A non-repeatable read involves reading properly committed data, just at two different points in time within the same transaction.

### 2.3 Which isolation level allows it

Both Read Uncommitted and Read Committed isolation allow non-repeatable reads, since neither one guarantees a row stays the same for the whole duration of a transaction.

### 2.4 How it is prevented

Repeatable Read isolation, or a stricter level, prevents non-repeatable reads by guaranteeing that once a transaction reads a row, it will see the same value for that row for the rest of the transaction.

### 2.5 When this problem genuinely matters

This problem matters most for transactions that read the same value more than once and rely on it staying consistent, like a report doing a calculation across multiple reads of related data.

| Isolation Level | Allows Non-Repeatable Reads |
|---|---|
| Read Uncommitted | Yes |
| Read Committed | Yes |
| Repeatable Read or stricter | No, prevented completely |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, how a non-repeatable read actually happens**
> 
> - Transaction 1 reads a row and sees a specific value.
> - Transaction 2 updates that same row and successfully commits the change.
> - Transaction 1, still running, reads the same row again.
> - Transaction 1 now sees the new, different, genuinely committed value.
> - Any logic in Transaction 1 relying on the value staying the same is now working with inconsistent data.

![Transaction 1 reading a price of 100, Transaction 2 updating and committing it to 120, Transaction 1 reading the row again and seeing 120](../images/non-repeatable-reads/1786039836993-196620776.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A dirty read involves reading data that was never actually committed, while a non-repeatable read involves reading data that was properly committed, just changed between two separate reads.

![A dirty read reading uncommitted data, compared with a non-repeatable read reading properly committed data that changed between two reads](../images/non-repeatable-reads/1786039838669-833239038.png)

Repeatable Read isolation, or a stricter level, guarantees the same row returns the same value throughout the entire transaction, preventing this problem completely.

![Repeatable Read isolation guaranteeing the same row returns the same value for the whole duration of a transaction](../images/non-repeatable-reads/1786039840348-808995266.png)

---

## 5. Examples

### 5.1 A simple example

A transaction reading a customer loyalty points balance twice, with a redemption happening and committing in between, seeing two different point totals.

### 5.2 A slightly bigger example

A financial reconciliation transaction reading an account balance at the start and again at the end, needing Repeatable Read isolation to guarantee it sees the same balance both times.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A billing system generating an invoice reads a customer usage total at the start of the process, and might read related usage data again later in the same transaction for a different calculation. Without Repeatable Read isolation, a concurrent update to that usage data partway through could cause the invoice calculation to use two different, inconsistent numbers, leading to a genuinely incorrect invoice being generated.

---

## 6. Code Implementation

Using Repeatable Read isolation to prevent a non-repeatable read.

```sql
-- Without Repeatable Read, reading the same row twice could
-- return two different values if another transaction commits
-- a change in between.
BEGIN;
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;

SELECT price FROM products WHERE id = 1; -- sees 100

-- Suppose another transaction updates and commits price to 120 here.

SELECT price FROM products WHERE id = 1; -- still sees 100, guaranteed
COMMIT;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both fully supporting Repeatable Read isolation to prevent this specific problem.
- Reporting and reconciliation tools, which often explicitly request Repeatable Read isolation for consistency.
- ORM transaction configuration options, usually letting you set isolation level per transaction as needed.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Repeatable Read guarantees consistent reads within a single transaction, simplifying calculations that read data more than once.
- It prevents a specific, well understood class of bugs in reporting and reconciliation logic.
- It is widely supported across major relational database systems.

### 8.2 Limitations

- Repeatable Read isolation typically costs more than Read Committed, since it needs to maintain a consistent view for longer.
- It does not automatically prevent phantom reads in every database system, covered in the next topic.
- Long transactions under Repeatable Read can hold more resources, affecting concurrency for others.

### 8.3 Alternatives to consider

For a transaction that only ever reads each row once, Read Committed is often sufficient, and the extra guarantee of Repeatable Read is unnecessary overhead.

---

## 9. Best Practices

- Use Repeatable Read isolation for any transaction that reads the same row more than once and needs consistency.
- Keep transactions using Repeatable Read as short as reasonably possible, to limit its extra resource cost.
- Test reporting or reconciliation logic under genuine concurrent updates, not just in isolation.

---

## 10. Real Company Usage

Billing and invoicing systems commonly use Repeatable Read isolation to ensure consistent numbers throughout a calculation.

Financial reconciliation processes rely on Repeatable Read to avoid comparing inconsistent snapshots of the same data.

Reporting systems that read related data multiple times within one transaction often request this isolation level explicitly.

---

## 11. Hands-on Project

Practice observing a non-repeatable read, and then preventing it.

1. Open two database sessions, one under Read Committed, one under Repeatable Read.
2. In each, read a row, then have a second session update and commit a change to it.
3. Read the row again in the first session, and compare the results under each isolation level.
4. Confirm Repeatable Read returned the same value both times, while Read Committed did not.

---

## 12. Production Tips & Debugging

- If a report shows inconsistent numbers within a single run, check whether it is reading the same data more than once under an isolation level that allows drift.
- Use Repeatable Read deliberately for any logic genuinely relying on consistent reads across a transaction.
- Watch for increased lock contention when using Repeatable Read heavily, and keep those transactions short.

> **Common mistake**
> 
> Writing a report or calculation that reads the same data more than once within a transaction, under Read Committed isolation, and not realizing the value could genuinely change in between those reads.

---

## 13. Summary

A non-repeatable read happens when a transaction reads the same row twice and gets two different, properly committed values, because another transaction changed it in between.

- Repeatable Read isolation, or stricter, guarantees the same row returns the same value for the whole transaction.
- This problem specifically affects logic that reads the same data more than once within one transaction.
- The next topic covers phantom reads, a closely related but distinct concurrency problem involving sets of rows rather than a single row.

