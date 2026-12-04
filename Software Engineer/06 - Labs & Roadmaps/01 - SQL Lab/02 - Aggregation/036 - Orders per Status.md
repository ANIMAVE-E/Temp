# Orders per Status

*SQL Lab › Aggregation* · Difficulty: **Easy** · Full Access · Problem #36

Source: https://algorithmxlr8.io/solve-sql/orders-per-status

## Task

The `Orders` table stores the current status of every order.

Count the orders in each status.

Return `status` and `order_count`, sorted by order_count from highest to lowest and then by status.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| status | varchar |

## Example 1

**Input**

**Orders**

| order_id | status |
|---|---|
| 1 | delivered |
| 2 | shipped |
| 3 | delivered |
| 4 | cancelled |
| 5 | shipped |
| 6 | delivered |

**Expected output**

**Result**

| status | order_count |
|---|---|
| delivered | 3 |
| shipped | 2 |
| cancelled | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

GROUP BY status gives one row per status.

</details>

<details><summary>Hint 2</summary>

Sort by the count first and break ties by status.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

