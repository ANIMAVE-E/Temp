# Weekly Sales

*SQL Lab › Dates* · Difficulty: **Medium** · Full Access · Problem #254

Source: https://algorithmxlr8.io/solve-sql/weekly-sales

## Task

The `Sales` table stores the date and amount of each sale. Weeks start on Monday.

Report the total sales of every week that has sales, together with the Monday that week starts on.

Return `week_start` and `total`, sorted by week_start.

## Tables

**Sales**

| Column | Type |
|---|---|
| sale_id (PK) | int |
| day | date |
| amount | int |

## Example 1

**Input**

**Sales**

| sale_id | day | amount |
|---|---|---|
| 1 | 2024-06-03 | 100 |
| 2 | 2024-06-09 | 50 |
| 3 | 2024-06-10 | 70 |
| 4 | 2024-06-12 | 30 |
| 5 | 2024-06-02 | 20 |

**Expected output**

**Result**

| week_start | total |
|---|---|
| 2024-05-27 | 20 |
| 2024-06-03 | 150 |
| 2024-06-10 | 100 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

'weekday 1' moves forward to the next Monday, or stays if the date is already a Monday.

</details>

<details><summary>Hint 2</summary>

Step back 6 days first so it lands on the Monday on or before the date.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

