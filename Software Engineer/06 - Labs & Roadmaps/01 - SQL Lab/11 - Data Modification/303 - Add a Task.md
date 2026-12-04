# Add a Task

*SQL Lab › Data Modification* · Difficulty: **Easy** · Full Access · Problem #303

Source: https://algorithmxlr8.io/solve-sql/add-a-task

## Task

The `Tasks` table has default values: `done` is 0 and `priority` is `normal` unless given.

Add a task with task_id 10 and title `Write tests`. Leave `done` and `priority` to their defaults.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Tasks**

| Column | Type |
|---|---|
| task_id (PK) | int |
| title | varchar |
| done | int |
| priority | varchar |

- done defaults to 0.
- priority defaults to normal.

## Example 1

**Input**

**Tasks**

| task_id | title | done | priority |
|---|---|---|---|
| 1 | Plan sprint | 1 | high |
| 2 | Fix login bug | 0 | normal |

**Expected output**

**Result**

| task_id | title | done | priority |
|---|---|---|---|
| 1 | Plan sprint | 1 | high |
| 2 | Fix login bug | 0 | normal |
| 10 | Write tests | 0 | normal |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

List only the columns you fill in: INSERT INTO Tasks (task_id, title) VALUES (...).

</details>

<details><summary>Hint 2</summary>

Columns you leave out get their DEFAULT value.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT task_id, title, done, priority FROM Tasks ORDER BY task_id;

