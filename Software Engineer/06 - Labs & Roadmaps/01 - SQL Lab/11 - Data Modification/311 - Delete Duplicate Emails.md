# Delete Duplicate Emails

*SQL Lab › Data Modification* · Difficulty: **Medium** · Full Access · Problem #311

Source: https://algorithmxlr8.io/solve-sql/delete-duplicate-emails

## Task

The `Person` table has some repeated email addresses.

Delete the duplicate rows so that each email is kept only once, on the row with the smallest id.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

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
| 1 | john@mail.in |
| 2 | bob@mail.in |
| 3 | john@mail.in |

**Expected output**

**Result**

| id | email |
|---|---|
| 1 | john@mail.in |
| 2 | bob@mail.in |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Find the smallest id for each email with GROUP BY.

</details>

<details><summary>Hint 2</summary>

Delete every row whose id is not one of those.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT id, email FROM Person ORDER BY id;

