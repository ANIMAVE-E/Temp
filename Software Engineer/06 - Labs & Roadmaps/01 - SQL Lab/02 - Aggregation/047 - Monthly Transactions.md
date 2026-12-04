# Monthly Transactions

*SQL Lab › Aggregation* · Difficulty: **Medium** · Full Access · Problem #47

Source: https://algorithmxlr8.io/solve-sql/monthly-transactions

## Task

The `Transactions` table stores card transactions. `state` is `approved` or `declined`.

For each month and country, report the number of transactions and their total amount, and the number of approved transactions and their total amount.

Return `month` (as `YYYY-MM`), `country`, `trans_count`, `approved_count`, `trans_total_amount` and `approved_total_amount`. The rows can be in any order.

## Tables

**Transactions**

| Column | Type |
|---|---|
| id (PK) | int |
| country | varchar |
| state | varchar |
| amount | int |
| trans_date | date |

## Example 1

**Input**

**Transactions**

| id | country | state | amount | trans_date |
|---|---|---|---|---|
| 121 | IN | approved | 1000 | 2024-12-18 |
| 122 | IN | declined | 2000 | 2024-12-19 |
| 123 | US | approved | 2000 | 2025-01-01 |
| 124 | IN | approved | 2000 | 2025-01-07 |

**Expected output**

**Result**

| month | country | trans_count | approved_count | trans_total_amount | approved_total_amount |
|---|---|---|---|---|---|
| 2024-12 | IN | 2 | 1 | 3000 | 1000 |
| 2025-01 | IN | 1 | 1 | 2000 | 2000 |
| 2025-01 | US | 1 | 1 | 2000 | 2000 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Group by two columns: the month and the country.

</details>

<details><summary>Hint 2</summary>

Use CASE inside SUM for the approved numbers.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

