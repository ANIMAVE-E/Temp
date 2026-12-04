# Running Totals

*DBMS & SQL › SQL Interview Patterns*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/running-totals

The previous topic covered detecting consecutive runs. This topic covers running totals, a genuinely common, practical pattern, showing a cumulative sum alongside every individual row, building directly on the window functions module covered earlier in this course.

Running totals appear constantly in real financial and analytics reporting, and the pattern generalizes cleanly to moving averages and other cumulative calculations too.

![A running total, row 1 starting at 100, row 2 adding 150 to reach 250, row 3 adding 200 to reach 450](../images/running-totals/1786043187879-962373251.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A candidate was asked to show every individual transaction alongside a cumulative running balance, both the transaction itself and the total spent so far, together in the same row. A plain SUM with GROUP BY would have collapsed every row into just one total, losing the individual transaction detail entirely, exactly the opposite of what was needed. Using SUM total OVER, ordered by date, kept every individual row while still calculating the cumulative sum correctly, exactly what a running total genuinely requires.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A cumulative, running total genuinely needs both the individual row detail and a calculation across every prior row combined, something a plain GROUP BY aggregate cannot express, since it collapses rows into one summary.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A window function, SUM combined with OVER and ORDER BY, calculates a genuine running total, showing the cumulative sum at each row while keeping every individual row fully intact.

---

## 2. Core Concepts

### 2.1 The basic running total pattern

SUM column OVER, with ORDER BY inside the parentheses, calculates a cumulative sum, adding up every row from the very first up through the current one, in that specified order.

### 2.2 Why ORDER BY inside OVER matters

The ORDER BY inside OVER genuinely determines the running order, without it, or with the wrong column, the cumulative calculation would not represent a meaningful, real running total at all.

### 2.3 Resetting per group with PARTITION BY

Adding PARTITION BY inside OVER, alongside ORDER BY, resets the running total fresh for each group, like calculating a separate running total per individual customer.

### 2.4 Running totals versus moving averages

A running total sums every prior row without limit, while a moving average calculates an average over just a fixed, limited window of the most recent prior rows, both genuinely built using the same underlying window function mechanism.

### 2.5 Generalizing beyond SUM

This exact same OVER and ORDER BY pattern works with other aggregate functions too, AVG for a running average, MAX for a running maximum seen so far, and more.

| Pattern | Calculates |
|---|---|
| SUM OVER, ordered by date | A running, cumulative total |
| SUM OVER, PARTITION BY customer, ordered by date | A running total, reset fresh per customer |
| AVG OVER a limited window frame | A moving average |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, writing a running total query**
> 
> - Identify the column to sum cumulatively, and the column that defines the running order, like a date.
> - Write SUM of that column, followed by OVER.
> - Add ORDER BY inside OVER, using the column that defines the running order.
> - Add PARTITION BY inside OVER if the running total should reset fresh per group, like per customer.

![SUM total OVER, ordered by date, showing each row the cumulative sum up to that specific point](../images/running-totals/1786043190059-807822464.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Adding PARTITION BY alongside ORDER BY inside OVER resets the running total calculation fresh for each individual customer, rather than accumulating across every customer combined together.

![SUM total OVER PARTITION BY customer_id, ordered by date, with the running total resetting fresh for each individual customer](../images/running-totals/1786043191840-982165547.png)

A running total sums every single prior row without limit, while a moving average calculates over only a fixed, limited window of the most recent prior rows, a related but genuinely different variant.

![A running total summing every prior row, a moving average calculating over only the last N prior rows instead](../images/running-totals/1786043193598-772861950.png)

---

## 5. Examples

### 5.1 A simple example

SELECT order_date, total, SUM total OVER ordered by order_date AS running_total FROM orders, an overall running total.

### 5.2 A slightly bigger example

Adding PARTITION BY customer_id to the same query, calculating a separate running total for each individual customer.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A personal finance app shows every individual transaction alongside a running account balance, calculated using SUM amount OVER, partitioned by account id and ordered by transaction date, giving users both the specific transaction detail and the exact balance at every point in their transaction history, together in a single, unified view.

---

## 6. Code Implementation

A running total, and a per customer running total, together.

```sql
-- Overall running total, ordered by date.
SELECT order_date, total,
       SUM(total) OVER (ORDER BY order_date) AS running_total
FROM orders;

-- Running total per customer, resetting fresh for each one.
SELECT customer_id, order_date, total,
       SUM(total) OVER (PARTITION BY customer_id ORDER BY order_date) AS customer_running_total
FROM orders;

-- A 3-row moving average, using an explicit window frame.
SELECT order_date, total,
       AVG(total) OVER (ORDER BY order_date ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS moving_avg
FROM orders;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL (recent versions), both fully supporting this exact window function pattern.
- Financial and analytics reporting tools, relying heavily on running totals for period over period views.
- Practice platforms with SQL interview question sets, frequently featuring running total questions.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A running total shows both individual row detail and a cumulative calculation together, in one clean query.
- PARTITION BY lets the calculation reset per group cleanly, without needing separate queries.
- The same pattern generalizes naturally to moving averages and other cumulative calculations.

### 8.2 Limitations

- A running total over a genuinely huge table can be computationally expensive without careful indexing.
- Getting ORDER BY wrong inside OVER produces a running total that does not represent a meaningful, real sequence.
- Like other window functions, it cannot be filtered directly in WHERE, needing a CTE or subquery wrapper.

### 8.3 Alternatives to consider

If you only need one final, overall total, without the cumulative, row by row detail, a plain SUM with GROUP BY is simpler and more direct than a running total window function.

---

## 9. Best Practices

- Always order by the column that genuinely defines the running sequence, like a date or timestamp.
- Use PARTITION BY whenever the running total should reset per group, like per customer or per account.
- Index the ORDER BY and PARTITION BY columns for a running total calculated over a genuinely large table.

---

## 10. Real Company Usage

Financial and banking apps rely on running totals constantly for account balance history views.

Sales dashboards use running totals to show cumulative revenue progress toward a period goal.

This pattern is one of the most commonly asked window function interview questions across companies of all sizes.

---

## 11. Hands-on Project

Practice writing running total queries, overall and per group.

1. Create an orders table with customer_id, order_date, and total columns, and insert sample rows across a few customers and dates.
2. Write a query calculating an overall running total, ordered by date.
3. Add PARTITION BY customer_id, and confirm the running total resets fresh for each customer.
4. Write a 3-row moving average query using an explicit window frame.

---

## 12. Production Tips & Debugging

- If a running total looks wrong, double check the ORDER BY column inside OVER genuinely matches the intended sequence.
- Use PARTITION BY deliberately, confirming it matches the actual grouping your running total genuinely needs.
- Index the columns used in ORDER BY and PARTITION BY for a running total calculated over a genuinely large table.

> **Common mistake**
> 
> Forgetting ORDER BY inside OVER entirely, or using the wrong column, producing a cumulative sum in an arbitrary, meaningless order rather than a genuine, correct running total following the actual, intended sequence.

---

## 13. Summary

A running total, built using SUM combined with OVER and ORDER BY, shows a cumulative sum at every row while keeping every individual row fully intact, a genuinely common, practical window function pattern.

- PARTITION BY resets the running total fresh for each individual group.
- The same pattern generalizes naturally to moving averages and other cumulative calculations.
- The next topic covers gaps and islands, a related but genuinely distinct pattern for finding missing or grouped sequences.

