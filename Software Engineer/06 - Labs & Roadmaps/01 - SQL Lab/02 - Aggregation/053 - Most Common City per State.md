# Most Common City per State

*SQL Lab › Aggregation* · Difficulty: **Hard** · Full Access · Problem #53

Source: https://algorithmxlr8.io/solve-sql/most-common-city-per-state

## Task

The `Customers` table stores the state and city of every customer.

For each state, find the city or cities with the most customers. Report every city tied for the top.

Return `state`, `city` and `customers`, sorted by state and then by city.

## Tables

**Customers**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| state | varchar |
| city | varchar |

## Example 1

**Input**

**Customers**

| customer_id | state | city |
|---|---|---|
| 1 | Maharashtra | Pune |
| 2 | Maharashtra | Mumbai |
| 3 | Maharashtra | Pune |
| 4 | Karnataka | Mysuru |
| 5 | Karnataka | Bengaluru |
| 6 | Maharashtra | Nagpur |
| 7 | Gujarat | Surat |

**Expected output**

**Result**

| state | city | customers |
|---|---|---|
| Gujarat | Surat | 1 |
| Karnataka | Bengaluru | 1 |
| Karnataka | Mysuru | 1 |
| Maharashtra | Pune | 2 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Count customers per state and city first.

</details>

<details><summary>Hint 2</summary>

Then keep the rows whose count equals the largest count of their state.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

