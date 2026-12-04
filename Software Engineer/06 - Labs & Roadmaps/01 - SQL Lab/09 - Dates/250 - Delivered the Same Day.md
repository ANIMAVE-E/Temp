# Delivered the Same Day

*SQL Lab › Dates* · Difficulty: **Easy** · Full Access · Problem #250

Source: https://algorithmxlr8.io/solve-sql/delivered-the-same-day

## Task

The `Orders` table stores when each order was placed and when it was delivered, in the format `YYYY-MM-DD HH:MM`. `delivered_at` is NULL for orders not delivered yet.

Find the orders delivered on the same calendar day they were placed.

Return `order_id`, sorted from smallest to largest.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| ordered_at | datetime |
| delivered_at | datetime |

- delivered_at can be NULL.

## Example 1

**Input**

**Orders**

| order_id | ordered_at | delivered_at |
|---|---|---|
| 1 | 2024-05-01 09:00 | 2024-05-01 21:00 |
| 2 | 2024-05-01 23:30 | 2024-05-02 00:10 |
| 3 | 2024-05-03 10:00 | NULL |
| 4 | 2024-05-04 08:00 | 2024-05-04 08:45 |

**Expected output**

**Result**

| order_id |
|---|
| 1 |
| 4 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

date(t) keeps only the date part of a date and time.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

