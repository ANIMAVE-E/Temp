# Every Gate Entry

*SQL Lab › Set Operations* · Difficulty: **Easy** · Full Access · Problem #188

Source: https://algorithmxlr8.io/solve-sql/every-gate-entry

## Task

`GateA` and `GateB` log every entry into an event through two gates.

List the names of everyone who entered through either gate. Show a name once for every entry, so a person who entered twice appears twice.

Return `name`, sorted alphabetically.

## Tables

**GateA**

| Column | Type |
|---|---|
| entry_id (PK) | int |
| name | varchar |

**GateB**

| Column | Type |
|---|---|
| entry_id (PK) | int |
| name | varchar |

## Example 1

**Input**

**GateA**

| entry_id | name |
|---|---|
| 1 | Asha |
| 2 | Bilal |

**GateB**

| entry_id | name |
|---|---|
| 1 | Asha |
| 2 | Charu |

**Expected output**

**Result**

| name |
|---|
| Asha |
| Asha |
| Bilal |
| Charu |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

UNION ALL keeps repeated names.

</details>

<details><summary>Hint 2</summary>

ORDER BY at the end sorts the combined result.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

