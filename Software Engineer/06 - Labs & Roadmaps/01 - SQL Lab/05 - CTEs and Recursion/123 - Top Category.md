# Top Category

*SQL Lab › CTEs and Recursion* · Difficulty: **Easy** · Full Access · Problem #123

Source: https://algorithmxlr8.io/solve-sql/top-category-with-cte

## Task

The `Orders` table stores the category and amount of every order.

Find the category with the highest total sales. Exactly one category has the highest total.

Return `category` and `total`.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| category | varchar |
| amount | int |

## Example 1

**Input**

**Orders**

| order_id | category | amount |
|---|---|---|
| 1 | Books | 300 |
| 2 | Toys | 500 |
| 3 | Books | 400 |
| 4 | Shoes | 600 |

**Expected output**

**Result**

| category | total |
|---|---|
| Books | 700 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Put the category totals in a CTE.

</details>

<details><summary>Hint 2</summary>

The CTE can be used again inside a subquery.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

