# Closest to the Budget

*SQL Lab › Select and Filter* · Difficulty: **Hard** · Full Access · Problem #28

Source: https://algorithmxlr8.io/solve-sql/closest-to-the-budget

## Task

A customer has a budget of 1000. The `Products` table stores the price of every product.

Find the products whose price is closest to 1000, either above or below it. Report every product tied for the smallest difference.

Return `product_id`, `name` and `price`, sorted by product_id.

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
| 1 | Watch | 950 |
| 2 | Shoes | 1080 |
| 3 | Bag | 1050 |
| 4 | Cap | 400 |

**Expected output**

**Result**

| product_id | name | price |
|---|---|---|
| 1 | Watch | 950 |
| 3 | Bag | 1050 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

ABS(price - 1000) is the distance from the budget.

</details>

<details><summary>Hint 2</summary>

Compare each distance with the smallest one.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

