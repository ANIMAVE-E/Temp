# Best Contact Number

*SQL Lab › Conditional Logic* · Difficulty: **Easy** · Full Access · Problem #272

Source: https://algorithmxlr8.io/solve-sql/best-contact-number

## Task

The `Contacts` table stores a mobile number and an office number for each contact. Either can be NULL.

For each contact, report the mobile number if there is one, otherwise the office number, otherwise the text `N/A`.

Return `name` and `phone`. The rows can be in any order.

## Tables

**Contacts**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |
| mobile | varchar |
| office | varchar |

- mobile and office can be NULL.

## Example 1

**Input**

**Contacts**

| id | name | mobile | office |
|---|---|---|---|
| 1 | Asha | 98111 | NULL |
| 2 | Ben | NULL | 2244 |
| 3 | Cara | NULL | NULL |
| 4 | Dev | 98222 | 2255 |

**Expected output**

**Result**

| name | phone |
|---|---|
| Asha | 98111 |
| Ben | 2244 |
| Cara | N/A |
| Dev | 98222 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

COALESCE returns its first argument that is not NULL.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

