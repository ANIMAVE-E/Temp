# SELECT

*DBMS & SQL › SQL Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-select

The last six modules covered how relational databases are designed, organized, and scaled. This module moves into SQL itself, the language used to actually talk to a database, starting with the single most used SQL statement of all, SELECT.

Almost every single query you will ever write starts with SELECT, so getting genuinely comfortable with it here sets up everything else covered in the rest of this course.

![A SELECT statement choosing columns, a FROM clause naming the table, and rows returned as the result](../images/sql-select/1786041104169-480915349.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A new team member joined a company and was asked to check a specific customer details in the database. Without knowing any SQL, they would have had to ask someone else to look it up for them every single time. Learning a single SQL statement, SELECT name, email FROM customers WHERE id equals a specific value, let them answer that same question themselves, directly and instantly, without depending on anyone else.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without a way to ask a database a specific question directly, retrieving even simple information requires depending on someone else, or a separate tool, every single time.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> SELECT is the fundamental SQL statement for reading data, letting you choose exactly which columns you want back, from exactly which table, directly and on your own.

---

## 2. Core Concepts

### 2.1 The basic SELECT structure

A SELECT statement names the columns you want, followed by FROM and the table name, like SELECT name, email FROM customers.

### 2.2 SELECT star

SELECT star returns every column in the table, a quick, convenient way to see everything, though naming specific columns is usually the better practice in real application code.

### 2.3 Selecting specific columns

Naming specific columns, separated by commas, returns only the data you actually need, reducing wasted bandwidth and memory, exactly the practice covered in the query optimization basics topic earlier.

### 2.4 Column order in the result

The columns appear in the result in the same order you listed them in the SELECT clause, which does not have to match the order they were defined in the table.

### 2.5 Every query needs a FROM

A SELECT statement almost always needs a FROM clause, telling the database which table to actually read the data from.

| Clause | Purpose |
|---|---|
| SELECT | Chooses which columns to return |
| FROM | Names the table to read data from |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, writing a basic SELECT query**
> 
> - Decide which table holds the data you need.
> - Decide which specific columns you actually need from that table.
> - Write SELECT, followed by those column names, separated by commas.
> - Add FROM, followed by the table name.
> - Run the query and review the returned rows.

![Finding the table with FROM, picking the columns with SELECT, and getting back rows with those chosen columns](../images/sql-select/1786041107703-538132930.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

SELECT star returns every column, convenient for quick, exploratory looks at data, while naming specific columns returns only what you actually asked for, generally the better choice in real application code.

![SELECT star returning every column, compared with selecting specific, named columns only](../images/sql-select/1786041106113-774447335.png)

---

## 5. Examples

### 5.1 A simple example

SELECT star FROM customers, returning every column for every row in the customers table.

### 5.2 A slightly bigger example

SELECT name, email, city FROM customers, returning only those three specific columns for every row.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer support dashboard queries specifically SELECT name, email, order_count FROM customers, rather than SELECT star, since the dashboard only ever displays those three fields. Fetching only the columns actually needed keeps the query lighter and faster, especially once that customers table has many more columns than the dashboard actually uses.

---

## 6. Code Implementation

Basic SELECT statements, from returning everything to returning specific columns.

```sql
-- Returns every column for every row in customers.
SELECT * FROM customers;

-- Returns only the name and email columns.
SELECT name, email FROM customers;

-- Column order in the result matches the order listed here.
SELECT email, name FROM customers;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both using this same standard SELECT syntax.
- Database GUI tools, like pgAdmin or DBeaver, providing a place to write and run SELECT queries directly.
- ORMs, like Sequelize or Hibernate, generating SELECT statements automatically behind a higher level API.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- SELECT lets you retrieve exactly the data you need, directly and on your own.
- Naming specific columns keeps queries efficient, fetching only what is actually needed.
- It is the foundation every other SQL clause, covered in the rest of this module, builds on top of.

### 8.2 Limitations

- A plain SELECT with no filtering returns every row in the table, which can be a lot of data on a large table.
- SELECT star can silently break application code later if the table columns change.
- Without WHERE, covered in the next topic, you cannot narrow down to specific rows.

### 8.3 Alternatives to consider

For quick, exploratory checks during development, SELECT star is often fine, reserve naming specific columns for real, ongoing application code.

---

## 9. Best Practices

- Name specific columns in real application code, rather than relying on SELECT star.
- Use SELECT star mainly for quick, exploratory, one-off checks during development.
- Keep column lists readable, one per line for longer lists, in real, maintained code.

---

## 10. Real Company Usage

Every production application reading from a relational database relies on SELECT as its core, most used statement.

Code review standards at many companies specifically flag unnecessary SELECT star usage in real application code.

Analysts and engineers alike write SELECT queries daily to explore, verify, and retrieve real data.

---

## 11. Hands-on Project

Practice writing and comparing basic SELECT queries.

1. Create a simple customers table with a few columns and insert sample rows.
2. Write a SELECT star query and observe every column returned.
3. Write a SELECT query naming only two specific columns.
4. Change the order of the named columns and observe the result column order change too.

---

## 12. Production Tips & Debugging

- Avoid SELECT star in real, maintained application code, name the columns you actually need.
- If a query result includes unexpected columns, check whether SELECT star is being used unintentionally.
- Keep column lists updated as a table schema evolves, to avoid quietly missing new, relevant columns.

> **Common mistake**
> 
> Using SELECT star throughout real application code for convenience, and later having that code silently break, or fetch unnecessary data, once new columns are added to the table.

---

## 13. Summary

SELECT is the fundamental SQL statement for reading data, letting you choose exactly which columns you want, from exactly which table, using SELECT together with FROM.

- Naming specific columns is generally better practice than SELECT star in real application code.
- Every other SQL clause covered in this course builds directly on top of this basic SELECT structure.
- The next topic covers WHERE, filtering down to only the specific rows you actually need.

