# Customers without a Phone

*SQL Lab › Select and Filter* · Difficulty: **Easy** · Full Access · Problem #6

Source: https://algorithmxlr8.io/solve-sql/customers-without-phone

## Task

The `Customers` table stores a phone number for each customer. A missing phone number is stored as NULL. An empty string still counts as a phone number.

Find the customers who have no phone number.

Return `name`. The rows can be in any order.

## Tables

**Customers**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |
| phone | varchar |

- phone can be NULL.

## Example 1

**Input**

**Customers**

| id | name | phone |
|---|---|---|
| 1 | Asha | 98111 |
| 2 | Bilal | NULL |
| 3 | Charu |  |
| 4 | Dev | NULL |

**Expected output**

**Result**

| name |
|---|
| Bilal |
| Dev |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

`phone = NULL` is never true. Use IS NULL.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

