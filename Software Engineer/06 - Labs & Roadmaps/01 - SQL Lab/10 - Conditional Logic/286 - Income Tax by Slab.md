# Income Tax by Slab

*SQL Lab › Conditional Logic* · Difficulty: **Medium** · Full Access · Problem #286

Source: https://algorithmxlr8.io/solve-sql/income-tax-by-slab

## Task

The `Employees` table stores yearly income. Tax works in slabs: nothing on the first 300000, 5 percent on the part from 300001 to 700000, and 10 percent on the part above 700000.

Return `name` and `tax` rounded to 2 decimal places, sorted by emp_id.

## Tables

**Employees**

| Column | Type |
|---|---|
| emp_id (PK) | int |
| name | varchar |
| income | int |

## Example 1

**Input**

**Employees**

| emp_id | name | income |
|---|---|---|
| 1 | Asha | 250000 |
| 2 | Bilal | 500000 |
| 3 | Charu | 700000 |
| 4 | Dev | 1000000 |

**Expected output**

**Result**

| name | tax |
|---|---|
| Asha | 0 |
| Bilal | 10000 |
| Charu | 20000 |
| Dev | 50000 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Each slab only taxes the part of the income inside it.

</details>

<details><summary>Hint 2</summary>

Above 700000, the 5 percent slab is full: 400000 times 0.05.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

