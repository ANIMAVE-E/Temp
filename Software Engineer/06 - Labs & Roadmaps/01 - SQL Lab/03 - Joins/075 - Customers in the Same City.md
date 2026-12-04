# Customers in the Same City

*SQL Lab › Joins* · Difficulty: **Medium** · Full Access · Problem #75

Source: https://algorithmxlr8.io/solve-sql/customers-in-the-same-city

## Task

The `Customers` table stores the city of each customer.

Find every pair of different customers who live in the same city. Report each pair once, with the customer who has the smaller id first.

Return `city`, `customer_a` and `customer_b`, sorted by city, then by the first customer's id and then by the second customer's id.

## Tables

**Customers**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| name | varchar |
| city | varchar |

## Example 1

**Input**

**Customers**

| customer_id | name | city |
|---|---|---|
| 1 | Asha | Pune |
| 2 | Bilal | Delhi |
| 3 | Charu | Pune |
| 4 | Dev | Pune |
| 5 | Esha | Delhi |
| 6 | Farah | Goa |

**Expected output**

**Result**

| city | customer_a | customer_b |
|---|---|---|
| Delhi | Bilal | Esha |
| Pune | Asha | Charu |
| Pune | Asha | Dev |
| Pune | Charu | Dev |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Join the table with itself on city.

</details>

<details><summary>Hint 2</summary>

a.customer_id < b.customer_id keeps each pair once and skips pairing a customer with themselves.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

