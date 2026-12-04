# Gold Customer Orders

*SQL Lab › Subqueries* · Difficulty: **Easy** · Full Access · Problem #92

Source: https://algorithmxlr8.io/solve-sql/orders-from-gold-customers

## Task

The `Customers` table stores the loyalty tier of each customer. The `Orders` table stores every order.

Find all orders placed by customers whose tier is `Gold`.

Return `order_id` and `amount`. The rows can be in any order.

## Tables

**Customers**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| name | varchar |
| tier | varchar |

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer_id | int |
| amount | int |

## Example 1

**Input**

**Customers**

| customer_id | name | tier |
|---|---|---|
| 1 | Ira | Gold |
| 2 | Om | Silver |
| 3 | Pia | Gold |

**Orders**

| order_id | customer_id | amount |
|---|---|---|
| 10 | 1 | 500 |
| 11 | 2 | 300 |
| 12 | 3 | 900 |
| 13 | 1 | 150 |
| 14 | 4 | 700 |

**Expected output**

**Result**

| order_id | amount |
|---|---|
| 10 | 500 |
| 12 | 900 |
| 13 | 150 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Use IN with a subquery that returns the ids of Gold customers.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

