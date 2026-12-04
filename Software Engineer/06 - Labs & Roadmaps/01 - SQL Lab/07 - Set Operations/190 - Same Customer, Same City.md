# Same Customer, Same City

*SQL Lab › Set Operations* · Difficulty: **Easy** · Full Access · Problem #190

Source: https://algorithmxlr8.io/solve-sql/same-customer-same-city

## Task

`OldAddresses` and `NewAddresses` store the cities of customers in two address lists. A customer can have more than one city in a list.

Find the customer and city pairs that appear in both lists.

Return `customer_id` and `city`, sorted by customer_id and then by city.

## Tables

**OldAddresses**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| city (PK) | varchar |

**NewAddresses**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| city (PK) | varchar |

## Example 1

**Input**

**OldAddresses**

| customer_id | city |
|---|---|
| 1 | Pune |
| 2 | Delhi |
| 3 | Goa |

**NewAddresses**

| customer_id | city |
|---|---|
| 1 | Pune |
| 2 | Noida |
| 3 | Goa |
| 4 | Agra |

**Expected output**

**Result**

| customer_id | city |
|---|---|
| 1 | Pune |
| 3 | Goa |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Set operators compare whole rows, so both columns must match.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

