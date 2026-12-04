# Weather Labels

*SQL Lab › Conditional Logic* · Difficulty: **Medium** · Full Access · Problem #284

Source: https://algorithmxlr8.io/solve-sql/weather-labels

## Task

The `Readings` table stores temperature readings. A broken sensor stores NULL.

Label each reading: `Missing` when the temperature is NULL, `Cold` below 15, `Pleasant` from 15 to 30 included, and `Hot` above 30.

Return `city`, `temp` and `label`, sorted by reading_id.

## Tables

**Readings**

| Column | Type |
|---|---|
| reading_id (PK) | int |
| city | varchar |
| temp | int |

- temp can be NULL.

## Example 1

**Input**

**Readings**

| reading_id | city | temp |
|---|---|---|
| 1 | Shimla | 8 |
| 2 | Pune | 22 |
| 3 | Jaipur | 41 |
| 4 | Delhi | NULL |
| 5 | Goa | 30 |
| 6 | Leh | 15 |

**Expected output**

**Result**

| city | temp | label |
|---|---|---|
| Shimla | 8 | Cold |
| Pune | 22 | Pleasant |
| Jaipur | 41 | Hot |
| Delhi | NULL | Missing |
| Goa | 30 | Pleasant |
| Leh | 15 | Pleasant |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Every comparison with NULL is false, so a NULL would fall through to the ELSE branch.

</details>

<details><summary>Hint 2</summary>

Check for NULL first.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

