# Names Starting with a Vowel

*SQL Lab › Select and Filter* · Difficulty: **Medium** · Full Access · Problem #15

Source: https://algorithmxlr8.io/solve-sql/names-starting-with-vowel

## Task

The `Students` table stores the name of each student. Names can start with a capital or a small letter.

Find the students whose name starts with a vowel (a, e, i, o or u), ignoring letter case.

Return `name`, sorted alphabetically ignoring letter case and then by student_id.

## Tables

**Students**

| Column | Type |
|---|---|
| student_id (PK) | int |
| name | varchar |

## Example 1

**Input**

**Students**

| student_id | name |
|---|---|
| 1 | Arjun |
| 2 | bhavna |
| 3 | esha |
| 4 | Ojas |
| 5 | Kiran |
| 6 | Uday |

**Expected output**

**Result**

| name |
|---|
| Arjun |
| esha |
| Ojas |
| Uday |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

SUBSTR(name, 1, 1) is the first letter.

</details>

<details><summary>Hint 2</summary>

Compare in lowercase so both cases match.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

