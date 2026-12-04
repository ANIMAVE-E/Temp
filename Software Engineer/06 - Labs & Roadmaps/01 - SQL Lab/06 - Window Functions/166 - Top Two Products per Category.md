# Top Two Products per Category

*SQL Lab › Window Functions* · Difficulty: **Medium** · Full Access · Problem #166

Source: https://algorithmxlr8.io/solve-sql/top-two-products-per-category

## Task

The `Products` table stores the sales of every product.

For each category, find the 2 products with the most sales. When products tie, the one whose name comes first alphabetically ranks higher.

Return `category`, `name` and `sales`, sorted by category, then sales from highest to lowest and then name.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |
| category | varchar |
| sales | int |

## Example 1

**Input**

**Products**

| product_id | name | category | sales |
|---|---|---|---|
| 1 | iPhone | Mobiles | 900 |
| 2 | Pixel | Mobiles | 400 |
| 3 | Galaxy | Mobiles | 400 |
| 4 | Gita | Books | 100 |
| 5 | Atlas | Books | 300 |
| 6 | Kettle | Home | 50 |

**Expected output**

**Result**

| category | name | sales |
|---|---|---|
| Books | Atlas | 300 |
| Books | Gita | 100 |
| Home | Kettle | 50 |
| Mobiles | iPhone | 900 |
| Mobiles | Galaxy | 400 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Number the products of each category by sales and name.

</details>

<details><summary>Hint 2</summary>

Keep rows numbered 1 and 2.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

