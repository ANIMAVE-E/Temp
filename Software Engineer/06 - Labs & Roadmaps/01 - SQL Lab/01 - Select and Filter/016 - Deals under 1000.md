# Deals under 1000

*SQL Lab › Select and Filter* · Difficulty: **Medium** · Full Access · Problem #16

Source: https://algorithmxlr8.io/solve-sql/deals-under-1000

## Task

The `Products` table stores each product's price and its discount in percent. A NULL discount means no discount.

The final price is the price after the discount. Find the products whose final price is below 1000. Round the final price to 2 decimal places.

Return `product_id`, `name` and `final_price`, sorted by final_price and then by product_id.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |
| price | int |
| discount_pct | int |

- discount_pct can be NULL.

## Example 1

**Input**

**Products**

| product_id | name | price | discount_pct |
|---|---|---|---|
| 1 | Watch | 1200 | 20 |
| 2 | Shoes | 999 | NULL |
| 3 | Jacket | 2500 | 50 |
| 4 | Belt | 1000 | NULL |
| 5 | Cap | 1100 | 10 |

**Expected output**

**Result**

| product_id | name | final_price |
|---|---|---|
| 1 | Watch | 960 |
| 5 | Cap | 990 |
| 2 | Shoes | 999 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

COALESCE(discount_pct, 0) treats a missing discount as 0.

</details>

<details><summary>Hint 2</summary>

Use 100.0 so the division keeps decimals.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

