# Average Selling Price

*SQL Lab › Advanced Interview Problems* · Difficulty: **Medium** · Full Access · Problem #342

Source: https://algorithmxlr8.io/solve-sql/average-selling-price

## Task

`Prices` stores the price of each product for date ranges that do not overlap. `UnitsSold` stores how many units were sold on each date.

The average selling price of a product is its total revenue divided by its total units sold, rounded to 2 decimal places. A product that sold nothing has an average of 0.

Return `product_id` and `average_price`, sorted by product_id.

## Tables

**Prices**

| Column | Type |
|---|---|
| product_id (PK) | int |
| start_date (PK) | date |
| end_date | date |
| price | int |

**UnitsSold**

| Column | Type |
|---|---|
| product_id | int |
| purchase_date | date |
| units | int |

## Example 1

**Input**

**Prices**

| product_id | start_date | end_date | price |
|---|---|---|---|
| 1 | 2024-02-17 | 2024-02-28 | 5 |
| 1 | 2024-03-01 | 2024-03-22 | 20 |
| 2 | 2024-02-01 | 2024-02-20 | 15 |
| 2 | 2024-02-21 | 2024-03-31 | 30 |
| 3 | 2024-02-21 | 2024-03-31 | 30 |

**UnitsSold**

| product_id | purchase_date | units |
|---|---|---|
| 1 | 2024-02-25 | 100 |
| 1 | 2024-03-01 | 15 |
| 2 | 2024-02-10 | 200 |
| 2 | 2024-03-22 | 30 |

**Expected output**

**Result**

| product_id | average_price |
|---|---|
| 1 | 6.96 |
| 2 | 16.96 |
| 3 | 0 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Join each sale to the price range that contains its date.

</details>

<details><summary>Hint 2</summary>

LEFT JOIN keeps products with no sales, and COALESCE turns their NULL into 0.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

