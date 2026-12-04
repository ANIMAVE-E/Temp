# Aliases

*DBMS & SQL › SQL Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-aliases

The previous topic covered DISTINCT, removing duplicate rows. This topic covers aliases, giving a column or table a shorter, more readable temporary name within a single query, using the AS keyword.

Aliases become especially valuable once queries grow more complex, and they set up cleanly for the joins module later in this course, where table aliases are used constantly.

![A long column or table name being given a short, readable alias using AS](../images/sql-aliases/1786041368146-273477596.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A report needed to show a column called total_order_amount_including_tax as a simple, clean header labeled just Total in the final output. Without an alias, the raw, long column name would have appeared directly, cluttering the report unnecessarily. Adding SELECT total_order_amount_including_tax AS total gave the report exactly the short, clean label it needed, without changing anything in the underlying table itself.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Real column and table names are often long or technical, which is genuinely fine for storage, but can make a query result, or the query itself, harder to read than it needs to be.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> An alias gives a column or table a temporary, more readable name for just that one query, improving clarity without ever changing the actual underlying schema.

---

## 2. Core Concepts

### 2.1 Column aliases

A column alias renames how a specific column appears in the query result, using AS, like SELECT total_amount AS total.

### 2.2 Table aliases

A table alias gives a table a shorter name to refer to for the rest of that query, using AS, like FROM customers AS c, letting you write c instead of customers everywhere else in the query.

### 2.3 AS is often optional

Many databases let you drop the AS keyword entirely, writing SELECT total_amount total, though including it explicitly is generally considered clearer and easier to read.

### 2.4 Aliases are temporary

An alias exists only for the duration of that one query, it does not rename anything in the actual table or column definition itself.

### 2.5 Why aliases matter for joins

Once a query involves more than one table, covered in the joins module later in this course, table aliases become essential for keeping column references short and genuinely unambiguous.

| Alias Type | Example |
|---|---|
| Column alias | SELECT total_amount AS total |
| Table alias | FROM customers AS c |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, using aliases in a query**
> 
> - Identify a column or table name that is long, technical, or unclear in the query result.
> - Add AS, followed by a short, clear alias, right after that column or table name.
> - Use the alias name for the rest of the query, or in the final result, as needed.
> - Confirm the underlying table and column definitions remain completely unchanged.

![SELECT total_amount AS total, labeling the result column simply as total](../images/sql-aliases/1786041370066-881848070.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A table alias lets you refer to a table by a short name for the rest of the query, useful even in a single table query, and essential once multiple tables are involved.

![FROM customers AS c, letting the rest of the query refer to it simply as c](../images/sql-aliases/1786041371624-682366495.png)

Table aliases become especially valuable in queries joining several tables together, covered in a later module, keeping an otherwise long, repetitive query genuinely readable.

![Table aliases keeping a query joining several tables genuinely readable, instead of repeating long table names throughout](../images/sql-aliases/1786041373299-594893079.png)

---

## 5. Examples

### 5.1 A simple example

SELECT name AS customer_name FROM customers, relabeling the name column as customer_name in the result.

### 5.2 A slightly bigger example

SELECT c.name, c.email FROM customers AS c WHERE c.city equals Mumbai, using a table alias to shorten every reference to the customers table.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A reporting query calculating a derived value, like SELECT price * quantity AS line_total FROM order_items, uses a column alias to give that calculated value a clean, meaningful name in the result, rather than an unclear, auto generated column label the database might otherwise produce for a computed expression.

---

## 6. Code Implementation

Column and table aliases used together in a query.

```sql
-- Column alias, renaming a result column.
SELECT total_amount AS total FROM orders;

-- Table alias, shortening references within the query.
SELECT c.name, c.email
FROM customers AS c
WHERE c.city = 'Mumbai';

-- A column alias on a calculated expression.
SELECT price * quantity AS line_total FROM order_items;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both using this same standard AS syntax for aliases.
- ORMs, often generating table aliases automatically behind the scenes for generated SQL.
- Reporting tools, commonly relying on column aliases to produce clean, readable report headers.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Aliases make query results and the queries themselves genuinely more readable.
- They give calculated or derived columns clean, meaningful names.
- They become essential for keeping multi table queries, covered in a later module, manageable.

### 8.2 Limitations

- An alias only exists for the duration of that one query, it does not change anything in the underlying schema.
- Overly short, unclear aliases, like using single letters for every table, can hurt readability instead of helping it.
- Alias behavior in certain clauses, like whether WHERE can reference a column alias, can vary between database systems.

### 8.3 Alternatives to consider

For a genuinely simple, single table query with short, clear column names already, an alias may add little real value.

---

## 9. Best Practices

- Use column aliases to give calculated or unclear columns a clean, meaningful name.
- Use table aliases consistently once a query involves more than one table.
- Keep aliases short but still genuinely meaningful, avoid single letters that give no real hint of what they represent.

---

## 10. Real Company Usage

Reporting tools and dashboards rely heavily on column aliases to produce clean, business friendly labels.

Engineers writing multi table queries use table aliases as a standard, everyday practice for readability.

SQL style guides at many companies include explicit guidance on when and how to use aliases consistently.

---

## 11. Hands-on Project

Practice using both column and table aliases.

1. Create an orders table with a total_amount column, and insert sample rows.
2. Write a query with a column alias renaming total_amount to total in the result.
3. Write a query using a table alias for orders, and reference a column through that alias.
4. Create a calculated column, like price times quantity, and give it a clear column alias.

---

## 12. Production Tips & Debugging

- Use clear, meaningful table aliases, especially as queries grow to involve more than one or two tables.
- Check your specific database documentation for exactly where a column alias can and cannot be referenced within the same query.
- Keep alias naming consistent across your team codebase, for genuinely easier review and maintenance.

> **Common mistake**
> 
> Using extremely short, unclear table aliases, like a, b, and c, in a query joining several tables, making the query genuinely harder for anyone else, including your future self, to read and understand later.

---

## 13. Summary

Aliases give a column or table a temporary, more readable name for the duration of a single query, using the AS keyword, without changing the underlying schema at all.

- Column aliases clean up result labels, especially for calculated values.
- Table aliases become essential once a query involves more than one table, covered in a later module.
- The next and final topic in this module covers SQL execution order, the actual sequence a database processes these clauses in.

