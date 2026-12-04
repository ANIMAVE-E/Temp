# Price after Membership Discount

*SQL Lab › Conditional Logic* · Difficulty: **Easy** · Full Access · Problem #278

Source: https://algorithmxlr8.io/solve-sql/price-after-membership-discount

## Task

The `Orders` table stores each order's amount and the customer's membership tier. Gold members get 20 percent off and silver members get 10 percent off. Any other tier, or no tier (NULL), pays the full amount.

Return `order_id` and `final_amount` rounded to 2 decimal places, sorted by order_id.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| tier | varchar |
| amount | int |

- tier can be NULL.

## Example 1

**Input**

**Orders**

| order_id | tier | amount |
|---|---|---|
| 1 | gold | 1000 |
| 2 | silver | 999 |
| 3 | NULL | 500 |
| 4 | bronze | 800 |

**Expected output**

**Result**

| order_id | final_amount |
|---|---|
| 1 | 800 |
| 2 | 899.1 |
| 3 | 500 |
| 4 | 800 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

A simple CASE can compare one column with several values.

</details>

<details><summary>Hint 2</summary>

A NULL tier falls into the ELSE branch.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

