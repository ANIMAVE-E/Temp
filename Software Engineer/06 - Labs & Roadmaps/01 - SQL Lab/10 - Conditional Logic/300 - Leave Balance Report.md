# Leave Balance Report

*SQL Lab › Conditional Logic* · Difficulty: **Hard** · Full Access · Problem #300

Source: https://algorithmxlr8.io/solve-sql/leave-balance-report

## Task

Each employee gets 12 casual leaves and 8 sick leaves in a year. The `Leaves` table stores leave requests of kind `casual`, `sick` or `unpaid`, and only `approved` requests count.

For each employee, report the casual and sick leaves left (never below 0) and the unpaid days. Unpaid days are the approved unpaid leave plus any casual leave above 12 and any sick leave above 8. Employees with no leave keep their full balance.

Return `name`, `casual_left`, `sick_left` and `unpaid_days`, sorted by emp_id.

## Tables

**Employees**

| Column | Type |
|---|---|
| emp_id (PK) | int |
| name | varchar |

**Leaves**

| Column | Type |
|---|---|
| leave_id (PK) | int |
| emp_id | int |
| kind | varchar |
| days | int |
| status | varchar |

- status is approved, rejected or pending.

## Example 1

**Input**

**Employees**

| emp_id | name |
|---|---|
| 1 | Asha |
| 2 | Bilal |
| 3 | Charu |
| 4 | Dev |

**Leaves**

| leave_id | emp_id | kind | days | status |
|---|---|---|---|---|
| 1 | 1 | casual | 5 | approved |
| 2 | 1 | casual | 3 | approved |
| 3 | 1 | sick | 2 | approved |
| 4 | 1 | casual | 4 | rejected |
| 5 | 2 | casual | 14 | approved |
| 6 | 2 | sick | 10 | approved |
| 7 | 2 | unpaid | 2 | approved |
| 8 | 3 | casual | 2 | pending |
| 9 | 3 | sick | 1 | approved |

**Expected output**

**Result**

| name | casual_left | sick_left | unpaid_days |
|---|---|---|---|
| Asha | 4 | 6 | 0 |
| Bilal | 0 | 0 | 6 |
| Charu | 12 | 7 | 0 |
| Dev | 12 | 8 | 0 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Sum the approved days of each kind with SUM(CASE ... END).

</details>

<details><summary>Hint 2</summary>

An employee with no approved leave of a kind gets NULL from SUM, so wrap it in COALESCE.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

