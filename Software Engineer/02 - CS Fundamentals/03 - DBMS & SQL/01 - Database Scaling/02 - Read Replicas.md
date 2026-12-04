# Read Replicas

*DBMS & SQL › Database Scaling*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/read-replicas

The previous topic covered replication as a foundation for reliability and failover. This topic covers a different, very common use of that same mechanism, read replicas, deliberately using replicas to handle read traffic, taking real load off the primary database.

Read replicas are one of the most common, practical first steps companies take when a single database server starts struggling to keep up with growing read traffic.

![Writes going to the primary, reads spread across two read replicas, both kept up to date through replication](../images/read-replicas/1786040746136-78848680.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A news website single database server was struggling under heavy read traffic, thousands of readers loading articles every minute, while writes, new articles being published, happened relatively rarely by comparison. The team added two read replicas, and configured their application to send all article read requests to these replicas, while sending the occasional article write directly to the primary. The primary database load dropped dramatically, since it now only had to handle the much smaller volume of actual writes.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Many real applications are read heavy, far more reads happen than writes, and sending every single read to the same primary server handling writes can overload it unnecessarily.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Read replicas let you scale read capacity by simply adding more replicas, spreading read traffic across them, while keeping all writes flowing through the single primary.

---

## 2. Core Concepts

### 2.1 What a read replica is

A read replica is a replica database, from the previous topic, specifically used to serve read queries, taking that load off the primary database.

### 2.2 Splitting reads and writes

The application is configured to send all writes to the primary, and to spread read queries across one or more read replicas, a pattern often called read write splitting.

### 2.3 Horizontal read scaling

Because read replicas can be added relatively easily, read capacity can scale by simply adding more of them, a form of horizontal scaling specifically for reads.

### 2.4 Replication lag risk

Since read replicas are usually kept in sync asynchronously, covered in the previous topic, a read replica can briefly show slightly out of date data compared to the primary, right after a very recent write.

### 2.5 When read replicas fit well

Read replicas work best for read heavy applications where a small amount of replication lag is genuinely acceptable, like most content browsing or reporting use cases.

| Traffic Type | Routed To |
|---|---|
| Writes | The primary database |
| Reads | One or more read replicas |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, using read replicas**
> 
> - The application sends every write, INSERT, UPDATE, DELETE, to the primary database.
> - The primary streams these changes to its read replicas, through replication.
> - The application sends read queries, SELECT statements, to one of the read replicas instead of the primary.
> - The replica serves the read directly, without adding any load to the primary.

![An application sending writes to the primary and reads to the read replicas, splitting traffic by type](../images/read-replicas/1786040748237-990110654.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Because replication to read replicas is usually asynchronous, a very recent write might not yet be visible on a read replica, a small, real lag risk worth understanding clearly.

![A write going to the primary, replicated asynchronously, and a read replica potentially briefly showing slightly old data](../images/read-replicas/1786040749851-14582147.png)

Read capacity scales by simply adding more read replicas, each one adding more capacity to handle read traffic, a straightforward way to grow.

![Starting with one replica, adding more replicas, and read capacity growing with each one added](../images/read-replicas/1786040751569-924886354.png)

---

## 5. Examples

### 5.1 A simple example

A blog sending its article read traffic to a read replica, while sending new article publishes to the primary.

### 5.2 A slightly bigger example

An e-commerce platform sending product catalog browsing traffic to read replicas, while sending checkout and order writes to the primary.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A social media platform routes the vast majority of its read traffic, viewing posts, profiles, and feeds, to a pool of read replicas, while writes, like posting or liking something, go directly to the primary. This split lets them scale read capacity independently from write capacity, adding more read replicas during high traffic periods without needing to touch the primary at all.

---

## 6. Code Implementation

A simple application level pattern for routing reads and writes differently.

```javascript
// Application code routing reads and writes to different connections.
const primaryDb = connect('primary-host');
const replicaDb = connect('replica-host');

// Writes always go to the primary.
async function createOrder(order) {
    return primaryDb.query('INSERT INTO orders ...', order);
}

// Reads go to a replica, taking load off the primary.
async function getOrderHistory(customerId) {
    return replicaDb.query('SELECT * FROM orders WHERE customer_id = $1', [customerId]);
}
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both supporting read replicas natively through their built in replication features.
- Connection pooling and proxy tools, like PgBouncer or ProxySQL, sometimes used to automatically route reads and writes.
- Managed database services, like Amazon RDS Read Replicas, offering this pattern with minimal manual setup.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Read replicas let you scale read capacity by simply adding more of them.
- They take real load off the primary, letting it focus on writes.
- They work especially well for read heavy applications, a genuinely common real-world pattern.

### 8.2 Limitations

- Replication lag means a read replica can briefly show slightly out of date data.
- Write capacity does not scale through read replicas, the primary remains the single write bottleneck.
- Application code needs explicit logic to route reads and writes appropriately, adding some complexity.

### 8.3 Alternatives to consider

For an application where every read must reflect the absolute latest write immediately, reading from the primary directly may be necessary for that specific, critical read, even at some extra load cost.

---

## 9. Best Practices

- Route reads that can tolerate a small amount of lag to read replicas, keeping the primary focused on writes.
- Read from the primary directly for anything requiring the absolute latest, most current data.
- Monitor replication lag actively, especially as read replica load grows.

---

## 10. Real Company Usage

Social media and content platforms route the bulk of their heavy read traffic to read replicas as standard practice.

E-commerce platforms use read replicas for browsing and search, while keeping checkout writes on the primary.

Reporting and analytics queries are commonly pointed at a dedicated read replica, keeping heavy reporting load off the primary entirely.

---

## 11. Hands-on Project

Practice implementing a basic read write split.

1. Set up a primary database and one read replica.
2. Write application code that sends writes to the primary and reads to the replica.
3. Write data through the primary and confirm it appears correctly on the replica shortly after.
4. Observe and note any brief replication lag during this process.

---

## 12. Production Tips & Debugging

- Monitor replication lag continuously, especially under heavy read replica load.
- For anything requiring the absolute latest data immediately after a write, read from the primary directly.
- Add more read replicas as read traffic grows, rather than overloading a fixed, small number of them.

> **Common mistake**
> 
> Reading immediately after a write from a read replica and being confused when the just written data does not appear yet, without accounting for the small, expected replication lag covered in this topic.

---

## 13. Summary

Read replicas use replication deliberately to scale read capacity, spreading read traffic across additional servers while keeping all writes on the primary.

- They work especially well for read heavy applications, a genuinely common real-world pattern.
- Replication lag is a real, small tradeoff to understand and design around.
- The next topic covers sharding, a technique for scaling writes as well, by splitting data itself across multiple servers.

