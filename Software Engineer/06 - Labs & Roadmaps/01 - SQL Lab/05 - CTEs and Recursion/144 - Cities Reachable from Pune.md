# Cities Reachable from Pune

*SQL Lab › CTEs and Recursion* · Difficulty: **Hard** · Full Access · Problem #144

Source: https://algorithmxlr8.io/solve-sql/cities-reachable-from-pune

## Task

The `Roads` table stores one way roads between cities. Roads can form loops.

Find every city that can be reached from Pune by following roads, and the smallest number of roads needed to get there. Do not include Pune itself.

Return `city` and `hops`, sorted by hops and then by city.

## Tables

**Roads**

| Column | Type |
|---|---|
| from_city (PK) | varchar |
| to_city (PK) | varchar |

## Example 1

**Input**

**Roads**

| from_city | to_city |
|---|---|
| Pune | Mumbai |
| Mumbai | Nashik |
| Pune | Satara |
| Satara | Kolhapur |
| Kolhapur | Pune |
| Nashik | Mumbai |
| Goa | Pune |
| Mumbai | Surat |

**Expected output**

**Result**

| city | hops |
|---|---|
| Mumbai | 1 |
| Satara | 1 |
| Kolhapur | 2 |
| Nashik | 2 |
| Surat | 2 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Loops make a plain recursive query run forever.

</details>

<details><summary>Hint 2</summary>

Stop the recursion after a safe number of steps, for example the number of roads, and keep the smallest hop count per city.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

