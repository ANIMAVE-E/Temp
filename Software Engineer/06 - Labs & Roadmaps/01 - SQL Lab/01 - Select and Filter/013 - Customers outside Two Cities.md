# Customers outside Two Cities

*SQL Lab › Select and Filter* · Difficulty: **Medium** · Full Access · Problem #13

Source: https://algorithmxlr8.io/solve-sql/customers-outside-two-cities

## Task

The `Customers` table stores the city of each customer. The city is NULL when it is not known.

Find the customers who do not live in Mumbai or Delhi. Customers with an unknown city must be included.

Return `name`. The rows can be in any order.

## Tables

**Customers**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |
| city | varchar |

- city can be NULL.

## Example 1

**Input**

**Customers**

| id | name | city |
|---|---|---|
| 1 | Asha | Mumbai |
| 2 | Bilal | Pune |
| 3 | Charu | NULL |
| 4 | Dev | Delhi |
| 5 | Esha | Chennai |

**Expected output**

**Result**

| name |
|---|
| Bilal |
| Charu |
| Esha |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

`NULL NOT IN (...)` is not true, so NULL cities are dropped by NOT IN alone.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

