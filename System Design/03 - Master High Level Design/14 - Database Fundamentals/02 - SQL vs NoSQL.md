# SQL vs NoSQL

*Master High Level Design › Database Fundamentals*

Source: https://algorithmxlr8.io/hld/sql-vs-nosql

SQL and NoSQL are not competing technologies they are different tools built for different problems.

**SQL** databases prioritise structure, relationships, and correctness.

**NoSQL** databases prioritise flexibility, scale, and speed. Understanding *when *each matters is the real skill.

![Diagram contrasting SQL (structure, relationships, correctness) with NoSQL (flexibility, scale, speed) as the two core choices](../images/sql-vs-nosql/1785282669429-794656459.png)

> Most production systems use both.** SQL for data that needs integrity** and **complex queries**. NoSQL for **data that needs scale**, **speed**, or a **flexible** shape.

---

## 1. Data model

The most visible difference. SQL stores everything in **tables with fixed columns**. NoSQL lets each record have its own shape.

![Data model](../images/sql-vs-nosql/1785399129800-568382180.png)

In **SQL databases**, data is stored in tables with a fixed structure. Every row must follow the same columns, like`id`,`name`,`price`, and`stock`.

This means if you store a laptop and a T-shirt, both must have the exact same fields even if some don’t make sense. For example, if you want to add a “size” field for T-shirts, you must add that column for all products, including laptops.

This makes SQL strict and structured, which is great for consistency but less flexible.

![Diagram of a NoSQL products collection holding differently shaped documents, a laptop document and a T shirt document](../images/sql-vs-nosql/1785282671718-996493642.png)

In **NoSQL**, each document can have its own structure. A laptop can store specs like CPU and RAM, while a T-shirt can store sizes and colors, all in the same collection.

There’s no need to force the same fields for every item. This makes NoSQL flexible and better suited for handling diverse or changing data without modifying a fixed schema.

---

## 2. Schema ( rigid vs flexible )

SQL enforces schema before you insert a single row. NoSQL has no schema enforced by the database you can add fields to any record at any time without touching others.

![Diagram contrasting SQL rigid schema enforced before insert with NoSQL flexible schema that allows adding fields anytime](../images/sql-vs-nosql/1785282673395-921426043.png)

---

![Diagram of a SQL employees table needing an ALTER TABLE migration to add a new remote column across all existing rows](../images/sql-vs-nosql/1785396024007-793607599.png)

In **SQL**, you must define the schema before inserting any data. You decide all columns upfront (like id, name, dept, salary).

If later you want to add a new field (like `remote`), you need to run a migration using `ALTER TABLE`.

This change affects the entire table and all existing rows, which can be slow and sometimes require downtime in large systems. So SQL is strict and changes are heavier to manage.

****

---

![Diagram of a NoSQL collection where new documents can add fields like remote and skills without migrating older documents](../images/sql-vs-nosql/1785282677256-575023239.png)

In **NoSQL**, you don’t need to define everything upfront. You can simply add new fields whenever needed. Older records remain unchanged, while new ones can have additional fields like`remote`or`skills`.

There is no migration step and no impact on existing data. This makes NoSQL very flexible and ideal for fast-changing applications.

> SQL schema rigidity feels painful during development but pays off in production every row is guaranteed to have the same shape, and the database rejects bad data at insert time.

---

## 3. Scaling ( vertical vs horizontal )

SQL databases were designed for a single powerful machine. NoSQL databases were designed to run across many commodity machines from the start.

![Diagram contrasting SQL vertical scaling on a single bigger machine with NoSQL horizontal scaling across many commodity machines](../images/sql-vs-nosql/1785282679023-827957832.png)

**SQL** databases usually scale **vertically**, which means you improve performance by upgrading a single machine (more CPU, more RAM).

For **example**, you move from a small server to a much bigger, more powerful one. This works up to a point, but it becomes expensive and has a physical limit there’s only so big one machine can get.

![Scaling  vertical vs horizontal](../images/sql-vs-nosql/1785399129800-496233847.png)

NoSQL databases are designed to scale **horizontally**, meaning you add more machines (nodes) instead of upgrading one.

Data is distributed across multiple nodes, and you can keep adding more as your system grows. This makes scaling more flexible, cost-effective, and almost unlimited compared to vertical scaling.

> Horizontal scaling of SQL is possible (read replicas, sharding) but complex and often sacrifices features. Distributed joins across shards are expensive. NoSQL databases like Cassandra are designed peer-to-peer add a node, capacity grows automatically.

---

## 4. Query language

SQL has a single standardised query language across all relational databases. NoSQL databases each have their own syntax what works in MongoDB won't work in Cassandra.

![Diagram contrasting SQL as one standard query language across systems with NoSQL where each database has its own query syntax](../images/sql-vs-nosql/1785282681775-202321941.png)

SQL databases use a **standard language (SQL)** across almost all systems like MySQL, PostgreSQL, and SQL Server.

**javascript**

```javascript
-- Get users from Mumbai with orders > 5000
SELECT 
  u.name, 
  u.city, 
  o.product, 
  o.total
FROM users u
JOIN orders o ON u.id = o.user_id
WHERE u.city = 'Mumbai'
  AND o.total > 5000
ORDER BY o.total DESC;
```

Once you learn SQL, you can use the same syntax to query different databases.

