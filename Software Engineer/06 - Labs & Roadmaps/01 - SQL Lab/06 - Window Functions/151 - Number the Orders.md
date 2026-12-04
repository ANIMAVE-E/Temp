# Number the Orders

*SQL Lab › Window Functions* · Difficulty: **Easy** · Full Access · Problem #151

Source: https://algorithmxlr8.io/solve-sql/number-each-customers-orders

## Task

The `Orders` table stores every order with its customer and date. A customer places at most one order per day.

Number each customer's orders by date, starting at 1 for their first order.

Return `customer_id`, `order_id` and `order_number`, sorted by customer_id and then by order_number.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer_id | int |
| order_date | date |

## Example 1

**Input**

**Orders**

| order_id | customer_id | order_date |
|---|---|---|
| 1 | 1 | 2024-02-01 |
| 2 | 2 | 2024-01-15 |
| 3 | 1 | 2024-01-20 |
| 4 | 1 | 2024-03-05 |
| 5 | 2 | 2024-01-16 |

**Expected output**

**Result**

| customer_id | order_id | order_number |
|---|---|---|
| 1 | 3 | 1 |
| 1 | 1 | 2 |
| 1 | 4 | 3 |
| 2 | 2 | 1 |
| 2 | 5 | 2 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

ROW_NUMBER() OVER (PARTITION BY ... ORDER BY ...) restarts numbering for each customer.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

