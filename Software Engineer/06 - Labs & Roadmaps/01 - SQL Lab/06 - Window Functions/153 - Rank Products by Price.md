# Rank Products by Price

*SQL Lab › Window Functions* · Difficulty: **Easy** · Full Access · Problem #153

Source: https://algorithmxlr8.io/solve-sql/rank-products-by-price

## Task

The `Products` table stores the price of every product.

Rank the products from most to least expensive. Products with the same price share a rank, and the next rank skips numbers, for example 1, 1, 3.

Return `name`, `price` and `price_rank`, sorted by price_rank and then by name.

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
| 1 | Phone | 20000 |
| 2 | Watch | 5000 |
| 3 | Tablet | 20000 |
| 4 | Cable | 300 |
| 5 | Mouse | 5000 |

**Expected output**

**Result**

| name | price | price_rank |
|---|---|---|
| Phone | 20000 | 1 |
| Tablet | 20000 | 1 |
| Mouse | 5000 | 3 |
| Watch | 5000 | 3 |
| Cable | 300 | 5 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

RANK() leaves gaps after ties.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

