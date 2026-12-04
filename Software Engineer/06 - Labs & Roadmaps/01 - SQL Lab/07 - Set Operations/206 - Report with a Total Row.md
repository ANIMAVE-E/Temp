# Report with a Total Row

*SQL Lab › Set Operations* · Difficulty: **Hard** · Full Access · Problem #206

Source: https://algorithmxlr8.io/solve-sql/report-with-a-total-row

## Task

The `Sales` table stores sales with their region.

Report the total sales of each region, sorted by total from highest to lowest and then by region. After the regions, add one last row with region `Total` and the grand total of all sales.

Return `region` and `total`.

## Tables

**Sales**

| Column | Type |
|---|---|
| sale_id (PK) | int |
| region | varchar |
| amount | int |

## Example 1

**Input**

**Sales**

| sale_id | region | amount |
|---|---|---|
| 1 | North | 500 |
| 2 | South | 300 |
| 3 | North | 200 |
| 4 | East | 300 |

**Expected output**

**Result**

| region | total |
|---|---|
| North | 700 |
| East | 300 |
| South | 300 |
| Total | 1300 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Stack the region totals and the grand total with UNION ALL.

</details>

<details><summary>Hint 2</summary>

Add a helper column that is 0 for regions and 1 for the total row, and sort by it first.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

