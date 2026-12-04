# Refunds Needing Action

*SQL Lab › Select and Filter* · Difficulty: **Hard** · Full Access · Problem #23

Source: https://algorithmxlr8.io/solve-sql/refunds-needing-action

## Task

The `Refunds` table tracks refund requests. `approved` is 1 when approved, 0 when rejected and NULL when nobody has reviewed it yet. `paid` is 1 when the money was sent, and 0 or NULL when it was not.

A refund needs action when it has not been paid and either it was approved, or it has not been reviewed yet and the amount is at least 5000.

Return `refund_id`, sorted from smallest to largest.

## Tables

**Refunds**

| Column | Type |
|---|---|
| refund_id (PK) | int |
| amount | int |
| approved | int |
| paid | int |

- approved and paid can be NULL.

## Example 1

**Input**

**Refunds**

| refund_id | amount | approved | paid |
|---|---|---|---|
| 1 | 2000 | 1 | 0 |
| 2 | 7000 | NULL | NULL |
| 3 | 4999 | NULL | 0 |
| 4 | 9000 | 1 | 1 |
| 5 | 6000 | 0 | NULL |
| 6 | 300 | 1 | NULL |

**Expected output**

**Result**

| refund_id |
|---|
| 1 |
| 2 |
| 6 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

`paid = 0` misses the NULL rows. COALESCE(paid, 0) = 0 covers both.

</details>

<details><summary>Hint 2</summary>

Wrap the OR part in brackets.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

