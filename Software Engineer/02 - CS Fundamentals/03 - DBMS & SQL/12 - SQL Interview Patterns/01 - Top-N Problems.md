# Top-N Problems

*DBMS & SQL › SQL Interview Patterns*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/top-n-problems

This final module of the course pulls together everything covered so far into the actual interview patterns you are most likely to face, starting with Top-N problems, finding the highest or lowest N rows, either overall or within each group.

Top-N problems come up constantly in real interviews, and they combine ORDER BY, LIMIT, and ranking functions, all covered in earlier modules, into one of the most practical, frequently tested SQL patterns.

![Every row narrowed down by a Top-N pattern to just the top N results, based on some chosen measure](../images/top-n-problems/1786043000768-264995336.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A candidate was asked to find the top 3 highest paid employees overall, and answered correctly and quickly using ORDER BY salary DESC LIMIT 3. The interviewer then asked a follow up, find the top 3 highest paid employees within each department, a genuinely different, harder question. Simple LIMIT alone could not answer this, since it does not reset per group. Recognizing this needed RANK combined with PARTITION BY, wrapped in a CTE, and filtering on rank, solved the actual, harder question correctly.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A simple LIMIT gives you the overall top N rows, but many real questions genuinely need the top N within each separate group, a harder problem that LIMIT alone cannot solve.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Recognizing the difference between a simple, overall Top-N question and a per group Top-N question, and knowing the right tool for each, is one of the most practically useful SQL interview skills.

---

## 2. Core Concepts

### 2.1 Simple Top-N

A simple Top-N question, like the top 5 highest paid employees overall, is solved directly with ORDER BY and LIMIT, covered in the SQL Fundamentals module.

### 2.2 Top-N per group

A Top-N per group question, like the top 3 highest paid employees in each department, needs a ranking function, RANK or DENSE_RANK, combined with PARTITION BY, covered in the Advanced SQL module.

### 2.3 The RANK plus CTE pattern

Since a ranking function cannot be filtered directly in WHERE, due to SQL execution order covered in an earlier module, the standard pattern wraps the ranking calculation in a CTE, then filters on the calculated rank in the outer query.

### 2.4 Bottom-N, the reverse pattern

A Bottom-N question, like the 3 lowest performing products, uses the exact same techniques, simply reversing the ORDER BY direction.

### 2.5 Choosing ROW_NUMBER, RANK, or DENSE_RANK

As covered in the ranking functions topic, choose based on how ties should be handled, ROW_NUMBER for a strict N even with ties, RANK or DENSE_RANK if ties should be genuinely included together.

| Question Pattern | Right Tool |
|---|---|
| Top N overall | ORDER BY plus LIMIT |
| Top N per group | RANK or DENSE_RANK, PARTITION BY, filtered in a CTE |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, solving a Top-N per group problem**
> 
> - Recognize the question needs a top N within each separate group, not just overall.
> - Write a CTE calculating RANK, or DENSE_RANK, using PARTITION BY the group column, ordered by the measure column.
> - In the main query, select from that CTE, filtering with WHERE rank less than or equal to N.
> - Choose ROW_NUMBER, RANK, or DENSE_RANK deliberately, based on how ties should be handled.

![A simple Top-N solved with ORDER BY and LIMIT, a Top-N per group solved with RANK, PARTITION BY, and a filter](../images/top-n-problems/1786043002677-564747393.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The standard Top-N per group pattern calculates RANK with PARTITION BY inside a CTE, then filters on that calculated rank value in the outer, main query.

![RANK calculated with PARTITION BY department wrapped in a CTE, then filtered afterward with WHERE rank less than or equal to N](../images/top-n-problems/1786043004301-404000247.png)

Top-N problems generally fall into a few common variants, top N overall, top N per group, and bottom N, which simply reverses the sort direction.

![The common Top-N variants, top N overall, top N per group, and bottom N using reversed order](../images/top-n-problems/1786043005933-20144456.png)

---

## 5. Examples

### 5.1 A simple example

SELECT star FROM employees ORDER BY salary DESC LIMIT 5, the top 5 highest paid employees overall.

### 5.2 A slightly bigger example

Using a CTE with RANK OVER PARTITION BY department ordered by salary descending, then filtering WHERE rank less than or equal to 3, the top 3 earners in each department.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A sales platform dashboard showing the top 5 performing products within each store location uses exactly this RANK plus PARTITION BY plus CTE pattern, giving every single store manager a correctly scoped, per store top 5 list, rather than one single, overall top 5 list that would unfairly favor only the largest, highest volume stores.

---

## 6. Code Implementation

Simple Top-N, and Top-N per group, side by side.

```sql
-- Simple Top-N: top 5 highest paid employees overall.
SELECT name, salary FROM employees
ORDER BY salary DESC
LIMIT 5;

-- Top-N per group: top 3 highest paid employees, per department.
WITH ranked AS (
    SELECT name, department, salary,
           RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS rnk
    FROM employees
)
SELECT name, department, salary
FROM ranked
WHERE rnk <= 3;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL (recent versions), both supporting the ranking functions and CTEs this pattern depends on.
- Whiteboard or a simple text editor, most Top-N interview questions are answered by writing SQL directly.
- Practice platforms with SQL interview question sets, often featuring this exact Top-N pattern repeatedly.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- This pattern directly reuses ORDER BY, LIMIT, ranking functions, and CTEs, all covered earlier in this course.
- It cleanly handles both the simple, overall case and the harder, per group case.
- It is one of the most frequently tested, genuinely practical SQL interview patterns.

### 8.2 Limitations

- The per group pattern is noticeably more complex than the simple, overall LIMIT approach.
- Choosing the wrong ranking function for tie handling can produce a subtly incorrect result.
- On a very large table, a ranking function based approach needs a properly indexed PARTITION BY and ORDER BY column.

### 8.3 Alternatives to consider

For a genuinely simple, overall Top-N with no grouping involved, plain ORDER BY and LIMIT alone, covered in the SQL Fundamentals module, is simpler and sufficient.

---

## 9. Best Practices

- Recognize immediately whether a question needs a simple, overall Top-N, or a per group Top-N.
- Default to RANK or DENSE_RANK, wrapped in a CTE, for any per group Top-N question.
- Choose the specific ranking function deliberately, based on how ties should genuinely be handled.

---

## 10. Real Company Usage

Sales dashboards use per store or per region Top-N patterns constantly for performance reporting.

E-commerce platforms use Top-N per category for best selling product listings.

This exact pattern, RANK, PARTITION BY, and a CTE, is one of the most commonly asked SQL interview questions at companies of all sizes.

---

## 11. Hands-on Project

Practice solving both a simple and a per group Top-N problem.

1. Create an employees table with salary and department columns, and insert sample rows across a few departments.
2. Write a query finding the top 3 highest paid employees overall.
3. Write a query finding the top 2 highest paid employees within each department, using RANK and a CTE.
4. Confirm the per group result correctly resets for each department.

---

## 12. Production Tips & Debugging

- If a Top-N per group query returns unexpected results, double check the PARTITION BY column matches your actual, intended grouping.
- Choose RANK versus DENSE_RANK deliberately, based on whether gaps after ties should appear.
- Index the PARTITION BY and ORDER BY columns for genuinely large tables, to keep this pattern performing well.

> **Common mistake**
> 
> Using ORDER BY and LIMIT alone for a question that actually needed a per group Top-N, returning the overall top N rows instead, which unfairly excludes strong results from smaller or less represented groups entirely.

---

## 13. Summary

A simple Top-N question uses ORDER BY and LIMIT directly, while a Top-N per group question needs a ranking function combined with PARTITION BY, wrapped in a CTE and filtered afterward.

- Recognizing which variant a question is actually asking for is the key first step.
- This pattern directly reuses concepts from the SQL Fundamentals and Advanced SQL modules.
- The next topic covers a specific, extremely common variant of this pattern, finding the second highest salary.

