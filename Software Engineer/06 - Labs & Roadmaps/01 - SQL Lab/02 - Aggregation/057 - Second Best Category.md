# Second Best Category

*SQL Lab › Aggregation* · Difficulty: **Hard** · Full Access · Problem #57

Source: https://algorithmxlr8.io/solve-sql/second-best-category

## Task

The `Sales` table stores sales with their category and amount.

Find the category or categories with the second highest total revenue. If several categories share the highest total, the second highest is the next smaller total. If there is no second highest total, return no rows.

Return `category` and `revenue`, sorted by category.

## Tables

**Sales**

| Column | Type |
|---|---|
| sale_id (PK) | int |
| category | varchar |
| amount | int |

## Example 1

**Input**

**Sales**

| sale_id | category | amount |
|---|---|---|
| 1 | Mobiles | 500 |
| 2 | Books | 200 |
| 3 | Mobiles | 300 |
| 4 | Toys | 400 |
| 5 | Books | 200 |
| 6 | Shoes | 800 |

**Expected output**

**Result**

| category | revenue |
|---|---|
| Books | 400 |
| Toys | 400 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Total the revenue per category first.

</details>

<details><summary>Hint 2</summary>

Take the second value from the distinct totals.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

