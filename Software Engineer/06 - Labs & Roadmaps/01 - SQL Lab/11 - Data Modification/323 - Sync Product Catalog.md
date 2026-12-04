# Sync Product Catalog

*SQL Lab › Data Modification* · Difficulty: **Hard** · Full Access · Problem #323

Source: https://algorithmxlr8.io/solve-sql/sync-product-catalog

## Task

`Feed` is the latest full catalog from the supplier. Bring `Products` in line with it:

- A product in both tables gets the feed's name and price, keeps its stock and becomes active (`active` = 1).
- A product only in Feed is inserted with stock 0 and active 1.
- A product missing from Feed is kept but marked inactive (`active` = 0).

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |
| price | int |
| stock | int |
| active | int |

**Feed**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |
| price | int |

## Example 1

**Input**

**Products**

| product_id | name | price | stock | active |
|---|---|---|---|---|
| 1 | Pen | 10 | 100 | 1 |
| 2 | Ink | 25 | 0 | 1 |
| 3 | Pad | 40 | 12 | 0 |
| 4 | Clip | 3 | 500 | 1 |

**Feed**

| product_id | name | price |
|---|---|---|
| 1 | Gel Pen | 12 |
| 3 | Pad | 38 |
| 5 | Tape | 15 |

**Expected output**

**Result**

| product_id | name | price | stock | active |
|---|---|---|---|---|
| 1 | Gel Pen | 12 | 100 | 1 |
| 2 | Ink | 25 | 0 | 0 |
| 3 | Pad | 38 | 12 | 1 |
| 4 | Clip | 3 | 500 | 0 |
| 5 | Tape | 15 | 0 | 1 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

First mark the products missing from Feed as inactive.

</details>

<details><summary>Hint 2</summary>

Then upsert the feed: INSERT ... SELECT ... ON CONFLICT DO UPDATE.

</details>

<details><summary>Hint 3</summary>

SQLite needs a WHERE clause (even WHERE true) on the SELECT before ON CONFLICT.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT product_id, name, price, stock, active FROM Products ORDER BY product_id;

