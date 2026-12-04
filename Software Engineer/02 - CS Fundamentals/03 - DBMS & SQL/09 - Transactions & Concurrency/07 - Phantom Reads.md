# Phantom Reads

*DBMS & SQL › Transactions & Concurrency*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/phantom-reads

The previous topic covered non-repeatable reads, where a single row value changes between two reads. This topic covers a closely related but distinct problem, phantom reads, where the same query returns a different set of rows entirely when run twice.

The key difference is scope, a non-repeatable read is about one specific row changing, a phantom read is about new rows appearing or disappearing from a result set altogether.

![A transaction running a query and getting five rows, another transaction inserting a matching row and committing, and the same query returning six rows](../images/phantom-reads/1786039891472-139511379.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A transaction counts all pending orders at the start of a batch job, finding five of them, and plans to process exactly those five. While that transaction is still running, a completely separate transaction inserts a brand new pending order and commits successfully. When the batch job runs the same pending orders query again later in its own transaction, it now sees six rows, one that was never part of its original plan, a genuinely new row that simply appeared, a phantom.

### 1.2 The business problem

> 💡 **The business problem**
> 
> When a transaction relies on a query returning a consistent set of rows throughout its execution, new or disappearing rows caused by another concurrent transaction can lead to logic that processes the wrong, inconsistent set of data.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding phantom reads, and knowing that Serializable isolation, the strictest level, is what actually prevents them, helps you choose the right protection for logic that depends on a stable, consistent set of rows.

---

## 2. Core Concepts

### 2.1 What a phantom read is

A phantom read happens when a transaction runs the same query twice, and gets a different set of matching rows the second time, because another transaction inserted or deleted rows that match the query condition.

### 2.2 How it differs from a non-repeatable read

A non-repeatable read is about a specific, existing row changing its value. A phantom read is about the overall set of rows matching a condition changing, through inserts or deletes, not just updates to an existing row.

### 2.3 Which isolation levels allow it

Read Uncommitted, Read Committed, and traditionally Repeatable Read, can all still allow phantom reads, though some database systems, like PostgreSQL and MySQL InnoDB, actually extend Repeatable Read to prevent most phantom reads in practice.

### 2.4 How it is prevented

Serializable isolation, the strictest standard level, guarantees that the same query returns the same set of rows for the entire duration of a transaction, preventing phantom reads completely.

### 2.5 When this problem genuinely matters

Phantom reads matter most for logic that counts, sums, or processes a set of rows matching a condition, and depends on that set staying stable throughout the transaction.

| Problem | What Changes |
|---|---|
| Non-repeatable read | The value of one specific, existing row |
| Phantom read | The overall set of rows matching a query condition |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, how a phantom read actually happens**
> 
> - Transaction 1 runs a query matching a condition, like status equals pending, and gets a specific set of rows.
> - Transaction 2 inserts a new row matching that same condition, and commits successfully.
> - Transaction 1, still running, runs the exact same query again.
> - Transaction 1 now sees an extra row that was not part of the original result, a phantom.
> - Any logic relying on that original set staying stable is now working with an inconsistent picture.

![Transaction 1 querying pending orders and seeing five rows, Transaction 2 inserting and committing a new pending order, Transaction 1 querying again and seeing six rows](../images/phantom-reads/1786039893415-321402656.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A non-repeatable read affects one specific row value, while a phantom read affects the entire set of rows a query matches, a subtly different but related kind of inconsistency.

![A non-repeatable read changing one row value, compared with a phantom read changing the entire set of matching rows](../images/phantom-reads/1786039895110-247658289.png)

Serializable isolation, the strictest standard isolation level, guarantees the same query returns the same set of rows for the entire transaction, preventing phantom reads completely.

![Serializable isolation guaranteeing the same query returns the same set of rows for the whole duration of a transaction](../images/phantom-reads/1786039896765-582412835.png)

---

## 5. Examples

### 5.1 A simple example

A transaction counting unread notifications for a user, while a new notification is inserted concurrently, could see a different count on a repeated query.

### 5.2 A slightly bigger example

A batch job selecting all orders with a specific status to process, while a new matching order is inserted mid-batch, risks processing an inconsistent set of orders.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A financial reconciliation process that sums all transactions within a date range, run as part of a longer transaction, needs Serializable isolation if new, matching transactions could be inserted concurrently while it runs. Without it, the reconciliation total could quietly include or miss a transaction depending on exact timing, a subtle but genuinely serious correctness risk for financial reporting.

---

## 6. Code Implementation

Using Serializable isolation to prevent a phantom read.

```sql
-- Without Serializable, running the same query twice could
-- return a different set of rows if another transaction inserts
-- a matching row in between.
BEGIN;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

SELECT COUNT(*) FROM orders WHERE status = 'pending'; -- sees 5

-- Suppose another transaction inserts a new pending order and commits here.

SELECT COUNT(*) FROM orders WHERE status = 'pending'; -- still sees 5, guaranteed
COMMIT;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL, offering true Serializable isolation using a technique called serializable snapshot isolation.
- MySQL with InnoDB, using gap locks under Repeatable Read to prevent most, though not all, phantom read scenarios.
- Database documentation on isolation levels, essential reading since exact phantom read behavior genuinely differs across systems.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Serializable isolation gives the strongest, most predictable consistency guarantee available.
- It genuinely protects logic that depends on a stable set of matching rows, like batch processing or reconciliation.
- Understanding phantom reads clearly helps you reason correctly about set based, not just row based, consistency.

### 8.2 Limitations

- Serializable isolation is typically the most expensive isolation level, in terms of performance and concurrency.
- It can cause more transaction retries under heavy concurrent load, since conflicts are detected and rejected more aggressively.
- Not every operation genuinely needs this strictest level of protection.

### 8.3 Alternatives to consider

For many practical cases, Repeatable Read on a system like PostgreSQL or MySQL InnoDB already prevents most real phantom read scenarios, and Serializable should be reserved for genuinely critical, set dependent logic.

---

## 9. Best Practices

- Use Serializable isolation specifically for logic that depends on a stable set of rows across a transaction, like financial reconciliation.
- Understand your specific database actual phantom read behavior, it genuinely differs between systems, do not assume the textbook definition applies exactly everywhere.
- Keep Serializable transactions short and be prepared to retry them on conflict.

---

## 10. Real Company Usage

Financial reconciliation systems commonly use Serializable isolation for anything summing or counting a set of matching transactions.

Batch processing systems handling a changing set of matching rows carefully choose isolation level to avoid phantom rows appearing mid-batch.

Database heavy companies document their specific system phantom read behavior clearly for engineers relying on it.

---

## 11. Hands-on Project

Practice observing a phantom read, and then preventing it.

1. Open two database sessions, one under Repeatable Read, one under Serializable.
2. In each, run a query matching a condition, then have a second session insert a new matching row and commit.
3. Run the same query again in the first session under each isolation level and compare the results.
4. Note any difference in behavior between Repeatable Read and Serializable on your specific database.

---

## 12. Production Tips & Debugging

- If a batch job or report shows a changing row count within a single logical run, check for a phantom read.
- Test your specific database actual phantom read behavior directly, rather than relying purely on the textbook definition.
- Reserve Serializable isolation for logic that genuinely needs a stable set of matching rows, not as a default everywhere.

> **Common mistake**
> 
> Assuming Repeatable Read isolation fully prevents phantom reads on every database system, without checking that this specific guarantee genuinely varies between PostgreSQL, MySQL, and other relational databases.

---

## 13. Summary

A phantom read happens when a transaction query returns a different set of matching rows on a repeated run, because another transaction inserted or deleted matching rows in between.

- Serializable isolation, the strictest standard level, is what fully prevents phantom reads.
- This problem matters most for logic depending on a stable set of rows, like batch processing or reconciliation.
- The next topic covers isolation levels directly, tying dirty reads, non-repeatable reads, and phantom reads together into one clear picture.

