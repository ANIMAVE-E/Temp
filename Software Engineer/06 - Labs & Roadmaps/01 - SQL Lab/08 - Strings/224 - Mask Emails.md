# Mask Emails

*SQL Lab › Strings* · Difficulty: **Medium** · Full Access · Problem #224

Source: https://algorithmxlr8.io/solve-sql/mask-emails

## Task

The `Users` table stores email addresses.

Mask every email by keeping its first character, then writing five asterisks, then keeping everything from the `@` to the end. For example `asha@mail.in` becomes `a*****@mail.in`.

Return `user_id` and `masked`, sorted by user_id.

## Tables

**Users**

| Column | Type |
|---|---|
| user_id (PK) | int |
| email | varchar |

## Example 1

**Input**

**Users**

| user_id | email |
|---|---|
| 1 | asha@mail.in |
| 2 | b@x.in |
| 3 | charu.sharma@gmail.com |

**Expected output**

**Result**

| user_id | masked |
|---|---|
| 1 | a*****@mail.in |
| 2 | b*****@x.in |
| 3 | c*****@gmail.com |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

INSTR(email, '@') finds the position of @.

</details>

<details><summary>Hint 2</summary>

SUBSTR with only a start position keeps the rest of the text.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

