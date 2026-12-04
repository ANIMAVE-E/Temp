# Invoice Due Dates

*SQL Lab › Dates* · Difficulty: **Easy** · Full Access · Problem #246

Source: https://algorithmxlr8.io/solve-sql/invoice-due-dates

## Task

The `Invoices` table stores the date each invoice was issued. Payment is due 30 days later.

Return `invoice_id` and `due_on`, sorted by invoice_id.

## Tables

**Invoices**

| Column | Type |
|---|---|
| invoice_id (PK) | int |
| issued_on | date |

## Example 1

**Input**

**Invoices**

| invoice_id | issued_on |
|---|---|
| 1 | 2024-01-15 |
| 2 | 2024-02-10 |
| 3 | 2024-12-15 |

**Expected output**

**Result**

| invoice_id | due_on |
|---|---|
| 1 | 2024-02-14 |
| 2 | 2024-03-11 |
| 3 | 2025-01-14 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

date(d, '+30 days') adds days and handles month and year ends.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

