# Repeated Payments

*SQL Lab › Aggregation* · Difficulty: **Medium** · Full Access · Problem #48

Source: https://algorithmxlr8.io/solve-sql/repeated-payments

## Task

The `Payments` table stores UPI payments. A payment looks repeated when the same user paid the same amount to the same merchant more than once on the same day.

Report each repeated group once, with the number of payments in it.

Return `user_id`, `merchant`, `amount`, `paid_on` and `times`. The rows can be in any order.

## Tables

**Payments**

| Column | Type |
|---|---|
| payment_id (PK) | int |
| user_id | int |
| merchant | varchar |
| amount | int |
| paid_on | date |

## Example 1

**Input**

**Payments**

| payment_id | user_id | merchant | amount | paid_on |
|---|---|---|---|---|
| 1 | 1 | Swiggy | 250 | 2024-06-01 |
| 2 | 1 | Swiggy | 250 | 2024-06-01 |
| 3 | 1 | Swiggy | 250 | 2024-06-02 |
| 4 | 2 | Zomato | 300 | 2024-06-01 |
| 5 | 2 | Zomato | 300 | 2024-06-01 |
| 6 | 2 | Zomato | 300 | 2024-06-01 |
| 7 | 3 | Uber | 120 | 2024-06-01 |
| 8 | 3 | Uber | 125 | 2024-06-01 |

**Expected output**

**Result**

| user_id | merchant | amount | paid_on | times |
|---|---|---|---|---|
| 1 | Swiggy | 250 | 2024-06-01 | 2 |
| 2 | Zomato | 300 | 2024-06-01 | 3 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Group by every column that must match.

</details>

<details><summary>Hint 2</summary>

HAVING COUNT(*) > 1 keeps the repeated groups.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

