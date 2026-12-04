# Order Count per Customer

*SQL Lab › Subqueries* · Difficulty: **Easy** · Full Access · Problem #100

Source: https://algorithmxlr8.io/solve-sql/order-count-per-customer

## Task

The `Orders` table stores the customer of each order.

Show every customer with their number of orders. Customers without orders show 0.

Return `name` and `order_count`, sorted by name.

## Tables

**Customers**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| name | varchar |

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer_id | int |

## Example 1

**Input**

**Customers**

| customer_id | name |
|---|---|
| 1 | Asha |
| 2 | Bilal |
| 3 | Charu |

**Orders**

| order_id | customer_id |
|---|---|
| 1 | 1 |
| 2 | 1 |
| 3 | 3 |

**Expected output**

**Result**

| name | order_count |
|---|---|
| Asha | 2 |
| Bilal | 0 |
| Charu | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

A correlated subquery in the SELECT list runs once for each customer.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

