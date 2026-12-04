# Track Address History

*SQL Lab › Data Modification* · Difficulty: **Hard** · Full Access · Problem #328

Source: https://algorithmxlr8.io/solve-sql/track-address-history

## Task

`AddressHistory` keeps every address a customer has had. The current address has `valid_to` NULL. The `Moves` table has at most one new address per customer.

For each move:

- If the current address is already the same, change nothing.
- Otherwise, close the current row by setting valid_to to `moved_on`, and add a new current row for the new address starting on `moved_on`.
- A customer with no history just gets the new current row.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**AddressHistory**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| address | varchar |
| valid_from (PK) | date |
| valid_to | date |

- valid_to is NULL for the current address.

**Moves**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| address | varchar |
| moved_on | date |

## Example 1

**Input**

**AddressHistory**

| customer_id | address | valid_from | valid_to |
|---|---|---|---|
| 1 | Pune | 2020-01-01 | 2022-06-30 |
| 1 | Mumbai | 2022-07-01 | NULL |
| 2 | Delhi | 2021-03-01 | NULL |
| 3 | Goa | 2019-01-01 | NULL |

**Moves**

| customer_id | address | moved_on |
|---|---|---|
| 1 | Bengaluru | 2024-05-01 |
| 2 | Delhi | 2024-05-10 |
| 4 | Indore | 2024-04-01 |

**Expected output**

**Result**

| customer_id | address | valid_from | valid_to |
|---|---|---|---|
| 1 | Pune | 2020-01-01 | 2022-06-30 |
| 1 | Mumbai | 2022-07-01 | 2024-05-01 |
| 1 | Bengaluru | 2024-05-01 | NULL |
| 2 | Delhi | 2021-03-01 | NULL |
| 3 | Goa | 2019-01-01 | NULL |
| 4 | Indore | 2024-04-01 | NULL |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Close the current rows that really changed first.

</details>

<details><summary>Hint 2</summary>

After that, every move whose customer has no current row needs a new row.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT customer_id, address, valid_from, valid_to FROM AddressHistory ORDER BY customer_id, valid_from;

