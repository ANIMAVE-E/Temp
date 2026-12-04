# Sales per Year

*SQL Lab › Aggregation* · Difficulty: **Easy** · Full Access · Problem #39

Source: https://algorithmxlr8.io/solve-sql/sales-per-year

## Task

The `Sales` table stores each sale with its date in the format `YYYY-MM-DD`.

Report the total sales amount for each year.

Return `year` (the four digit year) and `total_sales`, sorted by year.

## Tables

**Sales**

| Column | Type |
|---|---|
| sale_id (PK) | int |
| sale_date | date |
| amount | int |

## Example 1

**Input**

**Sales**

| sale_id | sale_date | amount |
|---|---|---|
| 1 | 2022-12-31 | 500 |
| 2 | 2023-01-01 | 200 |
| 3 | 2023-06-15 | 300 |
| 4 | 2024-02-29 | 1000 |
| 5 | 2022-03-03 | 50 |

**Expected output**

**Result**

| year | total_sales |
|---|---|
| 2022 | 550 |
| 2023 | 500 |
| 2024 | 1000 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

SUBSTR(sale_date, 1, 4) gives the year.

</details>

<details><summary>Hint 2</summary>

You can group by the computed year.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

