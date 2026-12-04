# Duplicate Usernames Ignoring Case

*SQL Lab › Strings* · Difficulty: **Medium** · Full Access · Problem #229

Source: https://algorithmxlr8.io/solve-sql/duplicate-usernames-ignoring-case

## Task

The `Users` table stores usernames. The app should treat `Asha` and `asha` as the same username, but old data has such clashes.

Find every username that appears more than once when letter case is ignored. Show it in lowercase with the number of accounts using it.

Return `username` and `accounts`, sorted by username.

## Tables

**Users**

| Column | Type |
|---|---|
| user_id (PK) | int |
| username | varchar |

## Example 1

**Input**

**Users**

| user_id | username |
|---|---|
| 1 | Asha |
| 2 | asha |
| 3 | ASHA |
| 4 | bilal |
| 5 | Charu |
| 6 | charu |

**Expected output**

**Result**

| username | accounts |
|---|---|
| asha | 3 |
| charu | 2 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Group by the lowercase username.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

