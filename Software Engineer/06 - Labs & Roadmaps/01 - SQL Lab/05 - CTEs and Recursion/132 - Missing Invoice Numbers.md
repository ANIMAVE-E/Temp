# Missing Invoice Numbers

*SQL Lab › CTEs and Recursion* · Difficulty: **Medium** · Full Access · Problem #132

Source: https://algorithmxlr8.io/solve-sql/missing-invoice-numbers

## Task

Invoice ids should run from 1 up to the largest invoice id with no gaps, but some invoices were deleted.

Find the missing ids.

Return `missing_id`, sorted from smallest to largest.

## Tables

**Invoices**

| Column | Type |
|---|---|
| invoice_id (PK) | int |
| amount | int |

- The table has at least one row.

## Example 1

**Input**

**Invoices**

| invoice_id | amount |
|---|---|
| 1 | 100 |
| 2 | 200 |
| 4 | 300 |
| 7 | 50 |

**Expected output**

**Result**

| missing_id |
|---|
| 3 |
| 5 |
| 6 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Generate every number from 1 to the largest id with a recursive CTE.

</details>

<details><summary>Hint 2</summary>

Keep the numbers that are not in Invoices.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

