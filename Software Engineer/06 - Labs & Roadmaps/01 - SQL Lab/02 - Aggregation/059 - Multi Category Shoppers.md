# Multi Category Shoppers

*SQL Lab › Aggregation* · Difficulty: **Hard** · Full Access · Problem #59

Source: https://algorithmxlr8.io/solve-sql/multi-category-shoppers

## Task

The `Orders` table stores the category and amount of every order.

Find the customers who bought from at least 3 different categories and whose biggest category makes up less than 50 percent of their total spend.

Return `customer_id`, sorted from smallest to largest.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer_id | int |
| category | varchar |
| amount | int |

## Example 1

**Input**

**Orders**

| order_id | customer_id | category | amount |
|---|---|---|---|
| 1 | 1 | Books | 300 |
| 2 | 1 | Toys | 300 |
| 3 | 1 | Shoes | 400 |
| 4 | 2 | Books | 100 |
| 5 | 2 | Toys | 100 |
| 6 | 2 | Mobiles | 900 |
| 7 | 3 | Books | 500 |
| 8 | 3 | Toys | 500 |
| 9 | 4 | Books | 200 |
| 10 | 4 | Toys | 200 |
| 11 | 4 | Shoes | 100 |
| 12 | 4 | Shoes | 100 |

**Expected output**

**Result**

| customer_id |
|---|
| 1 |
| 4 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

First total each customer's spend per category.

</details>

<details><summary>Hint 2</summary>

Then group again per customer to get the number of categories, the biggest category and the total.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

