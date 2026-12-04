# B-Tree Index

*DBMS & SQL › Indexing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/b-tree-index

The last several topics covered different kinds of indexes, clustered, non-clustered, composite, and covering. This topic goes one level deeper, covering the B-Tree, the actual data structure most relational database indexes are genuinely built on underneath.

Understanding the B-Tree structure explains why indexes behave the way they do, fast lookups, fast range scans, and why they stay fast even as a table grows extremely large.

![A B-Tree structure, a root node branching down through branch nodes to leaf nodes holding the actual data pointers](../images/b-tree-index/1786040433744-620934916.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer once wondered why a database index lookup on a table with a million rows was barely any slower than the same lookup on a table with just a thousand rows. The answer lies in the B-Tree structure, since it is balanced, the number of steps needed to find any row grows extremely slowly as the table grows, roughly ten steps for a thousand rows, and only about twenty steps for a million rows, a genuinely small increase for a thousand times more data.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without an efficient underlying structure, an index would not actually help much as a table grows very large, since even organized data needs a genuinely fast way to be searched through.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> The B-Tree structure is specifically designed to stay balanced and shallow even as data grows enormously, which is exactly why database indexes remain fast at real, large scale.

---

## 2. Core Concepts

### 2.1 What a B-Tree is

A B-Tree is a balanced, sorted tree data structure, where every leaf node sits at roughly the same depth from the root, and data is organized to be found in relatively few steps.

### 2.2 Root, branch, and leaf nodes

A B-Tree has a root node at the top, branch nodes guiding the search down through the tree, and leaf nodes at the bottom holding the actual pointers to the real data.

### 2.3 Balanced structure

A B-Tree stays balanced automatically as data is inserted or deleted, meaning every leaf remains roughly the same distance from the root, keeping lookups consistently fast.

### 2.4 Logarithmic search time

Because the tree is balanced and each node can hold many entries, the number of steps needed to find a value grows very slowly, logarithmically, even as the total number of rows grows enormously.

### 2.5 Efficient range scans

B-Tree leaf nodes are linked together in sorted order, which is exactly what makes range queries, like BETWEEN or greater than comparisons, efficient, the database simply walks along the connected leaves.

| B-Tree Part | Role |
|---|---|
| Root node | The starting point of every search |
| Branch nodes | Guide the search down toward the right leaf |
| Leaf nodes | Hold the actual pointers to real data, linked in sorted order |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, a B-Tree search**
> 
> - The search starts at the root node.
> - At each branch node, the search compares the target value and moves left or right accordingly.
> - This repeats down through each level of the tree.
> - The search reaches a leaf node, which holds a pointer to the actual matching row.
> - Because the tree is balanced, this whole path stays short, even for a very large table.

![A search starting at the root, moving left or right at each level, and reaching the matching leaf quickly](../images/b-tree-index/1786040437300-115272335.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A balanced tree keeps every leaf roughly the same distance from the root, which is exactly what keeps lookup time consistently fast, regardless of which specific value is being searched for.

![A balanced B-Tree where every leaf sits roughly the same distance from the root](../images/b-tree-index/1786040435704-928364907.png)

Because leaf nodes are linked together in sorted order, a range scan simply walks along these connected leaves, without needing to search the tree again for every single row in the range.

![B-Tree leaf nodes linked together in sorted order, letting a range scan walk along them directly](../images/b-tree-index/1786040438936-410096836.png)

The number of steps needed grows extremely slowly as the number of rows grows, roughly ten steps for a thousand rows, and only about twenty steps for a million rows.

![A B-Tree needing about ten steps for a thousand rows, and only about twenty steps for a million rows](../images/b-tree-index/1786040440979-500297661.png)

---

## 5. Examples

### 5.1 A simple example

A B-Tree index on a primary key, letting a lookup by id find the matching row in a handful of steps, regardless of table size.

### 5.2 A slightly bigger example

A B-Tree index on order_date, letting a range query like orders from the last thirty days walk efficiently along the sorted, linked leaf nodes.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Nearly every default index you create in PostgreSQL or MySQL is a B-Tree index, chosen as the default specifically because it handles both equality lookups and range queries well, across almost every real, common use case. This single structure quietly powers the vast majority of fast queries running in production databases everywhere.

---

## 6. Code Implementation

B-Tree is the default index type, created automatically without needing to specify it.

```sql
-- This creates a B-Tree index by default, no special syntax needed.
CREATE INDEX idx_orders_order_date ON orders(order_date);

-- Explicitly specifying B-Tree in PostgreSQL, though it is the default anyway.
CREATE INDEX idx_orders_order_date_explicit ON orders USING BTREE (order_date);

-- Both equality and range queries benefit from this same B-Tree index.
SELECT * FROM orders WHERE order_date = '2026-01-15';
SELECT * FROM orders WHERE order_date BETWEEN '2026-01-01' AND '2026-01-31';
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both defaulting CREATE INDEX to the B-Tree structure.
- Computer science data structure courses, covering B-Trees in depth as a foundational structure well beyond databases.
- EXPLAIN plans, referring to a B-Tree index scan explicitly when this structure is used.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- B-Tree search time grows very slowly as data grows, staying fast even at a huge scale.
- It efficiently supports both equality lookups and range queries with the same structure.
- It is the well tested, reliable default choice for the vast majority of indexing needs.

### 8.2 Limitations

- B-Tree is not the most efficient structure for pure equality lookups compared to a hash index, covered in the next topic.
- Maintaining balance during inserts and deletes has some overhead, though it is well optimized in practice.
- It is not naturally suited to certain specialized data types, like full text search, which need different index types entirely.

### 8.3 Alternatives to consider

For a column used exclusively for equality comparisons, and never for range queries or sorting, a hash index, covered next, can sometimes be a faster, more specialized alternative.

---

## 9. Best Practices

- Default to a B-Tree index, it is the right choice for the vast majority of real, everyday indexing needs.
- Rely on B-Tree for any column used in range queries, sorting, or general equality lookups.
- Consider a specialized index type only when you have a genuinely specific, different need, like full text search.

---

## 10. Real Company Usage

Virtually every production relational database relies primarily on B-Tree indexes for the bulk of its query performance.

Database administrators default to B-Tree unless a query pattern specifically calls for a different, specialized index type.

Performance tuning teams study B-Tree behavior specifically to understand and improve range query performance.

---

## 11. Hands-on Project

Practice observing B-Tree index behavior directly.

1. Create a table with a reasonably large number of sample rows.
2. Add a B-Tree index, the default, on a column used in both equality and range queries.
3. Run an equality query and a range query, checking EXPLAIN for both.
4. Confirm both query types use the same underlying B-Tree index efficiently.

---

## 12. Production Tips & Debugging

- Trust the default B-Tree index type unless you have a specific, measured reason to choose differently.
- Use EXPLAIN to confirm whether a query is using an index scan or an index only scan against your B-Tree index.
- Investigate a specialized index type, like hash or full text, only when B-Tree genuinely does not fit a specific access pattern.

> **Common mistake**
> 
> Assuming every index type behaves identically, without realizing the default B-Tree structure is specifically what enables efficient range queries, something a purely equality focused structure like a hash index cannot do as well.

---

## 13. Summary

The B-Tree is the balanced, sorted tree structure most relational database indexes are actually built on, keeping lookups fast through a shallow, balanced path from root to leaf.

- It efficiently supports both equality lookups and range queries with one structure.
- It is the sensible default for the vast majority of real indexing needs.
- The next topic covers hash indexes, a different, more specialized structure built purely for fast equality lookups.

