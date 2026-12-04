# Sales and Returns per Product

*SQL Lab › Joins* · Difficulty: **Hard** · Full Access · Problem #84

Source: https://algorithmxlr8.io/solve-sql/sales-and-returns-per-product

## Task

The `Sales` table stores sales and the `Returns` table stores refunds, both per product. A product can have many sales and many returns.

For every product, report total sales, total returns and net revenue, which is sales minus returns. A product with no sales or no returns has 0 for that part.

Return `name`, `total_sales`, `total_returns` and `net`, sorted by product_id.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |

**Sales**

| Column | Type |
|---|---|
| sale_id (PK) | int |
| product_id | int |
| amount | int |

**Returns**

| Column | Type |
|---|---|
| return_id (PK) | int |
| product_id | int |
| amount | int |

## Example 1

**Input**

**Products**

| product_id | name |
|---|---|
| 1 | Phone |
| 2 | Cover |
| 3 | Charger |

**Sales**

| sale_id | product_id | amount |
|---|---|---|
| 1 | 1 | 10000 |
| 2 | 1 | 12000 |
| 3 | 2 | 500 |
| 4 | 1 | 10000 |

**Returns**

| return_id | product_id | amount |
|---|---|---|
| 1 | 1 | 10000 |
| 2 | 1 | 2000 |
| 3 | 3 | 300 |

**Expected output**

**Result**

| name | total_sales | total_returns | net |
|---|---|---|---|
| Phone | 32000 | 12000 | 20000 |
| Cover | 500 | 0 | 500 |
| Charger | 0 | 300 | -300 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Joining Sales and Returns together repeats rows, so each sum gets multiplied.

</details>

<details><summary>Hint 2</summary>

Total each table on its own first, then join the totals to Products.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

