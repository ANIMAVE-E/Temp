# Insert Several Rows

*SQL Lab › Data Modification* · Difficulty: **Easy** · Full Access · Problem #304

Source: https://algorithmxlr8.io/solve-sql/insert-several-rows

## Task

Add these three cities to the `Cities` table with a single INSERT statement:

- 101, Pune, Maharashtra
- 102, Mysuru, Karnataka
- 103, Indore, Madhya Pradesh

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Cities**

| Column | Type |
|---|---|
| city_id (PK) | int |
| name | varchar |
| state | varchar |

## Example 1

**Input**

**Cities**

| city_id | name | state |
|---|---|---|
| 1 | Delhi | Delhi |
| 2 | Jaipur | Rajasthan |

**Expected output**

**Result**

| city_id | name | state |
|---|---|---|
| 1 | Delhi | Delhi |
| 2 | Jaipur | Rajasthan |
| 101 | Pune | Maharashtra |
| 102 | Mysuru | Karnataka |
| 103 | Indore | Madhya Pradesh |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

One INSERT can take many rows: VALUES (...), (...), (...).

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT city_id, name, state FROM Cities ORDER BY city_id;

