# Sales Amount by Year

*SQL Lab › Advanced Interview Problems* · Difficulty: **Hard** · Full Access · Problem #356

Source: https://algorithmxlr8.io/solve-sql/sales-amount-by-year

## Task

Each product has one sales period, from `period_start` to `period_end` (both days included), with the same sales amount every day. A period can cross into the next year.

Report each product's total sales amount in every year its period touches.

Return `product_id`, `product_name`, `report_year` (as text, like `2024`) and `total_amount`, sorted by product_id and then report_year.

## Tables

**Product**

| Column | Type |
|---|---|
| product_id (PK) | int |
| product_name | varchar |

**Sales**

| Column | Type |
|---|---|
| product_id (PK) | int |
| period_start | date |
| period_end | date |
| average_daily_sales | int |

## Example 1

**Input**

**Product**

| product_id | product_name |
|---|---|
| 1 | Phone |
| 2 | Laptop |
| 3 | Watch |

**Sales**

| product_id | period_start | period_end | average_daily_sales |
|---|---|---|---|
| 1 | 2023-01-25 | 2023-02-28 | 100 |
| 2 | 2023-12-01 | 2025-01-01 | 10 |
| 3 | 2024-12-01 | 2025-01-31 | 1 |

**Expected output**

**Result**

| product_id | product_name | report_year | total_amount |
|---|---|---|---|
| 1 | Phone | 2023 | 3500 |
| 2 | Laptop | 2023 | 310 |
| 2 | Laptop | 2024 | 3660 |
| 2 | Laptop | 2025 | 10 |
| 3 | Watch | 2024 | 31 |
| 3 | Watch | 2025 | 31 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Build the list of years with a recursive CTE and join every sale to the years it touches.

</details>

<details><summary>Hint 2</summary>

Inside a year, the period runs from the later of its start and 1 January to the earlier of its end and 31 December.

</details>

<details><summary>Hint 3</summary>

julianday(b) - julianday(a) + 1 counts the days from a to b.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

