# Long Usernames

*SQL Lab › Strings* · Difficulty: **Easy** · Full Access · Problem #214

Source: https://algorithmxlr8.io/solve-sql/long-usernames

## Task

The `Users` table stores the username of each user.

Find the usernames that are longer than 8 characters.

Return `username` and `length`, sorted by length from longest to shortest and then by username.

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
| 1 | asha_rao |
| 2 | bilal_khan_99 |
| 3 | dev |
| 4 | charu.sharma |
| 5 | esha12345 |

**Expected output**

**Result**

| username | length |
|---|---|
| bilal_khan_99 | 13 |
| charu.sharma | 12 |
| esha12345 | 9 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

LENGTH counts the characters of a text.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

