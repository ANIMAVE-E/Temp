# Keep the Latest Record

*SQL Lab › Window Functions* · Difficulty: **Medium** · Full Access · Problem #165

Source: https://algorithmxlr8.io/solve-sql/keep-the-latest-record

## Task

The `Contacts` table has duplicate rows for some emails, each with its own phone number and update time.

For each email, keep only the most recently updated row. If two rows share the latest time, keep the one with the larger row_id.

Return `email` and `phone`, sorted by email.

## Tables

**Contacts**

| Column | Type |
|---|---|
| row_id (PK) | int |
| email | varchar |
| phone | varchar |
| updated_at | datetime |

## Example 1

**Input**

**Contacts**

| row_id | email | phone | updated_at |
|---|---|---|---|
| 1 | asha@mail.in | 98000 | 2024-01-01 10:00 |
| 2 | asha@mail.in | 98111 | 2024-03-01 09:00 |
| 3 | bilal@mail.in | 97000 | 2024-02-02 08:00 |
| 4 | charu@mail.in | 96000 | 2024-01-01 10:00 |
| 5 | charu@mail.in | 96111 | 2024-01-01 10:00 |

**Expected output**

**Result**

| email | phone |
|---|---|
| asha@mail.in | 98111 |
| bilal@mail.in | 97000 |
| charu@mail.in | 96111 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Number the rows of each email, newest first.

</details>

<details><summary>Hint 2</summary>

Keep the rows numbered 1.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

