# Nearest Store

*SQL Lab › Joins* · Difficulty: **Hard** · Full Access · Problem #90

Source: https://algorithmxlr8.io/solve-sql/nearest-store

## Task

The `Stores` table stores the x and y position of each store on a city map. There are at least 2 stores.

For every store, find the nearest other store using straight line distance, the square root of the squared differences of x and y. If two stores are equally near, pick the one with the smaller store_id. Round the distance to 2 decimal places.

Return `store_id`, `nearest_id` and `distance`, sorted by store_id.

## Tables

**Stores**

| Column | Type |
|---|---|
| store_id (PK) | int |
| name | varchar |
| x | int |
| y | int |

## Example 1

**Input**

**Stores**

| store_id | name | x | y |
|---|---|---|---|
| 1 | Andheri | 0 | 0 |
| 2 | Bandra | 3 | 4 |
| 3 | Colaba | 0 | 2 |
| 4 | Dadar | 10 | 10 |

**Expected output**

**Result**

| store_id | nearest_id | distance |
|---|---|---|
| 1 | 3 | 2 |
| 2 | 3 | 3.61 |
| 3 | 1 | 2 |
| 4 | 2 | 9.22 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Pair every store with every other store.

</details>

<details><summary>Hint 2</summary>

Comparing squared distances is enough to find the nearest one.

</details>

<details><summary>Hint 3</summary>

SQLite has a SQRT function.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

