# Archive Old Orders

*SQL Lab › Data Modification* · Difficulty: **Medium** · Full Access · Problem #318

Source: https://algorithmxlr8.io/solve-sql/archive-old-orders

## Task

Move every order placed before 2024-01-01 from `Orders` into `ArchivedOrders`. After the move, those orders must exist only in ArchivedOrders. Orders that were already archived stay there.

After your statements run, we read the tables with the check query shown below and compare the result with the expected table.

## Tables

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer | varchar |
| order_date | date |
| amount | int |

**ArchivedOrders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| customer | varchar |
| order_date | date |
| amount | int |

## Example 1

**Input**

**Orders**

| order_id | customer | order_date | amount |
|---|---|---|---|
| 1 | Asha | 2023-11-20 | 500 |
| 2 | Bilal | 2023-12-31 | 800 |
| 3 | Charu | 2024-01-01 | 300 |
| 4 | Dev | 2024-02-14 | 1200 |

**ArchivedOrders**

| order_id | customer | order_date | amount |
|---|---|---|---|
| 90 | Esha | 2022-05-01 | 50 |

**Expected output**

**Result**

| place | order_id | customer | order_date | amount |
|---|---|---|---|---|
| active | 3 | Charu | 2024-01-01 | 300 |
| active | 4 | Dev | 2024-02-14 | 1200 |
| archived | 1 | Asha | 2023-11-20 | 500 |
| archived | 2 | Bilal | 2023-12-31 | 800 |
| archived | 90 | Esha | 2022-05-01 | 50 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Copy first with INSERT INTO ... SELECT, then DELETE the same rows.

</details>

<details><summary>Hint 2</summary>

Write both statements one after the other, separated by a semicolon.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT 'active' AS place, order_id, customer, order_date, amount FROM Orders UNION ALL SELECT 'archived', order_id, customer, order_date, amount FROM ArchivedOrders ORDER BY place, order_id;

