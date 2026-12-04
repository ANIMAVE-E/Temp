# Unique Buyers per City

*SQL Lab › Aggregation* · Difficulty: **Easy** · Full Access · Problem #40

Source: https://algorithmxlr8.io/solve-sql/unique-buyers-per-city

## Task

The `Orders` table stores the customer and the delivery city of each order. A customer can order many times and in different cities.

For each city, count the different customers who placed an order there.

Return `city` and `buyers`. The rows can be in any order.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer_id | int |
| city | varchar |

## Example 1

**Input**

**Orders**

| order_id | customer_id | city |
|---|---|---|
| 1 | 1 | Pune |
| 2 | 1 | Pune |
| 3 | 2 | Pune |
| 4 | 3 | Delhi |
| 5 | 1 | Delhi |

**Expected output**

**Result**

| city | buyers |
|---|---|
| Delhi | 2 |
| Pune | 2 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

COUNT(DISTINCT column) counts each value once.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

