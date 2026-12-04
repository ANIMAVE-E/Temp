# Longest Referral Chain

*SQL Lab › CTEs and Recursion* · Difficulty: **Hard** · Full Access · Problem #148

Source: https://algorithmxlr8.io/solve-sql/longest-referral-chain

## Task

The `Users` table stores who referred each user. `referred_by` is NULL for users who joined without a referral. There are no cycles.

A referral chain starts at a user who joined without a referral and continues through the users they referred, then the users those people referred, and so on.

Return a single column `longest_chain` with the number of users in the longest chain.

## Tables

**Users**

| Column | Type |
|---|---|
| user_id (PK) | int |
| referred_by | int |

- referred_by can be NULL.

## Example 1

**Input**

**Users**

| user_id | referred_by |
|---|---|
| 1 | NULL |
| 2 | 1 |
| 3 | 2 |
| 4 | 1 |
| 5 | 4 |
| 6 | 5 |
| 7 | 6 |
| 8 | NULL |
| 9 | 8 |

**Expected output**

**Result**

| longest_chain |
|---|
| 5 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Walk down from every user without a referrer and count the length as you go.

</details>

<details><summary>Hint 2</summary>

The answer is the largest length.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

