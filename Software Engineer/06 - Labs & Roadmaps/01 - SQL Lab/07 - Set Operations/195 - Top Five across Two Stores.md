# Top Five across Two Stores

*SQL Lab › Set Operations* · Difficulty: **Medium** · Full Access · Problem #195

Source: https://algorithmxlr8.io/solve-sql/top-five-across-two-stores

## Task

`StoreA` and `StoreB` store the sales of products in two stores. The same product can be sold in both.

Combine both stores and find the 5 rows with the most sales. Break ties by store (A before B) and then by product.

Return `store`, `product` and `sales` in that order.

## Tables

**StoreA**

| Column | Type |
|---|---|
| product (PK) | varchar |
| sales | int |

**StoreB**

| Column | Type |
|---|---|
| product (PK) | varchar |
| sales | int |

## Example 1

**Input**

**StoreA**

| product | sales |
|---|---|
| Pen | 50 |
| Ink | 90 |
| Pad | 30 |

**StoreB**

| product | sales |
|---|---|
| Pen | 90 |
| Mug | 70 |
| Cap | 10 |
| Bag | 60 |

**Expected output**

**Result**

| store | product | sales |
|---|---|---|
| A | Ink | 90 |
| B | Pen | 90 |
| B | Mug | 70 |
| B | Bag | 60 |
| A | Pen | 50 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

ORDER BY and LIMIT after a UNION ALL apply to the combined result.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

