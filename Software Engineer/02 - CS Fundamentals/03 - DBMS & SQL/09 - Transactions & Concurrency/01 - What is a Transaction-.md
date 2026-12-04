# What is a Transaction?

*DBMS & SQL › Transactions & Concurrency*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/what-is-a-transaction

The earlier modules covered how data is structured and organized. This module moves into a different, equally important area, transactions and concurrency, how a database handles multiple operations happening together, safely and correctly.

This first topic covers the most basic idea in this whole module, what a transaction actually is, and why grouping operations together matters so much.

![A transaction beginning, running one or more operations, and then either committing or rolling back](../images/what-is-a-transaction/1786039540155-23230949.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Think back to the ACID properties topic from the very first module, a bank transfer that debits one account and credits another. If these two steps were run as two completely separate, unrelated statements, a crash between them could debit the first account without ever crediting the second, and the money would simply disappear. Wrapping both steps inside a single transaction is exactly what prevents this, the database guarantees either both steps happen together, or neither does.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without a way to group related operations together as one unit, a partial failure partway through a multi step operation can leave data in a genuinely broken, inconsistent state.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A transaction gives you a reliable way to group operations together, so the database can guarantee they either all happen, or none of them do, exactly the atomicity property covered earlier in this course.

![A debit succeeding and a credit failing due to a crash, with no way to recover the vanished money, without a transaction](../images/what-is-a-transaction/1786039545761-591742002.png)

---

## 2. Core Concepts

### 2.1 What a transaction is

A transaction is a group of one or more database operations that are treated as a single, indivisible unit of work.

### 2.2 BEGIN, COMMIT, and ROLLBACK

A transaction typically starts with BEGIN, or START TRANSACTION, and ends with either COMMIT, making every change permanent, or ROLLBACK, undoing every change made so far.

### 2.3 Autocommit mode

By default, most databases run in autocommit mode, where every individual SQL statement is automatically treated as its own small transaction, unless you explicitly start a larger one with BEGIN.

### 2.4 A transaction can span multiple statements

A transaction is not limited to one statement, it can group any number of INSERT, UPDATE, or DELETE statements together, all succeeding or all failing as one unit.

### 2.5 Why transactions connect back to ACID

A transaction is the actual mechanism that delivers the ACID guarantees covered in an earlier module, atomicity, consistency, isolation, and durability all describe how a transaction behaves.

| Command | Effect |
|---|---|
| BEGIN | Starts a new transaction |
| COMMIT | Makes every change in the transaction permanent |
| ROLLBACK | Undoes every change made since BEGIN |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, running a transaction**
> 
> - Start a transaction explicitly with BEGIN.
> - Run one or more operations, INSERT, UPDATE, or DELETE, as part of that transaction.
> - If every operation succeeds, run COMMIT to make all the changes permanent together.
> - If any operation fails, or you decide to cancel, run ROLLBACK to undo everything since BEGIN.

![A debit and a credit grouped together and treated as one single unit of work](../images/what-is-a-transaction/1786039542101-492562187.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A transaction ends in one of exactly two ways, COMMIT if every operation succeeded, making the changes permanent, or ROLLBACK if something failed, undoing every change completely.

![A transaction ending with COMMIT when everything succeeds, or ROLLBACK when something fails, undoing changes completely](../images/what-is-a-transaction/1786039543723-347790854.png)

Even a single statement run without an explicit BEGIN is still technically a transaction, handled automatically through autocommit mode.

![A single statement without an explicit BEGIN being automatically treated as its own one statement transaction under autocommit](../images/what-is-a-transaction/1786039547398-160559643.png)

---

## 5. Examples

### 5.1 A simple example

A single INSERT statement, run under autocommit, is technically its own small, automatic transaction.

### 5.2 A slightly bigger example

An order placement that both reduces product stock and inserts a new order record, wrapped in one explicit transaction so both succeed or fail together.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Every payment processing system wraps a payment, and the corresponding update to an order status, inside a single transaction. If the payment succeeds but updating the order status fails for any reason, the whole transaction rolls back, and the customer payment is not charged for an order the system never actually marked as paid, exactly the kind of consistency a real financial system depends on completely.

---

## 6. Code Implementation

A simple transaction wrapping two related operations together.

```sql
-- Explicit transaction: both steps succeed together, or neither does.
BEGIN;

UPDATE accounts SET balance = balance - 500 WHERE id = 1;
UPDATE accounts SET balance = balance + 500 WHERE id = 2;

COMMIT;
-- Both balance updates are now permanent, together.
```

```sql
-- If something goes wrong partway through, roll back instead.
BEGIN;

UPDATE accounts SET balance = balance - 500 WHERE id = 1;
-- Suppose an application level check here finds account 2 does not exist.

ROLLBACK;
-- The debit from account 1 is undone completely, as if nothing happened.
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both supporting BEGIN, COMMIT, and ROLLBACK directly in SQL.
- ORMs, like Sequelize, Hibernate, or Prisma, provide their own transaction API wrapping these same underlying commands.
- Database drivers, in almost every programming language, expose explicit transaction control for exactly this use case.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Transactions guarantee related operations either all happen, or none do.
- They make error handling around multi step operations far simpler and more reliable.
- They are the foundation every ACID guarantee, and every later topic in this module, builds on.

### 8.2 Limitations

- A transaction that runs for too long can hold resources and hurt concurrency for other operations.
- Wrapping every single small operation in an explicit transaction, when autocommit already handles it, is unnecessary overhead.
- A transaction spanning multiple network calls or services needs more careful design, covered in distributed systems contexts.

### 8.3 Alternatives to consider

For a genuinely single, independent statement, relying on the database default autocommit behavior is simpler than wrapping it in an explicit, unnecessary transaction.

---

## 9. Best Practices

- Wrap any set of operations that must succeed or fail together inside an explicit transaction.
- Keep transactions as short as possible, to reduce how long they hold locks on shared data.
- Always handle the failure path explicitly with ROLLBACK, do not assume every operation will succeed.

---

## 10. Real Company Usage

Banking and payment systems wrap every financial operation in an explicit transaction as standard, non negotiable practice.

E-commerce platforms wrap order placement and stock updates together in a transaction to avoid overselling.

Every serious production application uses transactions for any operation touching more than one related piece of data.

---

## 11. Hands-on Project

Practice writing and testing a simple transaction.

1. Create two accounts with a starting balance in a simple table.
2. Write a transaction that debits one account and credits the other.
3. Intentionally cause a failure partway through and roll back, confirming both balances stay unchanged.
4. Run the full, successful transaction and confirm both balances update together correctly.

---

## 12. Production Tips & Debugging

- If you see a partial update where only some related changes happened, check whether the operation was ever wrapped in a proper transaction.
- Watch for transactions left open accidentally, without a COMMIT or ROLLBACK, they can hold locks unnecessarily.
- Test the rollback path explicitly during development, not just the happy, successful path.

> **Common mistake**
> 
> Running related operations as separate, unwrapped statements, assuming they will always succeed together, and discovering a partial failure has left data inconsistent only after it happens in production.

---

## 13. Summary

A transaction groups one or more operations into a single, indivisible unit, guaranteeing they either all happen together, or none of them do.

- BEGIN starts a transaction, COMMIT makes it permanent, and ROLLBACK undoes it completely.
- Transactions are the actual mechanism that delivers the ACID guarantees covered earlier in this course.
- The next topic goes deeper into ACID properties, connecting each guarantee directly back to how a transaction behaves.

