# Top 3 Bestsellers

*SQL Lab › Advanced Interview Problems* · Difficulty: **Easy** · Full Access · Problem #331

Source: https://algorithmxlr8.io/solve-sql/top-three-bestsellers

## Task

The `Sales` table stores every sale with the product and the quantity.

Find the three products with the highest total quantity sold. No two products have the same total.

Return `product` and `total_quantity`, sorted by total_quantity from highest to lowest.

## Tables

**Sales**

| Column | Type |
|---|---|
| sale_id (PK) | int |
| product | varchar |
| quantity | int |

## Example 1

**Input**

**Sales**

| sale_id | product | quantity |
|---|---|---|
| 1 | Pen | 10 |
| 2 | Pad | 4 |
| 3 | Ink | 7 |
| 4 | Pen | 5 |
| 5 | Clip | 2 |
| 6 | Pad | 9 |

**Expected output**

**Result**

| product | total_quantity |
|---|---|
| Pen | 15 |
| Pad | 13 |
| Ink | 7 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Total per product, sort the totals, and keep the first 3 rows.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

