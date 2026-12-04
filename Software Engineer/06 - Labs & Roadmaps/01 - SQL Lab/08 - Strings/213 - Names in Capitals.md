# Names in Capitals

*SQL Lab › Strings* · Difficulty: **Easy** · Full Access · Problem #213

Source: https://algorithmxlr8.io/solve-sql/names-in-capitals

## Task

The `Users` table stores user names typed in any case.

Show every name in capital letters.

Return `user_id` and `upper_name`, sorted by user_id.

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
| 1 | asha |
| 2 | Bilal Khan |
| 3 | charu |

**Expected output**

**Result**

| user_id | upper_name |
|---|---|
| 1 | ASHA |
| 2 | BILAL KHAN |
| 3 | CHARU |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

UPPER turns text into capital letters.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

