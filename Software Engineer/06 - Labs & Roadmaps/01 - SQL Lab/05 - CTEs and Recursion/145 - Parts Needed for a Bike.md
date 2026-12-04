# Parts Needed for a Bike

*SQL Lab › CTEs and Recursion* · Difficulty: **Hard** · Full Access · Problem #145

Source: https://algorithmxlr8.io/solve-sql/parts-needed-for-a-bike

## Task

The `Parts` table is a bill of materials. Each row says that one unit of `parent` needs `qty` units of `child`. A base part is a part that has no children of its own.

Find how many units of each base part are needed to build one `Bike`. A part can be needed through several paths, so add them all up.

Return `part` and `total_qty`, sorted by part.

## Tables

**Parts**

| Column | Type |
|---|---|
| parent (PK) | varchar |
| child (PK) | varchar |
| qty | int |

## Example 1

**Input**

**Parts**

| parent | child | qty |
|---|---|---|
| Bike | Wheel | 2 |
| Bike | Frame | 1 |
| Wheel | Spoke | 32 |
| Wheel | Tyre | 1 |
| Wheel | Bolt | 2 |
| Frame | Bolt | 4 |
| Frame | Tube | 3 |

**Expected output**

**Result**

| part | total_qty |
|---|---|
| Bolt | 8 |
| Spoke | 64 |
| Tube | 3 |
| Tyre | 2 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Multiply the quantities as you walk down the tree.

</details>

<details><summary>Hint 2</summary>

Use UNION ALL so that the same part reached through two paths is counted twice.

</details>

<details><summary>Hint 3</summary>

Keep only parts that never appear as a parent.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

