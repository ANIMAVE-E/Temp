# Median from a Frequency Table

*SQL Lab › Aggregation* · Difficulty: **Hard** · Full Access · Problem #58

Source: https://algorithmxlr8.io/solve-sql/median-from-frequency

## Task

The `Numbers` table describes a list of numbers in compressed form: each `num` appears `frequency` times in the list.

Find the median of the full list. When the list has an even length, the median is the average of the two middle numbers.

Return a single column `median`, rounded to 1 decimal place.

## Tables

**Numbers**

| Column | Type |
|---|---|
| num (PK) | int |
| frequency | int |

- frequency is at least 1.

## Example 1

**Input**

**Numbers**

| num | frequency |
|---|---|
| 1 | 2 |
| 2 | 2 |
| 3 | 1 |
| 5 | 3 |

**Expected output**

**Result**

| median |
|---|
| 2.5 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

A number is a median when at least half the list is at or below it and at least half is at or above it.

</details>

<details><summary>Hint 2</summary>

Average the numbers that pass both checks.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

