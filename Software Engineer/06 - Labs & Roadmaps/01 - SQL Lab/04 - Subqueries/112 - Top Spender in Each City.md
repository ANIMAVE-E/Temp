# Top Spender in Each City

*SQL Lab › Subqueries* · Difficulty: **Hard** · Full Access · Problem #112

Source: https://algorithmxlr8.io/solve-sql/top-spender-per-city

## Task

The `Customers` table stores the city of each customer and the `Orders` table stores every order.

For each city, find the customers whose total order amount is the highest in that city. Report every customer in a tie. Customers without orders are never reported.

Return `city`, `name` and `total_spent`. The rows can be in any order.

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
| 2 | Bhanu | Pune |
| 3 | Chirag | Delhi |
| 4 | Dia | Delhi |
| 5 | Esha | Goa |

**Orders**

| order_id | customer_id | amount |
|---|---|---|
| 1 | 1 | 500 |
| 2 | 1 | 300 |
| 3 | 2 | 800 |
| 4 | 3 | 1000 |
| 5 | 4 | 600 |
| 6 | 4 | 300 |

**Expected output**

**Result**

| city | name | total_spent |
|---|---|---|
| Pune | Asha | 800 |
| Pune | Bhanu | 800 |
| Delhi | Chirag | 1000 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Total the orders per customer first.

</details>

<details><summary>Hint 2</summary>

Keep a row when its total equals the highest total of its city.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

