# Running Balance

*SQL Lab › Window Functions* · Difficulty: **Medium** · Full Access · Problem #162

Source: https://algorithmxlr8.io/solve-sql/running-balance

## Task

The `Transactions` table stores deposits as positive amounts and withdrawals as negative amounts. Each account has at most one transaction per day.

For every transaction, report the account balance right after it. The balance is the running total of amounts for that account in date order.

Return `account_id`, `txn_date` and `balance`, sorted by account_id and then by txn_date.

## Tables

**Transactions**

| Column | Type |
|---|---|
| txn_id (PK) | int |
| account_id | int |
| txn_date | date |
| amount | int |

## Example 1

**Input**

**Transactions**

| txn_id | account_id | txn_date | amount |
|---|---|---|---|
| 1 | 1 | 2024-01-01 | 1000 |
| 2 | 1 | 2024-01-03 | -200 |
| 3 | 2 | 2024-01-02 | 500 |
| 4 | 1 | 2024-01-05 | 300 |
| 5 | 2 | 2024-01-04 | -100 |

**Expected output**

**Result**

| account_id | txn_date | balance |
|---|---|---|
| 1 | 2024-01-01 | 1000 |
| 1 | 2024-01-03 | 800 |
| 1 | 2024-01-05 | 1100 |
| 2 | 2024-01-02 | 500 |
| 2 | 2024-01-04 | 400 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

SUM can be used as a window function.

</details>

<details><summary>Hint 2</summary>

PARTITION BY account_id and ORDER BY txn_date inside OVER().

</details>

## Starter query

```sql
-- Write your SQLite query below
```

