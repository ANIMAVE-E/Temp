# Orders per Weekday

*SQL Lab › Dates* · Difficulty: **Medium** · Full Access · Problem #260

Source: https://algorithmxlr8.io/solve-sql/orders-per-weekday

## Task

The `Orders` table stores the date of each order. Weekdays are numbered from 0 for Sunday to 6 for Saturday.

Report the number of orders on each weekday that has orders.

Return `weekday` as a number and `orders`, sorted by orders from highest to lowest and then by weekday.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| order_date | date |

## Example 1

**Input**

**Orders**

| order_id | order_date |
|---|---|
| 1 | 2024-06-03 |
| 2 | 2024-06-04 |
| 3 | 2024-06-10 |
| 4 | 2024-06-08 |
| 5 | 2024-06-17 |
| 6 | 2024-06-11 |

**Expected output**

**Result**

| weekday | orders |
|---|---|
| 1 | 3 |
| 2 | 2 |
| 6 | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

strftime('%w', d) gives the weekday number as text.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

