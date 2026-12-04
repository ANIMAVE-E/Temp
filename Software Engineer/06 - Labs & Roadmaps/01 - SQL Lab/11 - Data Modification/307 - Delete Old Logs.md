# Delete Old Logs

*SQL Lab › Data Modification* · Difficulty: **Easy** · Full Access · Problem #307

Source: https://algorithmxlr8.io/solve-sql/delete-old-logs

## Task

The `Logs` table stores application logs with a level of `debug`, `info`, `warn` or `error`.

Delete every log created before 2024-01-01, except logs with level `error`, which are kept forever.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Logs**

| Column | Type |
|---|---|
| log_id (PK) | int |
| level | varchar |
| message | varchar |
| created_at | datetime |

- created_at looks like 2024-01-01 09:30:00.

## Example 1

**Input**

**Logs**

| log_id | level | message | created_at |
|---|---|---|---|
| 1 | info | Server started | 2023-12-31 23:59:59 |
| 2 | error | Disk full | 2023-11-02 10:00:00 |
| 3 | warn | Slow query | 2024-01-01 00:00:00 |
| 4 | debug | Cache miss | 2023-06-15 08:30:00 |
| 5 | info | User login | 2024-03-10 09:00:00 |

**Expected output**

**Result**

| log_id | level | message | created_at |
|---|---|---|---|
| 2 | error | Disk full | 2023-11-02 10:00:00 |
| 3 | warn | Slow query | 2024-01-01 00:00:00 |
| 5 | info | User login | 2024-03-10 09:00:00 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Text dates in this format compare correctly as strings.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT log_id, level, message, created_at FROM Logs ORDER BY log_id;