![Diagram showing one standard SQL query working across MySQL, PostgreSQL, and SQL Server without rewriting it](../images/sql-vs-nosql/1785282684517-156631205.png)

Complex operations like joins, filtering, and sorting are consistent and powerful, making it easier to work across multiple SQL systems without relearning everything.

**javascript**

```javascript
db.orders.aggregate([
  {
    $lookup: {
      from: "users",
      localField: "userId",
      foreignField: "_id",
      as: "user"
    }
  },
  { $unwind: "$user" },
  {
    $match: {
      "user.city": "Mumbai",
      total: { $gt: 5000 }
    }
  },
  {
    $project: {
      name: "$user.name",
      city: "$user.city",
      product: 1,
      total: 1
    }
  },
  { $sort: { total: -1 } }
]);
```

NoSQL databases don’t follow a single standard language. Each database has its **own API or query style**.

For **example**, MongoDB uses aggregation pipelines, while Cassandra uses its own query language (CQL).

This means you need to learn different ways of querying depending on the database, which adds flexibility but reduces standardization.

---

## 5. Transactions ( ACID vs BASE )

SQL gives you **ACID transactions** the strongest guarantees in databases. NoSQL systems often follow **BASE** trading immediate correctness for higher availability and speed.

![Transactions  ACID vs BASE](../images/sql-vs-nosql/1785399130291-909302953.png)

**SQL** databases follow ACID properties**, which means transactions are fully reliable. In the example of transferring money, both operations (debit from Rahul and credit to Priya) must succeed together.

**If even one step fails,** the entire transaction is rolled back, so no partial update happens. This guarantees strong consistency and is critical for systems like banking where correctness matters.

****

![Transactions  ACID vs BASE](../images/sql-vs-nosql/1785399130292-845106400.png)

**NoSQL** databases often follow BASE (eventual consistency)**. Instead of strict transactions across multiple operations, they focus on availability and scalability.

Updates may not be instantly consistent across all nodes, but eventually, all replicas will sync.

Some **NoSQL** systems support limited or single-partition transactions, but they don’t guarantee full ACID behavior across complex operations.

![Diagram contrasting SQL ACID transaction guarantees with NoSQL BASE eventual consistency guarantees](../images/sql-vs-nosql/1785282686401-220859544.png)

---

## 6. Relationships (joins vs embedding)

SQL expresses relationships between entities using foreign keys and joins. NoSQL handles relationships by either **embedding** related data inside one document or **referencing** by ID and doing the join in application code.

In **SQL**, data is stored in separate tables (like users and orders), and relationships are handled using joins at query time.

![Relationships joins vs embedding](../images/sql-vs-nosql/1785399130292-955580326.png)

When you need **combined** data (e.g., user name + orders)

![Diagram of a SQL JOIN combining the users table and orders table on user_id into one merged result set](../images/sql-vs-nosql/1785282688251-522768567.png)

The database performs a join to fetch and merge data from multiple tables. This keeps data normalized and avoids duplication, but joins can become slower and more complex as data grows.

**javascript**

```javascript
SELECT u.name, o.item
FROM users u
JOIN orders o ON u.id = o.user_id;
```

---

In **NoSQL**, related data is often stored together in a single document (embedding).

**javascript**

```javascript
{
  id: 1,
  name: "Rahul",
  orders: [
    { id: 101, item: "Phone", price: 18999 },
    { id: 102, item: "Case", price: 499 }
  ]
}
```

For **example**, a user document can directly contain all their orders. This means you can fetch everything in one read without joins, making reads faster and simpler.

**However**, it can lead to data duplication and is less flexible if you need to query that embedded data independently.

---

## 7. Performance at Scale

When it comes to performance, SQL and NoSQL are optimized for **different kinds of workloads**, not that one is universally faster than the other.

![Diagram contrasting SQL performance strength for structured joins with NoSQL performance strength for high throughput simple lookups](../images/sql-vs-nosql/1785282689907-628020777.png)

---

#### SQL Performance (Strong for structured queries)

SQL databases perform extremely well when your data is structured and relationships matter.

- They are optimized for **complex queries** involving joins across multiple tables.
- Powerful for **aggregations** like SUM, COUNT, GROUP BY, etc., which are common in reporting and analytics.
- With proper indexing, they handle **read-heavy workloads** very efficiently.
- Ideal for systems where **data consistency + query flexibility** is more important than raw scale.

> **Note**
> 
> **Example**:
> 
> Generating monthly revenue reports, filtering users based on multiple conditions, or joining orders with users and payments.

#### Limitation:

As data grows to massive scale (billions of rows), performance starts to depend heavily on **sharding, indexing, and query optimization**, which increases complexity.

---

#### NoSQL Performance (Built for massive scale)

NoSQL databases are designed for **high throughput and horizontal scalability** from the ground up.

- Can handle **millions of writes per second** (e.g., Cassandra)
- Provide **extremely fast reads** (e.g., Redis with sub-millisecond latency)
- Scale easily by **distributing data across many nodes** (no single bottleneck)
- Optimized for **simple, predictable access patterns** rather than complex queries

> **Note**
> 
> **Example: **
> 
> Logging systems ingesting huge volumes of events Real-time feeds (likes, comments, views)Caching systems serving millions of requests instantly

#### Limitation:

They are not great for **complex joins or ad-hoc queries**. You often need to design data specifically for your query patterns.
