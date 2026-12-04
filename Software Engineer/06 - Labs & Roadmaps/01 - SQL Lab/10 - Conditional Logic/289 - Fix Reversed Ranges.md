# Fix Reversed Ranges

*SQL Lab › Conditional Logic* · Difficulty: **Medium** · Full Access · Problem #289

Source: https://algorithmxlr8.io/solve-sql/fix-reversed-ranges

## Task

The `Ranges` table stores number ranges, but some were saved with low and high swapped.

Show every range with the smaller number as `low` and the larger one as `high`.

Return `range_id`, `low` and `high`, sorted by range_id.

## Tables

**Ranges**

| Column | Type |
|---|---|
| range_id (PK) | int |
| low | int |
| high | int |

## Example 1

**Input**

**Ranges**

| range_id | low | high |
|---|---|---|
| 1 | 10 | 20 |
| 2 | 50 | 5 |
| 3 | 7 | 7 |

**Expected output**

**Result**

| range_id | low | high |
|---|---|---|
| 1 | 10 | 20 |
| 2 | 5 | 50 |
| 3 | 7 | 7 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Use CASE to pick the smaller and the larger value.

</details>

<details><summary>Hint 2</summary>

SQLite's MIN(a, b) and MAX(a, b) with two arguments also work.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

