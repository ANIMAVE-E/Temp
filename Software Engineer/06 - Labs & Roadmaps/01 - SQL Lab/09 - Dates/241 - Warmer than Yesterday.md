# Warmer than Yesterday

*SQL Lab › Dates* · Difficulty: **Easy** · Full Access · Problem #241

Source: https://algorithmxlr8.io/solve-sql/warmer-than-yesterday

## Task

The `Weather` table stores the temperature recorded on some days. Some days can be missing.

Find the ids of days that were warmer than the previous calendar day. If the previous calendar day is missing, the day is not counted.

Return `id`. The rows can be in any order.

## Tables

**Weather**

| Column | Type |
|---|---|
| id (PK) | int |
| record_date | date |
| temperature | int |

## Example 1

**Input**

**Weather**

| id | record_date | temperature |
|---|---|---|
| 1 | 2024-01-01 | 10 |
| 2 | 2024-01-02 | 25 |
| 3 | 2024-01-03 | 20 |
| 4 | 2024-01-04 | 30 |

**Expected output**

**Result**

| id |
|---|
| 2 |
| 4 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Join the table with itself on dates that are one day apart.

</details>

<details><summary>Hint 2</summary>

In SQLite, julianday(a) - julianday(b) gives the number of days between two dates.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

