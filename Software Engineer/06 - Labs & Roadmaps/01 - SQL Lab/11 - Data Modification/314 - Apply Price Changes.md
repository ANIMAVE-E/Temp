# Apply Price Changes

*SQL Lab › Data Modification* · Difficulty: **Medium** · Full Access · Problem #314

Source: https://algorithmxlr8.io/solve-sql/apply-price-changes

## Task

The `PriceChanges` table stores the new price of some products. Set each of those products to its new price. Products without a change keep their current price, and changes for products that do not exist are ignored.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |
| price | int |

**PriceChanges**

| Column | Type |
|---|---|
| product_id (PK) | int |
| new_price | int |

## Example 1

**Input**

**Products**

| product_id | name | price |
|---|---|---|
| 1 | Pen | 10 |
| 2 | Ink | 25 |
| 3 | Pad | 40 |

**PriceChanges**

| product_id | new_price |
|---|---|
| 2 | 30 |
| 3 | 35 |
| 9 | 99 |

**Expected output**

**Result**

| product_id | name | price |
|---|---|---|
| 1 | Pen | 10 |
| 2 | Ink | 30 |
| 3 | Pad | 35 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Without a WHERE clause, products with no change would get NULL from the subquery.

</details>

<details><summary>Hint 2</summary>

UPDATE ... FROM PriceChanges also works in SQLite.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT product_id, name, price FROM Products ORDER BY product_id;

