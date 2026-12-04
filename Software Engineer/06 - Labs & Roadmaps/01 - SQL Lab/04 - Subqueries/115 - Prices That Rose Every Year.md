# Prices That Rose Every Year

*SQL Lab › Subqueries* · Difficulty: **Hard** · Full Access · Problem #115

Source: https://algorithmxlr8.io/solve-sql/prices-that-rose-every-year

## Task

The `PriceHistory` table stores the price of each product per year. A product has a row for every year between its first and last year, with no gaps.

Find the products whose price went up every year compared with the year before. A product needs at least two years of history.

Return `product_id`, sorted from smallest to largest.

## Tables

**PriceHistory**

| Column | Type |
|---|---|
| product_id (PK) | int |
| year (PK) | int |
| price | int |

## Example 1

**Input**

**PriceHistory**

| product_id | year | price |
|---|---|---|
| 1 | 2021 | 100 |
| 1 | 2022 | 110 |
| 1 | 2023 | 130 |
| 2 | 2021 | 50 |
| 2 | 2022 | 50 |
| 2 | 2023 | 60 |
| 3 | 2023 | 40 |
| 4 | 2022 | 90 |
| 4 | 2023 | 80 |
| 5 | 2020 | 10 |
| 5 | 2021 | 20 |

**Expected output**

**Result**

| product_id |
|---|
| 1 |
| 5 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Pair each year with the next year of the same product.

</details>

<details><summary>Hint 2</summary>

A product qualifies when no such pair shows a price that stayed the same or fell.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

