# Not Referred by Customer 2

*SQL Lab › Select and Filter* · Difficulty: **Easy** · Problem #3

Source: https://algorithmxlr8.io/solve-sql/not-referred-by-customer-two

## Task

The `Customer` table stores each customer and the id of the customer who referred them. `referee_id` is NULL when nobody referred the customer.

Write a query to find the names of customers who were not referred by the customer with id 2. A customer with no referrer counts as not referred by customer 2.

Return `name`. The rows can be in any order.

## Tables

**Customer**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |
| referee_id | int |

- referee_id can be NULL.

## Example 1

**Input**

**Customer**

| id | name | referee_id |
|---|---|---|
| 1 | Ananya | NULL |
| 2 | Rohan | NULL |
| 3 | Priya | 2 |
| 4 | Vikram | NULL |
| 5 | Neha | 1 |
| 6 | Arjun | 2 |

**Expected output**

**Result**

| name |
|---|
| Ananya |
| Rohan |
| Vikram |
| Neha |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

`referee_id <> 2` is never true when referee_id is NULL.

</details>

<details><summary>Hint 2</summary>

Add a separate IS NULL check.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

