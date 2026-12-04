# Average Delivery Time per City

*SQL Lab › Dates* · Difficulty: **Medium** · Full Access · Problem #255

Source: https://algorithmxlr8.io/solve-sql/average-delivery-time-per-city

## Task

The `Orders` table stores the city, order date and delivery date of each order. Orders not delivered yet have a NULL delivered_date and must be ignored.

For each city with at least one delivered order, report the average delivery time in days, rounded to 2 decimal places.

Return `city` and `avg_days`, sorted by city.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| city | varchar |
| order_date | date |
| delivered_date | date |

- delivered_date can be NULL.

## Example 1

**Input**

**Orders**

| order_id | city | order_date | delivered_date |
|---|---|---|---|
| 1 | Pune | 2024-05-01 | 2024-05-03 |
| 2 | Pune | 2024-05-02 | 2024-05-03 |
| 3 | Delhi | 2024-05-01 | 2024-05-05 |
| 4 | Delhi | 2024-05-03 | NULL |
| 5 | Goa | 2024-05-01 | NULL |
| 6 | Pune | 2024-05-04 | 2024-05-08 |

**Expected output**

**Result**

| city | avg_days |
|---|---|
| Delhi | 4 |
| Pune | 2.33 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Filter out undelivered orders before grouping.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

