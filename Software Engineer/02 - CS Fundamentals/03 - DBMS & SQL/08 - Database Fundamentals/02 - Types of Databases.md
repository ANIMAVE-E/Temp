# Types of Databases

*DBMS & SQL › Database Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/types-of-databases

The previous topic looked at why a database is needed at all. Not every database works the same way, and different types of databases exist because different kinds of data and access patterns need different things.

This topic covers the main types of databases, relational, document, key-value, graph, and columnar, and when each one genuinely fits best.

![Several types of databases branching out, relational, document, key-value, graph, and columnar](../images/types-of-databases/1786026034023-445028589.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a social network first stored user profiles in a relational database, with a fixed set of columns for every user. As the product grew, different users needed different, flexible fields, one added a portfolio link, another added a list of skills, and the rigid column structure kept forcing awkward workarounds. Switching that specific piece of data to a document database, which allows flexible fields per record, solved the problem directly.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Using the wrong type of database for the shape of your data leads to constant workarounds, extra complexity, and worse performance than necessary.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Knowing the main types of databases and their actual strengths lets you pick the right one for each piece of data, instead of forcing every problem into a single tool.

---

## 2. Core Concepts

### 2.1 Relational databases

A relational database stores data in tables with a fixed structure, and links related tables together using keys, covered in a later module. This course focuses mainly on relational databases and SQL.

### 2.2 Document databases

A document database stores each record as a flexible document, often JSON-like, where different records can have different fields. MongoDB is a well known example.

### 2.3 Key-value databases

A key-value database stores data as a simple key paired with a value, and looks it up directly by that key. Redis is a common example, often used for caching.

### 2.4 Graph databases

A graph database stores data as nodes and the relationships between them, and is built for deeply connected data, like a social network or a recommendation system.

### 2.5 Columnar databases

A columnar database stores data by column instead of by row, which suits analytical queries that scan large amounts of data across a few columns.

| Database Type | Best Suited For |
|---|---|
| Relational | Structured data with clear relationships |
| Document | Flexible, nested, varying record shapes |
| Key-value | Simple, fast lookups by a known key |
| Graph | Deeply connected, relationship-heavy data |
| Columnar | Large scale analytical queries |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, choosing the right type of database**
> 
> - Look at the actual shape of your data, fixed and structured, or flexible and varying.
> - Consider your main access pattern, lookups by key, complex relationships, or large scale scans.
> - Match that shape and pattern to the database type built for it.
> - Remember a single application can use more than one type for different pieces of data.

![A decision point matching data shape and access pattern to relational, document, key-value, or graph](../images/types-of-databases/1786026041007-942443609.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A relational database links separate tables together using keys, covered in the next module, keeping related data consistent across them.

![A customers table linked to an orders table through a shared key](../images/types-of-databases/1786026035991-400227728.png)

A document database instead keeps all of one record fields together in a single flexible document, without needing a join.

![A single customer stored as one flexible document, with all fields together](../images/types-of-databases/1786026037590-728234849.png)

A key-value database looks up a value directly by its key, with no query language needed for the simple case.

![A key looked up directly to fetch its stored value](../images/types-of-databases/1786026039213-706587244.png)

---

## 5. Examples

### 5.1 A simple example

A blog stores its posts and authors in a relational database, since the relationship between them is clear and fixed.

### 5.2 A slightly bigger example

A product catalog with wildly different attributes per category, electronics, clothing, books, fits naturally into a document database.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A large e-commerce platform commonly uses a relational database for orders and payments, where correctness and relationships matter most, alongside a key-value store like Redis for session data and caching, where speed matters most. Using one type for everything would mean giving up strength somewhere.

![One application using a relational database for orders and a key-value cache for sessions](../images/types-of-databases/1786026042760-568652252.png)

---

## 6. Code Implementation

A simple comparison showing the same data modeled in a relational table versus a flexible document.

```sql
-- Relational: a fixed structure, every row has the same columns.
CREATE TABLE products (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL
);

INSERT INTO products (id, name, price) VALUES (1, 'Notebook', 5.00);
```

```javascript
// Document: each record can have a different set of fields.
{
  "id": 1,
  "name": "Notebook",
  "price": 5.00,
  "pages": 200
}
{
  "id": 2,
  "name": "T-Shirt",
  "price": 12.00,
  "size": "M",
  "color": "blue"
}
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, widely used relational databases, the focus of this course.
- MongoDB, a widely used document database.
- Redis, a widely used key-value store, often used as a cache.
- Neo4j, a widely used graph database.

| Type | Example System |
|---|---|
| Relational | PostgreSQL, MySQL |
| Document | MongoDB |
| Key-value | Redis |
| Graph | Neo4j |

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Choosing the right type for each job improves both performance and code simplicity.
- A relational database gives strong consistency and clear relationships.
- Non relational types can offer more flexibility or raw speed for their specific use case.

### 8.2 Limitations

- Running more than one type of database adds real operational complexity.
- A document database gives up some of the strict consistency a relational database provides.
- A key-value store usually cannot express complex relationships or queries well.

### 8.3 Alternatives to consider

For a small application with simple, fixed data, a single relational database is often enough on its own, without adding other types.

---

## 9. Best Practices

- Start with a relational database unless you have a clear, specific reason not to.
- Add a different database type only for the specific piece of data that genuinely needs it.
- Avoid mixing types just because a new tool seems interesting, match it to a real need.

---

## 10. Real Company Usage

E-commerce platforms commonly combine a relational database for orders with a key-value cache for speed.

Social networks often use a graph database or graph-like structure for friend and follower relationships.

Content platforms with varying content shapes often use a document database for flexibility.

---

## 11. Hands-on Project

Practice recognizing which database type fits different kinds of data.

1. List three different datasets from an app you use daily, like orders, chat messages, and friend connections.
2. For each one, decide whether relational, document, key-value, or graph fits best.
3. Write down the reasoning behind each choice.
4. Create a simple relational table for the dataset that fits relational best.

---

## 12. Production Tips & Debugging

- If you find yourself constantly working around a rigid schema, reconsider whether a document database fits that specific data better.
- If a relational query with many joins is consistently slow at scale, that may be a sign a different type or a denormalized structure fits better.
- Do not switch database types without a clear, measured reason, since switching has a real migration cost.

> **Common mistake**
> 
> Picking a trendy database type because it is popular, rather than because the actual shape of the data and access pattern genuinely needs it.

---

## 13. Summary

Different types of databases exist because different data shapes and access patterns need different strengths.

- Relational databases suit structured data with clear relationships, and are the focus of this course.
- Document, key-value, and graph databases each solve a different, specific kind of problem well.
- The next topic compares relational databases directly against NoSQL databases in more depth.

