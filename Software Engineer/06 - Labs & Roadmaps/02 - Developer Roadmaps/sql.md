# SQL

*skill roadmap* · about 90 hours · Databases, Absolute Beginners

> Step by step guide to learning SQL in 2026

Source: https://roadmap.algorithmxlr8.io/sql

SQL is the language used to ask questions of relational databases and to change the data inside them. Almost every app, report and analytics tool you will meet reads or writes data with it.
This roadmap takes you from your first SELECT to joins, aggregates, window functions, schema design and query tuning. Practice every step on a real database, because SQL is learned by writing queries.

## 1. Database Basics

### Overview

Before writing queries, learn what a relational database actually stores and how it is organised.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/why-databases-exist

- *article*: [Relational database](https://en.wikipedia.org/wiki/Relational_database)
- *article*: [SQL](https://en.wikipedia.org/wiki/SQL)

### What is a database?

A database is a system that stores data so it can be searched, changed and kept consistent. A DBMS is the software that manages it.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/types-of-databases

- *article*: [Database](https://en.wikipedia.org/wiki/Database)

### Tables, rows and columns

Data lives in tables. Each row is one record and each column is one typed attribute of that record.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/tables-rows-columns

### Primary and foreign keys

A primary key identifies a row. A foreign key points to a row in another table and links the two together.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/primary-key

- *article*: [Foreign key](https://en.wikipedia.org/wiki/Foreign_key)

### Relational vs NoSQL

Relational databases enforce structure and relations. NoSQL stores trade some of that for flexible shapes or scale. Know when each fits.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/rdbms-vs-nosql

## 2. Setting Up

### Overview *(rec)*

Get a database running locally so you can try every example as you read.

Lesson: https://algorithmxlr8.io/software-engineer/sql-lab

- *official*: [PostgreSQL documentation](https://www.postgresql.org/docs/)

### SQL clients

Tools like psql, DBeaver or your editor let you run queries and browse tables comfortably.

Lesson: https://algorithmxlr8.io/software-engineer/sql-lab

- *tool*: [DBeaver](https://dbeaver.io/)

### Sample datasets

Load a ready made dataset with a few related tables so you have realistic data to query.

### PostgreSQL *(rec)*

A powerful open source database with strong standards support. A good long term choice for learning and for work.

### SQLite *(alt)*

A file based database with zero setup. Perfect for quick practice and small apps.

- *official*: [SQLite](https://www.sqlite.org/)

### MySQL *(alt)*

Another very popular open source database, common in web hosting and older codebases.

- *official*: [MySQL documentation](https://dev.mysql.com/doc/)

## 3. Querying Data

### Overview *(rec)*

SELECT is the heart of SQL. Learn to pick the columns and rows you want.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-select

- *official*: [PostgreSQL: Queries](https://www.postgresql.org/docs/current/queries.html)

### SELECT and FROM

Choose columns from a table. Use aliases to rename columns and avoid SELECT star in real code.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-select

### WHERE filtering

Keep only rows that match a condition using comparison operators, AND, OR and NOT.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-where

### ORDER BY

Sort results ascending or descending by one or more columns.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-order-by

### LIMIT and OFFSET

Return only the first rows or skip some. Useful for pagination but slow on huge offsets.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-limit

### DISTINCT

Remove duplicate rows from a result.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-distinct

### IN, BETWEEN and LIKE

Handy operators for lists, ranges and simple pattern matching.

### NULL handling

NULL means unknown, not zero. Use IS NULL and COALESCE and remember that comparisons with NULL are never true.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/null-handling

### More

#### checkpoint

Checkpoint: Reading data. You can now pull the exact rows and columns you need from a single table.

## 4. Data Types

### Overview *(rec)*

Every column has a type. Choosing well saves space and prevents bugs.

### Numbers

Integers, decimals and floats. Use exact decimals for money and never floats.

### Text

CHAR, VARCHAR and TEXT. Learn collation and how case sensitivity differs across databases.

### Dates and times

DATE, TIME and TIMESTAMP, plus time zones. Many real bugs hide in date handling.

### Booleans and enums

True or false values and fixed lists of allowed values.

### JSON columns *(opt)*

Store semi structured data inside a relational table and query it with JSON operators.

### Casting *(opt)*

Convert between types explicitly with CAST or the double colon form.

## 5. Changing Data

### Overview *(rec)*

Learn to add, update and remove rows safely.

- *official*: [PostgreSQL: Data manipulation](https://www.postgresql.org/docs/current/dml.html)

### INSERT

Add one or many rows. Name your columns so the statement survives schema changes.

### UPDATE

Change existing rows. Always include a WHERE clause and test it with a SELECT first.

### DELETE

Remove rows. The same care applies as with UPDATE.

### UPSERT

Insert a row or update it if it already exists, using ON CONFLICT or MERGE depending on the database.

### RETURNING

Get the changed rows back from a write statement without a second query.

### TRUNCATE *(opt)*

Empty a whole table quickly. It is not the same as DELETE and may skip triggers.

## 6. Aggregation

### Overview *(rec)*

Summarise many rows into a few numbers.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/aggregate-functions

### COUNT, SUM, AVG

The core aggregate functions. COUNT star counts rows while COUNT of a column skips NULLs.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/count-vs-count-star

### MIN and MAX

Find the smallest or largest value in a group or a whole table.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/aggregate-functions

### GROUP BY

Split rows into groups and compute an aggregate for each group.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-group-by

### HAVING

Filter groups after aggregation. WHERE filters rows before grouping.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-having

### Order of execution

SQL runs FROM, WHERE, GROUP BY, HAVING, SELECT then ORDER BY. Knowing this explains many errors.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-execution-order

## 7. Joins

### Overview *(rec)*

Joins combine tables that are related by keys. This is where SQL becomes powerful.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/inner-join

- *article*: [Join (SQL)](https://en.wikipedia.org/wiki/Join_(SQL))

### INNER JOIN

Keep only rows that match in both tables.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/inner-join

### LEFT and RIGHT JOIN

Keep all rows from one side and fill gaps with NULL when there is no match.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/left-join

### FULL OUTER JOIN

Keep unmatched rows from both sides.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/full-join

### CROSS JOIN

Every row of one table paired with every row of another. Rarely needed but good to understand.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/cross-join

### Self joins

Join a table to itself, for example employees to their managers.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/self-join

### Joining many tables

Chain joins carefully and watch for rows multiplying because of one to many links.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/join-interview-questions

### More

#### checkpoint

Checkpoint: Multi table queries. You can now answer real questions that span several related tables.

## 8. Subqueries and CTEs

### Overview *(rec)*

Break big questions into smaller named steps.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/subqueries

### Subqueries

A query inside another query, used in WHERE, FROM or SELECT.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/subqueries

### EXISTS and IN

Check whether related rows exist without joining everything.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/correlated-subqueries

### CTEs *(rec)*

WITH clauses give names to intermediate results and make long queries readable.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/ctes

- *official*: [PostgreSQL: WITH queries](https://www.postgresql.org/docs/current/queries-with.html)

### Recursive CTEs

Walk trees and graphs such as org charts or category hierarchies.

### UNION and INTERSECT

Combine or compare the results of two queries.

### Views *(opt)*

Save a query as a virtual table to reuse and to hide complexity.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/views

## 9. Window Functions

### Overview *(rec)*

Calculate across related rows without collapsing them into groups.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/window-functions

- *official*: [PostgreSQL: Window functions](https://www.postgresql.org/docs/current/tutorial-window.html)

### ROW_NUMBER and RANK

Number or rank rows within a partition. Great for top N per group.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/ranking-functions

### LAG and LEAD

Look at the previous or next row to compute changes over time.

### PARTITION BY

Define the groups a window function works inside.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/window-functions

### Running totals

Use SUM over an ordered window to build cumulative values.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/running-totals

### Frames *(opt)*

ROWS and RANGE clauses control exactly which neighbouring rows are included.

## 10. Built In Functions

### Overview *(rec)*

Databases ship with many helpers for text, dates and logic.

### String functions

Concatenate, trim, split, replace and search text.

### Date functions

Extract parts, add intervals and truncate dates for reporting.

### CASE expressions

If then else logic inside a query, useful for buckets and conditional sums.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/case-statements

### Math functions

Round, floor, ceiling and modulo for calculations.

### Regular expressions *(opt)*

Pattern matching more powerful than LIKE, with different syntax per database.

## 11. Schema Design

### Overview *(rec)*

Good tables make good queries. Design them with care.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/schema-design-basics

- *article*: [Database normalization](https://en.wikipedia.org/wiki/Database_normalization)

### CREATE TABLE

Define columns, types and defaults for a new table.

### ALTER and DROP

Change or remove tables. Treat these as risky changes on live data.

### Constraints

NOT NULL, UNIQUE, CHECK and foreign keys keep bad data out at the source.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/candidate-composite-keys

### Normalization

Split data to avoid duplication. Know the first three normal forms.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/why-normalization

### Relationships

One to one, one to many and many to many with a join table.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/relationships

### Denormalization *(opt)*

Duplicate data on purpose to speed up reads, and accept the cost.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/denormalization

### Normal forms

1NF, 2NF, 3NF and BCNF with examples.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/1nf

### ER diagrams

Draw entities and relationships before you write tables.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/er-diagrams

## 12. Indexes and Performance

### Overview *(rec)*

Fast queries need the right indexes and a habit of checking plans.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/why-indexing

- *official*: [PostgreSQL: Indexes](https://www.postgresql.org/docs/current/indexes.html)

### How indexes work

An index is a sorted structure that helps the database find rows without scanning the whole table. It speeds reads and slows writes.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/how-indexes-affect-queries

### B-tree and other types

B-tree is the default. Hash, GIN and others fit special cases.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/b-tree-index

### EXPLAIN

Show the plan the database chose and look for sequential scans on big tables.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/reading-execution-plans

### Composite indexes

Multi column indexes where column order matters.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/composite-index

### Common pitfalls

Functions on indexed columns, leading wildcards and implicit casts can stop an index being used.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/index-tradeoffs

### Clustered and non clustered

How the table and its indexes are stored on disk.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/clustered-index

### Covering indexes

Answer a query from the index alone.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/covering-index

### Slow query analysis

Find the queries that hurt and why.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/slow-query-analysis

## 13. Transactions

### Overview *(rec)*

Keep multiple changes consistent even when things fail.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/what-is-a-transaction

- *article*: [ACID](https://en.wikipedia.org/wiki/ACID)

### ACID

Atomicity, consistency, isolation and durability are the guarantees of a transaction.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/acid-deep-dive

### BEGIN, COMMIT, ROLLBACK

Group statements so they all succeed or all undo.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/transaction-lifecycle

### Isolation levels

Read committed, repeatable read and serializable trade safety for speed.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/isolation-levels

### Locks and deadlocks

Understand why queries wait and how deadlocks happen.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/deadlocks-in-databases

### Read anomalies

Dirty, non repeatable and phantom reads.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/dirty-reads

### More

#### checkpoint

Checkpoint: Production ready SQL. You can design tables, write joins and windows, and check plans before shipping a query.

## 14. Interview Patterns

### Overview *(rec)*

The SQL problems that come up again and again in interviews.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-aggregation-interview

### Top N per group

Pick the best rows in every group with window functions.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/top-n-problems

### Second highest salary

The classic ranking question and its edge cases.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/second-highest-salary

### Gaps and islands

Find runs of consecutive values in a table.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/gaps-and-islands

### Consecutive records

Detect streaks across rows.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/consecutive-records

### Duplicate detection

Find and remove repeated rows safely.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/duplicate-detection

### Practice in SQL Lab

Solve real problems with a live SQL editor.

Lesson: https://algorithmxlr8.io/software-engineer/sql-lab

## 15. Beyond the Basics

### Overview *(opt)*

Optional topics that make you faster once the core is solid.

### Stored procedures

Server side routines for repeated logic. Useful but keep business rules in code when possible.

### Triggers

Run logic automatically when rows change.

### SQL injection

Always use parameterised queries to keep user input from becoming code.

Lesson: https://algorithmxlr8.io/ai/engineering/home/security/common-attacks/sql-injection

- *official*: [OWASP: SQL Injection](https://owasp.org/www-community/attacks/SQL_Injection)

### Migrations

Track schema changes in version controlled files and apply them in order.

### Backups

Know how to dump and restore a database before you need to.

## FAQ

**How long does it take to learn SQL?**

You can write useful queries after two or three weeks of regular practice. Getting comfortable with joins, window functions and performance usually takes two to three months of using it on real data.

**Which database should I practice on?**

PostgreSQL is a great default because it is free, standards friendly and used widely in industry. SQLite is the easiest to start with since it needs no server. The core of SQL is the same everywhere.

**Is SQL still worth learning with AI tools that write queries?**

Yes. AI can draft a query but you must check that it is correct, safe and fast. Without knowing joins, NULL handling and indexes you cannot tell a right answer from a plausible wrong one.

**Do I need to learn every topic here?**

No. Purple ticks mark the core path. Green ticks are alternatives and grey ticks can wait. For most jobs, selecting, joining, grouping, subqueries and basic indexing cover the daily work.

## Related roadmaps

- [postgresql](postgresql.md)
- [backend](backend.md)
- [data-analyst](data-analyst.md)

