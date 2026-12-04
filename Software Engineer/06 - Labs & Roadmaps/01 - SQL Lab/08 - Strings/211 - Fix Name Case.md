# Fix Name Case

*SQL Lab › Strings* · Difficulty: **Easy** · Full Access · Problem #211

Source: https://algorithmxlr8.io/solve-sql/fix-name-case

## Task

The `Users` table stores names typed with random capital letters.

Fix every name so that only its first letter is uppercase and the rest are lowercase.

Return `user_id` and `name`, sorted by user_id.

## Tables

**Users**

| Column | Type |
|---|---|
| user_id (PK) | int |
| name | varchar |

## Example 1

**Input**

**Users**

| user_id | name |
|---|---|
| 1 | aLICE |
| 2 | bOB |
| 3 | KARAN |

**Expected output**

**Result**

| user_id | name |
|---|---|
| 1 | Alice |
| 2 | Bob |
| 3 | Karan |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

SUBSTR(name, 1, 1) is the first letter and SUBSTR(name, 2) is the rest.

</details>

<details><summary>Hint 2</summary>

In SQLite, || joins two strings.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

