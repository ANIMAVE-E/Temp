# City Codes

*SQL Lab › Strings* · Difficulty: **Easy** · Full Access · Problem #216

Source: https://algorithmxlr8.io/solve-sql/city-codes

## Task

The `Cities` table stores city names.

A city's code is the first three letters of its name in capital letters.

Return `name` and `code`, sorted by name.

## Tables

**Cities**

| Column | Type |
|---|---|
| city_id (PK) | int |
| name | varchar |

## Example 1

**Input**

**Cities**

| city_id | name |
|---|---|
| 1 | Pune |
| 2 | Delhi |
| 3 | Bhopal |

**Expected output**

**Result**

| name | code |
|---|---|
| Bhopal | BHO |
| Delhi | DEL |
| Pune | PUN |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

SUBSTR(name, 1, 3) takes the first three characters.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

