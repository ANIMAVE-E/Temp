# Class Rank

*SQL Lab › Window Functions* · Difficulty: **Easy** · Full Access · Problem #154

Source: https://algorithmxlr8.io/solve-sql/class-rank

## Task

The `Students` table stores each student's class and marks.

Rank students inside their own class by marks, highest first. Equal marks share a rank and the next rank does not skip, for example 1, 1, 2.

Return `name`, `class` and `class_rank`, sorted by class, then class_rank and then name.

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
| 1 | Asha | 10A | 90 |
| 2 | Bilal | 10A | 85 |
| 3 | Charu | 10A | 90 |
| 4 | Dev | 10B | 70 |
| 5 | Esha | 10B | 95 |
| 6 | Farah | 10A | 80 |

**Expected output**

**Result**

| name | class | class_rank |
|---|---|---|
| Asha | 10A | 1 |
| Charu | 10A | 1 |
| Bilal | 10A | 2 |
| Farah | 10A | 3 |
| Esha | 10B | 1 |
| Dev | 10B | 2 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

PARTITION BY class restarts the ranking for each class.

</details>

<details><summary>Hint 2</summary>

DENSE_RANK() does not leave gaps.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

