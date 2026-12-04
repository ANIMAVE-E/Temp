# Coupons Valid on a Date

*SQL Lab › Select and Filter* · Difficulty: **Hard** · Full Access · Problem #29

Source: https://algorithmxlr8.io/solve-sql/coupons-valid-on-a-date

## Task

The `Coupons` table stores discount coupons. A NULL `valid_from` means the coupon has no start date and a NULL `valid_to` means it never expires.

A coupon can be used on 2024-08-15 when it is active (`active` is 1), it starts on or before that day, and it ends on or after that day.

Return `code` of every coupon that can be used, sorted alphabetically.

## Tables

**Coupons**

| Column | Type |
|---|---|
| code (PK) | varchar |
| active | int |
| valid_from | date |
| valid_to | date |

- valid_from and valid_to can be NULL.

## Example 1

**Input**

**Coupons**

| code | active | valid_from | valid_to |
|---|---|---|---|
| FREEDOM | 1 | 2024-08-14 | 2024-08-16 |
| MONSOON | 1 | 2024-07-01 | 2024-08-14 |
| WELCOME | 1 | NULL | NULL |
| OLD50 | 0 | NULL | NULL |
| AUG15 | 1 | 2024-08-15 | 2024-08-15 |
| SOON | 1 | 2024-08-16 | NULL |

**Expected output**

**Result**

| code |
|---|
| AUG15 |
| FREEDOM |
| WELCOME |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Each limit needs its own NULL check.

</details>

<details><summary>Hint 2</summary>

Put each pair of conditions in brackets.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

