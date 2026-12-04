# Worst Repayment Status

*SQL Lab › Conditional Logic* · Difficulty: **Hard** · Full Access · Problem #296

Source: https://algorithmxlr8.io/solve-sql/worst-repayment-status

## Task

The `Payments` table stores every EMI of every loan with a status of `on time`, `late`, `missed` or `default`, from best to worst.

For each loan, report its worst status and how many of its EMIs have that status.

Return `loan_id`, `worst_status` and `times`, sorted by loan_id.

## Tables

**Payments**

| Column | Type |
|---|---|
| payment_id (PK) | int |
| loan_id | int |
| due_date | date |
| status | varchar |

## Example 1

**Input**

**Payments**

| payment_id | loan_id | due_date | status |
|---|---|---|---|
| 1 | 1 | 2024-01-05 | on time |
| 2 | 1 | 2024-02-05 | on time |
| 3 | 1 | 2024-03-05 | on time |
| 4 | 2 | 2024-01-05 | on time |
| 5 | 2 | 2024-02-05 | late |
| 6 | 2 | 2024-03-05 | late |
| 7 | 3 | 2024-01-05 | late |
| 8 | 3 | 2024-02-05 | missed |
| 9 | 3 | 2024-03-05 | on time |
| 10 | 4 | 2024-01-05 | missed |
| 11 | 4 | 2024-02-05 | default |

**Expected output**

**Result**

| loan_id | worst_status | times |
|---|---|---|
| 1 | on time | 3 |
| 2 | late | 2 |
| 3 | missed | 1 |
| 4 | default | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

MAX on the text gives alphabetical order, not severity.

</details>

<details><summary>Hint 2</summary>

Map each status to a number, take the MAX, then map the number back to text.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

