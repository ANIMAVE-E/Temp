# Concurrency Problems

*DBMS & SQL › Transactions & Concurrency*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/concurrency-problems

This module has covered transactions and their lifecycle in detail. This topic introduces the core problem the rest of this module deals with, what can actually go wrong when multiple transactions run at the same time, touching the same data.

This topic gives you the overview, and the next three topics go deep into three of these specific problems, dirty reads, non-repeatable reads, and phantom reads, one at a time.

![The main concurrency problems, dirty reads, non-repeatable reads, phantom reads, and lost updates](../images/concurrency-problems/1786039722734-212151625.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Two bank employees both open the same customer account record at almost the same moment, each reading a balance of one thousand rupees. One employee processes a deposit, adding two hundred, and saves. A moment later, the second employee processes a separate deposit, adding one hundred, but since they read the balance before the first employee saved, their update also starts from one thousand, and their save overwrites the first employee update entirely. The final balance shows one thousand one hundred, when it genuinely should have shown one thousand three hundred, one whole update was silently lost.

### 1.2 The business problem

> 💡 **The business problem**
> 
> When multiple transactions read and write the same data at close to the same time, without proper care, their operations can interfere with each other in ways that silently produce wrong, inconsistent results.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Recognizing the specific kinds of concurrency problems that can occur, dirty reads, non-repeatable reads, phantom reads, and lost updates, is the first step to understanding how a database protects against them.

![Two transactions touching the same shared data at the same time, which can interfere with each other without proper care](../images/concurrency-problems/1786039724730-928927822.png)

---

## 2. Core Concepts

### 2.1 Dirty read

A dirty read happens when one transaction reads data that another transaction has changed but not yet committed, data that might still be rolled back and never actually become real. Covered in full depth in the next topic.

### 2.2 Non-repeatable read

A non-repeatable read happens when a transaction reads the same row twice, and gets a different result the second time, because another transaction changed and committed it in between. Covered in full depth two topics ahead.

### 2.3 Phantom read

A phantom read happens when a transaction runs the same query twice, and gets a different set of rows the second time, because another transaction inserted or deleted matching rows in between. Covered in full depth three topics ahead.

### 2.4 Lost update

A lost update happens when two transactions both read the same value, and both write back a change based on that original value, with one overwriting the other completely, exactly the bank deposit example above.

### 2.5 Why these problems exist at all

These problems exist because running transactions fully one at a time, with no overlap, would be extremely slow at real scale, so databases allow controlled overlap, and isolation levels, covered in a later topic, decide exactly how much of this overlap is allowed.

| Problem | What Happens |
|---|---|
| Dirty read | Reading another transaction uncommitted, possibly rolled back, data |
| Non-repeatable read | The same row returns different values on a second read |
| Phantom read | The same query returns a different set of rows on a second run |
| Lost update | One transaction update silently overwrites another |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, recognizing a concurrency problem**
> 
> - Identify whether more than one transaction is touching the same data at close to the same time.
> - Check whether one transaction could read another uncommitted data, a dirty read.
> - Check whether a transaction reading the same row twice could see different values, a non-repeatable read.
> - Check whether a transaction running the same query twice could see a different set of rows, a phantom read.
> - Check whether two transactions could both read, then write, the same value, risking a lost update.

![Two transactions both reading the same starting balance, both writing an update, with one silently overwriting the other](../images/concurrency-problems/1786039726396-155364631.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Isolation levels, covered in a later topic in this module, are the actual mechanism a database gives you to control exactly how much of this overlap, and which of these problems, are allowed to occur.

![Concurrency problems being controlled through isolation levels, covered in a later topic in this module](../images/concurrency-problems/1786039728119-744949038.png)

These problems have a rough severity order, a dirty read is generally considered the most dangerous, while a fully isolated transaction, avoiding all of them, is the safest, though usually the slowest, option.

![Dirty reads being the most severe problem, moving toward fully isolated transactions being the safest](../images/concurrency-problems/1786039729743-964291744.png)

---

## 5. Examples

### 5.1 A simple example

Two people both trying to book the last seat on a flight at nearly the same moment is a classic lost update risk if not handled carefully.

### 5.2 A slightly bigger example

A report that reads a customer order total once, and then reads it again a moment later within the same transaction, could see two different totals if another transaction updated it in between, a non-repeatable read.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> E-commerce flash sales are a classic real-world setting for concurrency problems, hundreds of customers trying to buy the last few units of a popular item at the exact same moment. Without proper handling, lost updates could let more units sell than actually exist in stock. Real platforms handle this carefully using the isolation and locking techniques covered later in this module, specifically to prevent this exact class of problem.

---

## 6. Code Implementation

A simplified illustration of a lost update, two transactions both starting from the same balance.

```sql
-- Transaction 1
BEGIN;
SELECT balance FROM accounts WHERE id = 1; -- reads 1000

-- Transaction 2, running concurrently
BEGIN;
SELECT balance FROM accounts WHERE id = 1; -- also reads 1000
UPDATE accounts SET balance = 1000 + 100 WHERE id = 1;
COMMIT; -- balance is now 1100

-- Back in Transaction 1, still using the value it read earlier
UPDATE accounts SET balance = 1000 + 200 WHERE id = 1;
COMMIT; -- balance becomes 1200, Transaction 2's update is lost
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both offering isolation levels specifically to control these concurrency problems.
- Database load testing tools, sometimes used to deliberately simulate concurrent access and catch these issues before production.
- Application level optimistic locking patterns, a common technique to prevent lost updates, covered further in the locking basics topic.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Recognizing these specific problems by name makes them much easier to spot, discuss, and fix.
- Understanding the risk helps you choose appropriate isolation levels and locking strategies deliberately.
- These same four problems come up constantly in real interviews and real production incidents alike.

### 8.2 Limitations

- Fully preventing every one of these problems usually costs some performance, through stricter isolation or locking.
- Some concurrency bugs are genuinely hard to reproduce reliably, since they depend on precise timing.
- Not every application needs the strictest possible protection against every one of these problems.

### 8.3 Alternatives to consider

For data where a rare, minor inconsistency is genuinely acceptable, a lighter isolation level can be a reasonable, deliberate tradeoff for better performance.

---

## 9. Best Practices

- Identify which of these problems your specific operation is actually at risk of, before choosing an isolation level.
- Test concurrent access scenarios deliberately, not just single user flows, during development.
- Use appropriate locking, covered in a later topic, for operations genuinely at risk of a lost update.

---

## 10. Real Company Usage

E-commerce platforms handle flash sale stock updates carefully to prevent lost updates and overselling.

Banking systems choose stricter isolation levels specifically for balance updates, where a lost update is unacceptable.

Ticket booking systems use locking or careful isolation to prevent double booking the same seat.

---

## 11. Hands-on Project

Practice recognizing concurrency problems in a simple scenario.

1. Design a simple stock table for a flash sale scenario.
2. Describe how a lost update could occur if two customers buy the last item at the same time.
3. Describe how a non-repeatable read could occur if a report reads stock twice during a sale.
4. Note which isolation level, covered in a later topic, would help prevent each problem.

---

## 12. Production Tips & Debugging

- If you see numbers that do not add up correctly after concurrent operations, suspect a lost update first.
- If a report shows inconsistent results within a single run, suspect a non-repeatable or phantom read.
- Load test genuinely concurrent scenarios before launch, especially for anything resembling a flash sale or limited stock situation.

> **Common mistake**
> 
> Testing an application only with a single user during development, and never actually simulating concurrent access, only discovering a lost update problem once real, simultaneous users hit it in production.

---

## 13. Summary

Concurrency problems, dirty reads, non-repeatable reads, phantom reads, and lost updates, occur when multiple transactions touch the same data without enough protection.

- Each problem has a specific cause and a specific fix, covered individually in the next several topics.
- Isolation levels, covered later in this module, are the main tool for controlling how much overlap is allowed.
- The next topic goes deep into dirty reads specifically, the most severe of these problems.

