# Swap Sex Values

*SQL Lab › Data Modification* · Difficulty: **Easy** · Full Access · Problem #301

Source: https://algorithmxlr8.io/solve-sql/swap-sex-values

## Task

The `Salary` table stores each employee's sex as `m` or `f`.

Write a single UPDATE statement that swaps every `m` with `f` and every `f` with `m`.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Salary**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |
| sex | varchar |
| salary | int |

## Example 1

**Input**

**Salary**

| id | name | sex | salary |
|---|---|---|---|
| 1 | Arjun | m | 2500 |
| 2 | Bhavna | f | 1500 |
| 3 | Chetan | m | 5500 |
| 4 | Divya | f | 500 |

**Expected output**

**Result**

| id | name | sex | salary |
|---|---|---|---|
| 1 | Arjun | f | 2500 |
| 2 | Bhavna | m | 1500 |
| 3 | Chetan | f | 5500 |
| 4 | Divya | m | 500 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

UPDATE ... SET column = CASE ... END changes every row in one go.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT id, name, sex, salary FROM Salary ORDER BY id;

