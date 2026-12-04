# Remove Customers without Orders

*SQL Lab › Data Modification* · Difficulty: **Medium** · Full Access · Problem #315

Source: https://algorithmxlr8.io/solve-sql/remove-customers-without-orders

## Task

Delete every customer who has never placed an order. Orders from guest checkout have a NULL `customer_id`.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Customers**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| name | varchar |

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer_id | int |

- customer_id is NULL for guest orders.

## Example 1

**Input**

**Customers**

| customer_id | name |
|---|---|
| 1 | Asha |
| 2 | Bilal |
| 3 | Charu |
| 4 | Dev |

**Orders**

| order_id | customer_id |
|---|---|
| 1 | 1 |
| 2 | 3 |
| 3 | NULL |
| 4 | 1 |

**Expected output**

**Result**

| customer_id | name |
|---|---|
| 1 | Asha |
| 3 | Charu |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

NOT IN (SELECT customer_id FROM Orders) is never true when that list contains a NULL.

</details>

<details><summary>Hint 2</summary>

Use NOT EXISTS instead.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT customer_id, name FROM Customers ORDER BY customer_id;

