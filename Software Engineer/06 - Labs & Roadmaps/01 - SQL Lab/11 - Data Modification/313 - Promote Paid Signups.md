# Promote Paid Signups

*SQL Lab › Data Modification* · Difficulty: **Medium** · Full Access · Problem #313

Source: https://algorithmxlr8.io/solve-sql/promote-paid-signups

## Task

Copy every paid signup (`paid` = 1) into `Customers`. Use signup_id as customer_id and set `joined_from` to `signup`. Signups that are already customers (same id) must not be copied again.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Signups**

| Column | Type |
|---|---|
| signup_id (PK) | int |
| name | varchar |
| email | varchar |
| paid | int |

**Customers**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| name | varchar |
| email | varchar |
| joined_from | varchar |

## Example 1

**Input**

**Signups**

| signup_id | name | email | paid |
|---|---|---|---|
| 1 | Asha | asha@mail.in | 1 |
| 2 | Bilal | bilal@mail.in | 1 |
| 3 | Charu | charu@mail.in | 1 |
| 4 | Dev | dev@mail.in | 0 |
| 5 | Esha | esha@mail.in | 1 |

**Customers**

| customer_id | name | email | joined_from |
|---|---|---|---|
| 1 | Asha | asha@mail.in | sales |
| 3 | Charu | charu@mail.in | signup |

**Expected output**

**Result**

| customer_id | name | email | joined_from |
|---|---|---|---|
| 1 | Asha | asha@mail.in | sales |
| 2 | Bilal | bilal@mail.in | signup |
| 3 | Charu | charu@mail.in | signup |
| 5 | Esha | esha@mail.in | signup |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

INSERT INTO ... SELECT ... copies the rows a query returns.

</details>

<details><summary>Hint 2</summary>

Skip ids that are already in Customers.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT customer_id, name, email, joined_from FROM Customers ORDER BY customer_id;

