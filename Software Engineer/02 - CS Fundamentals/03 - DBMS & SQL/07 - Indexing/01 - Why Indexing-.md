# Why Indexing?

*DBMS & SQL › Indexing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/why-indexing

The previous module covered transactions and concurrency, how a database handles multiple operations safely. This module moves into a different, equally important area, indexing, how a database makes queries fast, even across millions of rows.

This first topic explains why indexing matters at all, using a genuine before and after comparison that makes the difference immediately obvious.

![A query without an index scanning every row, a query with an index jumping directly to matching rows](../images/why-indexing/1786040137868-305953336.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A support team built a simple tool to look up a customer by their email address, and it worked fine during testing with a handful of sample rows. Once the customers table grew to a few million real rows, that same lookup started taking several seconds every single time, because the database had to check every single row one by one to find a match. Adding an index on the email column brought that same lookup down to a few milliseconds, instantly, without changing a single line of application code.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without an index, finding rows that match a condition means checking every single row in the table, one at a time, which becomes genuinely, painfully slow as a table grows to millions of rows.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> An index gives the database a fast, organized way to jump directly to matching rows, instead of checking every row one by one, and understanding how it works is essential for building anything that needs to perform well at real scale.

---

## 2. Core Concepts

### 2.1 What an index is

An index is a separate, organized data structure that a database maintains alongside a table, specifically to make finding matching rows fast.

### 2.2 The book index analogy

An index works much like the index at the back of a textbook, instead of reading every single page to find a topic, you jump straight to the right page using the index.

### 2.3 Full table scan

A full table scan is what happens without an index, the database checks every single row against the condition, one at a time, which is slow at any real scale.

### 2.4 Index lookup

An index lookup uses the index structure to jump almost directly to the matching rows, skipping the need to check every other row in the table.

### 2.5 Indexes are not free

An index speeds up reads on the column it covers, but it also costs something, extra storage space, and slightly slower writes, since the index itself has to be updated on every insert, update, or delete.

| Without an Index | With an Index |
|---|---|
| Every row is checked, one by one | The database jumps almost directly to matching rows |
| Slower as the table grows larger | Stays fast even as the table grows large |
| No extra storage used | Uses extra storage for the index structure |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, a query using an index**
> 
> - A query runs with a condition on a specific column, like WHERE email equals a value.
> - The database checks whether an index exists on that column.
> - If an index exists, the database uses it to jump almost directly to matching rows.
> - If no index exists, the database falls back to a full table scan, checking every row.
> - The matching rows are returned to the query.

![A book with no index requiring every page to be read, a book with an index letting you jump straight to the right page](../images/why-indexing/1786040143162-123348940.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Without an index, searching for one specific customer among a million rows means checking every single row, one at a time, a genuinely slow operation at that scale.

![Searching for one customer among a million rows without an index, checking every single row one by one](../images/why-indexing/1786040139764-780532554.png)

With an appropriate index, that same search jumps almost directly to the matching row, without checking every other row along the way.

![Searching for one customer among a million rows with an index, jumping almost directly to the matching row](../images/why-indexing/1786040141440-245588626.png)

This performance benefit is not free, an index costs some extra storage and slightly slower writes, a tradeoff explored much further in the index tradeoffs topic later in this module.

![An index making reads faster on the column it covers, while costing slightly slower writes and extra storage](../images/why-indexing/1786040144777-509437637.png)

---

## 5. Examples

### 5.1 A simple example

A users table with an index on the email column, making login lookups by email fast, even with millions of users.

### 5.2 A slightly bigger example

An orders table with an index on customer_id, making it fast to fetch every order belonging to a specific customer.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce platform search feature relies heavily on proper indexes across product name, category, and price columns. Without these indexes, searching or filtering products across a catalog of millions of items would take seconds per search, an experience no real customer would tolerate. Every fast search experience you use daily depends on indexing working correctly behind the scenes.

---

## 6. Code Implementation

Comparing a query before and after adding an index.

```sql
-- Without an index, this query does a full table scan.
SELECT * FROM customers WHERE email = 'priya@example.com';

-- Adding an index on the email column.
CREATE INDEX idx_customers_email ON customers(email);

-- The same query now uses the index instead of scanning every row.
SELECT * FROM customers WHERE email = 'priya@example.com';

-- EXPLAIN shows the actual plan chosen, confirming the index is used.
EXPLAIN SELECT * FROM customers WHERE email = 'priya@example.com';
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both supporting CREATE INDEX directly, with several index types covered later in this module.
- EXPLAIN and EXPLAIN ANALYZE, the tools used to confirm whether a query is actually using an index.
- Database monitoring tools, often surfacing slow queries that are missing a helpful index.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- An index can turn a query from seconds down to milliseconds on a large table.
- It keeps query performance stable even as a table grows to millions of rows.
- It requires no change to application code, only a schema level addition.

### 8.2 Limitations

- An index uses extra storage space, proportional to the size of the indexed column and table.
- Every write to an indexed column also has to update the index, adding some overhead.
- Adding too many indexes, especially ones rarely used, can hurt write performance without a matching read benefit.

### 8.3 Alternatives to consider

For a genuinely small table that will never grow large, an index may add more overhead than benefit, and a full table scan can remain perfectly fast enough.

---

## 9. Best Practices

- Add an index on any column frequently used in a WHERE clause, JOIN condition, or ORDER BY.
- Use EXPLAIN to confirm a query is actually using the index you expect.
- Avoid adding indexes speculatively on columns that are rarely queried.

---

## 10. Real Company Usage

Every production application handling real scale relies on carefully chosen indexes to keep queries fast.

Database administrators regularly review slow query logs specifically looking for missing, helpful indexes.

E-commerce search and filtering features depend entirely on well designed indexes to stay fast at scale.

---

## 11. Hands-on Project

Practice observing the real performance difference an index makes.

1. Create a table and insert a reasonably large number of sample rows.
2. Run a query filtering on a column with no index, and note it using EXPLAIN.
3. Add an index on that column, and run the same query again.
4. Compare the EXPLAIN output before and after, confirming the index is now being used.

---

## 12. Production Tips & Debugging

- If a specific query is consistently slow, check with EXPLAIN whether it is missing a helpful index.
- Watch for write performance degrading after adding many indexes to a heavily written table.
- Review and remove indexes that are genuinely never used, they add write overhead for no real read benefit.

> **Common mistake**
> 
> Assuming a database is automatically fast at any scale without any indexes, and only discovering the real cost of a full table scan once the table has grown large enough in production to actually notice.

---

## 13. Summary

An index gives a database a fast, organized way to jump directly to matching rows, instead of checking every row through a full table scan.

- Indexing keeps query performance stable and fast, even as a table grows to millions of rows.
- An index is not free, it costs extra storage and some write overhead in exchange for much faster reads.
- The next topic covers clustered indexes, the specific way a table data itself can be physically organized around an index.

