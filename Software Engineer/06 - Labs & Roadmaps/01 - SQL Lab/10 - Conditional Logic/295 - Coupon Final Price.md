# Coupon Final Price

*SQL Lab › Conditional Logic* · Difficulty: **Hard** · Full Access · Problem #295

Source: https://algorithmxlr8.io/solve-sql/coupon-final-price

## Task

The `Orders` table stores each order's amount and the coupon code the customer typed, if any. The `Coupons` table stores the valid coupons.

A coupon gives no discount when the code is missing or unknown, when the order date is after the coupon's expiry date, or when the amount is below the coupon's minimum order. Otherwise, a `flat` coupon takes `value` off, and a `percent` coupon takes `value` percent off, capped at `max_off` when it is not NULL. The discount can never be more than the order amount.

Return `order_id`, `discount` and `final_amount`, both rounded to 2 decimal places, sorted by order_id.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| amount | int |
| coupon | varchar |
| order_date | date |

- coupon can be NULL.

**Coupons**

| Column | Type |
|---|---|
| code (PK) | varchar |
| kind | varchar |
| value | int |
| min_order | int |
| max_off | int |
| expires_on | date |

- kind is flat or percent.
- max_off can be NULL.

## Example 1

**Input**

**Orders**

| order_id | amount | coupon | order_date |
|---|---|---|---|
| 1 | 800 | FLAT100 | 2024-05-01 |
| 2 | 400 | FLAT100 | 2024-05-01 |
| 3 | 1000 | SAVE10 | 2024-05-01 |
| 4 | 3000 | SAVE10 | 2024-05-01 |
| 5 | 1000 | OLD20 | 2024-03-01 |
| 6 | 300 | BIG500 | 2024-05-01 |
| 7 | 250 | NULL | 2024-05-01 |
| 8 | 250 | NOPE | 2024-05-01 |

**Coupons**

| code | kind | value | min_order | max_off | expires_on |
|---|---|---|---|---|---|
| FLAT100 | flat | 100 | 500 | NULL | 2024-12-31 |
| SAVE10 | percent | 10 | 0 | 150 | 2024-12-31 |
| OLD20 | percent | 20 | 0 | NULL | 2024-01-31 |
| BIG500 | flat | 500 | 0 | NULL | 2024-12-31 |

**Expected output**

**Result**

| order_id | discount | final_amount |
|---|---|---|
| 1 | 100 | 700 |
| 2 | 0 | 400 |
| 3 | 100 | 900 |
| 4 | 150 | 2850 |
| 5 | 0 | 1000 |
| 6 | 300 | 0 |
| 7 | 0 | 250 |
| 8 | 0 | 250 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

LEFT JOIN Coupons so a missing or unknown code gives NULL coupon columns.

</details>

<details><summary>Hint 2</summary>

MIN(a, b) with two arguments returns the smaller value.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

