# DISTINCT

*DBMS & SQL › SQL Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-distinct

The previous topic covered LIMIT, restricting how many rows come back. This topic covers DISTINCT, removing duplicate rows from a result, so each unique value or combination of values appears only once.

DISTINCT is genuinely useful anytime you want to know what unique values exist in your data, without caring about how many times each one repeats.

![Rows with repeated values being reduced by DISTINCT so each unique value appears only once](../images/sql-distinct/1786041316699-203040150.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A marketing team wanted to know which cities their customers actually lived in, to plan a regional campaign. Running SELECT city FROM customers alone returned the city value for every single customer row, with the same city repeated hundreds or thousands of times. Adding DISTINCT, SELECT DISTINCT city FROM customers, gave them exactly what they actually needed, a clean, short list of every unique city, with no repeats at all.

### 1.2 The business problem

> 💡 **The business problem**
> 
> When you only care about which unique values exist, not how many times each one appears, a plain query returning every row still shows the same value repeated many times, which is not actually what you need.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> DISTINCT removes duplicate rows from a result, giving you a clean, unique list of values, exactly what you need whenever repeats are not useful information.

---

## 2. Core Concepts

### 2.1 The basic DISTINCT structure

DISTINCT comes right after SELECT, like SELECT DISTINCT city FROM customers, removing duplicate values in the result.

### 2.2 DISTINCT on a single column

When applied to one column, DISTINCT returns each unique value in that column exactly once, no matter how many rows originally shared it.

### 2.3 DISTINCT on multiple columns

When applied to more than one column, DISTINCT returns each unique combination of those columns together, not each column independently.

### 2.4 DISTINCT versus GROUP BY

DISTINCT simply removes duplicate rows, while GROUP BY, covered in the next module, groups rows together, often specifically to calculate an aggregate value per group.

### 2.5 Performance consideration

DISTINCT requires the database to compare rows against each other to find duplicates, which can add real cost on a very large result set, so it should be used deliberately, not by habit.

| Query | Result |
|---|---|
| SELECT city FROM customers | Every row city, with repeats |
| SELECT DISTINCT city FROM customers | Each unique city, exactly once |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, using DISTINCT**
> 
> - Decide which column, or columns, you want unique values for.
> - Write SELECT DISTINCT, followed by those column names.
> - Add FROM and the table name, and any WHERE filter needed.
> - Run the query, confirming duplicate values or combinations have been removed from the result.

![A city column with repeated values, Mumbai, Pune, Mumbai, Delhi, Pune, reduced by SELECT DISTINCT city to Mumbai, Pune, Delhi](../images/sql-distinct/1786041318670-247021719.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

DISTINCT applied to more than one column returns unique combinations of those columns together, not each column considered independently on its own.

![DISTINCT on city and category together returning unique combinations of both columns, not each independently](../images/sql-distinct/1786041320330-167872447.png)

DISTINCT and GROUP BY solve genuinely different problems, DISTINCT simply removes duplicate rows, while GROUP BY, covered in a later module, groups rows together, typically to calculate an aggregate value per group.

![DISTINCT removing duplicate rows, GROUP BY grouping rows together, often for aggregation](../images/sql-distinct/1786041322019-940944898.png)

---

## 5. Examples

### 5.1 A simple example

SELECT DISTINCT city FROM customers, returning each unique city customers actually live in.

### 5.2 A slightly bigger example

SELECT DISTINCT city, category FROM orders, returning each unique combination of city and product category that has actually occurred.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An analytics team building a filter dropdown for a dashboard runs SELECT DISTINCT category FROM products to populate the exact list of real, currently used product categories, ensuring the dropdown only ever shows categories that genuinely exist in the data, rather than a hardcoded, possibly outdated list.

---

## 6. Code Implementation

DISTINCT on a single column and on multiple columns together.

```sql
-- Every unique city.
SELECT DISTINCT city FROM customers;

-- Every unique combination of city and category.
SELECT DISTINCT city, category FROM orders;

-- Combined with WHERE, filtering first, then finding unique values.
SELECT DISTINCT city FROM customers WHERE country = 'India';
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both using this same standard DISTINCT syntax.
- ORMs, translating a .distinct() method call into an actual SQL DISTINCT clause.
- EXPLAIN, useful for checking the actual cost of a DISTINCT operation on a large result set.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- DISTINCT gives you a clean, unique list of values, exactly what you need when repeats are not useful information.
- It works on both single columns and combinations of multiple columns.
- It is simple, direct syntax for a genuinely common, everyday need.

### 8.2 Limitations

- DISTINCT can add real cost on a very large result set, since it needs to compare rows to find duplicates.
- It is easy to misuse, applying it out of habit rather than because duplicates are genuinely a problem for a specific query.
- On multiple columns, it can be easy to forget it finds unique combinations, not unique values per column independently.

### 8.3 Alternatives to consider

If you actually need a count or other aggregate per unique group, rather than just a list of unique values, GROUP BY, covered in the next module, is the more appropriate tool.

---

## 9. Best Practices

- Use DISTINCT specifically when you need a clean, unique list of values, not by default on every query.
- Be clear about whether you want unique values for one column, or unique combinations across several.
- Check EXPLAIN on a large DISTINCT query if performance genuinely becomes a concern.

---

## 10. Real Company Usage

Filter dropdowns and search facets commonly use DISTINCT to populate accurate, real, currently used option lists.

Analytics teams use DISTINCT to explore what unique values genuinely exist across a dataset.

Data quality checks sometimes use DISTINCT to spot unexpected values or inconsistent data entry.

---

## 11. Hands-on Project

Practice using DISTINCT on single and multiple columns.

1. Create a customers table with a city column, and insert rows with repeated city values.
2. Write a query returning every unique city using DISTINCT.
3. Add a second column, like country, and write a query returning unique combinations of city and country.
4. Compare the result count with and without DISTINCT to see the actual difference.

---

## 12. Production Tips & Debugging

- If a DISTINCT query is slower than expected, check with EXPLAIN whether it is genuinely necessary, and whether an index could help.
- Remember DISTINCT on multiple columns finds unique combinations, not unique values per column separately.
- Consider whether GROUP BY, covered in the next module, might actually be the more appropriate tool for your real need.

> **Common mistake**
> 
> Applying DISTINCT out of habit on every query with any possible duplicates, without checking whether the duplicates were actually a real problem for that specific use case, adding unnecessary cost for no real benefit.

---

## 13. Summary

DISTINCT removes duplicate rows from a query result, returning either unique values from a single column, or unique combinations across multiple columns.

- It is genuinely useful whenever you care about which unique values exist, not how many times each repeats.
- It can add real cost on a large result set, and should be used deliberately.
- The next topic covers aliases, giving columns and tables more readable, temporary names within a query.

