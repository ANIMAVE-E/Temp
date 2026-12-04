# Accounts Above 10000

*SQL Lab › Advanced Interview Problems* · Difficulty: **Easy** · Full Access · Problem #340

Source: https://algorithmxlr8.io/solve-sql/accounts-above-10000

## Task

A user's balance is the sum of all their transaction amounts. Withdrawals are negative.

Find the users with a balance above 10000.

Return `name` and `balance`, sorted by name.

## Tables

**Users**

| Column | Type |
|---|---|
| account (PK) | int |
| name | varchar |

**Transactions**

| Column | Type |
|---|---|
| trans_id (PK) | int |
| account | int |
| amount | int |
| transacted_on | date |

## Example 1

**Input**

**Users**

| account | name |
|---|---|
| 900001 | Asha |
| 900002 | Bilal |
| 900003 | Charu |

**Transactions**

| trans_id | account | amount | transacted_on |
|---|---|---|---|
| 1 | 900001 | 7000 | 2024-08-01 |
| 2 | 900001 | 7000 | 2024-09-01 |
| 3 | 900001 | -3000 | 2024-09-02 |
| 4 | 900002 | 1000 | 2024-09-12 |
| 5 | 900003 | 6000 | 2024-08-07 |
| 6 | 900003 | 6000 | 2024-09-07 |
| 7 | 900003 | -4000 | 2024-09-11 |

**Expected output**

**Result**

| name | balance |
|---|---|
| Asha | 11000 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Sum the amounts per account and filter with HAVING.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

