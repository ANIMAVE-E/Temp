# New Users without a Quick Order

*SQL Lab › Joins* · Difficulty: **Medium** · Full Access · Problem #79

Source: https://algorithmxlr8.io/solve-sql/new-users-without-quick-order

## Task

The `Users` table stores signup dates and the `Orders` table stores orders.

Find the users who signed up in June 2024 and did not place any order within 7 days of signing up, that is on the signup day or in the 7 days after it. Orders placed later do not count.

Return `user_id`, sorted from smallest to largest.

## Tables

**Users**

| Column | Type |
|---|---|
| user_id (PK) | int |
| signup_date | date |

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| user_id | int |
| order_date | date |

## Example 1

**Input**

**Users**

| user_id | signup_date |
|---|---|
| 1 | 2024-06-01 |
| 2 | 2024-06-10 |
| 3 | 2024-06-20 |
| 4 | 2024-05-30 |
| 5 | 2024-06-25 |

**Orders**

| order_id | user_id | order_date |
|---|---|---|
| 1 | 1 | 2024-06-08 |
| 2 | 2 | 2024-06-18 |
| 3 | 3 | 2024-07-15 |
| 4 | 5 | 2024-06-25 |

**Expected output**

**Result**

| user_id |
|---|
| 2 |
| 3 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Put the 7 day window in the ON clause of a LEFT JOIN.

</details>

<details><summary>Hint 2</summary>

date(d, '+7 days') adds days in SQLite.

</details>

<details><summary>Hint 3</summary>

Rows where nothing matched have NULL order columns.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

