# Orders by Coupon

*SQL Lab › Aggregation* · Difficulty: **Medium** · Full Access · Problem #50

Source: https://algorithmxlr8.io/solve-sql/orders-by-coupon

## Task

The `Orders` table stores the coupon used on each order. Orders without a coupon have a NULL coupon.

Group the orders by coupon. Orders without a coupon must be grouped under the label `NO COUPON`.

Return `coupon`, `order_count` and `revenue`, sorted by revenue from highest to lowest and then by coupon.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| coupon | varchar |
| amount | int |

- coupon can be NULL.

## Example 1

**Input**

**Orders**

| order_id | coupon | amount |
|---|---|---|
| 1 | DIWALI | 500 |
| 2 | NULL | 300 |
| 3 | DIWALI | 700 |
| 4 | NULL | 900 |
| 5 | NEW50 | 200 |

**Expected output**

**Result**

| coupon | order_count | revenue |
|---|---|---|
| DIWALI | 2 | 1200 |
| NO COUPON | 2 | 1200 |
| NEW50 | 1 | 200 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

COALESCE(coupon, 'NO COUPON') replaces NULL with the label.

</details>

<details><summary>Hint 2</summary>

Group by the same expression.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

