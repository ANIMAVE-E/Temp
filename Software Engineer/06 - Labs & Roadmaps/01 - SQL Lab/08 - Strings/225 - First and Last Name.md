# First and Last Name

*SQL Lab › Strings* · Difficulty: **Medium** · Full Access · Problem #225

Source: https://algorithmxlr8.io/solve-sql/first-and-last-name

## Task

The `People` table stores full names. Every full name has exactly one space, between the first name and the last name.

Split each full name into its two parts.

Return `person_id`, `first_name` and `last_name`, sorted by person_id.

## Tables

**People**

| Column | Type |
|---|---|
| person_id (PK) | int |
| full_name | varchar |

## Example 1

**Input**

**People**

| person_id | full_name |
|---|---|
| 1 | Asha Rao |
| 2 | Bilal Khan |
| 3 | Charu Sharma |

**Expected output**

**Result**

| person_id | first_name | last_name |
|---|---|---|
| 1 | Asha | Rao |
| 2 | Bilal | Khan |
| 3 | Charu | Sharma |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Find the space with INSTR.

</details>

<details><summary>Hint 2</summary>

The first name ends just before it and the last name starts just after it.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

