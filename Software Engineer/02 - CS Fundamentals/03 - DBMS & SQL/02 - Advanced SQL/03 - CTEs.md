# CTEs

*DBMS & SQL › Advanced SQL*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/ctes

The previous two topics covered subqueries, including a subquery placed inside FROM as a derived table. This topic covers CTEs, Common Table Expressions, a genuinely more readable way to express that exact same idea, giving a temporary result a clear, named label using WITH.

CTEs are widely preferred over deeply nested subqueries for exactly this readability reason, and they set up directly for window functions, covered in the next topic.

![A WITH clause defining a named, temporary result, used by the main query afterward](../images/ctes/1786042382019-923065468.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team had a query with a subquery nested inside another subquery inside yet another subquery, calculating category averages, then filtering, then joining, all in one deeply nested block that was genuinely difficult to read top to bottom. Rewriting it using CTEs, naming each step, category_averages, then high_value_categories, then the final SELECT, made the exact same logic read naturally from top to bottom, each step clearly labeled and easy to follow.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A deeply nested subquery can express complex logic correctly, but reading it back later, especially for someone other than the original author, becomes genuinely difficult once the nesting gets more than one or two levels deep.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A CTE gives a temporary result a clear, named label, letting you build a complex query as a series of clearly named, readable steps, rather than one deeply nested block.

---

## 2. Core Concepts

### 2.1 The basic CTE structure

A CTE starts with WITH, followed by a name and AS, then a query in parentheses, like WITH high_value_customers AS, a full SELECT query.

### 2.2 Using a CTE in the main query

Once defined, a CTE can be referenced by name in the main query that follows, exactly like referencing a real table.

### 2.3 Multiple CTEs together

More than one CTE can be defined together, separated by commas, and a later CTE can even reference an earlier one defined in that same WITH clause.

### 2.4 CTE versus subquery in FROM

A CTE and a subquery placed in FROM can often express the exact same logic, but the CTE, being named and defined upfront, is generally considered noticeably more readable.

### 2.5 Recursive CTEs, a preview

A regular CTE runs its query once, while a recursive CTE, a more advanced variant, repeats, building on its own previous result, useful for hierarchies, a pattern covered briefly here and explored further in later, more advanced material.

| Approach | Readability |
|---|---|
| Deeply nested subquery | Reads inside out, can be hard to follow |
| CTE, using WITH | Reads top to bottom, each step clearly named |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, writing a query using a CTE**
> 
> - Break your complex logic down into clear, separate, named steps.
> - Write WITH, followed by a clear name and AS, for the first step.
> - Add additional CTEs as needed, separated by commas, each with its own clear name.
> - Write the main query afterward, referencing the CTEs by name as if they were real tables.

![A deeply nested subquery being hard to read top to bottom, a CTE with named steps reading naturally, top to bottom](../images/ctes/1786042383954-748606577.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Multiple CTEs can be defined together in a single WITH clause, and a later CTE can reference an earlier one, building up a genuinely complex calculation in clear, readable, named steps.

![A first CTE defined, a second CTE referencing the first, and the main query using both](../images/ctes/1786042385595-495584509.png)

A regular CTE runs its defined query once, while a recursive CTE repeats, building on its own previous result, a more advanced pattern useful for hierarchies.

![A regular CTE running once, a recursive CTE repeating, building on its own previous result](../images/ctes/1786042387168-60821034.png)

---

## 5. Examples

### 5.1 A simple example

WITH high_value_orders AS SELECT star FROM orders WHERE total greater than 5000, then SELECT star FROM high_value_orders, a simple, single CTE.

### 5.2 A slightly bigger example

Two CTEs together, one calculating category averages, a second filtering those averages, followed by a main query using the second CTE.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A financial reporting query calculating monthly revenue, then comparing it against the prior month, uses two CTEs, one calculating revenue per month, a second calculating the prior month value for comparison, followed by a main query joining both together, each step clearly named and easy for another engineer to follow and verify later.

---

## 6. Code Implementation

A single CTE, and multiple CTEs used together.

```sql
-- A single CTE, giving a subquery a clear, readable name.
WITH high_value_orders AS (
    SELECT * FROM orders WHERE total > 5000
)
SELECT customer_id, COUNT(*) AS order_count
FROM high_value_orders
GROUP BY customer_id;

-- Multiple CTEs, the second referencing the first.
WITH category_averages AS (
    SELECT category, AVG(price) AS avg_price
    FROM products
    GROUP BY category
),
high_value_categories AS (
    SELECT category FROM category_averages WHERE avg_price > 500
)
SELECT * FROM products WHERE category IN (SELECT category FROM high_value_categories);
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both fully supporting CTEs using the standard WITH syntax.
- Query formatting and linting tools, often recommending CTEs over deeply nested subqueries for readability.
- ORMs, sometimes offering direct support for generating CTEs in complex, generated queries.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- CTEs make complex, multi step queries dramatically more readable, breaking logic into clear, named steps.
- Multiple CTEs can build on each other, expressing genuinely layered calculations clearly.
- They read naturally top to bottom, unlike a deeply nested subquery.

### 8.2 Limitations

- A CTE is often logically equivalent to a subquery, offering a readability benefit rather than a guaranteed performance one.
- Some database systems historically optimized CTEs differently from an equivalent subquery, worth checking with EXPLAIN.
- Overusing CTEs for genuinely simple, single step queries can add unnecessary structure.

### 8.3 Alternatives to consider

For a genuinely simple, single step query, a plain subquery or direct filter may be simpler than introducing a full CTE structure.

---

## 9. Best Practices

- Use CTEs to break a genuinely complex query into clear, named, readable steps.
- Give each CTE a clear, descriptive name, reflecting exactly what it represents.
- Check EXPLAIN if performance matters, confirming the CTE is being executed efficiently by your specific database.

---

## 10. Real Company Usage

Financial and analytics reporting queries commonly use multiple CTEs to build up complex, layered calculations clearly.

Code review standards at many companies favor CTEs over deeply nested subqueries for readability.

Complex, multi step data transformations rely heavily on CTEs to stay maintainable over time.

---

## 11. Hands-on Project

Practice rewriting a nested subquery as a readable CTE.

1. Write a query using a subquery nested inside FROM, calculating and filtering category averages.
2. Rewrite the exact same logic using two named CTEs instead.
3. Compare the readability of both versions.
4. Add a third CTE, building on the second, extending the same query further.

---

## 12. Production Tips & Debugging

- Give every CTE a clear, descriptive name, avoiding vague names like temp or data.
- Break a genuinely complex query into CTEs proactively, rather than after it has already become hard to read.
- Check EXPLAIN on any performance sensitive query using CTEs, confirming your specific database executes it efficiently.

> **Common mistake**
> 
> Writing an increasingly deeply nested subquery instead of reaching for a CTE, ending up with a genuinely difficult to read query that a few clearly named CTE steps would have made dramatically clearer.

---

## 13. Summary

A CTE, defined with WITH, gives a temporary result a clear, named label, letting you build complex queries as a series of clearly named, readable steps instead of deeply nested subqueries.

- Multiple CTEs can be defined together, with later ones referencing earlier ones.
- CTEs are generally preferred over deeply nested subqueries specifically for readability.
- The next topic covers window functions, which work naturally alongside CTEs for genuinely advanced, per row calculations.

