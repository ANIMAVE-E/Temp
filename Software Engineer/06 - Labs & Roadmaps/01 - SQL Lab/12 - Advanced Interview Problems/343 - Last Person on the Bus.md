# Last Person on the Bus

*SQL Lab › Advanced Interview Problems* · Difficulty: **Medium** · Full Access · Problem #343

Source: https://algorithmxlr8.io/solve-sql/last-person-on-the-bus

## Task

People board a bus one at a time in order of `turn`. The bus can carry at most 1000 kg, and the first person always fits.

Return the `person_name` of the last person who can board without going over the limit.

## Tables

**Queue**

| Column | Type |
|---|---|
| person_id (PK) | int |
| person_name | varchar |
| weight | int |
| turn | int |

- turn runs from 1 to the number of people.

## Example 1

**Input**

**Queue**

| person_id | person_name | weight | turn |
|---|---|---|---|
| 1 | Esha | 500 | 6 |
| 2 | Farah | 200 | 4 |
| 3 | Charu | 350 | 2 |
| 4 | Bilal | 175 | 5 |
| 5 | Asha | 250 | 1 |
| 6 | Dev | 400 | 3 |

**Expected output**

**Result**

| person_name |
|---|
| Dev |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

A running SUM of weight in turn order shows the load after each person boards.

</details>

<details><summary>Hint 2</summary>

Keep the rows where the load is at most 1000 and take the last one.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

