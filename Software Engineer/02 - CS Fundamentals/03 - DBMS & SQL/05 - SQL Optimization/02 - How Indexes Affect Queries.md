# How Indexes Affect Queries

*DBMS & SQL › SQL Optimization*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/how-indexes-affect-queries

The previous topic covered reading execution plans in general. This topic focuses specifically on how indexes, covered in depth in an earlier module, actually affect a real query plan, including several genuinely common cases where an index that exists is still not actually used.

Understanding exactly when an index helps, and when it quietly does not, is essential for real, effective query optimization.

![A query being checked, does an existing index actually help this specific query, sometimes yes, sometimes genuinely no](../images/how-indexes-affect-queries/1786042738947-505161632.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team added an index on an email column, expecting it to speed up a search feature, but the search using WHERE email LIKE percent search term percent, a wildcard search matching anywhere in the string, was still just as slow as before. Checking EXPLAIN revealed the index was not being used at all, since a leading wildcard search genuinely cannot use a standard B-Tree index efficiently. Understanding this specific limitation explained exactly why the index, despite existing, was not actually helping.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Simply having an index on a column does not automatically guarantee every query filtering on it will actually use that index, several common query patterns genuinely prevent an index from being used at all.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Knowing the common patterns that prevent an index from being used, leading wildcards, functions on the indexed column, and low selectivity, lets you write queries that genuinely benefit from the indexes you have already created.

---

## 2. Core Concepts

### 2.1 Leading wildcard searches

A LIKE search with a wildcard at the very start, like percent search term, cannot use a standard B-Tree index efficiently, since the index is sorted, and a leading wildcard means the actual matching value could begin anywhere.

### 2.2 Functions applied to the indexed column

Wrapping an indexed column in a function, like LOWER email, generally prevents the standard index from being used, since the index stores the raw, unmodified value, not the function result.

### 2.3 Selectivity

Selectivity describes how many distinct values a column genuinely has, an index on a column with very few distinct values, like a boolean flag, is often not selective enough for the optimizer to actually prefer over a full scan.

### 2.4 Composite index leftmost prefix

As covered in the composite index topic in an earlier module, a query skipping the leftmost column of a composite index generally cannot use that index efficiently.

### 2.5 Confirming actual index usage

The only reliable way to confirm whether a specific query actually uses an existing index is to check with EXPLAIN directly, rather than assuming based on the schema alone.

| Pattern | Index Usage |
|---|---|
| WHERE column = value | Uses the index efficiently |
| WHERE column LIKE percent value | Cannot use a standard index |
| WHERE LOWER(column) = value | Generally cannot use a standard index |
| WHERE low_selectivity_column = value | May skip the index anyway, even if it exists |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, diagnosing why an existing index is not being used**
> 
> - Run EXPLAIN on the query, confirming whether the index is actually being used or not.
> - If not, check for a leading wildcard in a LIKE condition.
> - Check whether a function is being applied directly to the indexed column in the query.
> - Check the column selectivity, a very low number of distinct values may explain the optimizer choice.
> - Adjust the query, or consider a specialized index type, to address the specific cause found.

![A LIKE search with a leading wildcard being unable to use a standard B-Tree index efficiently](../images/how-indexes-affect-queries/1786042740896-318870665.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Applying a function directly to an indexed column in a WHERE condition generally prevents the standard index from being used, since the index stores the raw, original value, not the function transformed result.

![A function applied directly to the indexed column in WHERE, generally preventing the standard index from being used](../images/how-indexes-affect-queries/1786042742648-662661490.png)

A column with very low selectivity, few distinct values, may cause the optimizer to skip an existing index entirely, since a full scan can genuinely be just as fast, or even faster, for that specific case.

![An indexed column with only two possible values having low selectivity, causing the database to potentially skip the index for a full scan instead](../images/how-indexes-affect-queries/1786042744257-184416514.png)

---

## 5. Examples

### 5.1 A simple example

WHERE email equals a specific value uses an index on email efficiently, while WHERE email LIKE percent gmail dot com does not.

### 5.2 A slightly bigger example

WHERE UPPER country_code equals IN prevents an index on country_code from being used, while WHERE country_code equals IN, matching case exactly, uses it efficiently.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A search feature originally implemented as WHERE product_name LIKE percent search term percent was rebuilt using a dedicated full text search index instead, specifically because a standard B-Tree index genuinely cannot support this kind of leading wildcard search efficiently, a real, practical example of choosing the right tool once the limitation was clearly understood.

---

## 6. Code Implementation

Checking whether an index is actually used across a few common patterns.

```sql
-- Uses the index on email efficiently.
EXPLAIN SELECT * FROM customers WHERE email = 'priya@example.com';

-- Cannot use a standard index, leading wildcard.
EXPLAIN SELECT * FROM customers WHERE email LIKE '%example.com';

-- Cannot use a standard index, function applied to the column.
EXPLAIN SELECT * FROM customers WHERE LOWER(email) = 'priya@example.com';

-- A functional index CAN support this specific case, if created deliberately.
CREATE INDEX idx_customers_email_lower ON customers (LOWER(email));
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both supporting functional indexes, built specifically on the result of an expression.
- Full text search extensions, like PostgreSQL tsvector, built specifically for genuinely flexible, wildcard style text search.
- EXPLAIN, the essential, direct tool for confirming actual index usage on any specific query.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Understanding these patterns explains genuinely confusing cases where an index exists but is not actually helping.
- It leads directly to real, practical fixes, functional indexes or full text search, rather than confusion.
- It builds directly and naturally on the indexing module covered earlier in this course.

### 8.2 Limitations

- A functional index adds its own storage and write overhead, exactly like any other index, covered in the index tradeoffs topic.
- Full text search is a genuinely different, more specialized tool than a standard B-Tree index.
- Selectivity based optimizer decisions can be hard to predict without actually checking EXPLAIN directly.

### 8.3 Alternatives to consider

For genuinely flexible, wildcard style text search needs, a dedicated full text search index or external search engine is usually a better fit than trying to force a standard B-Tree index to do that job.

---

## 9. Best Practices

- Avoid wrapping an indexed column in a function in WHERE, unless you have created a matching functional index.
- Avoid a leading wildcard in LIKE searches on genuinely large tables, consider full text search instead.
- Always confirm actual index usage with EXPLAIN, rather than assuming based on the schema alone.

---

## 10. Real Company Usage

Search features at real companies are commonly rebuilt using full text search once a leading wildcard limitation is discovered.

Database administrators specifically check for functions applied to indexed columns during slow query investigations.

Performance conscious teams verify actual index usage with EXPLAIN as a standard, routine step.

---

## 11. Hands-on Project

Practice observing when an existing index is and is not actually used.

1. Create a customers table with an indexed email column, and insert sample rows.
2. Run EXPLAIN on a plain equality filter, confirming the index is used.
3. Run EXPLAIN on a leading wildcard LIKE search, and a LOWER function search, confirming the index is not used in either case.
4. Create a functional index on LOWER email, and confirm with EXPLAIN it now supports that specific search.

---

## 12. Production Tips & Debugging

- If a query with an indexed WHERE column is still slow, check specifically for a function applied to that column, or a leading wildcard.
- Check column selectivity if EXPLAIN shows the optimizer skipping an existing index unexpectedly.
- Consider a functional index, or full text search, for search patterns a standard index genuinely cannot support.

> **Common mistake**
> 
> Assuming an existing index automatically speeds up every query filtering on that column, without checking whether a wildcard, a function, or low selectivity is actually preventing that specific index from being used at all.

---

## 13. Summary

An existing index does not automatically help every query on that column, leading wildcards, functions applied to the column, and low selectivity are all common patterns that can prevent it from actually being used.

- Always confirm actual index usage directly with EXPLAIN, rather than assuming.
- Functional indexes and full text search address specific limitations a standard B-Tree index genuinely has.
- The next topic covers slow query analysis directly, a practical, structured approach to diagnosing real, slow queries.

