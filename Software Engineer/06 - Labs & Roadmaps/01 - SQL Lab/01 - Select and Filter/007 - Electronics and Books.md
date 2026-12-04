# Electronics and Books

*SQL Lab › Select and Filter* · Difficulty: **Easy** · Full Access · Problem #7

Source: https://algorithmxlr8.io/solve-sql/electronics-and-books

## Task

The `Products` table stores the category of each product.

Find the products in the `Electronics` or `Books` category. Category names must match exactly.

Return `product_id` and `name`. The rows can be in any order.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |
| category | varchar |

## Example 1

**Input**

**Products**

| product_id | name | category |
|---|---|---|
| 1 | Earphones | Electronics |
| 2 | Notebook | Stationery |
| 3 | Atomic Habits | Books |
| 4 | Kettle | Kitchen |
| 5 | Charger | Electronics |

**Expected output**

**Result**

| product_id | name |
|---|---|
| 1 | Earphones |
| 3 | Atomic Habits |
| 5 | Charger |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

IN checks a value against a list.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

