# Partitioning

*DBMS & SQL › Database Scaling*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/partitioning

The previous topic covered sharding, splitting data across multiple servers. This topic covers partitioning, a related but distinct technique, splitting a large table into smaller pieces within a single database server, without needing separate machines at all.

Partitioning is a genuinely simpler step than sharding, and is often reached for well before sharding becomes necessary, specifically to keep queries on a very large table fast.

![One logical table split into separate partitions by month, January, February, and March](../images/partitioning/1786040859540-464085005.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A logging platform stored years of log entries in a single, enormous table, and even simple queries filtering for just the last week of logs had become slow, since the database still had to consider the table full, massive size during query planning. Partitioning the table by month meant a query for the last week only needed to touch the current month partition, a tiny fraction of the total data, and query performance improved dramatically, without adding a single additional server.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A single, enormous table can become slow to query and maintain, even with good indexing, simply because of its sheer overall size, especially for operations that only ever need a small, recent slice of that data.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Partitioning splits a large table into smaller, more manageable pieces within the same database server, letting queries that only need a specific slice of data skip the rest entirely.

---

## 2. Core Concepts

### 2.1 What partitioning is

Partitioning splits one large logical table into smaller physical pieces, called partitions, while still letting the application query it as if it were a single table.

### 2.2 Range partitioning

Range partitioning splits data by a range of values, like one partition per month of a date column, a very common, practical approach for time series style data.

### 2.3 List partitioning

List partitioning splits data by a specific set of values, like one partition per region, grouping rows that share a specific, discrete value together.

### 2.4 Hash partitioning

Hash partitioning applies a hash function, the same idea covered in the hash index topic, to spread rows evenly across partitions, when no natural range or list grouping fits well.

### 2.5 Partition pruning

Partition pruning is the query optimizer ability to skip partitions that clearly cannot contain matching rows, based on the query filter, dramatically reducing how much data needs to be scanned.

| Partitioning Type | Best Suited For |
|---|---|
| Range | Time series data, like logs or orders by date |
| List | Data naturally grouped by a specific value, like region |
| Hash | Data with no natural grouping, spreading load evenly |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, partitioning a large table**
> 
> - Identify a large table where queries commonly filter on a specific column, like a date.
> - Choose a partitioning strategy, range, list, or hash, matching your actual query patterns.
> - Define the partitions, like one per month for range partitioning by date.
> - The database automatically routes inserts to the correct partition based on that column value.
> - Queries filtering on the partition column benefit from partition pruning, skipping irrelevant partitions entirely.

![A query filtering by March skipping the January and February partitions entirely, only scanning the relevant one](../images/partitioning/1786040863294-788678143.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Partitioning and sharding solve a similar underlying problem, but at a genuinely different scope, partitioning splits data within one server, sharding splits data across multiple servers entirely.

![Partitioning splitting data within one server, sharding splitting data across multiple servers](../images/partitioning/1786040861514-475068232.png)

Databases support a few common partitioning strategies, each suited to a different, real data and query pattern.

![Range partitioning by value ranges like dates, list partitioning by specific values like region, and hash partitioning spreading data evenly](../images/partitioning/1786040864980-305347680.png)

---

## 5. Examples

### 5.1 A simple example

A logs table range partitioned by month, letting a query for recent logs skip every older, irrelevant partition.

### 5.2 A slightly bigger example

An orders table list partitioned by region, letting region specific reports scan only their relevant partition.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Analytics and logging platforms handling years of historical data commonly range partition their largest tables by date, often by month or even by day. This lets them keep recent, actively queried data fast to access, while older partitions can even be moved to cheaper, slower storage or archived entirely, without touching the actively used, recent partitions at all.

---

## 6. Code Implementation

Creating a range partitioned table by date in PostgreSQL.

```sql
-- Create the parent, partitioned table.
CREATE TABLE logs (
    id INT NOT NULL,
    message TEXT NOT NULL,
    created_at DATE NOT NULL
) PARTITION BY RANGE (created_at);

-- Create individual partitions covering specific date ranges.
CREATE TABLE logs_2026_01 PARTITION OF logs
    FOR VALUES FROM ('2026-01-01') TO ('2026-02-01');

CREATE TABLE logs_2026_02 PARTITION OF logs
    FOR VALUES FROM ('2026-02-01') TO ('2026-03-01');

-- This query only scans the relevant partition, thanks to pruning.
SELECT * FROM logs WHERE created_at BETWEEN '2026-02-01' AND '2026-02-15';
```

---

## 7. Libraries & Ecosystem

- PostgreSQL declarative partitioning, supporting range, list, and hash partitioning natively.
- MySQL partitioning, offering similar range, list, and hash based partitioning support.
- Database monitoring tools, useful for confirming partition pruning is actually happening through EXPLAIN.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Partitioning keeps queries fast on a very large table, by letting the database skip irrelevant partitions entirely.
- It can simplify maintenance, like archiving or deleting old data, by working with entire partitions at once.
- It requires no additional servers, unlike sharding, making it a simpler first step.

### 8.2 Limitations

- Partitioning alone does not scale write throughput across multiple servers, the whole table still lives on one server.
- A poorly chosen partitioning column can leave queries unable to benefit from partition pruning at all.
- Some constraints, like certain unique constraints, can become more complex across partitions.

### 8.3 Alternatives to consider

If a single server, even partitioned, genuinely cannot handle your total write volume, sharding, covered in the previous topic, becomes the necessary next step.

---

## 9. Best Practices

- Partition on a column your real, common queries actually filter on, to genuinely benefit from partition pruning.
- Use partitioning to simplify maintenance tasks, like archiving old data by simply dropping an old partition.
- Confirm partition pruning is actually happening using EXPLAIN, rather than assuming it automatically works.

---

## 10. Real Company Usage

Logging and analytics platforms commonly range partition their largest tables by date, for both performance and easier archiving.

Multi region companies sometimes list partition data by region, aligning storage with how their data is actually queried.

Database administrators reach for partitioning as a first, simpler step before considering the added complexity of full sharding.

---

## 11. Hands-on Project

Practice creating and querying a partitioned table.

1. Create a range partitioned logs table by month, with a few sample partitions.
2. Insert sample rows across different months.
3. Run a query filtering by a specific month and confirm with EXPLAIN that only the relevant partition is scanned.
4. Try dropping an old partition entirely, and confirm it removes exactly that slice of data.

---

## 12. Production Tips & Debugging

- Always verify partition pruning is genuinely happening with EXPLAIN, rather than assuming it based on the schema alone.
- Choose a partitioning column that matches your real, common query filters, not an arbitrary one.
- Consider partitioning before reaching for the added complexity of sharding, if a single server can still handle your write volume.

> **Common mistake**
> 
> Partitioning a table on a column that queries rarely actually filter by, gaining none of the partition pruning benefit this technique is specifically meant to provide.

---

## 13. Summary

Partitioning splits a large table into smaller, manageable pieces within a single database server, letting queries skip irrelevant partitions entirely through partition pruning.

- It is a genuinely simpler step than sharding, requiring no additional servers.
- Choosing a partitioning column that matches your real, common query patterns is essential to actually benefit from it.
- The next topic covers consistency tradeoffs, connecting these scaling techniques back to the CAP theorem covered earlier in this course.

