# Customers above Average Spend

*SQL Lab › Subqueries* · Difficulty: **Medium** · Full Access · Problem #106

Source: https://algorithmxlr8.io/solve-sql/customers-above-average-spend

## Task

The `Orders` table stores the amount of each order. A customer's total spend is the sum of their orders.

Find the customers whose total spend is above the average total spend of all customers. Note that this is the average of the customer totals, not the average order amount.

Return `customer_id` and `total_spent`, sorted by customer_id.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer_id | int |
| amount | int |

## Example 1

**Input**

**Orders**

| order_id | customer_id | amount |
|---|---|---|
| 1 | 1 | 500 |
| 2 | 1 | 500 |
| 3 | 2 | 200 |
| 4 | 3 | 900 |
| 5 | 3 | 300 |
| 6 | 4 | 100 |

**Expected output**

**Result**

| customer_id | total_spent |
|---|---|
| 1 | 1000 |
| 3 | 1200 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Build the customer totals in a derived table, then average them.

</details>

<details><summary>Hint 2</summary>

Compare each customer's total in HAVING.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

