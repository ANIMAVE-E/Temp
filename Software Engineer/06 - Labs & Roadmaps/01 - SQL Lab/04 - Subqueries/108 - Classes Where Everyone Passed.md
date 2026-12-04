# Classes Where Everyone Passed

*SQL Lab › Subqueries* · Difficulty: **Medium** · Full Access · Problem #108

Source: https://algorithmxlr8.io/solve-sql/classes-where-everyone-passed

## Task

The `Students` table stores each student's class and marks. A student passes with at least 35 marks.

Find the classes in which every student passed.

Return `class`, sorted alphabetically.

## Tables

**Students**

| Column | Type |
|---|---|
| student_id (PK) | int |
| name | varchar |
| class | varchar |
| marks | int |

## Example 1

**Input**

**Students**

| student_id | name | class | marks |
|---|---|---|---|
| 1 | Asha | 10A | 80 |
| 2 | Bilal | 10A | 34 |
| 3 | Charu | 10B | 35 |
| 4 | Dev | 10B | 90 |
| 5 | Esha | 10C | 50 |

**Expected output**

**Result**

| class |
|---|
| 10B |
| 10C |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Every student passed means no student in the class failed.

</details>

<details><summary>Hint 2</summary>

NOT EXISTS checks that no failing row exists.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

