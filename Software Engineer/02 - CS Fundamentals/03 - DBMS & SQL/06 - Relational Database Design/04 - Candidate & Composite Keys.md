# Candidate & Composite Keys

*DBMS & SQL › Relational Database Design*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/candidate-composite-keys

The last two topics covered primary keys and foreign keys, the two keys you will use the most in everyday database work. There are a couple of other important key ideas worth knowing well, candidate keys and composite keys, and this topic covers both in good detail.

These ideas come up constantly in real schema design and in interview questions, so it is worth taking the time to genuinely understand them, not just memorize the definitions.

![Candidate keys, composite keys, and the primary key chosen from among the candidates](../images/candidate-composite-keys/1786026713905-349712256.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A college wanted to track which students were enrolled in which courses. Neither the student id alone, nor the course id alone, could uniquely identify a row in the enrollments table, since one student takes many courses, and one course has many students. Only the combination of student id and course id together was actually unique for each enrollment. That combination is a composite key, and it is exactly the kind of situation where a single column simply cannot do the job on its own.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some real-world relationships genuinely need more than one column together to be uniquely identified, and if you try to force a single column key onto that kind of data, you either lose the true uniqueness rule or end up with an artificial key that does not really reflect what makes each row unique.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding candidate keys helps you see every column, or combination of columns, that could have been chosen as the primary key, and understanding composite keys lets you model relationships, like enrollments, correctly and honestly.

---

## 2. Core Concepts

### 2.1 Candidate key

A candidate key is any column, or set of columns, that could validly serve as the primary key, because it is unique and never empty for every row. A table can have more than one candidate key.

### 2.2 Choosing the primary key from candidates

Out of all the candidate keys a table has, exactly one is chosen to actually be the primary key. The remaining candidate keys are usually still enforced as unique keys, just not the primary one.

### 2.3 Composite key

A composite key is a key made up of two or more columns together, where no single one of those columns is unique on its own, but the combination is.

### 2.4 Composite primary keys

When a composite key is chosen as the actual primary key of a table, it is called a composite primary key, common in join or linking tables like enrollments.

### 2.5 Unique key versus primary key

A unique key enforces uniqueness just like a primary key, but a table can have several unique keys, and unlike a primary key, a unique key can usually allow one null value depending on the database system.

### 2.6 Super key

A super key is any set of columns that uniquely identifies a row, even if it includes extra, unnecessary columns. A candidate key is a super key with no unnecessary columns left in it, the smallest possible version.

| Key Type | Meaning |
|---|---|
| Candidate key | Any column set that could validly be the primary key |
| Primary key | The one candidate key actually chosen |
| Composite key | A key made of more than one column together |
| Unique key | Enforces uniqueness, but a table can have several |
| Super key | Any set of columns that uniquely identifies a row, possibly with extra columns |

![An employees table where both id and email could each serve as the primary key, both are candidate keys](../images/candidate-composite-keys/1786026716999-143469429.png)

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, identifying candidate and composite keys**
> 
> - List every column, or combination of columns, that is genuinely unique and never empty for every row.
> - Each of these is a candidate key.
> - Check whether any single column is unique on its own, or whether uniqueness only appears when combining columns together, which points to a composite key.
> - Pick the most stable, simplest candidate key as the actual primary key.
> - Enforce the remaining candidate keys as unique keys if they still matter.

![Several candidate keys existing for a table, with only one chosen as the primary key](../images/candidate-composite-keys/1786026721965-113340655.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

In an enrollments table, neither student_id alone nor course_id alone is unique, but the combination of the two together genuinely is, making it a composite key.

![student_id alone and course_id alone both not unique, but the combination of the two together being unique](../images/candidate-composite-keys/1786026718586-231017265.png)

When that composite key is chosen as the actual primary key of the table, every row is uniquely identified by that pair of values together.

![Two rows in an enrollments table, uniquely identified together by a composite primary key of student_id and course_id](../images/candidate-composite-keys/1786026720399-456155708.png)

A primary key and a regular unique key behave slightly differently, a table can only have one primary key, but it can have several unique keys, and a unique key can often allow one null value where a primary key cannot.

![A primary key allowing exactly one per table and never null, a unique key allowing several and sometimes one null](../images/candidate-composite-keys/1786026723778-196253939.png)

---

## 5. Examples

### 5.1 A simple example

A students table where both id and admission_number are unique candidate keys, but only id is chosen as the actual primary key.

### 5.2 A slightly bigger example

An order_items table using a composite primary key of order_id and product_id together, since one order can contain many products, and one product appears in many orders.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A ride sharing app tracking which drivers are available for which trips at a given time often uses a composite key of driver_id and trip_id together in its assignment table, since a driver can be linked to many trips over time, and a trip could theoretically involve more than one candidate driver during matching. The composite key correctly captures that this is really a relationship between two things, not a property of just one.

---

## 6. Code Implementation

Defining a table with a composite primary key.

```sql
-- A join table between students and courses, using a composite primary key.
CREATE TABLE enrollments (
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    enrolled_on DATE NOT NULL,
    PRIMARY KEY (student_id, course_id)
);

-- Each combination of student and course must be unique.
INSERT INTO enrollments (student_id, course_id, enrolled_on)
VALUES (1, 5, '2026-01-10');

-- This fails, student 1 is already enrolled in course 5.
-- INSERT INTO enrollments (student_id, course_id, enrolled_on)
-- VALUES (1, 5, '2026-02-01');

-- This works fine, same student, a different course.
INSERT INTO enrollments (student_id, course_id, enrolled_on)
VALUES (1, 8, '2026-02-01');
```

```sql
-- A table with more than one candidate key, only one chosen as primary.
CREATE TABLE employees (
    id INT PRIMARY KEY,
    email VARCHAR(150) UNIQUE NOT NULL,
    employee_code VARCHAR(20) UNIQUE NOT NULL
);
-- id is the primary key, but email and employee_code are also
-- candidate keys, enforced here as separate unique keys.
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both fully supporting composite primary keys and multiple unique keys per table.
- ORMs, like Sequelize or Hibernate, support composite keys, though they often need a little extra configuration compared to a single column key.
- Database design tools display composite keys clearly when you draw out an ER diagram, covered in a later topic.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Composite keys model real-world relationships honestly, especially in join or linking tables.
- Recognizing candidate keys helps you make a genuinely informed choice about what to use as the primary key.
- Unique keys let you enforce more than one uniqueness rule on the same table where genuinely needed.

### 8.2 Limitations

- Composite keys are a little more work to reference from other tables, since a foreign key then needs to include every column of the composite key.
- Queries and joins involving composite keys can read as slightly more verbose than a single column key.
- Some ORMs and tools support composite keys less smoothly than a simple single column primary key.

### 8.3 Alternatives to consider

For a join table, some teams prefer to add a simple surrogate id column as the primary key instead, and enforce the real uniqueness rule as a separate unique constraint on the combination of columns.

---

## 9. Best Practices

- Use a composite key when a relationship genuinely depends on the combination of two or more columns, like a join table.
- List out all candidate keys during design, even if only one becomes the actual primary key.
- Keep composite keys to two or three columns, a much longer composite key usually signals a design worth reconsidering.

---

## 10. Real Company Usage

E-commerce platforms commonly use composite keys in order_items and similar linking tables, connecting orders to products correctly.

Educational platforms use composite keys in enrollment tables, connecting students to courses.

Companies with multiple candidate keys on a table, like both an internal id and an external reference code, enforce the extra ones as unique keys.

---

## 11. Hands-on Project

Practice designing a table with a composite key.

1. Create a students table and a courses table, each with its own primary key.
2. Create an enrollments table with a composite primary key of student_id and course_id.
3. Insert a few enrollments and try inserting a duplicate combination to see it get rejected.
4. Add a unique constraint on another column in one of the tables, and identify it as a second candidate key.

---

## 12. Production Tips & Debugging

- If a join table keeps ending up with duplicate looking rows, check whether it actually has a composite primary key defined.
- When referencing a table with a composite primary key from another table, remember the foreign key needs to include every column of that composite key too.
- Review candidate keys during schema design reviews, not just after a bug shows up later.

> **Common mistake**
> 
> Adding a simple auto incrementing id to a join table and forgetting to also enforce uniqueness on the actual combination of columns that should not repeat, which quietly allows duplicate enrollments or similar bad data.

---

## 13. Summary

Candidate keys are every column or combination that could serve as the primary key, and composite keys are keys made of more than one column together, common in relationship or join tables.

- Only one candidate key becomes the actual primary key, the rest can still be enforced as unique keys.
- A composite primary key is common and correct for tables like enrollments, where uniqueness genuinely depends on more than one column.
- The next topic covers relationships, one-to-one, one-to-many, and many-to-many, in real detail.

