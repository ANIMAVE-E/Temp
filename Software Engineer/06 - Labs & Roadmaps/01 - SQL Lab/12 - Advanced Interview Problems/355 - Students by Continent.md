# Students by Continent

*SQL Lab › Advanced Interview Problems* · Difficulty: **Hard** · Full Access · Problem #355

Source: https://algorithmxlr8.io/solve-sql/students-by-continent

## Task

Every student comes from `America`, `Asia` or `Europe`.

Show the names in three columns, one per continent. Each column lists that continent's names in alphabetical order, from the top row down. A column with fewer names has NULL in its remaining rows.

Return `America`, `Asia` and `Europe`, one row per position.

## Tables

**Student**

| Column | Type |
|---|---|
| name (PK) | varchar |
| continent | varchar |

## Example 1

**Input**

**Student**

| name | continent |
|---|---|
| Jai | America |
| Pooja | Asia |
| Xavier | Europe |
| Jack | America |

**Expected output**

**Result**

| America | Asia | Europe |
|---|---|---|
| Jack | Pooja | Xavier |
| Jai | NULL | NULL |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Number the names inside each continent with ROW_NUMBER().

</details>

<details><summary>Hint 2</summary>

Group by that number and pick each continent's name with MAX(CASE ...).

</details>

## Starter query

```sql
-- Write your SQLite query below
```

