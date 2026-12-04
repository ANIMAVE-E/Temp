# Orders in 2024 per Buyer

*SQL Lab › Advanced Interview Problems* · Difficulty: **Medium** · Full Access · Problem #347

Source: https://algorithmxlr8.io/solve-sql/orders-in-2024-per-buyer

## Task

For every user, report their join date and how many orders they placed as a buyer in 2024. Users with no such orders show 0.

Return `buyer_id`, `join_date` and `orders_in_2024`, sorted by buyer_id.

## Tables

**Users**

| Column | Type |
|---|---|
| user_id (PK) | int |
| join_date | date |

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| order_date | date |
| item_id | int |
| buyer_id | int |
| seller_id | int |

## Example 1

**Input**

**Users**

| user_id | join_date |
|---|---|
| 1 | 2023-01-01 |
| 2 | 2023-02-09 |
| 3 | 2023-01-19 |
| 4 | 2023-05-21 |

**Orders**

| order_id | order_date | item_id | buyer_id | seller_id |
|---|---|---|---|---|
| 1 | 2024-08-01 | 4 | 1 | 2 |
| 2 | 2023-08-02 | 2 | 1 | 3 |
| 3 | 2024-08-03 | 3 | 2 | 3 |
| 4 | 2023-08-04 | 1 | 4 | 2 |
| 5 | 2023-08-04 | 1 | 3 | 4 |
| 6 | 2024-08-05 | 2 | 2 | 4 |

**Expected output**

**Result**

| buyer_id | join_date | orders_in_2024 |
|---|---|---|
| 1 | 2023-01-01 | 1 |
| 2 | 2023-02-09 | 2 |
| 3 | 2023-01-19 | 0 |
| 4 | 2023-05-21 | 0 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Put the 2024 filter in the ON clause of the LEFT JOIN.

</details>

<details><summary>Hint 2</summary>

A filter in WHERE would drop users with no 2024 orders.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

