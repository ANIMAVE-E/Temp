# Always above the City Average

*SQL Lab › Subqueries* · Difficulty: **Hard** · Full Access · Problem #114

Source: https://algorithmxlr8.io/solve-sql/always-above-city-average

## Task

The `Customers` table stores each customer's city and the `Orders` table stores their orders. The city average is the average amount of all orders placed by customers from that city.

Find the customers who placed at least one order and whose every order is above their city average.

Return `name`, sorted alphabetically.

## Tables

**Customers**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| name | varchar |
| city | varchar |

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer_id | int |
| amount | int |

## Example 1

**Input**

**Customers**

| customer_id | name | city |
|---|---|---|
| 1 | Asha | Pune |
| 2 | Bilal | Pune |
| 3 | Charu | Delhi |
| 4 | Dev | Delhi |
| 5 | Esha | Goa |
| 6 | Farah | Delhi |

**Orders**

| order_id | customer_id | amount |
|---|---|---|
| 1 | 1 | 800 |
| 2 | 1 | 700 |
| 3 | 2 | 100 |
| 4 | 2 | 900 |
| 5 | 3 | 500 |
| 6 | 4 | 500 |
| 7 | 5 | 300 |
| 8 | 6 | 700 |

**Expected output**

**Result**

| name |
|---|
| Asha |
| Farah |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Every order above the average means no order is at or below it.

</details>

<details><summary>Hint 2</summary>

The city average needs its own subquery that joins orders to customers.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

