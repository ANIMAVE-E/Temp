# Pricier than Every Book

*SQL Lab › Subqueries* · Difficulty: **Medium** · Full Access · Problem #109

Source: https://algorithmxlr8.io/solve-sql/pricier-than-every-book

## Task

The `Products` table stores the category and price of every product. There is at least one product in the `Books` category.

Find the products outside the Books category that cost more than every book.

Return `name`, sorted alphabetically.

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
| 1 | Gita | Books | 300 |
| 2 | Atlas | Books | 900 |
| 3 | Pen | Stationery | 50 |
| 4 | Lamp | Home | 1200 |
| 5 | Kettle | Home | 900 |
| 6 | Speaker | Electronics | 2500 |

**Expected output**

**Result**

| name |
|---|
| Lamp |
| Speaker |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

More than every book means more than the most expensive book.

</details>

<details><summary>Hint 2</summary>

SQLite has no ALL keyword, so compare with MAX.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

