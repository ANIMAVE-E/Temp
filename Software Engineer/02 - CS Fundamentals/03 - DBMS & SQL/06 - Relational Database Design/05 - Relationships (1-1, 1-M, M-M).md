# Relationships (1-1, 1-M, M-M)

*DBMS & SQL › Relational Database Design*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/relationships

The last topic covered composite keys, which often exist specifically to support relationships between tables. This topic covers those relationships directly, one-to-one, one-to-many, and many-to-many, the three fundamental ways tables connect to each other.

Getting these relationships right is at the heart of good relational database design, and it directly shapes how you write joins later in this course.

![Tables connected through one-to-one, one-to-many, and many-to-many relationships](../images/relationships/1786026775037-572357622.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A college registration system needed to track which students were taking which courses. A single student takes many courses, and a single course has many students, so this could not be modeled as a simple one-to-one or even one-to-many link. Only a proper many-to-many relationship, implemented with a separate enrollments table, captured this correctly, and getting this design right at the start saved the team from a painful rework months later.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Modeling a relationship incorrectly, like forcing a many-to-many connection into a one-to-many shape, leads to duplicated or missing data, and often forces awkward, incorrect workarounds later.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Knowing the three relationship types, and recognizing which one genuinely applies to your data, is one of the most important skills in relational database design.

---

## 2. Core Concepts

### 2.1 One-to-one

A one-to-one relationship means one row in a table relates to exactly one row in another table, and vice versa. This is used less often, usually to split optional or sensitive data into a separate table.

### 2.2 One-to-many

A one-to-many relationship means one row in a table can relate to many rows in another table, but each of those rows relates back to only one row in the first table. A customer having many orders is the classic example.

### 2.3 Many-to-many

A many-to-many relationship means many rows in one table can relate to many rows in another table. Students and courses is the classic example, one student takes many courses, and one course has many students.

### 2.4 Implementing one-to-many

A one-to-many relationship is implemented with a foreign key on the many side, pointing back to the primary key on the one side, exactly as covered in the foreign key topic.

### 2.5 Implementing many-to-many

A many-to-many relationship needs a separate join table in between, with a composite key made of foreign keys pointing to both related tables, exactly as covered in the composite key topic.

| Relationship | Real-World Example | How It Is Implemented |
|---|---|---|
| One-to-one | A user and their profile settings | A foreign key with a unique constraint |
| One-to-many | A customer and their orders | A foreign key on the many side |
| Many-to-many | Students and courses | A join table with a composite key |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, identifying the right relationship type**
> 
> - Ask, for one row in table A, how many rows in table B can it relate to.
> - Ask the same question in reverse, for one row in table B, how many rows in table A can it relate to.
> - If both answers are one, it is one-to-one.
> - If one side is one and the other is many, it is one-to-many.
> - If both sides can be many, it is many-to-many, and needs a join table.

![One customer relating to many orders, a one-to-many relationship](../images/relationships/1786026778587-976889067.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A one-to-one relationship links exactly one row to exactly one other row, often used to keep optional or less frequently accessed data in a separate table.

![One employee relating to exactly one employee profile, a one-to-one relationship](../images/relationships/1786026776985-99125034.png)

A many-to-many relationship needs a join table sitting between the two related tables, holding a composite key of foreign keys pointing to both sides.

![A students table and a courses table, connected through an enrollments join table in between](../images/relationships/1786026782367-696552471.png)

This one-to-one pattern is often used to separate core, frequently accessed data from optional, less frequently accessed data, like splitting user login details from an extended profile.

![A users table holding core data, linked one-to-one to a user_profiles table holding optional extra data](../images/relationships/1786026783976-632025121.png)

---

## 5. Examples

### 5.1 A simple example

A one-to-many relationship between authors and books, one author can write many books, but each book has one author.

### 5.2 A slightly bigger example

A many-to-many relationship between actors and movies, one actor appears in many movies, and one movie has many actors, requiring a join table like movie_cast.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A ride sharing app models drivers and trips as one-to-many, one driver completes many trips over time, but each trip belongs to exactly one driver. It separately models drivers and vehicles as one-to-one in some setups, where each driver profile links to exactly one currently assigned vehicle. Getting each relationship type right kept their schema honest and easy to query correctly.

![Two students each connected to two courses, a many-to-many relationship](../images/relationships/1786026780700-909752970.png)

---

## 6. Code Implementation

Implementing a one-to-many relationship between customers and orders.

```sql
CREATE TABLE customers (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

-- One-to-many: many orders, each referencing exactly one customer.
CREATE TABLE orders (
    id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    total DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);
```

```sql
-- Many-to-many: students and courses, connected through enrollments.
CREATE TABLE students (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL);
CREATE TABLE courses (id INT PRIMARY KEY, title VARCHAR(100) NOT NULL);

CREATE TABLE enrollments (
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    PRIMARY KEY (student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES students(id),
    FOREIGN KEY (course_id) REFERENCES courses(id)
);
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both natively supporting all three relationship types through foreign keys and join tables.
- ORMs, like Sequelize, Hibernate, or Prisma, provide direct syntax for defining one-to-one, one-to-many, and many-to-many relationships.
- ER diagram tools, covered in the next topic, visually represent these relationships using standard notation.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Modeling relationships correctly keeps data honest and avoids duplication.
- A well designed relationship structure makes writing correct joins straightforward later.
- These three relationship types cover the vast majority of real-world data connections.

### 8.2 Limitations

- A many-to-many relationship always needs an extra join table, adding a bit of design complexity.
- Getting a relationship type wrong early on can require a real, sometimes painful schema change later.
- Some relationships genuinely change over time, like a one-to-many that later needs to become many-to-many.

### 8.3 Alternatives to consider

For a genuinely simple one-to-one relationship where the split data is always accessed together, it can sometimes be simpler to just merge both into a single table instead.

---

## 9. Best Practices

- Ask the relationship question from both directions before deciding the type.
- Always use a join table for a many-to-many relationship, do not try to force it into a single foreign key.
- Revisit relationship design early if requirements suggest a one-to-many might need to become many-to-many.

---

## 10. Real Company Usage

E-commerce platforms model customers and orders as one-to-many, and products and categories often as many-to-many.

Educational platforms model students and courses as many-to-many through an enrollments table.

User account systems commonly use one-to-one relationships to separate core login data from extended profile data.

---

## 11. Hands-on Project

Practice identifying and implementing all three relationship types.

1. Model authors and books as one-to-many, with a foreign key on books.
2. Model actors and movies as many-to-many, using a join table.
3. Model users and user_profiles as one-to-one, using a unique foreign key.
4. Insert sample data into each and confirm the relationships behave as expected.

---

## 12. Production Tips & Debugging

- If you notice repeated, duplicated data across rows, check whether a relationship was actually modeled as many-to-many but implemented incorrectly as one-to-many.
- If a one-to-one relationship starts needing multiple related rows, that is a sign it has actually become one-to-many, and the schema should be updated.
- Review relationship design during code review, not just table structure alone.

> **Common mistake**
> 
> Trying to implement a many-to-many relationship by adding a single foreign key column directly, instead of creating a proper join table, which cannot correctly represent the true many-to-many connection.

---

## 13. Summary

One-to-one, one-to-many, and many-to-many are the three fundamental relationship types in relational database design, and each is implemented differently.

- One-to-many uses a foreign key on the many side.
- Many-to-many needs a separate join table with a composite key.
- The next topic covers ER diagrams, the standard way to visualize these relationships during design.

