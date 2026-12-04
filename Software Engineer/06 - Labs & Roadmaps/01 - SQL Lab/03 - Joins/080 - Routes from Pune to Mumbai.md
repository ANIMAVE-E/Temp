# Routes from Pune to Mumbai

*SQL Lab › Joins* · Difficulty: **Medium** · Full Access · Problem #80

Source: https://algorithmxlr8.io/solve-sql/routes-from-pune-to-mumbai

## Task

The `Stops` table stores the stops of bus routes in order. `stop_no` is 1 for the first stop of a route, 2 for the second, and so on.

Find the routes that stop at Pune and, at a later stop, at Mumbai.

Return `route_id`, sorted from smallest to largest, each route once.

## Tables

**Stops**

| Column | Type |
|---|---|
| route_id (PK) | int |
| stop_no (PK) | int |
| city | varchar |

## Example 1

**Input**

**Stops**

| route_id | stop_no | city |
|---|---|---|
| 1 | 1 | Pune |
| 1 | 2 | Lonavala |
| 1 | 3 | Mumbai |
| 2 | 1 | Mumbai |
| 2 | 2 | Pune |
| 3 | 1 | Pune |
| 3 | 2 | Satara |
| 4 | 1 | Nashik |
| 4 | 2 | Pune |
| 4 | 3 | Thane |
| 4 | 4 | Mumbai |

**Expected output**

**Result**

| route_id |
|---|
| 1 |
| 4 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Join Stops with itself on route_id.

</details>

<details><summary>Hint 2</summary>

One side is the Pune stop and the other is a later Mumbai stop.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

