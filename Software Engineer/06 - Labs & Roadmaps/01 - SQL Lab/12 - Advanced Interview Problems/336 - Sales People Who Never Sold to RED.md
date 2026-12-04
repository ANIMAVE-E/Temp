# Sales People Who Never Sold to RED

*SQL Lab › Advanced Interview Problems* · Difficulty: **Easy** · Full Access · Problem #336

Source: https://algorithmxlr8.io/solve-sql/never-sold-to-red

## Task

Find the names of all salespeople who have no order with the company named `RED`.

Return `name`, sorted alphabetically.

## Tables

**SalesPerson**

| Column | Type |
|---|---|
| sales_id (PK) | int |
| name | varchar |

**Company**

| Column | Type |
|---|---|
| com_id (PK) | int |
| name | varchar |
| city | varchar |

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| order_date | date |
| com_id | int |
| sales_id | int |
| amount | int |

## Example 1

**Input**

**SalesPerson**

| sales_id | name |
|---|---|
| 1 | Jai |
| 2 | Asha |
| 3 | Meena |
| 4 | Dev |
| 5 | Ravi |

**Company**

| com_id | name | city |
|---|---|---|
| 1 | RED | Pune |
| 2 | ORANGE | Delhi |
| 3 | YELLOW | Goa |
| 4 | GREEN | Agra |

**Orders**

| order_id | order_date | com_id | sales_id | amount |
|---|---|---|---|---|
| 1 | 2024-01-01 | 3 | 4 | 10000 |
| 2 | 2024-02-01 | 4 | 5 | 5000 |
| 3 | 2024-03-01 | 1 | 1 | 50000 |
| 4 | 2024-04-01 | 1 | 4 | 25000 |

**Expected output**

**Result**

| name |
|---|
| Asha |
| Meena |
| Ravi |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

First find the salespeople who did sell to RED.

</details>

<details><summary>Hint 2</summary>

Then keep everyone who is not in that list.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

