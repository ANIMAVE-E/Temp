# Why Databases Exist

*DBMS & SQL › Database Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/why-databases-exist

Every application needs somewhere to keep its data safely, and a database is that place. It stores information in an organized way, lets many people read and write it at the same time, and makes sure the data stays correct even when things go wrong.

This topic looks at why databases exist in the first place, what problem they actually solve, and what a real database gives you that a plain file cannot.

![An application reading and writing to a database, which keeps data safe, organized, and consistent](../images/why-databases-exist/1786025958852-633521629.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Imagine a small shop that keeps its stock list in a single spreadsheet file on one computer. Two employees open the file at the same time to update stock. One of them saves first, and a few minutes later the second employee saves too, without ever seeing the first change. The first update is gone completely, and nobody notices until a customer is told an item is in stock when it is actually sold out.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A flat file has no real way to handle two people writing at once. Whoever saves last simply overwrites whoever saved first, silently and without any warning. As more people and more data get involved, this kind of silent data loss becomes common instead of rare.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A database exists to solve exactly this problem. It manages concurrent access properly, enforces rules about what data is allowed, and keeps everything consistent even when many users are reading and writing at the same time.

![Two clerks writing to the same file at once, with one save silently overwriting the other](../images/why-databases-exist/1786025960853-313039583.png)

---

## 2. Core Concepts

### 2.1 Structured storage

A database organizes data into a defined structure, usually tables with rows and columns, instead of a loose, unstructured file. This structure is what makes it possible to search, filter, and combine data reliably.

### 2.2 Concurrent, safe access

A database allows many users to read and write data at the same time, without one person silently overwriting another. It does this using transactions and locking, both covered in later modules.

### 2.3 Consistent rules, enforced automatically

A database can enforce rules on its own, such as a column that must always have a value, or an order that must always belong to a real, existing customer. A flat file cannot check any of this.

### 2.4 Fast lookups at scale

A database uses indexes, covered in a later module, to find matching rows quickly, even across millions of records. Searching a flat file means reading through it line by line.

### 2.5 Durability

Once a database confirms that data has been saved, that data survives a crash or power failure. A flat file offers no such guarantee.

| Without a Database | With a Database |
|---|---|
| Two writers can silently overwrite each other | Concurrent writes are managed safely |
| No automatic rule checking | Rules are enforced on every write |
| Searching means reading the whole file | Indexes make lookups fast |
| A crash can lose unsaved changes | Confirmed writes survive a crash |

![A real database providing structured storage, safe concurrent access, enforced rules, and fast lookups](../images/why-databases-exist/1786025962394-152286986.png)

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, a query going through a database**
> 
> - An application sends a SQL query to the database.
> - The database parses the query and checks it is valid.
> - An optimizer, covered in a later module, picks an efficient plan to run it.
> - The storage engine reads or writes the actual data on disk.
> - The result is returned back to the application.

![A SQL query being parsed, optimized, executed against storage, and a result returned](../images/why-databases-exist/1786025965684-195485337.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A database sits between the application and the actual stored data, in layers. A query engine parses and understands the query, a transaction manager keeps concurrent access safe, and a storage engine reads and writes the data on disk.

![An application talking to a query engine, then a transaction manager, then a storage engine holding the data](../images/why-databases-exist/1786025963967-783711522.png)

The next few modules go deeper into each of these layers, relational design, transactions, and indexing.

---

## 5. Examples

### 5.1 A simple example

A small blog stores its posts in a database table instead of separate text files, making it easy to search, sort, and update posts.

### 5.2 A slightly bigger example

An online store keeps its product catalog, orders, and customers in a database, letting multiple staff members update stock at the same time without conflicts.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A banking application must handle thousands of account transfers happening at once, and it cannot afford to lose or duplicate even one of them. It relies entirely on a database to keep every transfer safe, correct, and consistent, exactly the guarantee a flat file could never provide.

---

## 6. Code Implementation

A simple example of the kind of structure a database gives you, storing shop stock as an actual table instead of a spreadsheet row.

```sql
-- Create a simple table to store stock, with rules the database enforces automatically.
CREATE TABLE stock (
    id INT PRIMARY KEY,
    item_name VARCHAR(100) NOT NULL,
    quantity INT NOT NULL CHECK (quantity >= 0)
);

-- Insert a new stock item.
INSERT INTO stock (id, item_name, quantity) VALUES (1, 'Notebook', 50);

-- Update stock safely, the database handles concurrent updates correctly.
UPDATE stock SET quantity = quantity - 1 WHERE id = 1;

-- Read the current stock.
SELECT * FROM stock WHERE id = 1;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, widely used open source relational databases.
- SQLite, a lightweight, file-based database used inside many mobile and desktop applications.
- Oracle Database and SQL Server, widely used in large enterprise systems.

| Database | Common Use |
|---|---|
| PostgreSQL | General purpose relational database, strong on correctness |
| MySQL | General purpose relational database, widely used in web applications |
| SQLite | Embedded database, no separate server needed |

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Safely handles many users reading and writing data at the same time.
- Enforces rules automatically, keeping data consistent.
- Finds matching data quickly, even at a large scale.

### 8.2 Limitations

- A database server needs real setup and ongoing maintenance.
- Running a full database is more overhead than a single flat file for very small, single user needs.
- Poor schema design can still cause real performance and consistency problems, covered in later modules.

### 8.3 Alternatives to consider

For a genuinely tiny, single user script with no concurrent access, a plain file can still be an acceptable, simple choice.

![A flat file with frequent corruption from a single writer, compared with a real database keeping many users consistent](../images/why-databases-exist/1786025967241-42849653.png)

---

## 9. Best Practices

- Use a real database as soon as more than one process or person needs to read and write the same data.
- Let the database enforce rules directly, rather than relying only on application code.
- Choose a database that matches your actual needs, covered further in the next topic on types of databases.

---

## 10. Real Company Usage

Every major company you use daily, from an online store to a banking app, stores its core data in a database, not in flat files.

Banks rely on databases to keep every account transfer safe and consistent, even under heavy, simultaneous load.

E-commerce platforms use databases to manage stock and orders correctly, even when thousands of people are shopping at the same time.

---

## 11. Hands-on Project

Practice seeing the difference a database makes over a flat file.

1. Create a simple stock table with a quantity column that cannot go below zero.
2. Insert a few rows and try updating the same row from two different sessions.
3. Observe how the database keeps the final result correct and consistent.
4. Add a rule, like a NOT NULL constraint, and try inserting invalid data to see it get rejected.

---

## 12. Production Tips & Debugging

- If two users seem to be losing each other updates, check whether the underlying storage is really a database or just a shared file.
- Use database constraints to catch bad data early, rather than discovering it later during analysis.
- Keep a real database in mind from the start of a project, since migrating away from flat files later is far more work.

> **Common mistake**
> 
> Starting a real, multi user application on a plain file or spreadsheet because it feels simpler at first, then running into silent data loss and corruption once more than one person starts using it.

---

## 13. Summary

A database exists to solve the problems a plain file cannot, safe concurrent access, enforced rules, and fast lookups at scale.

- A flat file lets one writer silently overwrite another, with no warning.
- A real database manages structure, concurrency, rules, and durability together.
- The next topic looks at the different types of databases available and when to use each one.

