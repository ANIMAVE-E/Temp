# Running Balance with Reversals

*SQL Lab › Conditional Logic* · Difficulty: **Hard** · Full Access · Problem #297

Source: https://algorithmxlr8.io/solve-sql/running-balance-with-reversals

## Task

The `Transactions` table stores bank transactions of kind `credit`, `debit` or `reversal`. A reversal has no amount of its own: it undoes the transaction in `ref_id`, so reversing a credit takes that amount out and reversing a debit puts it back.

Every account starts at 0. Show the balance of the account after each transaction, in txn_id order, with a flag of `Overdrawn` when the balance is below 0 and `OK` otherwise.

Return `account_id`, `txn_id`, `balance` and `flag`, sorted by account_id and then txn_id.

## Tables

**Transactions**

| Column | Type |
|---|---|
| txn_id (PK) | int |
| account_id | int |
| kind | varchar |
| amount | int |
| ref_id | int |

- amount is NULL for a reversal.
- ref_id is NULL unless kind is reversal.
- A reversal always points to a credit or a debit.

## Example 1

**Input**

**Transactions**

| txn_id | account_id | kind | amount | ref_id |
|---|---|---|---|---|
| 1 | 1 | credit | 500 | NULL |
| 2 | 1 | debit | 700 | NULL |
| 3 | 1 | reversal | NULL | 2 |
| 4 | 2 | credit | 300 | NULL |
| 5 | 1 | debit | 100 | NULL |
| 6 | 2 | reversal | NULL | 4 |
| 7 | 2 | debit | 50 | NULL |

**Expected output**

**Result**

| account_id | txn_id | balance | flag |
|---|---|---|---|
| 1 | 1 | 500 | OK |
| 1 | 2 | -200 | Overdrawn |
| 1 | 3 | 500 | OK |
| 1 | 5 | 400 | OK |
| 2 | 4 | 300 | OK |
| 2 | 6 | 0 | OK |
| 2 | 7 | -50 | Overdrawn |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Join each row to the transaction it reverses to find that transaction's kind and amount.

</details>

<details><summary>Hint 2</summary>

Give every row a signed amount with CASE, then take a running SUM per account.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

