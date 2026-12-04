# Names Starting with S

*SQL Lab › Strings* · Difficulty: **Easy** · Full Access · Problem #219

Source: https://algorithmxlr8.io/solve-sql/names-starting-with-s

## Task

The `Customers` table stores customer names. Some names were typed in lowercase.

Find the customers whose name starts with the letter S, in any case.

Return `name`. The rows can be in any order.

## Tables

**Customers**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| name | varchar |

## Example 1

**Input**

**Customers**

| customer_id | name |
|---|---|
| 1 | Sneha |
| 2 | sahil |
| 3 | Asha |
| 4 | Suresh |
| 5 | Kishore |

**Expected output**

**Result**

| name |
|---|
| Sneha |
| sahil |
| Suresh |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

LIKE 's%' matches text that starts with s, and SQLite's LIKE ignores case.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

