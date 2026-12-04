# Biggest Spender

*SQL Lab › Aggregation* · Difficulty: **Easy** · Full Access · Problem #35

Source: https://algorithmxlr8.io/solve-sql/top-spending-customer

## Task

The `Orders` table stores every order with the customer who placed it and the order amount.

Write a query to find the customer who spent the most in total across all of their orders. Exactly one customer has the highest total.

Return `customer_number`.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer_number | int |
| amount | int |

## Example 1

**Input**

**Orders**

| order_id | customer_number | amount |
|---|---|---|
| 1 | 1 | 100 |
| 2 | 2 | 300 |
| 3 | 3 | 150 |
| 4 | 3 | 200 |

**Expected output**

**Result**

| customer_number |
|---|
| 3 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Total the amounts per customer.

</details>

<details><summary>Hint 2</summary>

Sort the totals and keep only the first row.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

