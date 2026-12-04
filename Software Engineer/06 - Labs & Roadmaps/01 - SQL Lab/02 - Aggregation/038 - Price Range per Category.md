# Price Range per Category

*SQL Lab › Aggregation* · Difficulty: **Easy** · Full Access · Problem #38

Source: https://algorithmxlr8.io/solve-sql/price-range-per-category

## Task

The `Products` table stores the category and price of every product.

For each category, report the lowest and the highest price.

Return `category`, `min_price` and `max_price`, sorted by category.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |
| category | varchar |
| price | int |

## Example 1

**Input**

**Products**

| product_id | name | category | price |
|---|---|---|---|
| 1 | Pen | Stationery | 10 |
| 2 | Notebook | Stationery | 60 |
| 3 | Kettle | Kitchen | 899 |
| 4 | Pan | Kitchen | 650 |
| 5 | Marker | Stationery | 35 |

**Expected output**

**Result**

| category | min_price | max_price |
|---|---|---|
| Kitchen | 650 | 899 |
| Stationery | 10 | 60 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

MIN and MAX work on each group.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

