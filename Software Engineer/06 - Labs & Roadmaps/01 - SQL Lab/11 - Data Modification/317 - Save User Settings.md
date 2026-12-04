# Save User Settings

*SQL Lab › Data Modification* · Difficulty: **Medium** · Full Access · Problem #317

Source: https://algorithmxlr8.io/solve-sql/save-user-settings

## Task

Save these settings in one statement:

- user 1, `theme` = `dark`
- user 1, `language` = `hi`
- user 2, `theme` = `light`

A setting that already exists gets the new value, and a new setting is inserted. All other settings stay the same.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Settings**

| Column | Type |
|---|---|
| user_id (PK) | int |
| key (PK) | varchar |
| value | varchar |

## Example 1

**Input**

**Settings**

| user_id | key | value |
|---|---|---|
| 1 | theme | light |
| 1 | font | mono |
| 2 | language | en |
| 3 | theme | dark |

**Expected output**

**Result**

| user_id | key | value |
|---|---|---|
| 1 | font | mono |
| 1 | language | hi |
| 1 | theme | dark |
| 2 | language | en |
| 2 | theme | light |
| 3 | theme | dark |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

INSERT ... ON CONFLICT (...) DO UPDATE is an upsert.

</details>

<details><summary>Hint 2</summary>

excluded.value is the value you tried to insert.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT user_id, key, value FROM Settings ORDER BY user_id, key;

