# Ranking Functions

*DBMS & SQL › Advanced SQL*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/ranking-functions

The previous topic covered window functions broadly. This topic focuses specifically on ranking functions, ROW_NUMBER, RANK, and DENSE_RANK, a genuinely common, specialized category of window function used for ordering and ranking rows.

These three functions look similar at first, but differ in exactly one important way, how they each handle ties, and understanding that difference clearly is genuinely important.

![The three ranking functions, ROW_NUMBER always unique, RANK with gaps after ties, DENSE_RANK with no gaps after ties](../images/ranking-functions/1786042492297-991242867.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A sales team wanted to rank salespeople by total revenue, and two salespeople happened to have the exact same revenue, genuinely tied for second place. Using RANK, the result showed 1, 2, 2, 4, skipping rank 3 entirely, since two people shared rank 2. Using DENSE_RANK instead showed 1, 2, 2, 3, with no gap, since it counts distinct rank values rather than row positions. Choosing the right one mattered for how the team actually wanted ties to be presented and interpreted.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Ranking data that contains ties needs a clear, deliberate decision about how those ties should actually be represented, since different, reasonable interpretations exist and genuinely produce different results.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> ROW_NUMBER, RANK, and DENSE_RANK each handle ties differently, and choosing the right one deliberately, based on how you actually want ties represented, produces a genuinely correct, meaningful ranking.

---

## 2. Core Concepts

### 2.1 ROW_NUMBER

ROW_NUMBER assigns a unique, sequential number to every row, 1, 2, 3, 4, with no ties at all, even genuinely equal values get different, arbitrary numbers.

### 2.2 RANK

RANK assigns the same rank to tied rows, but leaves a gap afterward, matching how many rows shared that tied rank, like 1, 2, 2, 4.

### 2.3 DENSE_RANK

DENSE_RANK also assigns the same rank to tied rows, but leaves no gap afterward, counting only distinct rank values, like 1, 2, 2, 3.

### 2.4 Choosing the right one

Use ROW_NUMBER when you need a guaranteed unique number per row, RANK when gaps after ties make sense for your use case, and DENSE_RANK when a continuous, gap free ranking makes more sense.

### 2.5 Ranking functions are window functions

All three ranking functions use the exact same OVER, PARTITION BY, and ORDER BY structure covered in the previous topic, they are simply a specialized category of window function.

| Rank Position | ROW_NUMBER | RANK | DENSE_RANK |
|---|---|---|---|
| 1st | 1 | 1 | 1 |
| 2nd (tied) | 2 | 2 | 2 |
| 2nd (tied) | 3 | 2 | 2 |
| Next | 4 | 4 | 3 |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, choosing and using a ranking function**
> 
> - Decide how ties should genuinely be represented, unique numbers, gaps after ties, or no gaps.
> - Choose ROW_NUMBER, RANK, or DENSE_RANK accordingly.
> - Add OVER, with ORDER BY defining the ranking order.
> - Add PARTITION BY if the ranking should reset per group, like per department.

![Two rows tied for second place, showing how RANK, DENSE_RANK, and ROW_NUMBER each handle that same tie differently](../images/ranking-functions/1786042494211-995286272.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Combined with PARTITION BY, a ranking function resets fresh for each distinct group, like ranking employees separately within each individual department.

![RANK OVER PARTITION BY department, with the ranking resetting fresh for each individual department](../images/ranking-functions/1786042495796-115949883.png)

A genuinely common, practical pattern combines a ranking function with a CTE, covered in an earlier topic, to find the top N results within each group.

![RANK calculated per department, then filtered with WHERE rank less than or equal to 3 using a CTE, finding the top 3 earners per department](../images/ranking-functions/1786042497532-441653081.png)

---

## 5. Examples

### 5.1 A simple example

SELECT name, salary, RANK OVER ordered by salary descending, ranking every employee by salary, highest first.

### 5.2 A slightly bigger example

SELECT name, department, salary, RANK OVER PARTITION BY department ordered by salary descending, ranking employees separately within each department.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A sales leaderboard feature calculates DENSE_RANK OVER ordered by revenue descending, specifically choosing DENSE_RANK over RANK so tied salespeople display consecutive rank numbers without a confusing gap, exactly the presentation choice the product team decided was clearest for salespeople viewing their own standing.

---

## 6. Code Implementation

All three ranking functions compared directly, and a top N per group pattern using a CTE.

```sql
-- Comparing all three ranking functions on the same data.
SELECT name, salary,
       ROW_NUMBER() OVER (ORDER BY salary DESC) AS row_num,
       RANK() OVER (ORDER BY salary DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY salary DESC) AS dense_rnk
FROM employees;
```

```sql
-- Top 3 earners per department, using RANK inside a CTE.
WITH ranked_employees AS (
    SELECT name, department, salary,
           RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS dept_rank
    FROM employees
)
SELECT name, department, salary
FROM ranked_employees
WHERE dept_rank <= 3;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL (recent versions), both fully supporting ROW_NUMBER, RANK, and DENSE_RANK.
- CTEs, covered in an earlier topic, commonly paired with ranking functions for top N per group queries.
- Leaderboard and ranking features across many real applications, built directly on these three functions.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Ranking functions solve genuinely common needs, leaderboards, top N per group, directly in SQL.
- Choosing between the three gives precise, deliberate control over exactly how ties are represented.
- They combine naturally with PARTITION BY for per group ranking.

### 8.2 Limitations

- Like other window functions, they cannot be used directly in WHERE, needing a CTE or subquery wrapper instead.
- Choosing the wrong one for your actual tie handling need can produce a subtly misleading ranking.
- They add real computational cost on a very large, unindexed dataset.

### 8.3 Alternatives to consider

If ties genuinely never occur in your specific data, all three functions behave identically, and the choice between them becomes less important.

---

## 9. Best Practices

- Choose ROW_NUMBER, RANK, or DENSE_RANK deliberately, based on how you genuinely want ties represented.
- Use PARTITION BY for any ranking that should reset per group, like per department or per category.
- Combine a ranking function with a CTE for a clean, readable top N per group pattern.

---

## 10. Real Company Usage

Sales leaderboards and gamified features rely heavily on RANK or DENSE_RANK for tie handling.

E-commerce platforms use ROW_NUMBER combined with a CTE for pagination and top N per category listings.

HR analytics use RANK within PARTITION BY department for salary and performance comparisons.

---

## 11. Hands-on Project

Practice using and comparing all three ranking functions.

1. Create an employees table with salary and department columns, including at least one genuine tie in salary.
2. Write a query comparing ROW_NUMBER, RANK, and DENSE_RANK on the same data.
3. Add PARTITION BY department, and observe the ranking reset for each department.
4. Use a CTE to find the top 3 earners within each department.

---

## 12. Production Tips & Debugging

- If a ranking result looks confusing around tied values, double check which of the three functions is actually being used.
- Use PARTITION BY carefully, confirming it matches the actual grouping your ranking genuinely needs.
- Wrap a ranking function in a CTE whenever you need to filter on the calculated rank itself.

> **Common mistake**
> 
> Using RANK when DENSE_RANK was actually the better fit, producing a ranking with unexpected gaps after ties that confuses users viewing a leaderboard or report, when a continuous, gap free ranking was what was genuinely intended.

---

## 13. Summary

ROW_NUMBER, RANK, and DENSE_RANK each assign a rank to rows, differing specifically in how they handle ties, unique numbers, gaps after ties, or no gaps at all.

- Choosing the right one deliberately depends on how you genuinely want ties represented in your specific use case.
- Combined with a CTE, they solve the common, practical top N per group pattern cleanly.
- The next topic covers CASE statements, adding conditional logic directly inside a SQL query.

