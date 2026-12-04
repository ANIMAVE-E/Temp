# Classes with Five or More Students

*SQL Lab › Advanced Interview Problems* · Difficulty: **Easy** · Full Access · Problem #335

Source: https://algorithmxlr8.io/solve-sql/classes-with-five-students

## Task

Find every class that has at least five students.

Return `class`, sorted alphabetically.

## Tables

**Enrollments**

| Column | Type |
|---|---|
| student (PK) | varchar |
| class (PK) | varchar |

## Example 1

**Input**

**Enrollments**

| student | class |
|---|---|
| A | Math |
| B | English |
| C | Math |
| D | Biology |
| E | Math |
| F | Computer |
| G | Math |
| H | Math |
| I | Math |

**Expected output**

**Result**

| class |
|---|
| Math |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Count students per class and keep the groups with at least five.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

