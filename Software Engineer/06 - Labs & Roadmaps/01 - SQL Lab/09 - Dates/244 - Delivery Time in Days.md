# Delivery Time in Days

*SQL Lab › Dates* · Difficulty: **Easy** · Full Access · Problem #244

Source: https://algorithmxlr8.io/solve-sql/delivery-time-in-days

## Task

The `Orders` table stores the order date and the delivery date of each order.

For every order, report the number of days between the order date and the delivery date.

Return `order_id` and `days`, sorted by order_id.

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
| 1 | 2024-05-01 | 2024-05-04 |
| 2 | 2024-05-30 | 2024-06-02 |
| 3 | 2024-12-31 | 2025-01-01 |
| 4 | 2024-02-28 | 2024-03-01 |

**Expected output**

**Result**

| order_id | days |
|---|---|
| 1 | 3 |
| 2 | 3 |
| 3 | 1 |
| 4 | 2 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

julianday turns a date into a day number, so subtracting two of them gives days.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

