# Settle Pending Transfers

*SQL Lab › Data Modification* · Difficulty: **Hard** · Full Access · Problem #325

Source: https://algorithmxlr8.io/solve-sql/settle-pending-transfers

## Task

The `Transfers` table stores money transfers between accounts with a status of `pending`, `done` or `failed`.

Apply every pending transfer: take the amount from the sender and add it to the receiver. Then mark those transfers `done`. Transfers that are already done or failed must not be applied again. Balances may go below 0.

After your statements run, we read the tables with the check query shown below and compare the result with the expected table.

## Tables

**Accounts**

| Column | Type |
|---|---|
| account_id (PK) | int |
| holder | varchar |
| balance | int |

**Transfers**

| Column | Type |
|---|---|
| transfer_id (PK) | int |
| from_id | int |
| to_id | int |
| amount | int |
| status | varchar |

## Example 1

**Input**

**Accounts**

| account_id | holder | balance |
|---|---|---|
| 1 | Asha | 1000 |
| 2 | Bilal | 500 |
| 3 | Charu | 0 |

**Transfers**

| transfer_id | from_id | to_id | amount | status |
|---|---|---|---|---|
| 1 | 1 | 2 | 300 | pending |
| 2 | 2 | 3 | 700 | pending |
| 3 | 1 | 3 | 100 | done |
| 4 | 3 | 1 | 50 | failed |
| 5 | 1 | 3 | 200 | pending |

**Expected output**

**Result**

| kind | id | value |
|---|---|---|
| account | 1 | 500 |
| account | 2 | 100 |
| account | 3 | 900 |
| transfer | 1 | done |
| transfer | 2 | done |
| transfer | 3 | done |
| transfer | 4 | failed |
| transfer | 5 | done |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Each account gains the pending money sent to it and loses the pending money it sent.

</details>

<details><summary>Hint 2</summary>

Update the balances before you mark the transfers done.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT 'account' AS kind, account_id AS id, balance AS value FROM Accounts UNION ALL SELECT 'transfer', transfer_id, status FROM Transfers ORDER BY kind, id;

