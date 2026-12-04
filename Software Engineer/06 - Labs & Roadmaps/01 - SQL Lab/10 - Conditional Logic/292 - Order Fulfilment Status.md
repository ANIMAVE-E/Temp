# Order Fulfilment Status

*SQL Lab › Conditional Logic* · Difficulty: **Hard** · Full Access · Problem #292

Source: https://algorithmxlr8.io/solve-sql/order-fulfilment-status

## Task

The `OrderItems` table stores the items of each order with a status of `pending`, `shipped`, `delivered` or `cancelled`.

Derive one status per order, checking the rules in this order:

- `Empty` when the order has no items
- `Cancelled` when every item is cancelled
- `Delivered` when at least one item is delivered and no item is pending or shipped
- `Partially delivered` when at least one item is delivered
- `In transit` when at least one item is shipped
- `Pending` otherwise

Return `order_id` and `status`, sorted by order_id.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer | varchar |

**OrderItems**

| Column | Type |
|---|---|
| item_id (PK) | int |
| order_id | int |
| status | varchar |

## Example 1

**Input**

**Orders**

| order_id | customer |
|---|---|
| 1 | Asha |
| 2 | Bilal |
| 3 | Charu |
| 4 | Dev |
| 5 | Esha |
| 6 | Farah |
| 7 | Gopal |

**OrderItems**

| item_id | order_id | status |
|---|---|---|
| 1 | 1 | delivered |
| 2 | 1 | delivered |
| 3 | 2 | delivered |
| 4 | 2 | cancelled |
| 5 | 3 | delivered |
| 6 | 3 | pending |
| 7 | 4 | shipped |
| 8 | 4 | pending |
| 9 | 5 | cancelled |
| 10 | 5 | cancelled |
| 11 | 7 | pending |

**Expected output**

**Result**

| order_id | status |
|---|---|
| 1 | Delivered |
| 2 | Delivered |
| 3 | Partially delivered |
| 4 | In transit |
| 5 | Cancelled |
| 6 | Empty |
| 7 | Pending |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

LEFT JOIN so orders without items stay.

</details>

<details><summary>Hint 2</summary>

Count each kind of item with SUM(condition), then check the rules in order with CASE.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

