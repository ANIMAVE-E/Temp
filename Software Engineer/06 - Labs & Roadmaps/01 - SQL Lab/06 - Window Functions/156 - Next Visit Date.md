# Next Visit Date

*SQL Lab › Window Functions* · Difficulty: **Easy** · Full Access · Problem #156

Source: https://algorithmxlr8.io/solve-sql/next-visit-date

## Task

The `Visits` table stores the date of each patient visit to a clinic.

For every visit, show the date of the same patient's next visit. The last visit of a patient shows NULL.

Return `visit_id`, `visit_date` and `next_visit`, sorted by visit_id.

## Tables

**Visits**

| Column | Type |
|---|---|
| visit_id (PK) | int |
| patient_id | int |
| visit_date | date |

## Example 1

**Input**

**Visits**

| visit_id | patient_id | visit_date |
|---|---|---|
| 1 | 10 | 2024-03-01 |
| 2 | 11 | 2024-03-02 |
| 3 | 10 | 2024-03-15 |
| 4 | 10 | 2024-04-01 |
| 5 | 11 | 2024-02-20 |

**Expected output**

**Result**

| visit_id | visit_date | next_visit |
|---|---|---|
| 1 | 2024-03-01 | 2024-03-15 |
| 2 | 2024-03-02 | NULL |
| 3 | 2024-03-15 | 2024-04-01 |
| 4 | 2024-04-01 | NULL |
| 5 | 2024-02-20 | 2024-03-02 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

LEAD looks one row ahead inside the window.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

