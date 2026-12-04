# Real Users Only

*SQL Lab › Select and Filter* · Difficulty: **Medium** · Full Access · Problem #19

Source: https://algorithmxlr8.io/solve-sql/real-users-only

## Task

The `Users` table has some test accounts mixed with real users. A test account has an email ending in `@test.com` or a name that contains the word `test` in any letter case.

Find the real users.

Return `user_id`, sorted from smallest to largest.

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
| 1 | Asha | asha@gmail.com |
| 2 | QA Test | qa@company.in |
| 3 | Bilal | bilal@test.com |
| 4 | Charu | charu@testing.in |
| 5 | TEST user | t@yahoo.com |

**Expected output**

**Result**

| user_id |
|---|
| 1 |
| 4 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

LIKE in SQLite ignores letter case for English letters.

</details>

<details><summary>Hint 2</summary>

Both conditions must be false for a real user.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

