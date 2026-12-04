# Salary Bands

*SQL Lab › Conditional Logic* · Difficulty: **Medium** · Full Access · Problem #281

Source: https://algorithmxlr8.io/solve-sql/salary-bands

## Task

The `Accounts` table stores the monthly income of every bank account.

Count the accounts in each band:

- `Low Salary` for income below 20000
- `Average Salary` for income from 20000 to 50000, both included
- `High Salary` for income above 50000

All three bands must appear in the result, even when their count is 0.

Return `category` and `accounts_count`. The rows can be in any order.

## Tables

**Accounts**

| Column | Type |
|---|---|
| account_id (PK) | int |
| income | int |

## Example 1

**Input**

**Accounts**

| account_id | income |
|---|---|
| 2 | 12747 |
| 3 | 108939 |
| 6 | 91796 |
| 8 | 87709 |

**Expected output**

**Result**

| category | accounts_count |
|---|---|
| Low Salary | 1 |
| Average Salary | 0 |
| High Salary | 3 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

A plain GROUP BY cannot create a band that has no rows.

</details>

<details><summary>Hint 2</summary>

Build one row per band and join them with UNION ALL.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

