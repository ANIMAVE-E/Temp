# Cities with Customers

*SQL Lab › Select and Filter* · Difficulty: **Easy** · Problem #5

Source: https://algorithmxlr8.io/solve-sql/cities-with-customers

## Task

The `Customers` table stores the city of every customer. Some customers have not given a city yet.

List every city that has at least one customer, each city once. Skip customers without a city.

Return `city`, sorted alphabetically.

## Tables

**Customers**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| name | varchar |
| city | varchar |

- city can be NULL.

## Example 1

**Input**

**Customers**

| customer_id | name | city |
|---|---|---|
| 1 | Asha | Pune |
| 2 | Bilal | Delhi |
| 3 | Charu | Pune |
| 4 | Dev | Agra |
| 5 | Esha | NULL |

**Expected output**

**Result**

| city |
|---|
| Agra |
| Delhi |
| Pune |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

DISTINCT removes repeated values.

</details>

<details><summary>Hint 2</summary>

DISTINCT keeps NULL as a value, so filter it out.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

