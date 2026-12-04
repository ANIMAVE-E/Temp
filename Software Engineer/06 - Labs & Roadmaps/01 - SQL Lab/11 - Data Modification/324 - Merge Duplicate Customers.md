# Merge Duplicate Customers

*SQL Lab › Data Modification* · Difficulty: **Hard** · Full Access · Problem #324

Source: https://algorithmxlr8.io/solve-sql/merge-duplicate-customers

## Task

Some customers signed up twice with the same email. Emails match when they are equal in lowercase.

For each `email` keep only the account with the smallest `id`. Move the orders of the other accounts to that account, then delete the other accounts. Orders of customers that do not exist stay unchanged.

After your statements run, we read the tables with the check query shown below and compare the result with the expected table.

## Tables

**Customers**

| Column | Type |
|---|---|
| id (PK) | int |
| name | varchar |
| email | varchar |

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer_id | int |
| amount | int |

## Example 1

**Input**

**Customers**

| id | name | email |
|---|---|---|
| 1 | Asha | asha@mail.in |
| 2 | Bilal | bilal@mail.in |
| 3 | Asha K | ASHA@mail.in |
| 4 | B | bilal@mail.in |
| 5 | Charu | charu@mail.in |

**Orders**

| order_id | customer_id | amount |
|---|---|---|
| 1 | 3 | 500 |
| 2 | 4 | 200 |
| 3 | 5 | 100 |
| 4 | 1 | 50 |
| 5 | 9 | 70 |

**Expected output**

**Result**

| kind | id | detail |
|---|---|---|
| customer | 1 | asha@mail.in |
| customer | 2 | bilal@mail.in |
| customer | 5 | charu@mail.in |
| order | 1 | 1 |
| order | 2 | 2 |
| order | 3 | 5 |
| order | 4 | 1 |
| order | 5 | 9 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Repoint the orders first, while the duplicate accounts still exist.

</details>

<details><summary>Hint 2</summary>

For an order's customer, the kept id is the smallest id with the same lowercase email.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT 'customer' AS kind, id, email AS detail FROM Customers UNION ALL SELECT 'order', order_id, customer_id FROM Orders ORDER BY kind, id;

