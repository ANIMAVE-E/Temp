# Venn Diagram Counts

*SQL Lab › Set Operations* · Difficulty: **Hard** · Full Access · Problem #208

Source: https://algorithmxlr8.io/solve-sql/venn-diagram-counts

## Task

`SetA` and `SetB` store user ids from two campaigns. A user can appear several times in a set.

Count the different users who are only in SetA, only in SetB, and in both.

Return one row with `only_a`, `only_b` and `both`.

## Tables

**SetA**

| Column | Type |
|---|---|
| user_id | int |

- This table has no primary key.

**SetB**

| Column | Type |
|---|---|
| user_id | int |

- This table has no primary key.

## Example 1

**Input**

**SetA**

| user_id |
|---|
| 1 |
| 2 |
| 3 |
| 3 |
| 4 |

**SetB**

| user_id |
|---|
| 3 |
| 4 |
| 5 |
| 6 |
| 6 |

**Expected output**

**Result**

| only_a | only_b | both |
|---|---|---|
| 2 | 2 | 2 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Each count is the size of a set operation.

</details>

<details><summary>Hint 2</summary>

Set operators already remove duplicates.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

