# INNER JOIN

*DBMS & SQL › SQL Joins*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/inner-join

The last two modules covered querying and aggregating a single table at a time. This module moves into SQL joins, combining data from more than one related table together, starting with INNER JOIN, the most commonly used join of all.

Joins are what actually make the relationships covered back in the relational database design module, foreign keys, one-to-many, useful in real, everyday queries.

![Customers and orders tables joined together with INNER JOIN, matched on customer_id, returning only rows with a match in both](../images/inner-join/1786041855283-124316044.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A support dashboard needed to show each order alongside the actual customer name who placed it, not just a raw customer_id number. The orders table alone only had the id, and the customers table alone only had the name, neither table alone could answer the real question. Using INNER JOIN to combine both tables, matched on customer_id, gave the dashboard exactly what it needed, order details sitting right alongside the real, actual customer name.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Normalized data, covered in an earlier module, deliberately spreads related information across multiple tables, but a real query often needs to combine that related information back together to actually be useful.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> INNER JOIN combines rows from two tables based on a matching condition, returning only the rows that genuinely have a match in both, exactly what most real, everyday combined queries need.

---

## 2. Core Concepts

### 2.1 The basic INNER JOIN structure

INNER JOIN combines two tables using an ON clause, naming the columns that must match, like ON customers.id equals orders.customer_id.

### 2.2 Only matching rows are returned

INNER JOIN returns only rows where the matching condition is genuinely true in both tables, a customer with no orders at all would not appear in the result.

### 2.3 Joining on a foreign key relationship

The most common INNER JOIN pattern matches a foreign key in one table against the primary key it references in another, exactly the relationship covered in the foreign key topic earlier in this course.

### 2.4 Selecting columns from both tables

Once joined, a SELECT can freely reference columns from either table, often using table aliases, covered in an earlier module, to keep column references short and clear.

### 2.5 INNER JOIN is the default JOIN

Writing plain JOIN, without specifying a type, defaults to INNER JOIN in standard SQL, though writing INNER JOIN explicitly is generally considered clearer.

| Table | Column | Matches |
|---|---|---|
| customers | id | The primary key |
| orders | customer_id | The foreign key referencing customers.id |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, writing an INNER JOIN**
> 
> - Identify the two tables that hold the related data you actually need.
> - Identify the matching columns, usually a foreign key and the primary key it references.
> - Write FROM the first table, then INNER JOIN the second table.
> - Add ON, naming the exact matching condition between the two tables.
> - Select the specific columns you need from either table in the result.

![FROM customers, INNER JOIN orders, ON customers.id equals orders.customer_id, the basic join syntax shape](../images/inner-join/1786041859012-468464847.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A customer who has placed orders is included in the result, since a genuine match exists, while a customer with no orders at all is excluded entirely, since INNER JOIN only returns rows with a match in both tables.

![A customer with orders being included, having a genuine match, a customer with no orders being excluded, having no match](../images/inner-join/1786041857379-623904142.png)

This matching pattern relies directly on the foreign key relationship covered earlier in this course, the foreign key in one table pointing to the primary key it references in another.

![orders.customer_id, a foreign key, matching against customers.id, the referenced primary key](../images/inner-join/1786041860561-909115434.png)

---

## 5. Examples

### 5.1 A simple example

SELECT orders.id, customers.name FROM orders INNER JOIN customers ON orders.customer_id equals customers.id, showing each order with its actual customer name.

### 5.2 A slightly bigger example

SELECT star FROM order_items INNER JOIN products ON order_items.product_id equals products.id, showing each order item alongside its actual product details.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce order confirmation page runs a query joining orders, customers, and order_items together, using INNER JOIN across all three relationships, to build a single, complete view combining customer details, order information, and every item purchased, exactly the kind of combined view a normalized schema is specifically designed to support through joins.

---

## 6. Code Implementation

A basic INNER JOIN, and one combining a filter and column selection from both tables.

```sql
CREATE TABLE customers (id INT PRIMARY KEY, name VARCHAR(100));
CREATE TABLE orders (id INT PRIMARY KEY, customer_id INT, total DECIMAL(10,2));

-- Basic INNER JOIN, combining orders with their customer.
SELECT orders.id, customers.name, orders.total
FROM orders
INNER JOIN customers ON orders.customer_id = customers.id;

-- Using table aliases, and adding a WHERE filter.
SELECT o.id, c.name, o.total
FROM orders AS o
INNER JOIN customers AS c ON o.customer_id = c.id
WHERE c.name = 'Priya';
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both using this same standard INNER JOIN syntax.
- EXPLAIN, useful for confirming a join is efficiently using indexes on the joined columns.
- ORMs, translating a relationship definition into an actual SQL INNER JOIN automatically.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- INNER JOIN lets you combine related data from multiple tables directly in one query.
- It works naturally with the normalized, related table design covered throughout this course.
- It is efficient when the joined columns are properly indexed, covered in an earlier module.

### 8.2 Limitations

- INNER JOIN excludes rows with no match at all, which is not always what you want, covered by LEFT JOIN in the next topic.
- A join on non indexed columns can become genuinely slow on large tables.
- Joining many tables together in one query can become harder to read and reason about.

### 8.3 Alternatives to consider

If you need every row from one table regardless of whether a match exists, LEFT JOIN, covered in the next topic, is the more appropriate choice instead of INNER JOIN.

---

## 9. Best Practices

- Write INNER JOIN explicitly, rather than relying on the plain JOIN default, for clearer, more readable queries.
- Index the columns used in join conditions, especially foreign key columns.
- Use table aliases for readability, especially once more than two tables are involved.

---

## 10. Real Company Usage

E-commerce platforms use INNER JOIN constantly to combine orders, customers, and products into complete, usable views.

Reporting and dashboard queries rely on INNER JOIN to bring related data together for meaningful display.

Every production application working with a normalized relational schema uses INNER JOIN as a core, everyday tool.

---

## 11. Hands-on Project

Practice writing and testing INNER JOIN queries.

1. Create customers and orders tables, with orders referencing customers through a foreign key.
2. Insert a few customers, including at least one with no orders at all.
3. Write an INNER JOIN query combining both tables, and confirm the customer with no orders does not appear.
4. Add a WHERE filter on top of the join, narrowing the result further.

---

## 12. Production Tips & Debugging

- If expected rows seem to be missing from a joined result, check whether INNER JOIN is correctly excluding rows with no match.
- Use EXPLAIN to confirm a join is using an index on the joined columns, not falling back to a full scan.
- Keep join conditions in ON, and any additional filtering in WHERE, for clarity.

> **Common mistake**
> 
> Using INNER JOIN when some rows from the first table genuinely have no match in the second table but should still appear in the result, silently losing those rows instead of using LEFT JOIN, covered in the next topic, which is built for exactly this case.

---

## 13. Summary

INNER JOIN combines rows from two tables based on a matching condition, returning only rows that genuinely have a match in both tables, the most commonly used and default kind of join.

- It typically matches a foreign key against the primary key it references.
- Rows with no match at all in either table are excluded from the result entirely.
- The next topic covers LEFT JOIN, which keeps every row from one table regardless of whether a match exists.

