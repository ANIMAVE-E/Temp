# Schema Design Basics

*DBMS & SQL › Relational Database Design*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/schema-design-basics

This module has covered tables, primary keys, foreign keys, candidate and composite keys, relationships, and ER diagrams. This final topic ties all of that together into a set of practical schema design basics you can actually apply.

Good schema design is one of those skills that pays off constantly, a well designed schema makes everything downstream, queries, application code, and future changes, noticeably easier.

![Good schema design made of clear entities, correct keys and relationships, sensible data types, and consistent naming](../images/schema-design-basics/1786026900878-141118788.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A startup once built its entire product on a single giant table, with columns for customer info, order info, and payment info all mixed together, since it seemed simpler to build quickly. Within a year, that single table had become extremely painful to maintain, full of repeated data and confusing to query correctly. Splitting it into properly related, focused tables, following the ideas in this module, took real effort but made everything afterward, from features to reports, dramatically simpler.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A poorly designed schema, even if it works at first, tends to become genuinely painful as an application grows, and fixing it later after real data exists is far more expensive than designing it well from the start.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Applying good schema design basics from the start, clear entities, correct keys, sensible data types, and consistent naming, saves real pain later and makes a database genuinely pleasant to work with.

---

## 2. Core Concepts

### 2.1 One table, one clear purpose

Each table should represent one clear kind of thing. Mixing unrelated data into a single table, like customer and payment details together, makes a schema harder to maintain.

### 2.2 Correct keys and relationships

Every table should have a clear primary key, and relationships between tables should be modeled correctly using foreign keys, exactly as covered earlier in this module.

### 2.3 Sensible data types

Choose the data type that actually matches the data, a date column should be DATE, not text, and money should generally be DECIMAL, not a floating point type that can introduce rounding errors.

### 2.4 Consistent naming

Use a consistent naming convention across every table and column, like always snake_case, and always customer_id rather than mixing customerId and CustID across different tables.

### 2.5 Avoid duplicated data

Data that can change, like a customer address, should generally live in one place, not be copied across multiple tables, an idea covered in much more depth in the normalization module next.

| Basic | What It Means |
|---|---|
| One table, one purpose | Do not mix unrelated data into a single table |
| Correct keys | Every table has a clear primary key, relationships use foreign keys |
| Sensible data types | Match the column type to the actual kind of data |
| Consistent naming | One naming convention, used everywhere |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, designing a schema from scratch**
> 
> - Gather the real-world requirements, what data actually needs to be tracked.
> - Identify entities and attributes, and sketch an ER diagram, as covered in the previous topic.
> - Choose appropriate primary keys, and model relationships with foreign keys.
> - Pick sensible, specific data types for every column.
> - Apply a consistent naming convention across every table and column.
> - Translate the design into actual CREATE TABLE statements.

![Requirements flowing through entities, an ER diagram, normalized tables, and finally an actual SQL schema](../images/schema-design-basics/1786026907214-941561430.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Consistent naming makes a schema far easier to read, write joins against, and maintain, while mixed naming conventions across tables create confusion and real bugs.

![customer_id used consistently everywhere, compared with a confusing mix of cust_id, customerId, and CustID](../images/schema-design-basics/1786026903273-936332429.png)

Choosing the right data type for each column matters more than it might first seem, a date stored as text cannot be sorted or filtered correctly, and money stored as a floating point type can accumulate small rounding errors over time.

![A date column using the DATE type, and a money column using DECIMAL instead of FLOAT](../images/schema-design-basics/1786026905326-627986004.png)

Splitting data into several focused, properly linked tables, instead of one giant table holding everything, is what keeps a schema maintainable as an application grows.

![One giant table mixing everything together, compared with several focused, properly linked tables](../images/schema-design-basics/1786026908957-719015111.png)

---

## 5. Examples

### 5.1 A simple example

A blog schema with separate authors and posts tables, each with a clear purpose and a proper foreign key link.

### 5.2 A slightly bigger example

An e-commerce schema with separate customers, orders, order_items, and products tables, each focused, correctly keyed, and consistently named.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Companies that scale successfully tend to invest real time in schema design early on, clear tables, correct keys, sensible types, and consistent naming, because retrofitting good design onto a messy schema with millions of live rows is dramatically harder than getting it right from the start.

---

## 6. Code Implementation

A small, well designed schema applying every basic covered in this topic.

```sql
-- Clear entities, correct keys, sensible types, consistent naming.
CREATE TABLE customers (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE orders (
    id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    total DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

CREATE TABLE order_items (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES orders(id)
);
-- Every table has one clear purpose, correct keys, sensible types,
-- and consistent snake_case naming throughout.
```

---

## 7. Libraries & Ecosystem

- dbdiagram.io and MySQL Workbench, useful for sketching schema design before writing SQL.
- Schema migration tools, like Flyway or Liquibase, help evolve a schema safely over time as an application grows.
- Linting and review checklists, some teams keep a written schema design checklist to review against during code review.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A well designed schema is far easier to query, extend, and maintain over time.
- Consistent naming and sensible types reduce real, everyday bugs.
- Good schema design pays for itself many times over as an application scales.

### 8.2 Limitations

- Careful schema design takes real, upfront time that can feel slow when moving fast early on.
- Requirements can genuinely change, sometimes forcing schema changes even with careful initial design.
- Over designing a schema for imagined future needs can also add unnecessary complexity.

### 8.3 Alternatives to consider

For a genuinely small prototype meant to be thrown away quickly, spending less time on perfect schema design can be a reasonable, deliberate tradeoff.

---

## 9. Best Practices

- Give every table one clear purpose, and avoid mixing unrelated data together.
- Choose data types that genuinely match the data, especially for dates and money.
- Apply one consistent naming convention across the entire schema, without exception.
- Sketch an ER diagram before writing SQL for any schema with more than a couple of related tables.

---

## 10. Real Company Usage

Engineering teams at established companies maintain schema design guidelines, covering naming, types, and key conventions.

Database administrators review new table designs against these basics before they go into production.

Companies that scale well generally treat schema design as a real, deliberate step, not an afterthought.

---

## 11. Hands-on Project

Practice applying schema design basics to a small system.

1. Pick a small system, like a food delivery app.
2. Design tables for customers, restaurants, and orders, each with one clear purpose.
3. Choose sensible data types and apply consistent naming across every table.
4. Write the actual CREATE TABLE statements and review them against the basics covered in this topic.

---

## 12. Production Tips & Debugging

- If a table is growing an unusually large number of columns, that is often a sign it is mixing more than one real entity together.
- Review naming consistency during code review, catching drift early is much easier than fixing it across a large, live schema later.
- Double check data types for money and dates specifically, they are the most common source of subtle, later bugs.

> **Common mistake**
> 
> Building a single, large table holding everything to move quickly at first, then paying for that decision repeatedly later as the application grows and the table becomes genuinely hard to maintain.

---

## 13. Summary

This topic tied together the whole relational database design module, clear entities, correct keys and relationships, sensible data types, and consistent naming.

- A well designed schema pays off constantly as an application grows and changes.
- Applying these basics from the start avoids expensive rework later.
- This closes out the Relational Database Design module. The next module covers normalization, a formal, deeper approach to organizing data correctly.

