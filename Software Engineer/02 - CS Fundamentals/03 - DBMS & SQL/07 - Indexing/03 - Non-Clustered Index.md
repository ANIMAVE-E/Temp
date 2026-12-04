# Non-Clustered Index

*DBMS & SQL › Indexing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/non-clustered-index

The previous topic covered the clustered index, which physically reorders a table data. This topic covers the non-clustered index, a genuinely different kind of index, a separate structure that points back to the actual rows, without touching their physical order at all.

Most of the indexes you create day to day in real application work are actually non-clustered indexes, so understanding this one clearly matters a lot in practice.

![Table data left in its original physical order, with a non-clustered index as a separate structure pointing back to matching rows](../images/non-clustered-index/1786040253410-251523101.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team needed fast lookups on a users table both by id, the primary key, and separately by email, for login. Since a table can have only one clustered index, and that was already the id column, they added a non-clustered index specifically on email instead. This gave them fast lookups by email too, as a completely separate structure sitting alongside the table, without disturbing the physical order the id based clustered index had already established.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A table can only have one clustered index, but real applications frequently need fast lookups on more than one column, like both id and email.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A non-clustered index lets you add fast lookups on additional columns, as many as you genuinely need, without being limited to the single clustered index a table can have.

---

## 2. Core Concepts

### 2.1 What a non-clustered index is

A non-clustered index is a separate structure that stores the indexed column values along with a pointer back to the actual row, without changing the table physical storage order at all.

### 2.2 Several allowed per table

Unlike a clustered index, a table can have many non-clustered indexes, one for each column, or combination of columns, you genuinely need fast lookups on.

### 2.3 The extra lookup step

Because a non-clustered index only stores a pointer, finding a row through it takes two steps, first finding the matching entry in the index, then following the pointer back to fetch the actual row.

### 2.4 Most indexes you create are non-clustered

When you run CREATE INDEX in most databases, without special configuration, you are creating a non-clustered index, the clustered one is usually already fixed to the primary key.

### 2.5 Good for equality and varied lookups

Non-clustered indexes work well for equality lookups, like searching by email, and for supporting several different lookup patterns on the same table at once.

| Aspect | Non-Clustered Index |
|---|---|
| Physical storage | Table rows are left in their original order |
| Count per table | Several allowed |
| Lookup mechanism | Index entry, then a pointer back to the row |
| Typical use | Most CREATE INDEX statements in everyday use |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, a non-clustered index in action**
> 
> - A non-clustered index is created on a specific column, like email.
> - The database builds a separate structure holding sorted email values, each with a pointer back to its actual row.
> - A query filtering by email finds the matching entry quickly in this separate structure.
> - The database follows the pointer to fetch the full row from the table.

![A non-clustered index on email finding a pointer to the matching row, then the database following that pointer to fetch the full row](../images/non-clustered-index/1786040255377-586829418.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A table can have several non-clustered indexes at once, each one supporting fast lookups on a different column, all sitting alongside the single clustered index.

![A table with several non-clustered indexes, on email, city, and created_at, each supporting a different lookup pattern](../images/non-clustered-index/1786040257050-773648985.png)

The extra pointer following step is the main tradeoff of a non-clustered index, since the actual row data lives separately from the index entry itself.

![A non-clustered index finding a match, then needing an extra step to follow a pointer back to the actual table row](../images/non-clustered-index/1786040258747-298892154.png)

The clustered index physically reorders the table itself and is limited to one per table, while a non-clustered index is a separate structure, and several are allowed per table.

![A clustered index physically reordering the table with only one allowed, compared with several non-clustered indexes as separate structures](../images/non-clustered-index/1786040261399-966142594.png)

---

## 5. Examples

### 5.1 A simple example

A non-clustered index on a users table email column, supporting fast login lookups separate from the id based clustered index.

### 5.2 A slightly bigger example

A products table with non-clustered indexes on both category and price, supporting fast filtering on either column independently.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce platform orders table typically has several non-clustered indexes, one on customer_id for fetching a customer order history, one on status for finding all pending orders, and one on order_date for date range reports. Each of these supports a genuinely different, common query pattern, and none of them require reordering the underlying table itself.

---

## 6. Code Implementation

Creating several non-clustered indexes on the same table for different lookup patterns.

```sql
CREATE TABLE orders (
    id INT PRIMARY KEY, -- typically the clustered index
    customer_id INT NOT NULL,
    status VARCHAR(20) NOT NULL,
    order_date DATE NOT NULL
);

-- Non-clustered indexes supporting different, common query patterns.
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_order_date ON orders(order_date);

-- Each of these queries can now use its own dedicated index.
SELECT * FROM orders WHERE customer_id = 42;
SELECT * FROM orders WHERE status = 'pending';
SELECT * FROM orders WHERE order_date >= '2026-01-01';
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both defaulting CREATE INDEX to a non-clustered style index.
- Database EXPLAIN plans, showing exactly which non-clustered index, if any, was used for a given query.
- Index usage monitoring tools, useful for identifying unused non-clustered indexes worth removing.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- You can add as many non-clustered indexes as your actual query patterns genuinely need.
- They do not require reordering or disturbing the underlying table physical storage.
- They work well for a wide variety of lookup patterns across different columns.

### 8.2 Limitations

- Each lookup through a non-clustered index needs an extra step, following a pointer back to the actual row.
- Every additional non-clustered index adds some write overhead, since it needs to be updated too.
- Too many non-clustered indexes on a heavily written table can meaningfully slow down inserts and updates.

### 8.3 Alternatives to consider

A covering index, covered in the next topic, can sometimes avoid the extra pointer following step entirely, by storing everything a query needs directly in the index itself.

---

## 9. Best Practices

- Add non-clustered indexes for columns genuinely used often in WHERE, JOIN, or ORDER BY clauses.
- Review and remove non-clustered indexes that are rarely or never actually used.
- Balance the number of indexes on a table against how frequently that table is written to.

---

## 10. Real Company Usage

E-commerce platforms typically maintain several non-clustered indexes per major table, matching their real, common query patterns.

Database administrators regularly audit non-clustered index usage, removing ones that no longer earn their write overhead.

Most production schemas rely on non-clustered indexes far more heavily than the single clustered index alone.

---

## 11. Hands-on Project

Practice creating and using non-clustered indexes for different lookup patterns.

1. Create an orders table with a primary key and a few other columns.
2. Add non-clustered indexes on two different columns, like status and customer_id.
3. Run queries filtering on each column and confirm with EXPLAIN that each uses its own index.
4. Remove one index and observe the query plan fall back to a full table scan.

---

## 12. Production Tips & Debugging

- Use EXPLAIN to confirm a query is actually using the non-clustered index you expect it to.
- Track index usage statistics in production, and remove indexes that are consistently unused.
- Watch for write performance regressions after adding several new non-clustered indexes to a busy table.

> **Common mistake**
> 
> Adding a non-clustered index for every column that might someday be queried, without checking actual usage, silently slowing down every write to that table for indexes that rarely, if ever, get used by a real query.

---

## 13. Summary

A non-clustered index is a separate structure pointing back to the actual table rows, letting you add fast lookups on many different columns without being limited to a single clustered index.

- It costs an extra pointer following step per lookup, compared to a clustered index.
- Most everyday indexes you create are non-clustered, supporting a wide range of query patterns.
- The next topic covers composite indexes, which combine more than one column into a single index.

