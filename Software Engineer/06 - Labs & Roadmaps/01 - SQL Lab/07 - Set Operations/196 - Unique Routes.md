# Unique Routes

*SQL Lab › Set Operations* · Difficulty: **Medium** · Full Access · Problem #196

Source: https://algorithmxlr8.io/solve-sql/unique-routes

## Task

The `Flights` table stores flights from a source city to a destination city.

A route between two cities is the same in both directions. List every unique route once, with the city that comes first alphabetically in `city_a`.

Return `city_a` and `city_b`, sorted by city_a and then by city_b.

## Tables

**Flights**

| Column | Type |
|---|---|
| flight_id (PK) | int |
| src | varchar |
| dst | varchar |

## Example 1

**Input**

**Flights**

| flight_id | src | dst |
|---|---|---|
| 1 | Pune | Delhi |
| 2 | Delhi | Pune |
| 3 | Mumbai | Goa |
| 4 | Agra | Jaipur |
| 5 | Pune | Delhi |

**Expected output**

**Result**

| city_a | city_b |
|---|---|
| Agra | Jaipur |
| Delhi | Pune |
| Goa | Mumbai |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Flip the reversed flights so the smaller city comes first.

</details>

<details><summary>Hint 2</summary>

UNION then removes the duplicates.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

