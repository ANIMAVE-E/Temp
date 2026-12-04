# Duplicate Emails

*SQL Lab › Aggregation* · Difficulty: **Easy** · Full Access · Problem #32

Source: https://algorithmxlr8.io/solve-sql/duplicate-emails

## Task

The `Person` table stores an email for every person. Some emails were entered more than once.

Write a query to report every email that appears more than once.

Return `email`. The rows can be in any order.

## Tables

**Person**

| Column | Type |
|---|---|
| id (PK) | int |
| email | varchar |

## Example 1

**Input**

**Person**

| id | email |
|---|---|
| 1 | asha@mail.in |
| 2 | bobby@mail.in |
| 3 | asha@mail.in |

**Expected output**

**Result**

| email |
|---|
| asha@mail.in |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Group the rows by email.

</details>

<details><summary>Hint 2</summary>

HAVING filters groups after they are counted.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

