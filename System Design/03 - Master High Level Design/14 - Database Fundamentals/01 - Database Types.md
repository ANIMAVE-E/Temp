# Database Types

*Master High Level Design › Database Fundamentals*

Source: https://algorithmxlr8.io/hld/database-types

Every app needs to store data, but different apps have different needs. For example, a food delivery app tracking live orders is very different from a blogging platform storing articles.

Because of this, there are many types of databases, each designed for specific use cases. The choice of database affects your system’s performance, scalability, and complexity.

This chapter gives you a basic overview. Later, we’ll explore concepts like transactions and data modeling in more detail.

---

A database is software that stores, organises, and retrieves data. But not all data looks the same a user's bank transactions look nothing like a social graph or a product catalogue. Different database types are built to solve different data problems.

![Diagram showing different data shapes (structured, flexible, connected, specialised) each mapping to a different database category](../images/database-types/1785282612689-84967731.png)

> **Choosing the right database type** is one of the first decisions in any system design. The wrong choice doesn't break the system but it makes everything harder: queries are slower, scaling is painful, and the data model fights you.

---

## 1. Why So Many Database Types Exist

At first, most applications used a single type of database relational databases. They were reliable, structured, and worked well for things like user data or transactions.

But as applications became more complex, new needs started to appear:

- **Different data shapes:** Not all data fits neatly into tables (e.g., JSON, graphs, logs)
- **Performance needs:** Some systems need super fast reads, others need heavy writes or real-time processing
- **Feature-specific problems:** Search engines, recommendation systems, and analytics require specialized storage
- **Scalability challenges:** Modern apps need to handle millions of users and massive data

Because of this, different database types were built each optimized for a specific problem.

Today, instead of one database doing everything, systems often use **the right tool for each job**.

---

## 2. The Database Ecosystem

![The Database Ecosystem](../images/database-types/1785399129490-638358962.png)

## 3. Relational Databases (RDBMS)

Relational databases organize data into structured tables made up of rows and columns.

They rely on SQL (Structured Query Language) to read and manipulate data, and they enforce predefined schemas that specify how the data should be structured.

Connections between different tables are maintained using foreign keys.

![Relational Databases RDBMS](../images/database-types/1785399129490-916121366.png)

- The **users** table stores user details (id, name, email).
- The **orders** table stores orders, and each order has a **user_id**.
- The **user_id** in orders acts as a **foreign key**, linking each order to a user.

So, one user can have multiple orders, and you can use a **JOIN** query to fetch a user along with all their orders in one go.

![Diagram of a relational Users table and Orders table linked by a user_id foreign key, joined by a JOIN query into combined results](../images/database-types/1785282615586-30632703.png)

> **Use when: **data has clear relationships, you need complex queries, or the system handles money. PostgreSQLis the default starting point for most products.

---

## 4. Key-value stores

The simplest model. A key maps directly to a value like a giant hashmap running on a server. You can store anything as the value. You retrieve it only by its exact key. No querying by field, no joins, no aggregations.

![Key-value stores](../images/database-types/1785399129490-730812544.png)

This diagram explains how a **key-value store** works using real-world examples:

- Data is stored as **key → value pairs** (like a dictionary).
- Each key is unique, and you retrieve data directly using that key.

##### Examples:

- **Session data** → `session:user441abc` stores user info + expiry
- **Cache data** → `cache:product:789` stores product details
- **Rate limiting** → `ratelimit:ip:103.21.1.5` stores request count

##### Key idea:

- No complex relations or joins
- Super fast lookups (**O(1)**) because you directly access data by key

> In short: **Key-value stores are simple, fast, and perfect for caching, sessions, and quick lookups.**

![Key idea:](../images/database-types/1785399129797-664314149.png)

**Use when: **caching DB query results, storing sessions, counting rate limits, or any pattern where you always know the exact key.Redisis the go-to.

---

## 5. Document databases

Data is stored as JSON-like documents. Each document is self-contained it can hold nested arrays and objects. Different documents in the same collection can have completely different fields. Schema is flexible by design.

![Document databases](../images/database-types/1785399129798-20097504.png)

- Same collection can store different data structures
- No fixed schema is required (schema-less design)
- Each record can have its own fields based on need
- Handles real-world, diverse data easily
- No need for frequent schema changes
- Makes development faster and more flexible
- Common in NoSQL/document databases like MongoDB

![Document databases](../images/database-types/1785399129798-918160828.png)

Use when: **your data is naturally nested, the schema evolves often, or you're building catalogues, CMS, or user profiles. MongoDB is the standard choice.

---

## 6. Wide-column stores

