# Ticket Price by Age

*SQL Lab › Conditional Logic* · Difficulty: **Easy** · Full Access · Problem #277

Source: https://algorithmxlr8.io/solve-sql/ticket-price-by-age

## Task

A museum charges by age: children under 5 enter free, ages 5 to 17 pay 200, ages 18 to 59 pay 400, and visitors aged 60 or more pay 250.

Return `name` and `price` for every visitor, sorted by visitor_id.

## Tables

**Visitors**

| Column | Type |
|---|---|
| visitor_id (PK) | int |
| name | varchar |
| age | int |

## Example 1

**Input**

**Visitors**

| visitor_id | name | age |
|---|---|---|
| 1 | Aarav | 4 |
| 2 | Diya | 5 |
| 3 | Kabir | 17 |
| 4 | Meera | 18 |
| 5 | Ravi | 59 |
| 6 | Sana | 60 |

**Expected output**

**Result**

| name | price |
|---|---|
| Aarav | 0 |
| Diya | 200 |
| Kabir | 200 |
| Meera | 400 |
| Ravi | 400 |
| Sana | 250 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Check the age bands from youngest to oldest.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

