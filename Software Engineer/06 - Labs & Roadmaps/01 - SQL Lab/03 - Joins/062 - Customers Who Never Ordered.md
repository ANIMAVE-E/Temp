# Customers Who Never Ordered

*SQL Lab › Joins* · Difficulty: **Easy** · Full Access · Problem #62

Source: https://algorithmxlr8.io/solve-sql/customers-without-orders

## Task

The `Customers` table stores every customer. The `Orders` table stores every order and the id of the customer who placed it.

Write a query to find the customers who have never placed an order.

Return `customer` with the customer's name. The rows can be in any order.

## Tables

**Customers**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |

**Orders**

| Column | Type |
|---|---|
| id (PK) | int |
| customer_id | int |

## Example 1

**Input**

**Customers**

| id | name |
|---|---|
| 1 | Rahul |
| 2 | Sneha |
| 3 | Aman |
| 4 | Pooja |

**Orders**

| id | customer_id |
|---|---|
| 1 | 3 |
| 2 | 1 |

**Expected output**

**Result**

| customer |
|---|
| Sneha |
| Pooja |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

LEFT JOIN Orders onto Customers.

</details>

<details><summary>Hint 2</summary>

Customers without orders have NULL in every Orders column.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

