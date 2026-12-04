# Shipping Rate with Default

*SQL Lab › Conditional Logic* · Difficulty: **Medium** · Full Access · Problem #288

Source: https://algorithmxlr8.io/solve-sql/shipping-rate-with-default

## Task

The `Rates` table stores the shipping rate for some cities. Cities not in Rates use the default rate of 50. A city can have a rate of 0 for free shipping.

Report the shipping rate of every order.

Return `order_id` and `rate`, sorted by order_id.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| city | varchar |

**Rates**

| Column | Type |
|---|---|
| city (PK) | varchar |
| rate | int |

## Example 1

**Input**

**Orders**

| order_id | city |
|---|---|
| 1 | Pune |
| 2 | Goa |
| 3 | Delhi |
| 4 | Leh |

**Rates**

| city | rate |
|---|---|
| Pune | 40 |
| Delhi | 60 |
| Leh | 0 |

**Expected output**

**Result**

| order_id | rate |
|---|---|
| 1 | 40 |
| 2 | 50 |
| 3 | 60 |
| 4 | 0 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

LEFT JOIN Rates and fall back to 50 with COALESCE.

</details>

<details><summary>Hint 2</summary>

A rate of 0 is a real rate, not a missing one.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

