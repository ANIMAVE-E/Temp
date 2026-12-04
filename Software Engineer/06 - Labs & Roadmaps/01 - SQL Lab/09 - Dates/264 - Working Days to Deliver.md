# Working Days to Deliver

*SQL Lab › Dates* · Difficulty: **Hard** · Full Access · Problem #264

Source: https://algorithmxlr8.io/solve-sql/working-days-to-deliver

## Task

The `Orders` table stores the order date and the delivery date of each order. The delivery date is never before the order date.

Count the working days, Monday to Friday, after the order date up to and including the delivery date. An order delivered on its order date has 0.

Return `order_id` and `working_days`, sorted by order_id.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| order_date | date |
| delivered_date | date |

## Example 1

**Input**

**Orders**

| order_id | order_date | delivered_date |
|---|---|---|
| 1 | 2024-06-07 | 2024-06-10 |
| 2 | 2024-06-03 | 2024-06-07 |
| 3 | 2024-06-05 | 2024-06-05 |
| 4 | 2024-06-14 | 2024-06-24 |

**Expected output**

**Result**

| order_id | working_days |
|---|---|
| 1 | 1 |
| 2 | 4 |
| 3 | 0 |
| 4 | 6 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

List every day after the order date up to the delivery date with a recursive CTE.

</details>

<details><summary>Hint 2</summary>

Count the days whose weekday is not 0 (Sunday) or 6 (Saturday).

</details>

## Starter query

```sql
-- Write your SQLite query below
```

