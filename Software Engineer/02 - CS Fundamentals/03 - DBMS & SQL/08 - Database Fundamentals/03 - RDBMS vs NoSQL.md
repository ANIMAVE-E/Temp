# RDBMS vs NoSQL

*DBMS & SQL › Database Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/rdbms-vs-nosql

The previous topic introduced several types of databases. Relational databases, or RDBMS, and NoSQL databases are the two broad camps most of that comparison falls into, and understanding the real tradeoff between them matters for almost every system design decision.

This topic compares RDBMS and NoSQL directly, covering schema, scaling, and consistency, so you can reason about when each one genuinely fits.

![RDBMS offering a fixed schema and strong consistency, NoSQL offering a flexible schema and easier scale out](../images/rdbms-vs-nosql/1786026102688-110231818.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A payments team once considered moving their transaction ledger to a NoSQL database purely because it promised faster writes at scale. After digging deeper, they realized their actual requirement was strict correctness, no transaction could ever be lost or double counted, which is exactly what a relational database with strong consistency guarantees. They stayed with RDBMS for the ledger, and used a NoSQL store separately for less critical, high volume event logs instead.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Picking a database based on hype or a single benchmark, without matching it to your actual correctness and scale needs, can create serious problems later, especially for data where correctness genuinely matters.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding the real tradeoffs between RDBMS and NoSQL lets you choose deliberately, based on your actual data and correctness needs, not on trends.

---

## 2. Core Concepts

### 2.1 Schema

An RDBMS enforces a fixed schema, every row in a table has the same columns. NoSQL databases usually allow a flexible schema, where different records can have different fields.

### 2.2 Relationships

An RDBMS is built around relationships between tables, using keys, covered in the next module. NoSQL databases generally avoid joins and instead keep related data together in a single record.

### 2.3 Scaling

An RDBMS traditionally scales up, a single, more powerful server. NoSQL databases are typically designed to scale out, spreading data across many servers, covered further in a later module on database scaling.

### 2.4 Consistency

An RDBMS usually gives strong consistency, every read sees the latest confirmed write. Many NoSQL databases trade some of that consistency for more scale and availability, an idea explored further in the CAP theorem topic.

### 2.5 Query language

An RDBMS uses SQL, a standard, powerful query language covered across this entire course. NoSQL databases often use their own, more limited query interface.

| Aspect | RDBMS | NoSQL |
|---|---|---|
| Schema | Fixed | Flexible |
| Relationships | Joins across tables | Usually kept within one record |
| Scaling | Typically scales up | Typically scales out |
| Consistency | Usually strong | Often eventual, for more scale |

![An RDBMS table where every row shares the same fixed columns, compared with a NoSQL document where each record has its own shape](../images/rdbms-vs-nosql/1786026104632-832894363.png)

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, deciding between RDBMS and NoSQL**
> 
> - Ask whether correctness and strict consistency are critical for this specific data.
> - Ask whether the data has clear relationships that benefit from joins.
> - Ask how much scale you genuinely expect, and whether it needs to scale out across many servers.
> - Choose RDBMS when correctness and relationships matter most, NoSQL when flexibility and massive scale matter most.

![A decision point weighing correctness and relationships against flexibility and massive scale](../images/rdbms-vs-nosql/1786026109420-939892447.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

RDBMS and NoSQL systems typically scale in different directions. An RDBMS usually scales up with a bigger single server, while NoSQL databases are usually designed to scale out across many servers together.

![An RDBMS scaling up with a bigger server, a NoSQL database scaling out across many servers](../images/rdbms-vs-nosql/1786026106275-877452035.png)

This scaling difference connects directly to consistency. Strong consistency, as an RDBMS provides, becomes harder to maintain across many distributed servers, which is why many NoSQL systems accept eventual consistency instead.

![An RDBMS giving strong consistency on every read, a NoSQL database often trading that for more scale through eventual consistency](../images/rdbms-vs-nosql/1786026107853-361920763.png)

---

## 5. Examples

### 5.1 A simple example

A small internal admin tool with structured, related data fits naturally into an RDBMS.

### 5.2 A slightly bigger example

A high volume clickstream logging system, where flexibility and write throughput matter more than strict relationships, fits well into a NoSQL store.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Large companies commonly run both together, an RDBMS for core, correctness critical data like orders and payments, and a NoSQL database for high volume, less structured data like activity logs or product recommendations. Neither replaces the other, they solve different problems.

---

## 6. Code Implementation

The same simple data modeled in an RDBMS with a fixed schema.

```sql
-- RDBMS: a fixed schema, enforced automatically.
CREATE TABLE orders (
    id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    total DECIMAL(10, 2) NOT NULL,
    status VARCHAR(20) NOT NULL
);

INSERT INTO orders (id, customer_id, total, status)
VALUES (1, 42, 99.50, 'confirmed');
```

```javascript
// NoSQL: a flexible document, no fixed schema enforced.
{
  "orderId": 1,
  "customerId": 42,
  "total": 99.50,
  "status": "confirmed",
  "giftWrap": true
}
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, the two most widely used open source RDBMS systems.
- MongoDB, a widely used document oriented NoSQL database.
- Cassandra, a NoSQL database built specifically for very large scale, distributed writes.

| System | Category |
|---|---|
| PostgreSQL | RDBMS |
| MySQL | RDBMS |
| MongoDB | NoSQL, document |
| Cassandra | NoSQL, wide column |

---

## 8. Advantages & Limitations

### 8.1 Advantages

- RDBMS gives strong correctness guarantees, ideal for critical, related data.
- NoSQL gives flexible schema and easier horizontal scale for high volume, varied data.
- Using both together lets each system handle the workload it fits best.

### 8.2 Limitations

- RDBMS can become harder to scale out compared to NoSQL, at very large scale.
- NoSQL often sacrifices some consistency and relationship handling for that scale.
- Running two different systems together adds real operational complexity.

### 8.3 Alternatives to consider

For most applications starting out, a single RDBMS is enough, and adding NoSQL should wait for a genuine, measured need.

---

## 9. Best Practices

- Default to RDBMS unless you have a specific, clear reason to choose NoSQL.
- Match the choice to your actual correctness and scale needs, not to trends.
- It is fine, and common, to use both RDBMS and NoSQL for different parts of the same system.

---

## 10. Real Company Usage

Banks and financial platforms rely on RDBMS for transaction data, where correctness cannot be compromised.

Large social platforms use NoSQL databases for activity feeds and high volume, less structured data.

Most large companies run RDBMS and NoSQL side by side, each handling the workload it fits best.

---

## 11. Hands-on Project

Practice reasoning through the RDBMS versus NoSQL decision.

1. Pick two different datasets, one relationship-heavy like orders, one high volume like page views.
2. For each, decide whether RDBMS or NoSQL fits better, and write down why.
3. Create the relationship-heavy dataset as an RDBMS table with a foreign key.
4. Sketch the high volume dataset as a flexible, NoSQL-style document instead.

---

## 12. Production Tips & Debugging

- If you are fighting a rigid schema constantly, check whether the data genuinely needs RDBMS or would fit NoSQL better.
- If you are seeing inconsistent reads and did not expect them, check whether the system is actually using eventual consistency somewhere.
- Do not migrate an entire system between RDBMS and NoSQL without a clear, measured reason and a solid migration plan.

> **Common mistake**
> 
> Assuming NoSQL is always faster or more scalable than RDBMS, without checking whether the actual workload and correctness needs genuinely call for it.

---

## 13. Summary

RDBMS and NoSQL solve different problems well, and the right choice depends on your actual correctness and scale needs.

- RDBMS gives a fixed schema, strong relationships, and strong consistency.
- NoSQL gives a flexible schema and easier scale out, often at the cost of some consistency.
- The next topic looks at database architecture in more depth, the internal pieces that make a database work.

