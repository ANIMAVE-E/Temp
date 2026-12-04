# Monthly Net Balance

*SQL Lab › Set Operations* · Difficulty: **Medium** · Full Access · Problem #193

Source: https://algorithmxlr8.io/solve-sql/monthly-net-balance

## Task

`Income` and `Expenses` store money in and money out, each with a month in the format `YYYY-MM`. A month can appear in only one of the tables.

For every month in either table, report the net balance: total income minus total expenses.

Return `month` and `net`, sorted by month.

## Tables

**Income**

| Column | Type |
|---|---|
| entry_id (PK) | int |
| month | varchar |
| amount | int |

**Expenses**

| Column | Type |
|---|---|
| entry_id (PK) | int |
| month | varchar |
| amount | int |

## Example 1

**Input**

**Income**

| entry_id | month | amount |
|---|---|---|
| 1 | 2024-01 | 50000 |
| 2 | 2024-02 | 50000 |
| 3 | 2024-02 | 5000 |

**Expenses**

| entry_id | month | amount |
|---|---|---|
| 1 | 2024-01 | 30000 |
| 2 | 2024-02 | 60000 |
| 3 | 2024-03 | 2000 |

**Expected output**

**Result**

| month | net |
|---|---|
| 2024-01 | 20000 |
| 2024-02 | -5000 |
| 2024-03 | -2000 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Stack both tables with UNION ALL and make expenses negative.

</details>

<details><summary>Hint 2</summary>

Then group by month and add up.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

