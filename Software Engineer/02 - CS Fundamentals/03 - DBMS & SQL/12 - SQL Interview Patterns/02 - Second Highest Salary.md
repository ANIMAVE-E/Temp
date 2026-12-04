# Second Highest Salary

*DBMS & SQL › SQL Interview Patterns*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/second-highest-salary

The previous topic covered Top-N problems broadly. This topic covers arguably the single most famous SQL interview question of all, finding the second highest salary, a genuinely deceptive question that trips up even experienced developers when ties are involved.

This topic covers three different, correct approaches, and explains exactly why a naive, seemingly obvious solution genuinely fails when duplicate values exist.

![Every salary being narrowed down to the second highest, distinct value, one specific, correct answer](../images/second-highest-salary/1786043061782-969483834.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A candidate confidently wrote SELECT salary FROM employees ORDER BY salary DESC LIMIT 1 OFFSET 1, and it worked correctly on the interviewer sample data. The interviewer then added a second employee with the exact same highest salary as the first, and asked the candidate to run the query again. It returned the same highest salary a second time, not the genuinely second highest distinct value, revealing the exact trap this classic question is specifically designed to test for.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A naive approach using LIMIT and OFFSET alone, without DISTINCT, silently gives the wrong answer whenever the highest value happens to be tied across more than one row, a genuinely easy trap to fall into.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding why the naive approach fails with ties, and knowing several correct, reliable ways to find the second highest distinct value, is exactly what this classic interview question is testing for.

---

## 2. Core Concepts

### 2.1 The naive, incorrect approach

SELECT salary FROM employees ORDER BY salary DESC LIMIT 1 OFFSET 1 looks correct, but fails whenever two or more employees share the exact same highest salary, since OFFSET counts rows, not distinct values.

### 2.2 Fixing it with DISTINCT

Adding DISTINCT before ORDER BY and LIMIT OFFSET, SELECT DISTINCT salary, fixes the problem directly, since it now counts distinct salary values, not raw rows.

### 2.3 The subquery approach

SELECT MAX salary FROM employees WHERE salary less than the result of SELECT MAX salary FROM employees finds the second highest by explicitly excluding the actual highest value first, then finding the new maximum.

### 2.4 The DENSE_RANK approach

Using DENSE_RANK OVER ordered by salary descending, wrapped in a CTE and filtered to WHERE rank equals 2, correctly handles ties, since DENSE_RANK, covered in the ranking functions topic, treats tied values as sharing the same rank.

### 2.5 Generalizing to Nth highest

The DENSE_RANK approach generalizes directly and cleanly to any Nth highest value, simply by changing the filter from rank equals 2 to rank equals N.

| Approach | Handles Ties Correctly |
|---|---|
| LIMIT 1 OFFSET 1, no DISTINCT | No, a classic, genuine trap |
| DISTINCT plus LIMIT OFFSET | Yes |
| Subquery, salary less than MAX | Yes |
| DENSE_RANK, filtered to rank 2 | Yes, and generalizes cleanly to Nth highest |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, solving second highest salary correctly**
> 
> - Recognize that ties in the data are the actual trap this question is testing for.
> - Choose DISTINCT with LIMIT OFFSET, a subquery, or DENSE_RANK, each a genuinely correct approach.
> - Test your query specifically against data containing a tie for the highest value.
> - Confirm it returns the correct, second highest distinct value, not a repeat of the highest.

![LIMIT 1 OFFSET 1 without DISTINCT, with two employees tied for highest, wrongly returning the highest salary again](../images/second-highest-salary/1786043063877-467610107.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Three genuinely correct approaches solve this problem, DISTINCT combined with LIMIT and OFFSET, a subquery finding a value less than the maximum, or DENSE_RANK filtered to rank 2.

![Three correct approaches, DISTINCT with LIMIT OFFSET, a subquery comparing against MAX, and DENSE_RANK filtered to rank 2](../images/second-highest-salary/1786043065545-100503991.png)

The DENSE_RANK approach generalizes cleanly beyond just the second highest, to any Nth highest value, simply by adjusting the rank filter.

![The second highest approach generalizing directly to Nth highest, using DENSE_RANK filtered to that specific rank](../images/second-highest-salary/1786043067133-632410862.png)

---

## 5. Examples

### 5.1 A simple example

With salaries 90000, 90000, 85000, the correct second highest is 85000, not 90000 again.

### 5.2 A slightly bigger example

Using DENSE_RANK to find the third highest salary, simply by changing the filter to WHERE rank equals 3.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A compensation analysis tool calculating salary percentile bands specifically uses the DENSE_RANK approach, rather than LIMIT and OFFSET, precisely because real employee salary data genuinely does contain ties, and the tool needs to correctly identify distinct salary tiers rather than accidentally treating two employees with the same salary as two separate, different tiers.

---

## 6. Code Implementation

All three correct approaches to finding the second highest salary, plus the naive, broken one for comparison.

```sql
-- BROKEN: fails if there's a tie for the highest salary.
SELECT DISTINCT salary FROM employees
ORDER BY salary DESC
LIMIT 1 OFFSET 1;
-- Note: DISTINCT here fixes the naive version above.

-- Subquery approach: correct, and handles ties correctly.
SELECT MAX(salary) AS second_highest
FROM employees
WHERE salary < (SELECT MAX(salary) FROM employees);

-- DENSE_RANK approach: correct, and generalizes to Nth highest.
WITH ranked AS (
    SELECT salary, DENSE_RANK() OVER (ORDER BY salary DESC) AS rnk
    FROM employees
)
SELECT DISTINCT salary FROM ranked WHERE rnk = 2;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL (recent versions), both supporting every approach covered in this topic.
- Practice platforms with SQL interview question sets, almost universally featuring this exact classic question.
- DENSE_RANK, covered in the ranking functions topic, the most flexible, generalizable approach here.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Understanding this pattern deeply prepares you for one of the most frequently asked SQL interview questions.
- The DENSE_RANK approach generalizes cleanly to any Nth highest value need.
- Testing explicitly against tied data catches this exact, common trap before it causes a real, silent bug.

### 8.2 Limitations

- The subquery approach can become awkward for genuinely finding the Nth highest, beyond just the second.
- DISTINCT with LIMIT OFFSET does not generalize as cleanly to Nth highest as DENSE_RANK does.
- None of these approaches fixes a fundamentally different, separate mistake, like forgetting NULL handling in the salary column.

### 8.3 Alternatives to consider

For genuinely finding just the second highest, and never any higher N, the simpler subquery approach can be perfectly sufficient without needing the added structure of DENSE_RANK.

---

## 9. Best Practices

- Always test a second highest or Nth highest query against data containing a genuine tie for the highest value.
- Prefer DENSE_RANK if you might need to generalize to Nth highest later.
- Use DISTINCT whenever using LIMIT and OFFSET for this kind of ranking based question.

---

## 10. Real Company Usage

This exact question, or a close variant of it, is genuinely one of the most commonly asked SQL interview questions across companies of every size.

Compensation and analytics tools handling real salary data specifically account for ties using DENSE_RANK or similar techniques.

Interviewers commonly follow up by asking for the Nth highest, specifically testing whether a candidate approach actually generalizes.

---

## 11. Hands-on Project

Practice solving second highest salary, including the tie trap.

1. Create an employees table and insert salaries with two employees genuinely tied for the highest.
2. Try the naive LIMIT 1 OFFSET 1 approach without DISTINCT, and observe it fail.
3. Fix it using DISTINCT, and separately using the subquery approach.
4. Solve it a third way using DENSE_RANK, and then extend it to find the third highest salary too.

---

## 12. Production Tips & Debugging

- Always test any Nth highest query against data containing a genuine tie, before trusting it in production.
- Prefer DENSE_RANK for any ranking logic that might need to generalize to a different N later.
- Be ready to explain why the naive LIMIT OFFSET approach fails, it is a genuinely common interview follow up.

> **Common mistake**
> 
> Writing SELECT salary FROM employees ORDER BY salary DESC LIMIT 1 OFFSET 1 without DISTINCT, and having it work correctly on sample data with no ties, only to silently return the wrong answer once real data with a genuine tie for the highest salary appears.

---

## 13. Summary

Finding the second highest salary correctly requires accounting for ties, using DISTINCT, a subquery, or DENSE_RANK, since a naive LIMIT and OFFSET approach alone silently fails whenever the highest value is duplicated.

- The DENSE_RANK approach generalizes cleanly to any Nth highest value.
- Always test this kind of query against data containing a genuine tie for the highest value.
- The next topic covers consecutive records, a genuinely different but related classic SQL interview pattern.

