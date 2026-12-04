# Revenue per Quarter

*SQL Lab › Dates* · Difficulty: **Medium** · Full Access · Problem #257

Source: https://algorithmxlr8.io/solve-sql/revenue-per-quarter

## Task

The `Sales` table stores the date and amount of each sale. Quarter 1 is January to March, quarter 2 is April to June, and so on.

Report the revenue of every quarter that has sales.

Return `year`, `quarter` and `revenue`, with year and quarter as numbers, sorted by year and then by quarter.

## Tables

**Sales**

| Column | Type |
|---|---|
| sale_id (PK) | int |
| day | date |
| amount | int |

## Example 1

**Input**

**Sales**

| sale_id | day | amount |
|---|---|---|
| 1 | 2024-01-15 | 100 |
| 2 | 2024-03-31 | 50 |
| 3 | 2024-04-01 | 70 |
| 4 | 2024-12-31 | 30 |
| 5 | 2023-11-11 | 20 |

**Expected output**

**Result**

| year | quarter | revenue |
|---|---|---|
| 2023 | 4 | 20 |
| 2024 | 1 | 150 |
| 2024 | 2 | 70 |
| 2024 | 4 | 30 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

For month m, (m + 2) / 3 with integer division gives the quarter.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

