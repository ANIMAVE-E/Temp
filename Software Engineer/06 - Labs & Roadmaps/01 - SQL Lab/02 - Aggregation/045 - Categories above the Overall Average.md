# Categories above the Overall Average

*SQL Lab › Aggregation* · Difficulty: **Medium** · Full Access · Problem #45

Source: https://algorithmxlr8.io/solve-sql/categories-above-overall-average

## Task

The `Products` table stores the category and price of every product.

Find the categories whose average price is higher than the average price of all products.

Return `category` and `avg_price` rounded to 2 decimal places. The rows can be in any order.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| category | varchar |
| price | int |

## Example 1

**Input**

**Products**

| product_id | category | price |
|---|---|---|
| 1 | Mobiles | 15000 |
| 2 | Mobiles | 25000 |
| 3 | Books | 300 |
| 4 | Books | 500 |
| 5 | Laptops | 60000 |
| 6 | Toys | 800 |

**Expected output**

**Result**

| category | avg_price |
|---|---|
| Laptops | 60000 |
| Mobiles | 20000 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

HAVING can compare a group's average with a subquery.

</details>

<details><summary>Hint 2</summary>

The overall average is over all products, not over the category averages.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

