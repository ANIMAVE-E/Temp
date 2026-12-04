# Age on a Date

*SQL Lab › Dates* · Difficulty: **Medium** · Full Access · Problem #253

Source: https://algorithmxlr8.io/solve-sql/age-on-a-date

## Task

The `People` table stores each person's date of birth.

Find each person's age in completed years on 2024-06-15. Someone born on 2000-06-15 is 24 on that day, while someone born on 2000-06-16 is still 23.

Return `name` and `age`, sorted by person_id.

## Tables

**People**

| Column | Type |
|---|---|
| person_id (PK) | int |
| name | varchar |
| birth_date | date |

## Example 1

**Input**

**People**

| person_id | name | birth_date |
|---|---|---|
| 1 | Asha | 2000-06-15 |
| 2 | Bilal | 2000-06-16 |
| 3 | Charu | 1995-01-01 |
| 4 | Dev | 2004-02-29 |
| 5 | Esha | 1990-12-31 |

**Expected output**

**Result**

| name | age |
|---|---|
| Asha | 24 |
| Bilal | 23 |
| Charu | 29 |
| Dev | 20 |
| Esha | 33 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Start from the difference in years.

</details>

<details><summary>Hint 2</summary>

Subtract 1 when the birthday has not come yet in 2024. Compare the month and day as MM-DD text.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

