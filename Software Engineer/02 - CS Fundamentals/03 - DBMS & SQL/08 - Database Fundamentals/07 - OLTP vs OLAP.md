# OLTP vs OLAP

*DBMS & SQL › Database Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/oltp-vs-olap

The previous topic looked at the CAP theorem, a tradeoff that matters for distributed systems. This topic covers a different, very practical distinction, OLTP versus OLAP, two different kinds of database workloads with different needs.

Understanding this difference explains why companies often run a separate reporting database alongside their main application database.

![OLTP handling many small, fast transactions, OLAP handling few large, complex analytical queries](../images/oltp-vs-olap/1786026359324-939362195.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> An online store ran its checkout process and its monthly sales report against the exact same database. Once the business grew, the report, which scanned millions of past orders, started slowing down live checkouts for real customers whenever it ran. Moving reporting to a separate OLAP database, built specifically for large scans, fixed the checkout slowdown completely, without touching the checkout database at all.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A single database optimized for fast, small transactions is not well suited to also running large, complex analytical queries, running both together can make one or both slow.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Recognizing whether a workload is OLTP or OLAP lets you design and choose the right kind of database for each, instead of forcing one system to do both jobs poorly.

---

## 2. Core Concepts

### 2.1 OLTP, online transaction processing

OLTP systems handle many small, fast transactions, like placing an order or updating a profile. They are optimized for quick reads and writes on individual rows.

### 2.2 OLAP, online analytical processing

OLAP systems handle fewer, larger, more complex queries, like a monthly sales report scanning millions of rows. They are optimized for large scans and aggregation, not individual row speed.

### 2.3 Schema shape

OLTP databases are usually normalized, covered in the next module, keeping data compact and writes fast. OLAP databases are often denormalized into wide, flat tables, making large scans simpler and faster.

### 2.4 Data freshness

OLTP data is always fully live and current. OLAP data is often refreshed periodically, hourly or daily, since perfect real time freshness matters less for most reporting.

| Aspect | OLTP | OLAP |
|---|---|---|
| Query type | Many small, simple queries | Fewer large, complex queries |
| Optimized for | Fast individual reads and writes | Large scans and aggregation |
| Schema | Normalized | Often denormalized |
| Data freshness | Always live | Often periodically refreshed |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, separating OLTP and OLAP workloads**
> 
> - The main application runs its everyday operations against an OLTP database, optimized for fast, small transactions.
> - Data is regularly extracted from the OLTP database into a separate OLAP system, often on a schedule.
> - The OLAP system stores that data in a shape suited to large scans, often denormalized.
> - Analysts and reports run against the OLAP system, without touching or slowing down the live OLTP database.

![Data regularly extracted from an OLTP database into a separate OLAP data warehouse for reporting](../images/oltp-vs-olap/1786026364805-722815835.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A single OLTP transaction, like placing one order, is fast and touches only a small number of rows.

![A customer placing one order, a single fast transaction updating one row](../images/oltp-vs-olap/1786026361203-279231912.png)

An OLAP query instead scans a huge number of rows to produce an aggregated result, and is expected to take longer.

![An analyst running a report that scans millions of rows to produce an aggregated result](../images/oltp-vs-olap/1786026363033-302356002.png)

The difference in schema shape reflects this, OLTP favors normalized tables for fast, safe writes, while OLAP favors wide, denormalized tables for fast, large scans.

![OLTP with normalized tables for fast writes, OLAP with denormalized, wide tables for fast scans](../images/oltp-vs-olap/1786026366538-422026705.png)

---

## 5. Examples

### 5.1 A simple example

An e-commerce checkout updating stock and creating an order is a classic OLTP transaction.

### 5.2 A slightly bigger example

A monthly revenue report grouping millions of orders by region and product category is a classic OLAP query.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Large e-commerce and banking companies run their live application on an OLTP database, and separately extract that data into an OLAP data warehouse for dashboards, reports, and analytics. This separation keeps checkout and account operations fast, while still allowing deep, heavy analysis elsewhere.

---

## 6. Code Implementation

A typical OLTP style query, small and fast.

```sql
-- OLTP style: fetch a single customer's most recent order, fast and small.
SELECT * FROM orders
WHERE customer_id = 42
ORDER BY created_at DESC
LIMIT 1;
```

```sql
-- OLAP style: aggregate revenue by month across all orders, large and heavy.
SELECT DATE_TRUNC('month', created_at) AS month, SUM(total) AS revenue
FROM orders
GROUP BY DATE_TRUNC('month', created_at)
ORDER BY month;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, commonly used as OLTP systems for live applications.
- Snowflake, BigQuery, and Redshift, purpose built OLAP data warehouses for large scale analytics.
- ETL and data pipeline tools, used to move data regularly from OLTP into OLAP systems.

| System | Typical Role |
|---|---|
| PostgreSQL, MySQL | OLTP, live application data |
| Snowflake, BigQuery, Redshift | OLAP, analytics and reporting |

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Separating OLTP and OLAP keeps live application performance fast and predictable.
- OLAP systems can be scaled and tuned specifically for large scans, without affecting the live app.
- Each system can use a schema shape suited to its actual workload.

### 8.2 Limitations

- Running two systems adds real operational complexity and cost.
- OLAP data is often not perfectly real time, since it is refreshed periodically.
- Building and maintaining a reliable data pipeline between the two takes real, ongoing engineering effort.

### 8.3 Alternatives to consider

For a small application with light reporting needs, running simple reports directly against the OLTP database can be acceptable, until it genuinely starts affecting live performance.

---

## 9. Best Practices

- Keep heavy, complex reporting queries off your live OLTP database once they start affecting performance.
- Extract data into a dedicated OLAP system for serious analytics needs.
- Design each system schema for its actual workload, normalized for OLTP, denormalized where it helps for OLAP.

---

## 10. Real Company Usage

E-commerce platforms run checkout on OLTP and sales dashboards on a separate OLAP warehouse.

Banks run account transactions on OLTP and risk or spending analysis on OLAP systems.

Most companies past a certain scale maintain this OLTP and OLAP separation as standard practice.

---

## 11. Hands-on Project

Practice recognizing OLTP versus OLAP workloads.

1. Write a query that looks up a single customer recent order, a typical OLTP query.
2. Write a query that aggregates total revenue by product category, a typical OLAP query.
3. Compare how each query would behave differently at a very large scale.

---

## 12. Production Tips & Debugging

- If live application performance degrades during report generation, that is a strong sign OLTP and OLAP workloads need separating.
- Monitor query patterns to catch heavy, OLAP-style queries accidentally running against your OLTP database.
- Keep the data pipeline between OLTP and OLAP monitored, a silently broken pipeline means stale reports nobody notices.

> **Common mistake**
> 
> Running heavy analytical reports directly against the live application database, slowing down real customer transactions during business hours.

---

## 13. Summary

OLTP and OLAP represent two different kinds of database workload, and recognizing which one you are dealing with shapes good database design.

- OLTP handles many small, fast transactions for everyday operations.
- OLAP handles fewer, larger, complex queries for analysis and reporting.
- This closes out the Database Fundamentals module. The next module moves into relational database design, starting with tables, rows, and columns.

