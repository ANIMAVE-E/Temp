# Orders with Customer Names

*SQL Lab › Joins* · Difficulty: **Easy** · Full Access · Problem #65

Source: https://algorithmxlr8.io/solve-sql/orders-with-customer-names

## Task

The `Customers` table stores customers and the `Orders` table stores their orders. Every order belongs to an existing customer.

Report every order with the name of the customer who placed it.

Return `order_id`, `name` and `amount`. The rows can be in any order.

## Tables

**Customers**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| name | varchar |
| city | varchar |

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer_id | int |
| amount | int |

## Example 1

**Input**

**Customers**

| customer_id | name | city |
|---|---|---|
| 1 | Asha | Pune |
| 2 | Bilal | Delhi |
| 3 | Charu | Agra |

**Orders**

| order_id | customer_id | amount |
|---|---|---|
| 10 | 2 | 500 |
| 11 | 1 | 250 |
| 12 | 2 | 100 |

**Expected output**

**Result**

| order_id | name | amount |
|---|---|---|
| 10 | Bilal | 500 |
| 11 | Asha | 250 |
| 12 | Bilal | 100 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

JOIN the two tables on customer_id.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

