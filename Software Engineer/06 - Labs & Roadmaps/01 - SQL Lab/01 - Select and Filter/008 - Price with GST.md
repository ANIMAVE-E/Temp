# Price with GST

*SQL Lab › Select and Filter* · Difficulty: **Easy** · Full Access · Problem #8

Source: https://algorithmxlr8.io/solve-sql/price-with-gst

## Task

The `Products` table stores the price of each product before tax.

Show the price of every product after adding 18 percent GST, rounded to 2 decimal places.

Return `product_id`, `name` and `price_with_gst`. The rows can be in any order.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |
| price | int |

## Example 1

**Input**

**Products**

| product_id | name | price |
|---|---|---|
| 1 | Pen | 10 |
| 2 | Bag | 499 |
| 3 | Lamp | 1250 |

**Expected output**

**Result**

| product_id | name | price_with_gst |
|---|---|---|
| 1 | Pen | 11.8 |
| 2 | Bag | 588.82 |
| 3 | Lamp | 1475 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Adding 18 percent is the same as multiplying by 1.18.

</details>

<details><summary>Hint 2</summary>

Name the computed column with AS.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

