# Company Email Users

*SQL Lab › Strings* · Difficulty: **Easy** · Full Access · Problem #212

Source: https://algorithmxlr8.io/solve-sql/company-email-users

## Task

The `Users` table stores each user's email address. Letter case is not consistent.

Find the users whose email address ends with `@algorithmxlr8.io`, ignoring letter case.

Return `user_id` and `name`. The rows can be in any order.

## Tables

**Users**

| Column | Type |
|---|---|
| user_id (PK) | int |
| name | varchar |
| email | varchar |

## Example 1

**Input**

**Users**

| user_id | name | email |
|---|---|---|
| 1 | Asha | asha@algorithmxlr8.io |
| 2 | Ben | ben@gmail.com |
| 3 | Cara | cara@ALGORITHMXLR8.IO |
| 4 | Dev | dev@algorithmxlr8.io.fake.com |

**Expected output**

**Result**

| user_id | name |
|---|---|
| 1 | Asha |
| 3 | Cara |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

% in LIKE matches any number of characters.

</details>

<details><summary>Hint 2</summary>

In SQLite, LIKE ignores letter case for English letters.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

