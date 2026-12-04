# Valid Pin Codes

*SQL Lab › Select and Filter* · Difficulty: **Hard** · Full Access · Problem #27

Source: https://algorithmxlr8.io/solve-sql/valid-pin-codes

## Task

The `Addresses` table stores pin codes typed by users.

An Indian pin code is valid when it has exactly 6 digits and does not start with 0. Spaces or any other characters make it invalid.

Return `id` of the addresses with a valid pin code, sorted from smallest to largest.

## Tables

**Addresses**

| Column | Type |
|---|---|
| id (PK) | int |
| city | varchar |
| pincode | varchar |

- pincode can be NULL.

## Example 1

**Input**

**Addresses**

| id | city | pincode |
|---|---|---|
| 1 | Pune | 411001 |
| 2 | Delhi | 11001 |
| 3 | Mumbai | 400 001 |
| 4 | Chennai | 600028 |
| 5 | Goa | 040001 |
| 6 | Agra | NULL |
| 7 | Surat | 3950071 |

**Expected output**

**Result**

| id |
|---|
| 1 |
| 4 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

GLOB matches the whole text and supports ranges like [0-9].

</details>

<details><summary>Hint 2</summary>

LIKE '______' would also accept letters.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

