# Unique Visitors across Apps

*SQL Lab › Set Operations* · Difficulty: **Medium** · Full Access · Problem #200

Source: https://algorithmxlr8.io/solve-sql/unique-visitors-across-apps

## Task

`WebVisits` and `AppVisits` log visits to a website and its app. A user can visit many times a day on either one.

For each day, count the different users who visited on the web or in the app. A user who used both on the same day counts once.

Return `day` and `users`, sorted by day.

## Tables

**WebVisits**

| Column | Type |
|---|---|
| user_id | int |
| day | date |

- This table has no primary key.

**AppVisits**

| Column | Type |
|---|---|
| user_id | int |
| day | date |

- This table has no primary key.

## Example 1

**Input**

**WebVisits**

| user_id | day |
|---|---|
| 1 | 2024-05-01 |
| 2 | 2024-05-01 |
| 1 | 2024-05-01 |
| 3 | 2024-05-02 |

**AppVisits**

| user_id | day |
|---|---|
| 1 | 2024-05-01 |
| 4 | 2024-05-01 |
| 3 | 2024-05-03 |

**Expected output**

**Result**

| day | users |
|---|---|
| 2024-05-01 | 3 |
| 2024-05-02 | 1 |
| 2024-05-03 | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

UNION of (user_id, day) pairs removes repeated visits.

</details>

<details><summary>Hint 2</summary>

Then count the pairs per day.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

