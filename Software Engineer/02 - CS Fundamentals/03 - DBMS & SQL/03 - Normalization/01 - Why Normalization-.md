# Why Normalization?

*DBMS & SQL › Normalization*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/why-normalization

The previous module covered schema design basics, including the idea of avoiding duplicated data. This module goes deep into normalization, the formal process of organizing tables to reduce duplication and avoid a set of specific, well known problems.

This first topic explains why normalization exists at all, using three classic problems, update, insertion, and deletion anomalies, that happen when data is not organized well.

![Unnormalized data with repeated values being organized through normalization into data where each fact is stored once](../images/why-normalization/1786026978370-940259372.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A shop stored customer city directly inside every single order row, instead of in a separate customers table. When one customer moved to a new city, the team had to update hundreds of old order rows to reflect the new city, and they missed a few, leaving some old orders showing the wrong city forever. If the city had been stored once, in a proper customers table, updating it in one place would have fixed it everywhere instantly.

### 1.2 The business problem

> 💡 **The business problem**
> 
> When the same piece of data is repeated across many rows, updating it correctly everywhere becomes error prone, and it becomes very easy for the data to quietly become inconsistent.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Normalization gives you a formal, well tested set of rules for organizing tables so that each real fact is stored in exactly one place, avoiding update, insertion, and deletion anomalies entirely.

---

## 2. Core Concepts

### 2.1 Update anomaly

An update anomaly happens when the same fact is repeated across many rows, and updating it means you have to change every single one of those rows correctly, or the data becomes inconsistent.

### 2.2 Insertion anomaly

An insertion anomaly happens when you cannot insert a genuinely valid fact because some unrelated piece of data is missing, like being unable to add a new course simply because no student has enrolled in it yet.

### 2.3 Deletion anomaly

A deletion anomaly happens when deleting one row accidentally removes a different, unrelated fact too, like losing course information entirely because the last enrolled student was removed.

### 2.4 What normalization actually does

Normalization organizes data into multiple, focused tables, connected with foreign keys, so each fact is stored in exactly one place, removing all three anomalies at once.

### 2.5 Normal forms

Normalization is applied in a series of steps called normal forms, 1NF, 2NF, 3NF, and BCNF, each one covered in its own topic later in this module, building on the one before it.

| Anomaly | What Goes Wrong |
|---|---|
| Update anomaly | The same fact repeated everywhere, easy to update inconsistently |
| Insertion anomaly | Cannot insert a valid fact due to unrelated missing data |
| Deletion anomaly | Deleting one row accidentally loses a different, unrelated fact |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, spotting the need for normalization**
> 
> - Look for the same value, like a city or a course name, repeated across many rows.
> - Ask what happens if that value needs to change, do you have to update many rows correctly.
> - Ask whether a valid new fact can be inserted without unrelated data existing first.
> - Ask whether deleting one row could accidentally remove a different, unrelated fact.
> - If any of these are a problem, the table likely needs to be normalized further, using the normal forms covered next in this module.

![A customer city repeated across five hundred order rows, needing every single one updated correctly when it changes](../images/why-normalization/1786026980294-128461265.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

An insertion anomaly happens when a genuinely valid fact, like a new course existing, cannot be recorded because it depends on unrelated data, like a student being enrolled, that does not exist yet.

![Wanting to add a new course but being unable to, since no student is enrolled yet to attach a row to](../images/why-normalization/1786026981977-698110030.png)

A deletion anomaly happens when removing one row, like the last student in a course, accidentally deletes unrelated information, like the course details themselves.

![The last student in a course being removed, and the course information being lost along with it by accident](../images/why-normalization/1786026983563-329559538.png)

Splitting data into separate, properly linked tables fixes all three anomalies together, each fact now lives in exactly one place.

![City stored once in a customers table, linked to orders, so a single change reflects correctly everywhere](../images/why-normalization/1786026985180-869100120.png)

---

## 5. Examples

### 5.1 A simple example

A single table storing student name, course name, and instructor name together in every row has all three anomalies waiting to happen.

### 5.2 A slightly bigger example

An orders table repeating full customer details, name, email, and address, in every single order row, instead of referencing a separate customers table.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A growing e-commerce company once discovered that a customer email address had drifted out of sync across different order rows in their database, some old orders showed an outdated email while newer ones showed the correct one, because the email had been stored redundantly instead of in one place. Normalizing that data into a single, authoritative customers table fixed the inconsistency permanently.

---

## 6. Code Implementation

An unnormalized table with repeated data, and the anomaly it creates.

```sql
-- Unnormalized: customer city repeated in every order row.
CREATE TABLE orders_unnormalized (
    id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    customer_city VARCHAR(100) NOT NULL,
    total DECIMAL(10, 2) NOT NULL
);

-- If a customer moves city, every matching row needs updating correctly.
UPDATE orders_unnormalized SET customer_city = 'Pune'
WHERE customer_name = 'Priya';
-- Miss even one row, and the data becomes silently inconsistent.
```

```sql
-- Normalized: city lives once, in a separate customers table.
CREATE TABLE customers (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL
);

CREATE TABLE orders (
    id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    total DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- Updating the city now takes exactly one statement, correct everywhere.
UPDATE customers SET city = 'Pune' WHERE id = 1;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both used to enforce a normalized schema through foreign keys and constraints.
- Database design review tools and checklists, often used to catch unnormalized designs during code review.
- Data profiling tools, sometimes used to detect existing inconsistent, duplicated data in a live database.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Normalization removes update, insertion, and deletion anomalies by storing each fact once.
- It keeps data consistent, since there is only one place to update.
- It generally leads to a cleaner, more logical table structure overall.

### 8.2 Limitations

- A fully normalized schema often needs more joins to reconstruct a complete picture of the data.
- Very heavily normalized schemas can sometimes hurt read performance for certain query patterns.
- Normalization takes real, upfront design effort compared to a single, simple table.

### 8.3 Alternatives to consider

For read heavy reporting systems, some deliberate denormalization, covered later in this module, can be a reasonable, informed tradeoff.

---

## 9. Best Practices

- Store each real fact, like a customer city, in exactly one place.
- Watch for repeated values across rows as an early warning sign of an anomaly waiting to happen.
- Apply the normal forms, covered next in this module, as a structured way to reach a well normalized schema.

---

## 10. Real Company Usage

Most production relational schemas are normalized to at least third normal form, covered in a later topic, as a baseline standard.

Companies regularly catch and fix update anomalies during schema reviews before they cause real, live data inconsistency.

Database administrators treat repeated, duplicated data as a clear signal that a table needs to be normalized further.

---

## 11. Hands-on Project

Practice spotting and fixing anomalies in an unnormalized table.

1. Create a single table combining student name, course name, and instructor name in every row.
2. Identify how an update anomaly could occur if an instructor name changes.
3. Identify how an insertion anomaly could occur for a new course with no students yet.
4. Split the table into properly normalized, linked tables to fix all three anomalies.

---

## 12. Production Tips & Debugging

- If you find the same value drifting out of sync across rows, that is a clear sign of an unnormalized design.
- Before adding a new column that repeats existing data, check whether it should instead live in a separate, related table.
- Review new table designs specifically for these three anomalies during code review.

> **Common mistake**
> 
> Repeating a value like a customer address across many rows for convenience, only to discover months later that the same customer has several different addresses on file due to inconsistent updates.

---

## 13. Summary

Normalization exists to solve three real, well known problems, update, insertion, and deletion anomalies, all caused by storing the same fact in more than one place.

- Storing each fact once, in one table, keeps data consistent and correct.
- The next several topics walk through the actual normal forms, 1NF, 2NF, 3NF, and BCNF, step by step.
- This foundation makes the rest of the normalization module much easier to follow.

