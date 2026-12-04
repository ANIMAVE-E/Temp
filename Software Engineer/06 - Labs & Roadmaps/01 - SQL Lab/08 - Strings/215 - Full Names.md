# Full Names

*SQL Lab › Strings* · Difficulty: **Easy** · Full Access · Problem #215

Source: https://algorithmxlr8.io/solve-sql/full-names

## Task

The `People` table stores first and last names in separate columns.

Build each person's full name as the first name, one space, and the last name.

Return `person_id` and `full_name`, sorted by person_id.

## Tables

**People**

| Column | Type |
|---|---|
| person_id (PK) | int |
| first_name | varchar |
| last_name | varchar |

## Example 1

**Input**

**People**

| person_id | first_name | last_name |
|---|---|---|
| 1 | Asha | Rao |
| 2 | Bilal | Khan |
| 3 | Charu | Sharma |

**Expected output**

**Result**

| person_id | full_name |
|---|---|
| 1 | Asha Rao |
| 2 | Bilal Khan |
| 3 | Charu Sharma |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

In SQLite, || joins two pieces of text.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

