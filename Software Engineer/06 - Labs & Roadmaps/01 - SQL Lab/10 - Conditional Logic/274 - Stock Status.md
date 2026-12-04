# Stock Status

*SQL Lab › Conditional Logic* · Difficulty: **Easy** · Full Access · Problem #274

Source: https://algorithmxlr8.io/solve-sql/stock-status

## Task

The `Products` table stores the quantity in stock of each product.

Label each product: `Out of stock` when the quantity is 0, `Low` from 1 to 10, and `In stock` above 10.

Return `name` and `status`, sorted by product_id.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |
| qty | int |

## Example 1

**Input**

**Products**

| product_id | name | qty |
|---|---|---|
| 1 | Pen | 0 |
| 2 | Ink | 5 |
| 3 | Pad | 10 |
| 4 | Clip | 11 |

**Expected output**

**Result**

| name | status |
|---|---|
| Pen | Out of stock |
| Ink | Low |
| Pad | Low |
| Clip | In stock |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

CASE checks its conditions from top to bottom and stops at the first true one.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

