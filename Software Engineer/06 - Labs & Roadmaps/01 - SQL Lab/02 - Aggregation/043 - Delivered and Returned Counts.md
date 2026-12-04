# Delivered and Returned Counts

*SQL Lab › Aggregation* · Difficulty: **Medium** · Full Access · Problem #43

Source: https://algorithmxlr8.io/solve-sql/delivered-and-returned-counts

## Task

The `Orders` table stores the seller and status of every order. `status` is `delivered`, `returned` or `cancelled`.

For each seller, report the number of delivered orders, the number of returned orders and the total number of orders. Show 0 when a seller has none of a status.

Return `seller`, `delivered`, `returned` and `total_orders`, sorted by seller.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| seller | varchar |
| status | varchar |

## Example 1

**Input**

**Orders**

| order_id | seller | status |
|---|---|---|
| 1 | Ravi Traders | delivered |
| 2 | Ravi Traders | returned |
| 3 | Shree Mart | delivered |
| 4 | Ravi Traders | delivered |
| 5 | Shree Mart | cancelled |
| 6 | Anand Store | cancelled |

**Expected output**

**Result**

| seller | delivered | returned | total_orders |
|---|---|---|---|
| Anand Store | 0 | 0 | 1 |
| Ravi Traders | 2 | 1 | 3 |
| Shree Mart | 1 | 0 | 2 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

SUM(CASE WHEN condition THEN 1 ELSE 0 END) counts only the rows that match.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

