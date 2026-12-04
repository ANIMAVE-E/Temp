# Database Bottlenecks

*DBMS & SQL › Database Scaling*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/database-bottlenecks

The last few topics covered specific scaling techniques, replication, read replicas, sharding, and partitioning. This topic steps back and covers database bottlenecks directly, how to actually recognize what is genuinely limiting your database performance, before reaching for any specific fix.

Choosing the right scaling technique depends entirely on correctly diagnosing the actual bottleneck first, applying the wrong fix wastes real effort and might not help at all.

![The main categories of database bottlenecks, CPU, memory, disk I O, and connections](../images/database-bottlenecks/1786040978132-590389087.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team assumed their slow database meant they needed to add read replicas immediately, and spent real time setting that up. Performance barely improved. After actually measuring, they discovered the real bottleneck was disk I O, their storage simply could not read and write data fast enough, a completely different problem read replicas do nothing to solve. Switching to faster storage fixed the actual issue directly, something proper diagnosis would have revealed immediately, without the wasted read replica effort first.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Applying a scaling technique without first correctly diagnosing the actual bottleneck can waste real engineering effort, and might not even address the genuine, underlying problem at all.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Knowing the main categories of database bottlenecks, CPU, memory, disk I O, and connections, and how to actually measure each one, lets you apply the right, targeted fix, rather than guessing.

---

## 2. Core Concepts

### 2.1 CPU bottleneck

A CPU bottleneck happens when the database server spends too much processing power on heavy computation, like complex queries, poor indexing, covered in the previous module, or inefficient sorting and aggregation.

### 2.2 Memory bottleneck

A memory bottleneck happens when the database does not have enough memory for its buffer cache, covered in the database architecture topic, forcing more frequent, slower disk reads.

### 2.3 Disk I O bottleneck

A disk I O bottleneck happens when the actual storage cannot read or write data fast enough, becoming the limiting factor regardless of how fast the CPU or memory could otherwise go.

### 2.4 Connection bottleneck

A connection bottleneck happens when too many simultaneous connections overwhelm the database, or too few pooled connections force the application to wait, a genuinely common, easily overlooked issue.

### 2.5 Diagnosing before fixing

Each of these bottlenecks needs a genuinely different fix, so correctly measuring which one is actually happening, using database and system monitoring tools, comes before choosing any specific solution.

| Bottleneck | Common Cause |
|---|---|
| CPU | Complex queries, poor indexing, heavy computation |
| Memory | Insufficient buffer cache, frequent disk reads |
| Disk I O | Storage unable to keep up with read and write demand |
| Connections | Too many simultaneous connections, or poor pooling |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, diagnosing a database bottleneck**
> 
> - Check CPU utilization on the database server first, is it consistently near its limit.
> - Check memory usage and buffer cache hit rate, is the database frequently falling back to disk.
> - Check disk I O metrics, is storage itself the limiting factor.
> - Check active connection count against your configured pool size and limits.
> - Apply a targeted fix matching the specific, actually measured bottleneck.

![A suspected bottleneck being actually measured across CPU, memory, disk, and connections, before choosing a fix](../images/database-bottlenecks/1786040980130-249833549.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Each specific bottleneck type calls for a genuinely different, targeted fix, a CPU bottleneck needs query and index optimization, a disk I O bottleneck needs faster storage or better caching, a connection bottleneck needs pooling.

![A CPU bottleneck fixed through query optimization and indexing, a disk I O bottleneck fixed through faster storage and caching, a connection bottleneck fixed through pooling](../images/database-bottlenecks/1786040982374-515607258.png)

The scaling techniques covered earlier in this module each address a different kind of bottleneck, read replicas for read heavy load, sharding for write heavy load, and partitioning for very large table performance.

![Read heavy bottlenecks addressed by read replicas, write heavy bottlenecks by sharding, large table bottlenecks by partitioning](../images/database-bottlenecks/1786040984150-185278484.png)

---

## 5. Examples

### 5.1 A simple example

A database with consistently high CPU usage during a specific, complex reporting query, pointing toward a query optimization or indexing fix.

### 5.2 A slightly bigger example

A database frequently running out of available connections during peak traffic, pointing toward a connection pooling fix, rather than a scaling technique at all.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A platform team investigating a slow application always starts by checking their database monitoring dashboard first, CPU, memory, disk I O, and connection count, before touching any code or infrastructure. This measurement-first discipline, the same one covered in the query optimization basics topic in the previous module, consistently leads them to the actual, real bottleneck faster than guessing ever would.

---

## 6. Code Implementation

Checking a few common bottleneck indicators directly in PostgreSQL.

```sql
-- Check active connection count against the configured maximum.
SELECT count(*) AS active_connections FROM pg_stat_activity;
SHOW max_connections;

-- Check buffer cache hit rate, a low rate can signal a memory bottleneck.
SELECT
  sum(heap_blks_hit) / nullif(sum(heap_blks_hit) + sum(heap_blks_read), 0) AS cache_hit_rate
FROM pg_statio_user_tables;

-- Check for currently long running queries, a sign of a CPU or lock bottleneck.
SELECT pid, now() - query_start AS duration, query
FROM pg_stat_activity
WHERE state = 'active'
ORDER BY duration DESC;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL pg_stat_activity and pg_statio views, useful for connection and cache hit rate diagnosis.
- System level monitoring tools, like top or a hosted metrics dashboard, for CPU, memory, and disk I O visibility.
- Connection pooling tools, like PgBouncer, directly addressing connection related bottlenecks.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Correctly diagnosing the actual bottleneck first saves real engineering effort on the right fix.
- It connects the scaling techniques covered in this module to the specific, real problems each one actually solves.
- It builds the same measurement-first habit as query optimization, covered in the previous module.

### 8.2 Limitations

- A production system can genuinely have more than one bottleneck at once, requiring careful, layered diagnosis.
- Some bottlenecks only appear under real, specific production load, and are hard to reproduce in testing.
- Monitoring and diagnosis take real, ongoing effort, not a one time check.

### 8.3 Alternatives to consider

For a genuinely small application well within its current capacity, deep bottleneck diagnosis is not yet necessary, focus that effort once real, measured performance issues actually appear.

---

## 9. Best Practices

- Always measure CPU, memory, disk I O, and connections before choosing a scaling technique.
- Match the fix to the specific, actually diagnosed bottleneck, not a generic, assumed one.
- Set up ongoing monitoring, so a bottleneck is caught early, before it becomes a genuine, urgent incident.

---

## 10. Real Company Usage

Platform and database teams maintain monitoring dashboards specifically tracking CPU, memory, disk I O, and connections continuously.

Performance incidents at real companies typically start with checking these same core metrics, before any specific fix is chosen.

Companies that scale successfully treat bottleneck diagnosis as a standard, recurring practice, not a one time exercise.

---

## 11. Hands-on Project

Practice diagnosing a database bottleneck using real metrics.

1. Set up monitoring, or use built in views, to check CPU, memory, disk, and connection metrics on a test database.
2. Run a deliberately heavy query and observe which metric moves the most.
3. Run a large number of simultaneous connections and observe connection related metrics.
4. Match each observed bottleneck to the appropriate fix covered in this topic.

---

## 12. Production Tips & Debugging

- Check all four bottleneck categories, CPU, memory, disk I O, and connections, before assuming which one is the actual cause.
- Set up alerting on these core metrics, so a genuine bottleneck is caught before it becomes a serious, urgent incident.
- Revisit bottleneck diagnosis periodically as traffic and data volume genuinely grow over time.

> **Common mistake**
> 
> Assuming a slow database automatically means adding a read replica or sharding is the right fix, without first actually measuring whether the real bottleneck is something entirely different, like disk I O or connection exhaustion.

---

## 13. Summary

Database bottlenecks fall into a few main categories, CPU, memory, disk I O, and connections, and correctly diagnosing which one is actually happening comes before choosing any specific fix.

- Each bottleneck type calls for a genuinely different, targeted solution.
- The scaling techniques covered earlier in this module each address a specific kind of bottleneck.
- The next and final topic in this module covers common database interview questions, tying this entire module together.

