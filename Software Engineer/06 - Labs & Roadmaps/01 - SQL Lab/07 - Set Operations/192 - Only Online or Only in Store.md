# Only Online or Only in Store

*SQL Lab › Set Operations* · Difficulty: **Medium** · Full Access · Problem #192

Source: https://algorithmxlr8.io/solve-sql/customers-in-exactly-one-channel

## Task

`OnlineBuyers` lists customers who bought online and `StoreBuyers` lists customers who bought in a store. A customer can appear many times.

Find the customers who bought online or in a store, but not both.

Return `customer_id`, sorted from smallest to largest.

## Tables

**OnlineBuyers**

| Column | Type |
|---|---|
| customer_id | int |

- This table has no primary key.

**StoreBuyers**

| Column | Type |
|---|---|
| customer_id | int |

- This table has no primary key.

## Example 1

**Input**

**OnlineBuyers**

| customer_id |
|---|
| 1 |
| 2 |
| 3 |
| 3 |

**StoreBuyers**

| customer_id |
|---|
| 2 |
| 4 |
| 5 |

**Expected output**

**Result**

| customer_id |
|---|
| 1 |
| 3 |
| 4 |
| 5 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

You need (online EXCEPT store) together with (store EXCEPT online).

</details>

<details><summary>Hint 2</summary>

Set operators run from left to right, so wrap each EXCEPT in its own subquery.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

