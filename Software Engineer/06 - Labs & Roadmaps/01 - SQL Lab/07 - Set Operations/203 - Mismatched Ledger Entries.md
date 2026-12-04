# Mismatched Ledger Entries

*SQL Lab › Set Operations* · Difficulty: **Hard** · Full Access · Problem #203

Source: https://algorithmxlr8.io/solve-sql/mismatched-ledger-entries

## Task

`BankLedger` and `CompanyLedger` record the same payments from two sides. An entry matches an entry on the other side with the same txn_ref and amount, and each entry can match only once. So if the bank has a txn_ref and amount twice but the company has it once, one bank entry is unmatched.

Report every txn_ref and amount that has unmatched entries, which side has the extra entries, and how many.

Return `txn_ref`, `amount`, `side` (`bank` or `company`) and `unmatched`, sorted by txn_ref, then amount and then side.

## Tables

**BankLedger**

| Column | Type |
|---|---|
| entry_id (PK) | int |
| txn_ref | varchar |
| amount | int |

**CompanyLedger**

| Column | Type |
|---|---|
| entry_id (PK) | int |
| txn_ref | varchar |
| amount | int |

## Example 1

**Input**

**BankLedger**

| entry_id | txn_ref | amount |
|---|---|---|
| 1 | T1 | 500 |
| 2 | T1 | 500 |
| 3 | T2 | 300 |
| 4 | T3 | 100 |

**CompanyLedger**

| entry_id | txn_ref | amount |
|---|---|---|
| 1 | T1 | 500 |
| 2 | T2 | 350 |
| 3 | T3 | 100 |
| 4 | T4 | 80 |

**Expected output**

**Result**

| txn_ref | amount | side | unmatched |
|---|---|---|---|
| T1 | 500 | bank | 1 |
| T2 | 300 | bank | 1 |
| T2 | 350 | company | 1 |
| T4 | 80 | company | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

EXCEPT works on sets, so it cannot see that an entry appears twice.

</details>

<details><summary>Hint 2</summary>

Count each (txn_ref, amount) on both sides and compare the counts.

</details>

<details><summary>Hint 3</summary>

UNION of the keys from both sides gives every key to check.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

