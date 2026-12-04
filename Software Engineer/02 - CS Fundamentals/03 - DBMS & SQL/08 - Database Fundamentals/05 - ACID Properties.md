# ACID Properties

*DBMS & SQL › Database Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/acid-properties

The previous topic looked at the internal architecture of a database, including the transaction manager. This topic explains exactly what that transaction manager is protecting, the four ACID properties, atomicity, consistency, isolation, and durability.

ACID is one of the most important ideas in relational databases, and it explains why an RDBMS can be trusted with critical data like money transfers.

![The four ACID properties, atomicity, consistency, isolation, and durability, together](../images/acid-properties/1786026225637-527492407.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Imagine a bank transfer of money from account A to account B. The system must debit account A and credit account B together. If only the debit happened and the server crashed right before the credit, the money would simply vanish. ACID, specifically atomicity, guarantees that either both steps happen, or neither does, so this kind of vanishing money can never occur.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without strong guarantees around partial failures and concurrent access, critical operations like money transfers or inventory updates can end up wrong, sometimes rarely, and sometimes in ways that are very hard to detect.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> ACID properties give you a strong, predictable guarantee, that a transaction either fully happens or does not happen at all, and that the database always stays valid, even under crashes and concurrent access.

---

## 2. Core Concepts

### 2.1 Atomicity

Atomicity means a transaction either completes fully, or has no effect at all. There is no partial state where only some of its steps happened.

### 2.2 Consistency

Consistency means a transaction always moves the database from one valid state to another valid state, respecting every defined rule and constraint.

### 2.3 Isolation

Isolation means concurrent transactions do not interfere with each other in visible, unexpected ways. Each transaction behaves as if it ran alone, covered further in a later module on isolation levels.

### 2.4 Durability

Durability means once a transaction is confirmed, its effects survive even a crash immediately afterward, thanks to the write ahead log covered in the previous topic.

| Property | Guarantee |
|---|---|
| Atomicity | All steps happen, or none do |
| Consistency | Every rule and constraint still holds afterward |
| Isolation | Concurrent transactions do not interfere visibly |
| Durability | Confirmed changes survive a crash |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, a transaction honoring ACID**
> 
> - A transaction begins, grouping one or more operations together.
> - Each operation runs, with the transaction manager tracking every change.
> - If every operation succeeds, the transaction commits, and all changes become permanent together.
> - If any operation fails, the whole transaction rolls back, as if nothing happened.
> - Once committed, the changes are written durably, surviving even a crash right after.

![A debit and a credit in a money transfer, guaranteed to either both succeed or both be undone](../images/acid-properties/1786026227863-76751418.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Consistency means every transaction leaves the database obeying its rules, constraints like a balance that cannot go negative are checked automatically.

![A transaction running, and every rule still holding true once it finishes](../images/acid-properties/1786026229477-542270913.png)

Isolation lets multiple transactions touch the same shared data safely, each one behaving as though it ran completely alone, an idea covered in far more depth in the transactions and concurrency module.

![Two transactions touching shared data, each behaving as if it ran in isolation](../images/acid-properties/1786026231068-35309382.png)

Durability guarantees that once a transaction is confirmed, even an immediate crash cannot undo it, the data is recovered correctly on restart.

![A confirmed transaction surviving a crash right after, recovered correctly on restart](../images/acid-properties/1786026232681-827735938.png)

---

## 5. Examples

### 5.1 A simple example

Inserting a single new row into a table is naturally atomic, it either fully happens or does not happen.

### 5.2 A slightly bigger example

Placing an order that both reduces stock and creates an order record needs both steps wrapped in one transaction, so they succeed or fail together.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Every major bank relies entirely on ACID guarantees for money transfers. A transfer debiting one account and crediting another is always wrapped in a single transaction, so a crash, network failure, or concurrent transfer can never leave the system in a state where money was created or destroyed by mistake.

---

## 6. Code Implementation

A money transfer wrapped properly in a transaction, honoring atomicity.

```sql
-- Wrap both steps in a transaction so they succeed or fail together.
BEGIN;

UPDATE accounts SET balance = balance - 100 WHERE id = 1;
UPDATE accounts SET balance = balance + 100 WHERE id = 2;

-- If both updates succeeded, make the change permanent.
COMMIT;

-- If anything went wrong instead, this would undo both updates.
-- ROLLBACK;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL with InnoDB, both fully ACID compliant relational databases.
- Oracle Database and SQL Server, both built around strong ACID guarantees for enterprise workloads.
- Many NoSQL databases relax some ACID guarantees for more scale, covered in the RDBMS vs NoSQL topic.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- ACID guarantees make critical data, like money and inventory, safe to manage confidently.
- Developers do not need to manually handle every partial failure case themselves.
- The database enforces correctness automatically, rather than relying only on careful application code.

### 8.2 Limitations

- Strong ACID guarantees can cost some performance compared to more relaxed models.
- Strict isolation can reduce how much concurrent work the database handles at once.
- Not every piece of data genuinely needs full ACID guarantees, some can tolerate relaxed consistency.

### 8.3 Alternatives to consider

For data where losing or slightly duplicating a record is truly acceptable, like non critical analytics events, a system with relaxed guarantees can be a reasonable, deliberate tradeoff.

---

## 9. Best Practices

- Wrap related operations that must succeed or fail together in a single transaction.
- Keep transactions short, to reduce how long they hold locks on shared data.
- Rely on the database ACID guarantees rather than trying to replicate them manually in application code.

---

## 10. Real Company Usage

Banking and payment systems depend entirely on ACID guarantees for every transaction.

E-commerce platforms wrap order creation and stock reduction in a transaction, avoiding overselling or lost orders.

Airline booking systems use ACID transactions to avoid double booking the same seat.

---

## 11. Hands-on Project

Practice writing a transaction that honors ACID properties.

1. Create two accounts with a starting balance in a simple table.
2. Write a transaction that debits one and credits the other.
3. Intentionally cause a failure partway through and confirm a rollback leaves both balances unchanged.
4. Confirm a full, successful transaction commits both changes together.

---

## 12. Production Tips & Debugging

- If you see a partial update where only some related rows changed, check whether the operation was ever wrapped in a proper transaction.
- Watch for very long running transactions, they can hold locks and hurt concurrency for everyone else.
- Test rollback behavior explicitly, not just the successful, happy path.

> **Common mistake**
> 
> Running related operations as separate, unwrapped statements instead of a single transaction, leaving the database in an inconsistent state if one of them fails partway through.

---

## 13. Summary

ACID properties, atomicity, consistency, isolation, and durability, are what make a relational database trustworthy for critical data.

- Atomicity ensures a transaction either fully happens or does not happen at all.
- Isolation and durability protect against concurrent access issues and crashes respectively.
- The next topic looks at the CAP theorem, a related idea that becomes especially important in distributed systems.

