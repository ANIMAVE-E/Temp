# Bought a Laptop and Mouse but No Keyboard

*SQL Lab › Joins* · Difficulty: **Hard** · Full Access · Problem #88

Source: https://algorithmxlr8.io/solve-sql/bought-laptop-and-mouse-not-keyboard

## Task

The `Orders` table stores the product of every order.

Find the customers who bought both a `Laptop` and a `Mouse` but never bought a `Keyboard`.

Return `name`, sorted alphabetically.

## Tables

**Customers**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| name | varchar |

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer_id | int |
| product | varchar |

## Example 1

**Input**

**Customers**

| customer_id | name |
|---|---|
| 1 | Asha |
| 2 | Bilal |
| 3 | Charu |
| 4 | Dev |

**Orders**

| order_id | customer_id | product |
|---|---|---|
| 1 | 1 | Laptop |
| 2 | 1 | Mouse |
| 3 | 2 | Laptop |
| 4 | 2 | Mouse |
| 5 | 2 | Keyboard |
| 6 | 3 | Laptop |
| 7 | 4 | Mouse |
| 8 | 4 | Laptop |
| 9 | 4 | Laptop |

**Expected output**

**Result**

| name |
|---|
| Asha |
| Dev |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

This is two semi joins and one anti join.

</details>

<details><summary>Hint 2</summary>

EXISTS and NOT EXISTS express them clearly. Conditional counts in a GROUP BY work too.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

