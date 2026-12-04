# All Contact Emails

*SQL Lab › Set Operations* · Difficulty: **Easy** · Full Access · Problem #181

Source: https://algorithmxlr8.io/solve-sql/all-contact-emails

## Task

The `Customers` and `Suppliers` tables both store email addresses. Some emails appear in both tables or more than once.

Build one list of every distinct email from both tables.

Return `email`, sorted alphabetically.

## Tables

**Customers**

| Column | Type |
|---|---|
| id (PK) | int |
| email | varchar |

**Suppliers**

| Column | Type |
|---|---|
| id (PK) | int |
| email | varchar |

## Example 1

**Input**

**Customers**

| id | email |
|---|---|
| 1 | asha@shop.in |
| 2 | dev@shop.in |

**Suppliers**

| id | email |
|---|---|
| 1 | bulk@trade.in |
| 2 | asha@shop.in |

**Expected output**

**Result**

| email |
|---|
| asha@shop.in |
| bulk@trade.in |
| dev@shop.in |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

UNION removes duplicates and UNION ALL keeps them.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

