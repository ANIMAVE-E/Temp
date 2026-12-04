# Electricity Bill Slabs

*SQL Lab › Conditional Logic* · Difficulty: **Hard** · Full Access · Problem #294

Source: https://algorithmxlr8.io/solve-sql/electricity-bill-slabs

## Task

The `Readings` table stores each customer's meter reading at the end of every month. The units used in a month are that month's reading minus the previous month's reading. A customer's first reading only sets the start, so it is not billed.

The energy charge is 3 per unit for the first 100 units, 5 per unit for units 101 to 300, and 8 per unit above 300. Senior citizens get 10 percent off the energy charge. Every bill also has a fixed charge of 50.

Return `name`, `month`, `units` and `amount` rounded to 2 decimal places, sorted by customer_id and then month.

## Tables

**Customers**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| name | varchar |
| senior | int |

- senior is 1 for senior citizens and 0 otherwise.

**Readings**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| month (PK) | varchar |
| reading | int |

- month looks like 2024-03.

## Example 1

**Input**

**Customers**

| customer_id | name | senior |
|---|---|---|
| 1 | Asha | 0 |
| 2 | Bilal | 1 |

**Readings**

| customer_id | month | reading |
|---|---|---|
| 1 | 2024-01 | 1000 |
| 1 | 2024-02 | 1080 |
| 1 | 2024-03 | 1330 |
| 1 | 2024-04 | 1730 |
| 2 | 2024-01 | 500 |
| 2 | 2024-02 | 600 |
| 2 | 2024-03 | 600 |

**Expected output**

**Result**

| name | month | units | amount |
|---|---|---|---|
| Asha | 2024-02 | 80 | 290 |
| Asha | 2024-03 | 250 | 1100 |
| Asha | 2024-04 | 400 | 2150 |
| Bilal | 2024-02 | 100 | 320 |
| Bilal | 2024-03 | 0 | 50 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

LAG gives the previous reading. The first month has no previous reading, so its units are NULL.

</details>

<details><summary>Hint 2</summary>

A full first slab costs 300 and the first two slabs together cost 1300.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

