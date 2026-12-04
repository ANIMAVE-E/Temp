# Products Leading Their Category

*SQL Lab › CTEs and Recursion* · Difficulty: **Medium** · Full Access · Problem #136

Source: https://algorithmxlr8.io/solve-sql/products-leading-their-category

## Task

The `Sales` table stores each sale with its product, category and amount.

Find the products whose total sales make up at least half of their category's total sales.

Return `product`, `category` and `share_pct` rounded to 2 decimal places, sorted by category and then by product.

## Tables

**Sales**

| Column | Type |
|---|---|
| sale_id (PK) | int |
| product | varchar |
| category | varchar |
| amount | int |

## Example 1

**Input**

**Sales**

| sale_id | product | category | amount |
|---|---|---|---|
| 1 | iPhone | Mobiles | 700 |
| 2 | Pixel | Mobiles | 200 |
| 3 | iPhone | Mobiles | 100 |
| 4 | Gita | Books | 50 |
| 5 | Atlas | Books | 50 |
| 6 | Kettle | Home | 30 |

**Expected output**

**Result**

| product | category | share_pct |
|---|---|---|
| Atlas | Books | 50 |
| Gita | Books | 50 |
| Kettle | Home | 100 |
| iPhone | Mobiles | 80 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

One CTE totals each product and a second CTE totals each category from the first one.

</details>

<details><summary>Hint 2</summary>

Join the two CTEs.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

