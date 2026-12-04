# Primary Key

*DBMS & SQL › Relational Database Design*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/primary-key

The previous topic covered tables, rows, and columns, the basic shape of a relational table. This topic covers the primary key, the column, or set of columns, that uniquely identifies every row in a table.

A primary key is what makes it possible to reliably point at one specific row, and it is one of the most important ideas in relational database design.

![A customers table with an id column acting as the primary key, uniquely identifying every row](../images/primary-key/1786026543235-969410624.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A school once tried to identify students only by their first name. Two different students named John Kumar joined the same class in the same year, and a grade update meant for one of them accidentally applied to the other, since the system had no reliable way to tell them apart. Assigning each student a unique roll number, a primary key, fixed the problem completely, every update could now point at exactly one specific student.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without a reliable way to uniquely identify each row, updates and lookups can accidentally target the wrong record, especially once real-world values like names turn out to repeat.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A primary key guarantees every row can be uniquely and reliably identified, which every other relational database feature, from updates to relationships, depends on.

![Two rows with the same name, with no reliable way to tell which one an update should target](../images/primary-key/1786026545289-65118594.png)

---

## 2. Core Concepts

### 2.1 What a primary key is

A primary key is a column, or set of columns, whose value uniquely identifies each row in a table.

### 2.2 Uniqueness

No two rows in a table can ever share the same primary key value, the database enforces this automatically.

### 2.3 Not null

A primary key column can never hold an empty or missing value, every row must have one.

### 2.4 Natural versus surrogate keys

A natural key uses a real-world value, like an email address, as the primary key. A surrogate key uses an artificial value, usually an auto incrementing number, created purely to identify the row.

### 2.5 Referenced by other tables

A primary key is what other tables point back to using a foreign key, covered in the next topic, linking related data together.

| Rule | Meaning |
|---|---|
| Unique | No two rows can share the same primary key value |
| Not null | Every row must have a primary key value |
| Stable | A primary key value should not need to change over time |

![A primary key column that must always have a value and must always be unique](../images/primary-key/1786026547212-489823411.png)

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, choosing a primary key**
> 
> - Look for a column that is naturally always unique and never empty, like an email address.
> - If no natural column fits well, use a surrogate key, usually an auto incrementing id.
> - Mark that column as the primary key when creating the table.
> - The database then enforces uniqueness and not null automatically on every insert.

![A new row being inserted, with the database assigning the next id automatically](../images/primary-key/1786026553847-353766535.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A primary key is what other tables reference to link related data together, this connection is the foundation of relational design, covered further in the next topic on foreign keys.

![A customers table primary key being referenced by an orders table foreign key](../images/primary-key/1786026551752-932717027.png)

Behind the scenes, most databases automatically create an index on the primary key, covered in a later module, which is why looking up a row by its primary key is typically very fast.

---

## 5. Examples

### 5.1 A simple example

A students table using an auto incrementing id column as its primary key.

### 5.2 A slightly bigger example

A users table using email as a natural primary key, since every user email is guaranteed unique in that system.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce platform assigns every order a unique, auto incrementing order id as its primary key. Every part of the system, from the checkout page to customer support tools, refers to that exact order using this one reliable id, never by guessing based on customer name or date.

---

## 6. Code Implementation

Defining a primary key when creating a table.

```sql
-- id is defined as the primary key, unique and never null.
CREATE TABLE customers (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL
);

-- This insert works fine, a new, unique id.
INSERT INTO customers (id, name, email) VALUES (1, 'Priya', 'priya@example.com');

-- This insert fails, id 1 already exists.
-- INSERT INTO customers (id, name, email) VALUES (1, 'Rahul', 'rahul@example.com');
```

---

## 7. Libraries & Ecosystem

- PostgreSQL SERIAL and MySQL AUTO_INCREMENT, both common ways to create surrogate primary keys.
- UUID generation, an alternative surrogate key format used across distributed systems.
- Every ORM, like Sequelize or Hibernate, expects a primary key defined on each table it manages.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A primary key guarantees every row can be uniquely and reliably identified.
- It enables fast lookups, since databases automatically index primary keys.
- It is the foundation that foreign key relationships are built on.

### 8.2 Limitations

- A poorly chosen natural key can turn out not to be as unique as assumed.
- Changing a primary key value later, once other tables reference it, is real, risky work.
- A surrogate key adds an extra column that carries no real business meaning on its own.

### 8.3 Alternatives to consider

For a table that genuinely has a stable, always unique natural value, a natural key can be simpler than adding a surrogate one.

---

## 9. Best Practices

- Prefer a surrogate key, like an auto incrementing id, unless a natural key is clearly stable and reliable.
- Never change a primary key value once other rows reference it.
- Always define a primary key on every table, even a small one.

---

## 10. Real Company Usage

E-commerce platforms use order ids and customer ids as primary keys across their entire system.

Banking systems use account numbers or internal ids as primary keys for every account record.

Almost every production relational table you will encounter has a clearly defined primary key.

---

## 11. Hands-on Project

Practice defining and testing a primary key.

1. Create a table with an id column as the primary key.
2. Insert a few rows with different id values.
3. Try inserting a row with a duplicate id and observe the database reject it.
4. Try inserting a row with a missing id and observe that fail too.

---

## 12. Production Tips & Debugging

- If an insert unexpectedly fails, check whether you are accidentally reusing an existing primary key value.
- Avoid ever changing a primary key value in production once other tables depend on it.
- When designing a new table, decide on the primary key early, it shapes how everything else connects to it.

> **Common mistake**
> 
> Forgetting to define a primary key on a table entirely, which makes it much harder later to reliably update or reference specific rows.

---

## 13. Summary

A primary key uniquely identifies every row in a table, and every other relational database table and feature depends on it working reliably.

- A primary key must always be unique and never empty.
- Surrogate keys, like auto incrementing ids, are usually safer than natural keys.
- The next topic covers foreign keys, how one table links to another using a primary key.

