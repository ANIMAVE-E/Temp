# Common Interview Problems

*DBMS & SQL › SQL Filtering & Aggregation*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-aggregation-interview

This module has covered GROUP BY, HAVING, the five core aggregate functions, the COUNT versus COUNT star distinction, and NULL handling. This final topic pulls it all together into the common mistakes and interview problems that come up around SQL aggregation specifically.

Most aggregation related interview struggles trace back to one of a small handful of genuinely common misunderstandings, and this topic walks through each one clearly.

![The common aggregation interview problems, GROUP BY versus HAVING confusion, COUNT mistakes, and NULL handling mistakes](../images/sql-aggregation-interview/1786041780227-514148743.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A candidate was asked to find customers who had placed more than five orders, and started by writing WHERE COUNT star greater than 5, immediately hitting an error. Recognizing the mistake quickly, connecting it back to the fact that WHERE runs before grouping and aggregation, and switching to HAVING instead, is exactly the kind of quick, confident recovery that leaves a genuinely strong impression, much more so than getting it right on the very first try without understanding why.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Aggregation related SQL mistakes are extremely common, even among genuinely experienced developers, since the WHERE versus HAVING distinction and NULL behavior are both easy to get wrong under real interview pressure.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Knowing the handful of most common aggregation mistakes ahead of time, and how to recognize and fix each one quickly, builds real, practical confidence for both interviews and everyday SQL work.

---

## 2. Core Concepts

### 2.1 The WHERE versus HAVING mistake

The single most common aggregation mistake is trying to use WHERE to filter on an aggregate result, forgetting WHERE runs before grouping, covered in depth in the HAVING topic earlier in this module.

### 2.2 The COUNT star versus COUNT column mistake

A close second common mistake is using COUNT star when COUNT of a specific column was actually needed, or vice versa, covered in depth in an earlier topic in this module.

### 2.3 The NULL in aggregates mistake

Forgetting that aggregate functions skip NULL values, and that AVG specifically divides by the count of non NULL values, not the total row count, is another genuinely common source of confusion.

### 2.4 The missing GROUP BY column mistake

Trying to SELECT a raw column that is neither in GROUP BY nor wrapped in an aggregate function is a frequent, immediate error, covered in the GROUP BY topic earlier in this module.

### 2.5 Top N per group, a genuinely harder pattern

Finding the top result within each group, like the highest order per customer, often cannot be solved with simple aggregation alone, and typically needs window functions, covered in a later module of this course.

| Common Mistake | The Fix |
|---|---|
| Filtering an aggregate with WHERE | Use HAVING instead |
| Wrong COUNT variant used | Match COUNT star or COUNT column to the actual question |
| Forgetting NULLs are skipped | Account for this in AVG and similar calculations |
| Raw column missing from GROUP BY | Add it to GROUP BY or wrap it in an aggregate |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, debugging a wrong aggregation result**
> 
> - Check whether a filter on an aggregate result was mistakenly placed in WHERE instead of HAVING.
> - Check whether COUNT star or COUNT of a column was the actually correct choice for the real question being asked.
> - Check whether NULL values are being skipped in a way that affects the specific result.
> - Check that every SELECT column is either in GROUP BY or wrapped in an aggregate function.

![A checklist for debugging a wrong aggregate result, NULL handling, WHERE versus HAVING placement, and the GROUP BY column list](../images/sql-aggregation-interview/1786041787644-294907413.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A genuinely harder, common interview pattern, finding the top result within each group, like the single highest order per customer, usually needs more than simple aggregation alone.

![Finding the top order per customer often needing more than aggregation alone, typically window functions, covered in a later module](../images/sql-aggregation-interview/1786041782442-14454835.png)

A related, extremely common interview question, finding the second highest salary, sits right at this same boundary between aggregation and more advanced techniques.

![Finding the second highest salary, a classic aggregation-adjacent interview question covered in full depth in a later module](../images/sql-aggregation-interview/1786041785744-901034761.png)

---

## 5. Examples

### 5.1 A simple example

Fixing WHERE SUM total greater than 1000 by moving that condition into HAVING instead, after GROUP BY.

### 5.2 A slightly bigger example

Fixing an unexpectedly low AVG result by checking whether some rows had a NULL value skipped from the calculation entirely.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A candidate asked to find categories with an average product price above a certain amount correctly wrote SELECT category, AVG price FROM products GROUP BY category HAVING AVG price greater than 500, demonstrating in one clean query fluency with GROUP BY, an aggregate function, and HAVING together, exactly the combination this module has built up step by step.

---

## 6. Code Implementation

A quick reference showing common mistakes fixed correctly, useful to review before an interview.

```sql
-- WRONG: WHERE cannot filter on an aggregate result.
-- SELECT customer_id, COUNT(*) FROM orders
-- WHERE COUNT(*) > 5 GROUP BY customer_id;

-- RIGHT: use HAVING instead, after grouping.
SELECT customer_id, COUNT(*) AS order_count
FROM orders
GROUP BY customer_id
HAVING COUNT(*) > 5;

-- RIGHT: correctly choosing COUNT(column) to count only non NULL phones.
SELECT COUNT(phone) AS customers_with_phone FROM customers;

-- RIGHT: every SELECT column either grouped or aggregated.
SELECT category, AVG(price) AS avg_price
FROM products
GROUP BY category
HAVING AVG(price) > 500;
```

---

## 7. Libraries & Ecosystem

- Whiteboard or a simple text editor, most aggregation interview questions are answered by writing SQL directly.
- A handful of ready, memorized examples covering GROUP BY, HAVING, and each aggregate function.
- Mock interview practice, specifically rehearsing these exact common mistakes out loud, builds real fluency fast.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Knowing these common mistakes ahead of time lets you catch and fix them quickly, rather than getting stuck.
- Recovering confidently from a mistake often leaves a stronger impression than avoiding it entirely by luck.
- These same concepts genuinely help in real, everyday SQL work, not just interviews.

### 8.2 Limitations

- Some genuinely harder aggregation questions, like top N per group, need techniques beyond this module, covered later in this course.
- Interview questions can combine aggregation with joins, covered in the next module, adding real additional complexity.
- Practicing memorized fixes without understanding the underlying reasoning can fall apart on a genuinely novel question.

### 8.3 Alternatives to consider

For questions specifically about ranking or top N per group, be ready to mention window functions as the more appropriate tool, even before that module is covered in full depth later in this course.

---

## 9. Best Practices

- Double check WHERE versus HAVING placement every time an aggregate condition is involved.
- Confirm you are using the correct COUNT variant for the actual question being asked.
- Account for NULL handling explicitly whenever it could affect an aggregate result.

---

## 10. Real Company Usage

SQL interviews at most companies include at least one aggregation focused question, often combined with a real, business flavored scenario.

Interviewers commonly present a deliberately tricky NULL or WHERE versus HAVING scenario, specifically testing for these exact common mistakes.

Strong candidates are usually the ones who catch and explain their own mistake quickly, not just the ones who never make one.

---

## 11. Hands-on Project

Practice catching and fixing each common aggregation mistake.

1. Write a deliberately broken query using WHERE to filter an aggregate result, then fix it using HAVING.
2. Write a query using the wrong COUNT variant for a given question, then correct it.
3. Write a query with an AVG calculation involving NULL values, and explain the actual result out loud.
4. Write a query missing a required GROUP BY column, then fix the error.

---

## 12. Production Tips & Debugging

- When a report shows an unexpected number, walk through this module checklist, WHERE versus HAVING, COUNT variant, and NULL handling, in order.
- Practice writing GROUP BY and HAVING queries from scratch regularly, not just reading about them.
- Keep a short, personal list of aggregation mistakes you have made before, and review it before interviews.

> **Common mistake**
> 
> Memorizing the correct syntax for GROUP BY and HAVING without genuinely understanding why WHERE cannot filter an aggregate, leading to the same mistake resurfacing under pressure on a slightly different, unfamiliar question.

---

## 13. Summary

This topic pulled together the most common SQL aggregation mistakes, WHERE versus HAVING confusion, COUNT variant mistakes, and NULL handling errors, along with how to recognize and fix each one quickly.

- Recovering confidently from a mistake is often more impressive than never making one at all.
- Genuinely harder patterns, like top N per group, need window functions, covered in a later module.
- This closes out the SQL Filtering and Aggregation module. The next module covers SQL joins, starting with INNER JOIN.

