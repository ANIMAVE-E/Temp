# Transactions per Visit

*SQL Lab › Advanced Interview Problems* · Difficulty: **Hard** · Full Access · Problem #357

Source: https://algorithmxlr8.io/solve-sql/transactions-per-visit

## Task

A user visits a shop on a date and can make several transactions during that visit. Every transaction belongs to the visit of the same user on the same date.

For every number of transactions from 0 up to the largest number made in one visit, report how many visits had exactly that many transactions. Numbers that no visit had show 0.

Return `transactions_count` and `visits_count`, sorted by transactions_count.

## Tables

**Visits**

| Column | Type |
|---|---|
| user_id (PK) | int |
| visit_date (PK) | date |

**Transactions**

| Column | Type |
|---|---|
| user_id | int |
| transaction_date | date |
| amount | int |

## Example 1

**Input**

**Visits**

| user_id | visit_date |
|---|---|
| 1 | 2024-01-01 |
| 2 | 2024-01-02 |
| 12 | 2024-01-01 |
| 19 | 2024-01-03 |
| 1 | 2024-01-02 |
| 2 | 2024-01-03 |
| 1 | 2024-01-04 |
| 7 | 2024-01-11 |
| 9 | 2024-01-25 |
| 8 | 2024-01-28 |

**Transactions**

| user_id | transaction_date | amount |
|---|---|---|
| 1 | 2024-01-02 | 120 |
| 2 | 2024-01-03 | 22 |
| 7 | 2024-01-11 | 232 |
| 1 | 2024-01-04 | 7 |
| 9 | 2024-01-25 | 33 |
| 9 | 2024-01-25 | 66 |
| 8 | 2024-01-28 | 1 |
| 9 | 2024-01-25 | 99 |

**Expected output**

**Result**

| transactions_count | visits_count |
|---|---|
| 0 | 4 |
| 1 | 5 |
| 2 | 0 |
| 3 | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Count the transactions of each visit with a LEFT JOIN so visits with none get 0.

</details>

<details><summary>Hint 2</summary>

Generate every number from 0 to the maximum with a recursive CTE, then LEFT JOIN the counts to it.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

