# Trim Names

*SQL Lab › Strings* · Difficulty: **Easy** · Full Access · Problem #218

Source: https://algorithmxlr8.io/solve-sql/trim-names

## Task

The `Users` table stores names that were saved with extra spaces at the start or the end.

Show every name without the spaces at both ends. Spaces between words stay.

Return `user_id` and `clean_name`, sorted by user_id.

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
| 1 |   Asha |
| 2 | Bilal   |
| 3 |  Charu Sharma  |

**Expected output**

**Result**

| user_id | clean_name |
|---|---|
| 1 | Asha |
| 2 | Bilal |
| 3 | Charu Sharma |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

TRIM removes spaces from both ends only.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

