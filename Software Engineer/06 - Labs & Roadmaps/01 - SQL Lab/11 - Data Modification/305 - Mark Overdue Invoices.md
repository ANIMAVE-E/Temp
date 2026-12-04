# Mark Overdue Invoices

*SQL Lab › Data Modification* · Difficulty: **Easy** · Full Access · Problem #305

Source: https://algorithmxlr8.io/solve-sql/mark-overdue-invoices

## Task

The `Invoices` table stores each invoice's due date and a status of `paid`, `unpaid` or `overdue`.

It is 2024-06-01. Every unpaid invoice with a due date before 2024-06-01 becomes `overdue`. Paid invoices never change.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Invoices**

| Column | Type |
|---|---|
| invoice_id (PK) | int |
| customer | varchar |
| due_date | date |
| status | varchar |

## Example 1

**Input**

**Invoices**

| invoice_id | customer | due_date | status |
|---|---|---|---|
| 1 | Asha | 2024-05-15 | unpaid |
| 2 | Bilal | 2024-05-20 | paid |
| 3 | Charu | 2024-06-01 | unpaid |
| 4 | Dev | 2024-04-01 | overdue |
| 5 | Esha | 2024-07-01 | unpaid |

**Expected output**

**Result**

| invoice_id | customer | due_date | status |
|---|---|---|---|
| 1 | Asha | 2024-05-15 | overdue |
| 2 | Bilal | 2024-05-20 | paid |
| 3 | Charu | 2024-06-01 | unpaid |
| 4 | Dev | 2024-04-01 | overdue |
| 5 | Esha | 2024-07-01 | unpaid |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Both conditions go in the WHERE clause with AND.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT invoice_id, customer, due_date, status FROM Invoices ORDER BY invoice_id;