Rows can have different columns and data is stored column-by-column on disk rather than row-by-row. This makes reading specific columns across billions of rows extremely fast. Built from the ground up for horizontal scale.

![Wide-column stores](../images/database-types/1785399129798-684822232.png)

- Each row can have different columns
- Not all rows need the same fields
- Missing fields are simply not stored
- Saves storage space (no empty/null columns)
- Flexible data model (no strict schema)
- Useful for sparse or optional data
- Common in column-family databases (like Cassandra)

![Diagram of a wide-column store column family where each row (user_441, user_882, user_910) has a different set of columns](../images/database-types/1785282618172-799068793.png)

Use when: **writing millions of rows per second, storing IoT events, time-series metrics, or activity logs across multiple regions. Cassandra or ScyllaDB.

---

## 7. Graph databases

Data is stored as **nodes** (entities) and **edges** (relationships between them). Relationships are first-class stored directly, not computed via joins. Traversing many hops through connected data is where graph DBs dramatically outperform relational ones.

![Graph databases](../images/database-types/1785399129799-382964748.png)

- Data is stored as nodes (entities)**and edges (relationships)**
- Relationships (like follows, friends, works_at) are stored directly
- No need to compute relationships using joins
- Faster for connected data queries (social networks, recommendations)
- Easy to traverse (move from one node to another)
- Complex queries become simple graph traversals
- Common in graph databases (like Neo4j)

![Graph databases](../images/database-types/1785399129799-725376899.png)

Use when: **the relationships between data are what you're querying social networks, fraud ring detection, recommendation engines. Neo4j is the standard.

---

## 8. Specialised databases

Beyond the five main types, some databases are built for a very specific kind of data or query pattern.

#### Time-Series Databases

![Time-Series Databases](../images/database-types/1785399129799-38755038.png)

- Designed for **time-based data (timestamps)**
- Efficient for continuous data (logs, sensors, metrics)
- Built-in functions like **avg, max, trends over time**
- Optimized for **high write + sequential data**
- Used in: monitoring systems, IoT, stock prices

---

#### Search Engine Databases

![Diagram of a search engine database building an inverted index from documents and returning ranked results for a text search](../images/database-types/1785282620347-360633682.png)

- Optimized for text search (not simple queries)**
- Use inverted indexes **for fast searching
- Support fuzzy search, ranking, filters**
- Much better than SQL for search features
- Used in: product search, log analysis, autocomplete

---

#### Vector Databases

![Diagram of a vector database pipeline: text converted to an embedding vector, indexed, and matched via nearest neighbor search](../images/database-types/1785396024507-599789396.png)

- Store embeddings (AI-generated vectors)**
- Used for similarity search (nearest neighbor)**
- Finds “similar meaning”, not exact matchCore for
- AI features like ChatGPT, recommendations**
- Used in: semantic search, RAG, recommendation systems

---

## 9. Quick comparison

![Decision diagram for quickly choosing a database type based on what the data needs: structure, flexibility, scale, or similarity search](../images/database-types/1785282625088-542082023.png)

---

## 10. Real systems use multiple types

Most production systems aren't picking one database they're picking several, each doing what it does best. This is called **polyglot persistence**.

![Real systems use multiple types](../images/database-types/1785399129799-837238240.png)

Different parts of an application have very different requirements, and trying to solve all of them with a **single database** usually leads to **compromises**.

For example, the way you store **user account data** is very different from how you handle **search queries** or **real-time activity logs**. A single database might handle one of these really well, but it will struggle or become **inefficient at scale**.

That’s why modern architectures use **multiple databases**, each chosen based on the type of problem it solves best.

For **transactional data** like payments or orders, you need **strong consistency** and **reliability**, so a **relational database** is preferred. But for features like search, you need **fast text matching**, **ranking**, and **filtering**, which requires a completely different kind of system optimized for **indexing**, not transactions.

Similarly, for high-speed access to frequently used data, systems rely on **in-memory stores**.

These are designed for **low latency** and **high throughput**, making them ideal for **caching** and **session management**. Without this layer, every request would hit a slower database, increasing **response time** and **system load**.

On the other hand, if you're dealing with massive streams of data like **user activity**, **logs**, or **analytics events **you need a system optimized for **high write throughput** and **horizontal scaling**.

These systems are built to handle **large-scale distributed workloads**, often trading off some **consistency** for better **availability** and **performance**.

> The key idea is **“use the right tool for the right job.”** No single database is perfect for everything.

By combining specialized systems, you get better **performance**, **scalability**, and **efficiency**, but at the cost of added **complexity** in managing and coordinating multiple data stores.
