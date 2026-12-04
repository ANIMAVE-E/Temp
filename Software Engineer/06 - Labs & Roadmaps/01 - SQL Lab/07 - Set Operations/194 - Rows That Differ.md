# Rows That Differ

*SQL Lab › Set Operations* · Difficulty: **Medium** · Full Access · Problem #194

Source: https://algorithmxlr8.io/solve-sql/rows-that-differ

## Task

`TableA` and `TableB` are two copies of a customer table that drifted apart.

Report every row that does not have an identical row in the other table. Label rows from TableA as `only_a` and rows from TableB as `only_b`.

Return `source`, `id`, `name` and `city`, sorted by id and then by source.

## Tables

**TableA**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |
| city | varchar |

- city can be NULL.

**TableB**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |
| city | varchar |

- city can be NULL.

## Example 1

**Input**

**TableA**

| id | name | city |
|---|---|---|
| 1 | Asha | Pune |
| 2 | Bilal | Delhi |
| 3 | Charu | Goa |

**TableB**

| id | name | city |
|---|---|---|
| 1 | Asha | Pune |
| 2 | Bilal | Noida |
| 4 | Dev | Agra |

**Expected output**

**Result**

| source | id | name | city |
|---|---|---|---|
| only_a | 2 | Bilal | Delhi |
| only_b | 2 | Bilal | Noida |
| only_a | 3 | Charu | Goa |
| only_b | 4 | Dev | Agra |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

A EXCEPT B gives rows missing from B, and B EXCEPT A the other way round.

</details>

<details><summary>Hint 2</summary>

EXCEPT treats two NULLs as equal, unlike the = operator.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

