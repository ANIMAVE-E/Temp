# Above Class Average

*SQL Lab › Subqueries* · Difficulty: **Easy** · Full Access · Problem #91

Source: https://algorithmxlr8.io/solve-sql/scores-above-class-average

## Task

The `Students` table stores the score of every student in a class.

Find the students whose score is above the average score of the whole class.

Return `name` and `score`. The rows can be in any order.

## Tables

**Students**

| Column | Type |
|---|---|
| student_id (PK) | int |
| name | varchar |
| score | int |

## Example 1

**Input**

**Students**

| student_id | name | score |
|---|---|---|
| 1 | Asha | 72 |
| 2 | Bilal | 85 |
| 3 | Charu | 64 |
| 4 | Dev | 91 |

**Expected output**

**Result**

| name | score |
|---|---|
| Bilal | 85 |
| Dev | 91 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

A subquery in WHERE can return one value, the class average.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

