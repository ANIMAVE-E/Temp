# All Sales from Two Channels

*SQL Lab › Set Operations* · Difficulty: **Easy** · Full Access · Problem #183

Source: https://algorithmxlr8.io/solve-sql/all-sales-from-two-channels

## Task

`OnlineSales` and `StoreSales` store the sales of two channels. The same sale_id can appear in both tables because each channel numbers its own sales.

Combine both into one list and label each row with its channel, `online` or `store`. Keep every row.

Return `channel`, `sale_id` and `amount`, sorted by channel and then by sale_id.

## Tables

**OnlineSales**

| Column | Type |
|---|---|
| sale_id (PK) | int |
| amount | int |

**StoreSales**

| Column | Type |
|---|---|
| sale_id (PK) | int |
| amount | int |

## Example 1

**Input**

**OnlineSales**

| sale_id | amount |
|---|---|
| 1 | 500 |
| 2 | 300 |

**StoreSales**

| sale_id | amount |
|---|---|
| 1 | 500 |
| 3 | 200 |

**Expected output**

**Result**

| channel | sale_id | amount |
|---|---|---|
| online | 1 | 500 |
| online | 2 | 300 |
| store | 1 | 500 |
| store | 3 | 200 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

UNION ALL stacks two results and keeps every row.

</details>

<details><summary>Hint 2</summary>

A text literal in each SELECT adds the label.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

