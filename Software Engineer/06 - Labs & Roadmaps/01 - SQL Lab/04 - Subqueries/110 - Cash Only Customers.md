# Cash Only Customers

*SQL Lab › Subqueries* · Difficulty: **Medium** · Full Access · Problem #110

Source: https://algorithmxlr8.io/solve-sql/cash-only-customers

## Task

The `Payments` table stores each payment with its method: `cash`, `upi` or `card`.

Find the customers who made at least one payment and paid in cash every time.

Return `customer_id`, sorted from smallest to largest.

## Tables

**Payments**

| Column | Type |
|---|---|
| payment_id (PK) | int |
| customer_id | int |
| method | varchar |

## Example 1

**Input**

**Payments**

| payment_id | customer_id | method |
|---|---|---|
| 1 | 1 | cash |
| 2 | 1 | cash |
| 3 | 2 | upi |
| 4 | 2 | cash |
| 5 | 3 | card |
| 6 | 4 | cash |

**Expected output**

**Result**

| customer_id |
|---|
| 1 |
| 4 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Paid in cash every time means there is no payment with another method.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

