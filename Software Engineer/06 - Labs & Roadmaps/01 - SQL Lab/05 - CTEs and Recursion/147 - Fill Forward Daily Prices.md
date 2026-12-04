# Fill Forward Daily Prices

*SQL Lab › CTEs and Recursion* · Difficulty: **Hard** · Full Access · Problem #147

Source: https://algorithmxlr8.io/solve-sql/fill-forward-prices

## Task

The `Prices` table stores a share price, but only on some days.

For every day from the first recorded day to the last one, report the price. On a day without a record, use the most recent recorded price before it.

Return `day` and `price`, sorted by day.

## Tables

**Prices**

| Column | Type |
|---|---|
| day (PK) | date |
| price | int |

## Example 1

**Input**

**Prices**

| day | price |
|---|---|
| 2024-03-01 | 100 |
| 2024-03-04 | 110 |
| 2024-03-05 | 105 |

**Expected output**

**Result**

| day | price |
|---|---|
| 2024-03-01 | 100 |
| 2024-03-02 | 100 |
| 2024-03-03 | 100 |
| 2024-03-04 | 110 |
| 2024-03-05 | 105 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Build a calendar of every day with a recursive CTE.

</details>

<details><summary>Hint 2</summary>

For each calendar day, pick the latest price on or before it.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

