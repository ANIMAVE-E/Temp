# Query Optimization

*Spring Boot & Microservices › Spring Boot Performance*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-40-spring-boot-performance/spring-boot-microservices-a-to-z-query-optimization

*Query optimization is the practice of reshaping a database query so it does the same job with far less work.*

![A slow query having its execution plan reviewed and then being rewritten or indexed into a fast query](../images/spring-boot-microservices-a-to-z-query-optimization/1788694672962-562065089.png)

---

## 1. What is Query Optimization?

Query optimization is the process of making a database query return the same correct result while doing less work.

It usually involves adding the right index rewriting the query itself or reducing the amount of data requested.

The previous two topics in this module focused on connections rather than the queries running over them.

A perfectly pooled connection still cannot rescue a query that scans an entire table on every call.

This topic focuses purely on the query itself once a healthy connection is already available.

> 💡 **Definition**
> 
> Query optimization is the practice of rewriting or indexing a database query so it achieves the same correct result using significantly less time and fewer resources.

---

## 2. Why Query Optimization Matters

A single unoptimized query can dominate the response time of an otherwise fast endpoint.

The cost of a bad query also grows as the underlying table grows which makes it worse over time.

### What Query Optimization Provides

- Lower response times for data heavy endpoints
- Reduced load on shared database infrastructure
- Query performance that stays stable as tables grow
- Fewer timeouts under concurrent load

---

## 3. Analogy: A Librarian Using An Index Card Catalog

Finding one book is instant with a catalog and painfully slow without one.

> 💡 **Analogy**
> 
> A librarian asked for a specific book has two options. Walking every single shelf from front to back eventually finds the book but wastes enormous time. Checking the index card catalog first jumps straight to the correct shelf and the correct spot on that shelf. A database index works exactly like that catalog. A query without a matching index forces the database engine to scan every row the slow way. The same query with the right index jumps directly to the matching rows.

![A book being requested and either found through a catalog lookup or found only by scanning every shelf](../images/spring-boot-microservices-a-to-z-query-optimization/1788694673581-839250431.png)

---

## 4. Core Concepts

A handful of ideas cover most real world query optimization work.

### 4.1 Indexes

An index lets the database jump directly to matching rows instead of scanning the entire table.

### 4.2 Execution Plans

An execution plan shows exactly how the database engine intends to run a given query.

### 4.3 Selecting Only What Is Needed

Requesting only the columns and rows actually needed reduces both database and network work.

### 4.4 Query Shape

Small rewrites such as avoiding functions on indexed columns can let the database use an index it would otherwise skip.

---

## 5. How It Works

A typical optimization pass follows the same repeatable steps.

1. A slow query is identified through logging or monitoring
2. The execution plan for that query is captured and reviewed
3. The plan reveals whether the database is scanning a full table or using an index
4. A missing index is added or the query itself is rewritten to be index friendly
5. The execution plan is checked again to confirm the new behavior
6. Response time is measured under realistic data volume to confirm the fix

---

## 6. Architecture & Components

A few pieces work together whenever a query gets optimized.

- The query planner deciding how to execute a given statement
- Indexes maintained by the database engine
- Table statistics the planner relies on to make good decisions
- The application layer deciding exactly what data to request

| Before Optimization | After Optimization |
|---|---|
| Full table scan on every call | Direct index lookup on every call |
| Selects every column even unused ones | Selects only the columns actually needed |
| Response time grows as the table grows | Response time stays roughly flat as the table grows |

---

## 7. Setup & Configuration

Most relational databases expose an EXPLAIN command directly through SQL for reviewing a query plan.

**sql**

```sql
EXPLAIN ANALYZE
SELECT id status total
FROM orders
WHERE status = 'OPEN'
ORDER BY created_at DESC;
```

Running this against a query with realistic data volume shows exactly where the database is spending its time.

---

## 8. Basic Implementation

Adding a matching index is often the single highest impact change available for a slow query.

**sql**

```sql
CREATE INDEX idx_orders_status_created_at
ON orders (status created_at DESC);
```

This index matches both the filter column and the sort column the earlier query actually uses letting the database avoid a full scan entirely.

---

## 9. Advanced Concepts

Two nuances matter once basic indexing is already in place.

### 9.1 Projection Queries

Returning a narrow DTO projection instead of a full entity avoids loading columns the caller never actually uses.

### 9.2 Composite Index Column Order

A composite index only helps efficiently when a query's filter and sort columns match the order the index was created with.

---

## 10. Practical / Real-World Usage

Picture a dashboard query that grows slower every month as an events table keeps accumulating rows.

- The team captures an execution plan and sees a full table scan on the events table
- A composite index is added matching the query's filter and sort columns
- The execution plan now shows a direct index scan instead of a full table scan
- Response time returns to normal and stays flat as the table continues growing

---

## 11. Error Handling & Troubleshooting

Query performance problems tend to fall into a small number of recognizable patterns.

| Problem | Likely Cause | Fix |
|---|---|---|
| Query gets slower as the table grows | No index supports the filter or sort columns used | Add a composite index matching the real query pattern |
| An index exists but is not being used | A function or type mismatch on the column disables the index | Rewrite the query so the indexed column is used directly |
| Query is fast alone but slow under load | Lock contention or resource competition on shared hardware | Review concurrent access patterns alongside the query itself |

> **Note**
> 
> Always verify an index actually gets used by rechecking the execution plan after adding it.

---

## 12. Testing Performance & Security

### Testing

Test query performance against a dataset sized close to production rather than a handful of rows.

### Performance

Query optimization typically delivers the largest single improvement available anywhere in a data heavy endpoint.

### Security

Always use parameterized queries so optimization work never reintroduces a SQL injection risk.

---

## 13. Best Practices

- Always review an execution plan before assuming why a query is slow
- Add indexes that match real filter and sort columns together
- Select only the columns an endpoint actually needs
- Reconfirm the execution plan after every change
- Revisit indexes periodically as query patterns evolve

### Key Takeaway

1. Query optimization reshapes a query to do the same job with far less work
2. Indexes and execution plans are the two most important tools available
3. Selecting narrower data reduces both database and network cost
4. This work often delivers the single biggest performance win in a data heavy endpoint

