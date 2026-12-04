# Pad Invoice Numbers

*SQL Lab › Strings* · Difficulty: **Medium** · Full Access · Problem #226

Source: https://algorithmxlr8.io/solve-sql/pad-invoice-numbers

## Task

The `Invoices` table stores invoice ids as numbers.

Show each invoice id as a code made of `INV-` followed by the id padded with zeros to at least 5 digits, for example 7 becomes `INV-00007`. Ids longer than 5 digits are not cut.

Return `invoice_id` and `code`, sorted by invoice_id.

## Tables

**Invoices**

| Column | Type |
|---|---|
| invoice_id (PK) | int |
| amount | int |

## Example 1

**Input**

**Invoices**

| invoice_id | amount |
|---|---|
| 7 | 500 |
| 123 | 800 |
| 45678 | 200 |

**Expected output**

**Result**

| invoice_id | code |
|---|---|
| 7 | INV-00007 |
| 123 | INV-00123 |
| 45678 | INV-45678 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

SQLite's printf('%05d', n) pads a number with zeros.

</details>

<details><summary>Hint 2</summary>

SUBSTR('00000' || id, -5) would cut longer ids.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

