# Tables, Rows & Columns

*DBMS & SQL › Relational Database Design*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/tables-rows-columns

The previous module covered database fundamentals at a high level. This module goes into relational database design in detail, and it starts with the most basic building block of all, tables, rows, and columns.

Every relational database, no matter how complex, is built entirely out of these three simple ideas.

![A table made of rows, each a single record, and columns, each a single attribute](../images/tables-rows-columns/1786026489898-386944348.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Think of a paper attendance register at a school. Each page has rows, one row per student, and columns, one column per date. A specific cell, where a student row meets a date column, holds one value, present or absent. A relational table works exactly the same way, just stored digitally, with rows for records and columns for attributes.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without a consistent, structured way to lay out data, every application would need its own ad hoc format, making it hard to search, compare, or combine data reliably.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Tables, rows, and columns give every relational database a single, consistent shape, which is exactly what lets SQL work the same way across every table and every database.

---

## 2. Core Concepts

### 2.1 Tables

A table represents one kind of thing, like customers, orders, or products. It is the container that holds all the records of that kind.

### 2.2 Rows

A row, also called a record, represents one specific instance of that thing, like one specific customer.

### 2.3 Columns

A column, also called a field or attribute, represents one specific piece of information about every row, like a name or an email address.

### 2.4 Cells

A cell is where a specific row and a specific column meet, holding exactly one value.

### 2.5 Data types

Every column has a defined data type, like an integer, text, or date, which the database uses to store and validate the values in that column.

| Term | Meaning |
|---|---|
| Table | A collection of records of one kind |
| Row | One specific record |
| Column | One specific attribute, shared across all rows |
| Cell | One value, at a specific row and column |

![A customers table, with a row for one customer, a column for one attribute, and a cell where they meet](../images/tables-rows-columns/1786026492220-53090523.png)

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, designing a simple table**
> 
> - Decide what real-world thing the table represents, like a customer.
> - List the attributes that thing needs, like name, email, and city.
> - Give each column an appropriate data type.
> - Each new customer becomes one new row in the table.

![A real-world customer represented as one row in a table](../images/tables-rows-columns/1786026497838-585228594.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Every column is defined with a specific data type, which the database enforces on every value stored in that column.

![A column defined with one data type, like INT, VARCHAR, or DATE](../images/tables-rows-columns/1786026494150-289256113.png)

Rows are typically distinguished from one another using a key, covered in the next topic, primary keys.

![Two rows, each identified uniquely by its key](../images/tables-rows-columns/1786026496035-611109002.png)

This basic table structure is what every later topic in this module builds on, keys, relationships, and normalization all start from tables, rows, and columns.

---

## 5. Examples

### 5.1 A simple example

A students table with columns for id, name, and grade, and one row per actual student.

### 5.2 A slightly bigger example

A products table with columns for id, name, price, and stock quantity, one row per actual product in the catalog.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce platform orders table has columns like order id, customer id, total, and status, with one row created every single time a real customer places an order. This simple structure scales to millions of rows without changing its basic shape at all.

---

## 6. Code Implementation

Creating a simple table and adding a row to it.

```sql
-- Create a table with a few columns and appropriate data types.
CREATE TABLE students (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    grade INT NOT NULL
);

-- Insert one row, representing one real student.
INSERT INTO students (id, name, grade) VALUES (1, 'Aditi', 10);

-- Read back the row.
SELECT * FROM students WHERE id = 1;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both organizing data into tables, rows, and columns.
- A visual database client, like pgAdmin or DBeaver, showing tables literally as a grid of rows and columns.
- Every SQL command in this course, SELECT, INSERT, UPDATE, and more, operates on tables, rows, and columns.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- The table, row, column structure is simple, consistent, and easy to reason about.
- It maps naturally to real-world things and their attributes.
- It is the foundation every relational database feature is built on top of.

### 8.2 Limitations

- Some data, like deeply nested or highly variable structures, does not fit neatly into flat rows and columns.
- A poorly designed set of columns can lead to duplicated or inconsistent data, covered in the normalization module.
- Very wide tables, with too many columns, can become hard to manage over time.

### 8.3 Alternatives to consider

For genuinely flexible, nested data, a document database, covered in an earlier topic, may fit more naturally than a rigid table.

---

## 9. Best Practices

- Name tables and columns clearly, matching the real-world thing and attribute they represent.
- Give every column an appropriate, specific data type, rather than defaulting everything to text.
- Keep one table focused on one kind of thing, rather than mixing unrelated data together.

---

## 10. Real Company Usage

Every company running a relational database, from a small startup to a large bank, stores its core data as tables, rows, and columns.

Database administrators design table structures carefully upfront, since changing them later at scale is real work.

Analysts and engineers alike think in terms of tables, rows, and columns daily when working with data.

---

## 11. Hands-on Project

Practice designing a simple table from scratch.

1. Pick a real-world thing, like a book or a movie.
2. List three or four attributes it should have as columns.
3. Create the table with appropriate data types.
4. Insert two or three rows representing real examples.

---

## 12. Production Tips & Debugging

- If a column is storing mixed or inconsistent data, its data type or design may need revisiting.
- Review table structure early in a project, changing it later after real data exists is more work.
- Keep column names consistent across related tables, like always using customer_id, not a mix of different names for the same idea.

> **Common mistake**
> 
> Storing multiple pieces of information in a single column, like a full name and email combined in one text field, making it hard to search or use each piece separately.

---

## 13. Summary

Tables, rows, and columns are the basic building blocks of every relational database, a table for one kind of thing, a row for one instance, and a column for one attribute.

- Every value sits in a cell, at the intersection of a row and a column.
- Every column has a defined data type the database enforces.
- The next topic covers primary keys, how a database uniquely identifies each row.

