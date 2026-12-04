# Customers without Returns

*SQL Lab › Subqueries* · Difficulty: **Easy** · Full Access · Problem #96

Source: https://algorithmxlr8.io/solve-sql/customers-without-returns

## Task

The `Returns` table stores product returns and the customer who made each one.

Find the customers who never returned anything.

Return `name`, sorted alphabetically.

## Tables

**Customers**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| name | varchar |

**Returns**

| Column | Type |
|---|---|
| return_id (PK) | int |
| customer_id | int |
| amount | int |

- customer_id is never NULL.

## Example 1

**Input**

**Customers**

| customer_id | name |
|---|---|
| 1 | Asha |
| 2 | Bilal |
| 3 | Charu |

**Returns**

| return_id | customer_id | amount |
|---|---|---|
| 1 | 2 | 500 |
| 2 | 2 | 100 |

**Expected output**

**Result**

| name |
|---|
| Asha |
| Charu |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

NOT IN with a subquery keeps the customers that are not in the list.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

