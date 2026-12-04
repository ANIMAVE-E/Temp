# Clustered Index

*DBMS & SQL › Indexing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/clustered-index

The previous topic covered why indexing matters in general. This topic covers the clustered index specifically, a special kind of index that actually determines the physical order data is stored in on disk.

A clustered index is genuinely different from every other index type covered later in this module, and understanding that difference clearly avoids a lot of confusion later.

![Table data organized by a clustered index, with rows physically stored in index order](../images/clustered-index/1786040196631-889285473.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A reporting query needed to fetch every order placed within a specific range of order ids, say orders one hundred through two hundred. Because the orders table primary key, id, was the clustered index, those rows were physically stored right next to each other on disk, and the database could read them in one smooth, sequential pass. If the table had been stored in no particular physical order, the database would have had to jump around the disk to gather the same rows, a noticeably slower operation.

### 1.2 The business problem

> 💡 **The business problem**
> 
> When rows related by a range, like a range of ids or dates, are scattered randomly across physical storage, reading that range efficiently becomes genuinely harder for the database.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A clustered index physically arranges table data in a specific, sorted order, which makes range based queries on that column noticeably faster, since the matching rows sit right next to each other on disk.

---

## 2. Core Concepts

### 2.1 What a clustered index is

A clustered index determines the actual, physical order table rows are stored in on disk, sorted by the indexed column, rather than being a separate structure pointing to the data.

### 2.2 Only one per table

A table can have only one clustered index, since the data itself can only be physically sorted in one order at a time.

### 2.3 Usually the primary key

Most databases automatically create the clustered index on the primary key, unless a different column is explicitly chosen instead.

### 2.4 Great for range queries

Because rows are physically stored in sorted order, a clustered index is especially efficient for range queries, like fetching every row between two id or date values.

### 2.5 Heap tables

A table with no clustered index is called a heap, its rows are stored in no particular physical order, usually just the order they were inserted.

| Aspect | Clustered Index |
|---|---|
| Physical storage | Table rows are physically sorted by the index key |
| Count per table | Only one allowed |
| Best for | Range queries and ordered scans |
| Usually built on | The primary key, by default |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, a clustered index in action**
> 
> - A table is created with a primary key, which most databases automatically use for the clustered index.
> - As rows are inserted, the database keeps them physically stored in sorted order by that key.
> - A range query, like a WHERE clause with BETWEEN, on that key can now read one contiguous block of rows.
> - This contiguous read is far faster than jumping around to gather scattered rows.

![Rows sorted physically on disk by id, making a range read very fast since it is sequential](../images/clustered-index/1786040198536-277227357.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A table can only have one clustered index, and most databases build it automatically on the primary key unless told otherwise.

![A table allowing only one clustered index, usually built automatically on the primary key](../images/clustered-index/1786040200095-896754057.png)

A query filtering a range on the clustered index key, like an id range, reads one contiguous block of physically sorted rows, a genuinely fast operation.

![A range query on the clustered index key reading one contiguous block of rows, very fast](../images/clustered-index/1786040201712-810126951.png)

Without a clustered index, a table is a heap, with rows stored in no particular physical order, generally the order they happened to be inserted in.

![A heap table with rows in no particular physical order, compared with a clustered index physically sorting rows by the index key](../images/clustered-index/1786040203298-843121050.png)

---

## 5. Examples

### 5.1 A simple example

An orders table with its clustered index on the auto incrementing id column, making it fast to fetch a recent, contiguous range of orders.

### 5.2 A slightly bigger example

A time series table with its clustered index on a timestamp column, making date range queries especially fast, since matching rows are physically adjacent.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A logging platform storing millions of log entries chose to cluster its main table on a timestamp column, rather than the default auto incrementing id, specifically because almost every real query filtered by a date or time range. This deliberate choice of clustering key, matching the actual, real query pattern, made their most common queries noticeably faster than leaving the default clustered index in place.

---

## 6. Code Implementation

Most databases build the clustered index automatically from the primary key, MySQL InnoDB shown here explicitly.

```sql
-- In MySQL InnoDB, the primary key IS the clustered index by default.
CREATE TABLE orders (
    id INT PRIMARY KEY, -- this becomes the clustered index automatically
    customer_id INT NOT NULL,
    order_date DATE NOT NULL
);

-- A range query on id benefits directly from the clustered index,
-- reading a contiguous block of physically sorted rows.
SELECT * FROM orders WHERE id BETWEEN 100 AND 200;
```

---

## 7. Libraries & Ecosystem

- MySQL with InnoDB, where the primary key is always the clustered index, by design.
- SQL Server, which allows explicitly choosing a different column as the clustered index.
- PostgreSQL, which technically does not maintain a true clustered index automatically, using the CLUSTER command instead for a one time physical reorder.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Range queries on the clustered index key are especially fast, reading contiguous, physically sorted rows.
- It requires no extra separate storage structure, since it defines the physical layout of the table itself.
- It naturally supports fast, sorted scans of the whole table by that key.

### 8.2 Limitations

- A table can only have one clustered index, so it must be chosen thoughtfully.
- Inserting a row out of physical sort order can be more expensive than appending to the end.
- Choosing the wrong clustering key can leave your actual most common query pattern without this specific benefit.

### 8.3 Alternatives to consider

If your actual most common queries filter on a column other than the primary key, consider whether that column would make a better clustering key instead, where the database supports choosing it explicitly.

---

## 9. Best Practices

- Let the clustered index default to the primary key unless you have a clear, measured reason to change it.
- Consider clustering on a column your application queries in ranges most often, like a timestamp for time series data.
- Avoid frequently inserting rows wildly out of clustered order, it can hurt insert performance.

---

## 10. Real Company Usage

Logging and time series platforms often deliberately cluster their main tables on a timestamp column for faster range queries.

Most everyday production tables simply use the default clustered index on their primary key without any issue.

Database administrators review clustering choices specifically for tables with heavy range query patterns.

---

## 11. Hands-on Project

Practice observing the benefit of a clustered index for range queries.

1. Create a table with an auto incrementing primary key and insert a reasonably large number of rows.
2. Run a range query using BETWEEN on the primary key and check its EXPLAIN plan.
3. Compare that against a range query filtering on a different, non indexed column.
4. Note the difference in how each query is executed.

---

## 12. Production Tips & Debugging

- If range queries on a specific column are consistently slow, consider whether that column would benefit from being the clustering key.
- Understand which column your specific database uses as the clustered index by default, it genuinely varies between systems.
- Avoid unnecessary, frequent physical reordering of a large, actively used table, it can be an expensive operation.

> **Common mistake**
> 
> Assuming every index behaves the same way as a clustered index, and being surprised when adding a regular, non-clustered index, covered in the next topic, does not physically reorder the table data at all.

---

## 13. Summary

A clustered index physically sorts a table data on disk by the indexed column, making range queries on that column especially fast, and every table can have only one.

- It usually defaults to the primary key, unless explicitly chosen otherwise.
- It is especially valuable for queries that filter or scan a range of values.
- The next topic covers non-clustered indexes, a genuinely different kind of index that does not affect physical row order.

