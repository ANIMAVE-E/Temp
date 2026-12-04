# Spending by Platform

*SQL Lab › Set Operations* · Difficulty: **Hard** · Full Access · Problem #201

Source: https://algorithmxlr8.io/solve-sql/web-and-app-spenders

## Task

The `Spending` table stores how much each user spent on the web site or the app on each date.

For each date, report how many users spent only on the web, only on the app, and on both, along with the total amount spent by each group. Every date in the table must have all three rows (`web`, `app` and `both`), with 0 users and 0 amount when a group is empty.

Return `spend_date`, `platform`, `total_amount` and `total_users`. The rows can be in any order.

## Tables

**Spending**

| Column | Type |
|---|---|
| user_id (PK) | int |
| spend_date (PK) | date |
| platform (PK) | varchar |
| amount | int |

- platform is web or app.

## Example 1

**Input**

**Spending**

| user_id | spend_date | platform | amount |
|---|---|---|---|
| 1 | 2024-07-01 | app | 100 |
| 1 | 2024-07-01 | web | 100 |
| 2 | 2024-07-01 | app | 100 |
| 3 | 2024-07-01 | web | 100 |
| 1 | 2024-07-02 | app | 100 |
| 2 | 2024-07-02 | app | 100 |

**Expected output**

**Result**

| spend_date | platform | total_amount | total_users |
|---|---|---|---|
| 2024-07-01 | app | 100 | 1 |
| 2024-07-01 | both | 200 | 1 |
| 2024-07-01 | web | 100 | 1 |
| 2024-07-02 | app | 200 | 2 |
| 2024-07-02 | both | 0 | 0 |
| 2024-07-02 | web | 0 | 0 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

First label each user on each date as web, app or both.

</details>

<details><summary>Hint 2</summary>

Build every (date, platform) pair with UNION ALL and a CROSS JOIN, then LEFT JOIN the labelled users.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

