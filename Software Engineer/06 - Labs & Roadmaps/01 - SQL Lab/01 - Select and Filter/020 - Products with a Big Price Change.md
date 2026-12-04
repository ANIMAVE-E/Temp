# Products with a Big Price Change

*SQL Lab › Select and Filter* · Difficulty: **Medium** · Full Access · Problem #20

Source: https://algorithmxlr8.io/solve-sql/big-price-changes

## Task

The `Products` table stores the old price and the new price of each product. Old prices are never 0.

The change in percent is (new price minus old price) times 100 divided by the old price. Find the products whose price moved up or down by at least 20 percent. Round the change to 2 decimal places.

Return `product_id`, `name` and `change_pct`, sorted by change_pct from highest to lowest and then by product_id.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |
| old_price | int |
| new_price | int |

## Example 1

**Input**

**Products**

| product_id | name | old_price | new_price |
|---|---|---|---|
| 1 | Rice | 100 | 125 |
| 2 | Oil | 200 | 150 |
| 3 | Salt | 50 | 55 |
| 4 | Tea | 300 | 360 |
| 5 | Milk | 60 | 48 |

**Expected output**

**Result**

| product_id | name | change_pct |
|---|---|---|
| 1 | Rice | 25 |
| 4 | Tea | 20 |
| 5 | Milk | -20 |
| 2 | Oil | -25 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

ABS gives the size of the change without its sign.

</details>

<details><summary>Hint 2</summary>

Multiply by 100.0 to avoid integer division.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

