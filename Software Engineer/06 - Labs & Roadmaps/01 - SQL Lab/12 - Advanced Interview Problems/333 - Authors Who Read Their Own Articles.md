# Authors Who Read Their Own Articles

*SQL Lab › Advanced Interview Problems* · Difficulty: **Easy** · Full Access · Problem #333

Source: https://algorithmxlr8.io/solve-sql/authors-who-read-their-own-articles

## Task

Each row of `Views` is one view of an article. The table can contain the same row more than once.

Find every author who viewed at least one of their own articles.

Return their id as `id`, sorted in ascending order, with each author listed once.

## Tables

**Views**

| Column | Type |
|---|---|
| article_id | int |
| author_id | int |
| viewer_id | int |
| view_date | date |

- Rows can repeat.

## Example 1

**Input**

**Views**

| article_id | author_id | viewer_id | view_date |
|---|---|---|---|
| 1 | 3 | 5 | 2024-08-01 |
| 1 | 3 | 6 | 2024-08-02 |
| 2 | 7 | 7 | 2024-08-01 |
| 2 | 7 | 6 | 2024-08-02 |
| 4 | 7 | 1 | 2024-07-22 |
| 3 | 4 | 4 | 2024-07-21 |
| 3 | 4 | 4 | 2024-07-21 |

**Expected output**

**Result**

| id |
|---|
| 4 |
| 7 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Compare two columns of the same row.

</details>

<details><summary>Hint 2</summary>

DISTINCT removes the repeats.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

