# SELF JOIN

*DBMS & SQL › SQL Joins*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/self-join

The last several topics covered joining two genuinely different tables together. This topic covers SELF JOIN, a table joined to itself, used whenever a table has a relationship pointing back to another row within that very same table.

The classic example, an employee table where each row also references its own manager, another row in that same employees table, is the pattern this entire topic is built around.

![An employees table joined to itself using SELF JOIN, on manager_id, matching each employee to their own manager](../images/self-join/1786042089663-2024543.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> An HR system stored every employee in one single employees table, with a manager_id column pointing to another row in that exact same table, the employee actual manager. Getting a report showing each employee name alongside their manager actual name required joining the employees table to itself, matching manager_id in one copy against id in the other copy, exactly the situation a SELF JOIN is specifically designed for.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some real relationships point from a row back to another row within that exact same table, like an employee and their manager, and a normal join between two different tables cannot express that kind of relationship.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A SELF JOIN lets you join a table to itself, using two different aliases to distinguish the two roles a row can play, exactly what a within-table relationship like employee and manager needs.

---

## 2. Core Concepts

### 2.1 What a SELF JOIN is

A SELF JOIN is simply a regular join, INNER or LEFT, where both sides of the join reference the very same table, rather than two different ones.

### 2.2 Why two aliases are required

Since both sides of a SELF JOIN reference the same table, you must use table aliases, covered in an earlier module, to distinguish the two roles a row can play in that specific query.

### 2.3 A common example, employee and manager

The classic SELF JOIN example joins an employees table to itself, matching each employee manager_id against the id of another row in that same table, their actual manager.

### 2.4 SELF JOIN can be INNER or LEFT

A SELF JOIN can use INNER JOIN, excluding employees with no manager set, or LEFT JOIN, keeping every employee even if they have no manager at all, exactly the same logic covered in the earlier join topics.

### 2.5 Other common uses

Beyond hierarchical relationships, SELF JOIN is also used for finding duplicate rows, and for comparing different rows within the same table against each other directly.

| Alias | Represents |
|---|---|
| e1 | The employee row |
| e2 | The manager row, same table, different role |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, writing a SELF JOIN**
> 
> - Identify the within-table relationship, like an employee pointing to their own manager.
> - Reference the same table twice, giving each reference its own distinct alias.
> - Write the JOIN, matching the foreign key in one alias against the primary key in the other.
> - Select columns from each alias, clearly distinguishing the two roles in the result.

![The same table used twice, needing two different aliases to tell the two roles apart in the query](../images/self-join/1786042091945-787675267.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

In the classic employee and manager example, one employee row manager_id points directly to another employee row id, both existing in that exact same employees table.

![An employee row manager_id pointing to another employee row, the manager, within the same employees table](../images/self-join/1786042093514-29869176.png)

SELF JOIN commonly supports a few distinct patterns, hierarchical relationships like employee and manager, finding duplicate rows, and directly comparing different rows within the same table.

![Common SELF JOIN uses, employee to manager relationships, finding duplicate rows, and comparing rows within the same table](../images/self-join/1786042095117-388303957.png)

---

## 5. Examples

### 5.1 A simple example

SELECT e1.name, e2.name AS manager_name FROM employees e1 JOIN employees e2 ON e1.manager_id equals e2.id, showing each employee alongside their manager name.

### 5.2 A slightly bigger example

Using LEFT JOIN instead of INNER JOIN in the same query, so employees with no manager set, like a CEO, still appear in the result, with a NULL manager name.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An organizational chart feature queries the employees table with a SELF JOIN, using LEFT JOIN specifically so the most senior employee, who has no manager at all, still appears correctly at the top of the chart, rather than being silently excluded the way an INNER JOIN based SELF JOIN would have excluded them.

---

## 6. Code Implementation

A SELF JOIN showing each employee alongside their manager, using both INNER and LEFT JOIN.

```sql
CREATE TABLE employees (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    manager_id INT
);

-- INNER JOIN: excludes employees with no manager set (like a CEO).
SELECT e1.name AS employee, e2.name AS manager
FROM employees e1
JOIN employees e2 ON e1.manager_id = e2.id;

-- LEFT JOIN: keeps every employee, even one with no manager.
SELECT e1.name AS employee, e2.name AS manager
FROM employees e1
LEFT JOIN employees e2 ON e1.manager_id = e2.id;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both supporting SELF JOIN using the exact same standard join syntax.
- ORMs, sometimes offering a dedicated self referencing relationship helper for this exact pattern.
- Organizational chart and hierarchy visualization tools, commonly built on top of a SELF JOIN query like this one.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- SELF JOIN correctly expresses a genuine within-table relationship, like employee and manager.
- It reuses the exact same join concepts already covered in this module, no new syntax needed.
- It supports several genuinely useful patterns, hierarchies, duplicate detection, and row comparison.

### 8.2 Limitations

- It requires careful, clear aliasing, since both sides reference the same underlying table.
- A SELF JOIN representing a multi level hierarchy, like a manager three levels up, needs more advanced techniques covered in a later module.
- It can be genuinely confusing to read at first, until the two alias roles are clearly understood.

### 8.3 Alternatives to consider

For a genuinely deep, multi level hierarchy, like finding every manager up an entire reporting chain, a recursive CTE, covered in a later module, is the more appropriate, powerful tool.

---

## 9. Best Practices

- Always use clear, meaningful aliases in a SELF JOIN, distinguishing the two roles a row plays.
- Choose INNER or LEFT JOIN deliberately, based on whether every row should appear regardless of a self match.
- Consider a recursive CTE, covered in a later module, for genuinely deep, multi level hierarchy needs.

---

## 10. Real Company Usage

HR and organizational systems rely on SELF JOIN constantly for employee and manager relationship queries.

Social platforms sometimes use SELF JOIN patterns for finding mutual connections or friend relationships.

Data quality processes use SELF JOIN to detect duplicate or near duplicate rows within a single table.

---

## 11. Hands-on Project

Practice writing a SELF JOIN for an employee and manager relationship.

1. Create an employees table with a manager_id column referencing the same table.
2. Insert several employees, including one with no manager, like a CEO.
3. Write an INNER JOIN based SELF JOIN, and note the CEO is excluded.
4. Rewrite it using LEFT JOIN, and confirm the CEO now appears with a NULL manager.

---

## 12. Production Tips & Debugging

- If a SELF JOIN result looks confusing, double check your two aliases are being used clearly and consistently.
- Use LEFT JOIN for a SELF JOIN whenever rows with no self match, like a top level manager, should still appear.
- Consider a recursive CTE for any hierarchy need going beyond one single level.

> **Common mistake**
> 
> Using INNER JOIN for an employee to manager SELF JOIN, and being confused when the most senior employee, who genuinely has no manager, silently disappears from the result entirely.

---

## 13. Summary

A SELF JOIN joins a table to itself, using two distinct aliases to distinguish the two roles a row plays, exactly what a within-table relationship like employee and manager needs.

- It can use INNER or LEFT JOIN, following the exact same logic covered earlier in this module.
- It supports hierarchies, duplicate detection, and within-table row comparison.
- The next topic covers CROSS JOIN, a genuinely different kind of join producing every possible combination of rows.

