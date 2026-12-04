# URL Slugs

*SQL Lab › Strings* · Difficulty: **Easy** · Full Access · Problem #217

Source: https://algorithmxlr8.io/solve-sql/url-slugs

## Task

The `Posts` table stores blog post titles. Words in a title are separated by single spaces.

The slug of a post is its title in lowercase with every space replaced by a hyphen.

Return `post_id` and `slug`, sorted by post_id.

## Tables

**Posts**

| Column | Type |
|---|---|
| post_id (PK) | int |
| title | varchar |

## Example 1

**Input**

**Posts**

| post_id | title |
|---|---|
| 1 | Learn SQL Fast |
| 2 | Window Functions Guide |
| 3 | Joins |

**Expected output**

**Result**

| post_id | slug |
|---|---|
| 1 | learn-sql-fast |
| 2 | window-functions-guide |
| 3 | joins |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

REPLACE swaps every space for a hyphen and LOWER changes the case.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

