# Three Rising Days

*SQL Lab › Window Functions* · Difficulty: **Hard** · Full Access · Problem #177

Source: https://algorithmxlr8.io/solve-sql/three-rising-days

## Task

The `Prices` table stores a share price for every day, with no missing days.

Find the days on which the price had risen for 3 days in a row: it was higher than the day before, which was higher than the day before it, which was higher than the day before that.

Return `day`, sorted from earliest to latest.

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
| 2024-06-01 | 100 |
| 2024-06-02 | 101 |
| 2024-06-03 | 102 |
| 2024-06-04 | 103 |
| 2024-06-05 | 104 |
| 2024-06-06 | 100 |
| 2024-06-07 | 101 |
| 2024-06-08 | 102 |
| 2024-06-09 | 101 |

**Expected output**

**Result**

| day |
|---|
| 2024-06-04 |
| 2024-06-05 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Three rises need four days of prices.

</details>

<details><summary>Hint 2</summary>

LAG(price, 2) looks two rows back.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

