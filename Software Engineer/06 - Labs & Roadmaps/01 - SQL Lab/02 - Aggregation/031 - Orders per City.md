# Orders per City

*SQL Lab › Aggregation* · Difficulty: **Easy** · Full Access · Problem #31

Source: https://algorithmxlr8.io/solve-sql/city-order-summary

## Task

The `Orders` table stores every order with the city it was delivered to and its amount.

For each city, report the number of orders and the total amount.

Return `city`, `total_orders` and `total_amount`, sorted by city in alphabetical order.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| city | varchar |
| amount | int |

## Example 1

**Input**

**Orders**

| order_id | city | amount |
|---|---|---|
| 1 | Pune | 500 |
| 2 | Delhi | 1200 |
| 3 | Pune | 300 |
| 4 | Mumbai | 800 |
| 5 | Delhi | 200 |

**Expected output**

**Result**

| city | total_orders | total_amount |
|---|---|---|
| Delhi | 2 | 1400 |
| Mumbai | 1 | 800 |
| Pune | 2 | 800 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

GROUP BY city gives one row per city.

</details>

<details><summary>Hint 2</summary>

Use COUNT(*) and SUM(amount) with aliases that match the expected column names.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

