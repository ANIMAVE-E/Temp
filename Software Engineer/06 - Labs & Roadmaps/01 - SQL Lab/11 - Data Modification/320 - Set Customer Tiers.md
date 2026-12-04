# Set Customer Tiers

*SQL Lab › Data Modification* · Difficulty: **Medium** · Full Access · Problem #320

Source: https://algorithmxlr8.io/solve-sql/set-customer-tiers

## Task

Set every customer's tier from the total amount of their `completed` orders: `gold` for 50000 or more, `silver` for 10000 or more, and `bronze` otherwise. Customers with no completed orders are `bronze`.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Customers**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| name | varchar |
| tier | varchar |

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer_id | int |
| amount | int |
| status | varchar |

## Example 1

**Input**

**Customers**

| customer_id | name | tier |
|---|---|---|
| 1 | Asha | NULL |
| 2 | Bilal | gold |
| 3 | Charu | bronze |
| 4 | Dev | NULL |

**Orders**

| order_id | customer_id | amount | status |
|---|---|---|---|
| 1 | 1 | 30000 | completed |
| 2 | 1 | 25000 | completed |
| 3 | 2 | 60000 | cancelled |
| 4 | 2 | 5000 | completed |
| 5 | 3 | 10000 | completed |
| 6 | 1 | 90000 | returned |

**Expected output**

**Result**

| customer_id | name | tier |
|---|---|---|
| 1 | Asha | gold |
| 2 | Bilal | bronze |
| 3 | Charu | silver |
| 4 | Dev | bronze |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Use a correlated subquery for each customer's completed total.

</details>

<details><summary>Hint 2</summary>

Wrap it in a CASE to turn the total into a tier.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT customer_id, name, tier FROM Customers ORDER BY customer_id;

