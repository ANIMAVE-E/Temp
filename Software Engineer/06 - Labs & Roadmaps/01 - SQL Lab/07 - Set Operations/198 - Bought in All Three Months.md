# Bought in All Three Months

*SQL Lab › Set Operations* · Difficulty: **Medium** · Full Access · Problem #198

Source: https://algorithmxlr8.io/solve-sql/bought-in-all-three-months

## Task

`JanBuyers`, `FebBuyers` and `MarBuyers` list the customers who bought something in each month. A customer can appear several times in a month.

Find the customers who bought in all three months.

Return `customer_id`, sorted from smallest to largest.

## Tables

**JanBuyers**

| Column | Type |
|---|---|
| customer_id | int |

- This table has no primary key.

**FebBuyers**

| Column | Type |
|---|---|
| customer_id | int |

- This table has no primary key.

**MarBuyers**

| Column | Type |
|---|---|
| customer_id | int |

- This table has no primary key.

## Example 1

**Input**

**JanBuyers**

| customer_id |
|---|
| 1 |
| 2 |
| 3 |
| 3 |

**FebBuyers**

| customer_id |
|---|
| 2 |
| 3 |
| 4 |

**MarBuyers**

| customer_id |
|---|
| 3 |
| 2 |
| 5 |

**Expected output**

**Result**

| customer_id |
|---|
| 2 |
| 3 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

INTERSECT can be chained.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

