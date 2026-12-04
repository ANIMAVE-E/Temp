# Count Salary Categories

*SQL Lab › Advanced Interview Problems* · Difficulty: **Medium** · Full Access · Problem #344

Source: https://algorithmxlr8.io/solve-sql/count-salary-categories

## Task

Count the accounts in each salary category:

- `Low Salary`: income below 20000
- `Average Salary`: income from 20000 to 50000 included
- `High Salary`: income above 50000

All three categories must appear, even with a count of 0.

Return `category` and `accounts_count` in any order.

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

GROUP BY would leave out a category with no accounts.

</details>

<details><summary>Hint 2</summary>

Count each category in its own query and stack them with UNION ALL.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

