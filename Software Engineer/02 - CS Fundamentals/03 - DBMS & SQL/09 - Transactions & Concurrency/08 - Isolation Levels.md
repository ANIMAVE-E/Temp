# Isolation Levels

*DBMS & SQL › Transactions & Concurrency*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/isolation-levels

The last three topics covered dirty reads, non-repeatable reads, and phantom reads individually. This topic ties them all together, covering the four standard isolation levels, Read Uncommitted, Read Committed, Repeatable Read, and Serializable, and exactly which problems each one prevents.

Choosing the right isolation level is one of the most practical, everyday decisions you will make when writing anything involving concurrent database access.

![The four standard isolation levels, Read Uncommitted, Read Committed, Repeatable Read, and Serializable, in increasing order of strictness](../images/isolation-levels/1786039950711-829077747.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a financial reconciliation feature initially used the database default isolation level without thinking much about it, and later discovered, during a genuine production incident, that the numbers occasionally did not add up correctly under concurrent load. Once they understood isolation levels properly and switched that specific reconciliation transaction to Serializable, the inconsistency disappeared completely. Everywhere else in their application, the original default level remained perfectly fine, since those other operations did not have the same strict consistency needs.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Using the same isolation level everywhere, without understanding the actual tradeoff, either wastes performance being stricter than necessary, or risks genuine correctness bugs from being looser than the situation actually needs.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Isolation levels give you a direct, deliberate way to choose exactly how much protection against concurrency problems a specific transaction gets, trading off against performance and concurrency.

---

## 2. Core Concepts

### 2.1 Read Uncommitted

Read Uncommitted is the loosest isolation level, allowing dirty reads, non-repeatable reads, and phantom reads, all three of the problems covered in this module.

### 2.2 Read Committed

Read Committed prevents dirty reads, guaranteeing you only ever read genuinely committed data, but still allows non-repeatable reads and phantom reads. It is the default isolation level in many databases, including PostgreSQL.

### 2.3 Repeatable Read

Repeatable Read additionally prevents non-repeatable reads, guaranteeing the same row returns the same value throughout a transaction. Some systems, like PostgreSQL and MySQL InnoDB, also prevent most phantom reads at this level, though this is not guaranteed by the SQL standard itself.

### 2.4 Serializable

Serializable is the strictest standard isolation level, preventing all three problems completely, behaving as if every transaction ran one at a time, fully isolated from every other.

### 2.5 The general tradeoff

Each stricter isolation level trades away some concurrency and performance for stronger correctness guarantees, there is no single right answer, only the right choice for a specific piece of logic.

| Isolation Level | Dirty Read | Non-Repeatable Read | Phantom Read |
|---|---|---|---|
| Read Uncommitted | Allowed | Allowed | Allowed |
| Read Committed | Prevented | Allowed | Allowed |
| Repeatable Read | Prevented | Prevented | Mostly prevented, system dependent |
| Serializable | Prevented | Prevented | Prevented |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, choosing an isolation level**
> 
> - Start with your database default, usually Read Committed, for most everyday operations.
> - If your logic reads the same row more than once and needs consistency, use Repeatable Read.
> - If your logic reads a set of rows more than once and needs that set to stay stable, consider Serializable.
> - Weigh the correctness need against the performance and concurrency cost of the stricter level.
> - Set the isolation level explicitly for that specific transaction, rather than changing it globally.

![Choosing Read Committed as the default for most everyday work, and a stricter level for correctness critical logic](../images/isolation-levels/1786039956112-242000305.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Isolation levels sit on a clear tradeoff scale, looser isolation allows more concurrency but more anomalies, stricter isolation allows less concurrency but fewer anomalies.

![Looser isolation offering more concurrency at the cost of more allowed anomalies, stricter isolation offering fewer anomalies at the cost of less concurrency](../images/isolation-levels/1786039952757-354015978.png)

Each isolation level builds on the one before it, adding one more layer of protection, Read Committed prevents dirty reads, Repeatable Read adds protection against non-repeatable reads, and Serializable closes the remaining phantom read gap.

![The four isolation levels and exactly which of the three concurrency problems each one prevents](../images/isolation-levels/1786039954416-832594437.png)

---

## 5. Examples

### 5.1 A simple example

A simple product listing page reading product data once per request works fine under the default Read Committed isolation.

### 5.2 A slightly bigger example

A shopping cart checkout process reading stock and price together, and needing them to stay consistent, benefits from Repeatable Read.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A large e-commerce platform runs most of its everyday operations, like browsing and adding to cart, under Read Committed, the default, since performance matters most there and the correctness risk is low. Its checkout and payment processing, however, deliberately uses stricter isolation, since a lost update or phantom row during payment could cause a real financial mistake. This mixed approach, choosing isolation level per transaction based on actual need, is exactly the practical, deliberate strategy this topic recommends.

---

## 6. Code Implementation

Setting different isolation levels explicitly for different transactions, based on their actual needs.

```sql
-- Default, Read Committed, fine for a simple, low risk read.
BEGIN;
SELECT * FROM products WHERE id = 1;
COMMIT;
```

```sql
-- Stricter, Repeatable Read, for logic reading the same row twice.
BEGIN;
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT price FROM products WHERE id = 1;
-- ... some calculation happens here ...
SELECT price FROM products WHERE id = 1; -- guaranteed same value
COMMIT;
```

```sql
-- Strictest, Serializable, for logic needing a fully stable
-- set of rows, like a financial reconciliation total.
BEGIN;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT SUM(amount) FROM transactions WHERE date = CURRENT_DATE;
COMMIT;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL, defaulting to Read Committed, and supporting all four standard isolation levels explicitly.
- MySQL with InnoDB, defaulting to Repeatable Read, notably different from PostgreSQL default.
- ORMs, like Sequelize, Hibernate, or Prisma, typically allow setting isolation level per transaction in their transaction API.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Isolation levels let you choose the exact right tradeoff between correctness and performance, per transaction.
- They give you a precise, standard vocabulary for discussing and reasoning about concurrency behavior.
- Most databases offer sensible defaults, so you only need to think carefully about the exceptions.

### 8.2 Limitations

- Stricter isolation levels reduce concurrency and can increase transaction retries or wait times.
- Exact isolation behavior genuinely differs between database systems, the standard defines a minimum, not identical implementation.
- Choosing the wrong isolation level, too loose or too strict, is a genuinely common, real-world mistake.

### 8.3 Alternatives to consider

For some workloads, application level techniques like optimistic locking, covered in the locking basics topic next, can address specific concurrency risks without needing the strictest isolation level everywhere.

---

## 9. Best Practices

- Know your database default isolation level explicitly, do not assume it.
- Choose isolation level per transaction based on its actual correctness needs, not a single blanket setting.
- Reserve Serializable for genuinely critical logic, since it has the highest performance and concurrency cost.

---

## 10. Real Company Usage

E-commerce platforms typically mix isolation levels, Read Committed for browsing, stricter levels for checkout and payment.

Financial systems lean toward stricter isolation for anything involving money, accepting the performance cost deliberately.

Database administrators document isolation level choices clearly for critical transactions, so the reasoning is not lost over time.

---

## 11. Hands-on Project

Practice comparing behavior across all four isolation levels.

1. Set up two concurrent database sessions against the same table.
2. Run the same sequence of operations under each of the four isolation levels.
3. Note exactly which concurrency problems occur, and which do not, at each level.
4. Write down which isolation level you would choose for a payment transaction, and why.

---

## 12. Production Tips & Debugging

- If you suspect a concurrency related bug, check the isolation level the affected transaction actually ran under.
- Do not default to Serializable everywhere out of caution, it can hurt performance more than the correctness benefit justifies for most operations.
- Document why a specific transaction uses a non default isolation level, future engineers will need that context.

> **Common mistake**
> 
> Never explicitly thinking about isolation level at all, relying entirely on whatever the database default happens to be, and only discovering it was the wrong choice after a real, hard to reproduce concurrency bug shows up in production.

---

## 13. Summary

The four standard isolation levels, Read Uncommitted, Read Committed, Repeatable Read, and Serializable, each prevent a different, increasing set of concurrency problems, at an increasing cost to performance and concurrency.

- Choosing isolation level deliberately, per transaction, based on actual correctness needs, is the practical, professional approach.
- Read Committed is a reasonable default for most everyday work, with stricter levels reserved for genuinely critical logic.
- The next topic covers locking basics, a related mechanism that works alongside isolation levels to manage concurrent access.

