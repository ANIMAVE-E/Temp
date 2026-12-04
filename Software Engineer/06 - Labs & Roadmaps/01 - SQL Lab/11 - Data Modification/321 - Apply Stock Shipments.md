# Apply Stock Shipments

*SQL Lab › Data Modification* · Difficulty: **Hard** · Full Access · Problem #321

Source: https://algorithmxlr8.io/solve-sql/apply-stock-shipments

## Task

The `Inventory` table stores the stock of each product. Each row of `Shipments` is a delivery of a product. A product can get many shipments, and some shipped products are not in Inventory yet.

Apply every shipment to the inventory. If the product is already in Inventory, add its shipped quantity to the stock. If it is not, insert it with the total shipped quantity. Products that were not shipped stay unchanged.

After your statements run, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Inventory**

| Column | Type |
|---|---|
| product_id (PK) | int |
| quantity | int |

**Shipments**

| Column | Type |
|---|---|
| shipment_id (PK) | int |
| product_id | int |
| quantity | int |

## Example 1

**Input**

**Inventory**

| product_id | quantity |
|---|---|
| 1 | 10 |
| 2 | 5 |
| 3 | 0 |

**Shipments**

| shipment_id | product_id | quantity |
|---|---|---|
| 1 | 1 | 5 |
| 2 | 4 | 7 |
| 3 | 1 | 3 |
| 4 | 3 | 2 |

**Expected output**

**Result**

| product_id | quantity |
|---|---|
| 1 | 18 |
| 2 | 5 |
| 3 | 2 |
| 4 | 7 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Total the shipments per product first.

</details>

<details><summary>Hint 2</summary>

SQLite supports INSERT ... ON CONFLICT(product_id) DO UPDATE, often called an upsert.

</details>

<details><summary>Hint 3</summary>

You can also run an UPDATE for existing products and then an INSERT for new ones.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT product_id, quantity FROM Inventory ORDER BY product_id;

