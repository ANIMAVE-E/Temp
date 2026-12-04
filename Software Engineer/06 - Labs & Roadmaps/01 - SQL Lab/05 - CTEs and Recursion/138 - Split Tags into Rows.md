# Split Tags into Rows

*SQL Lab › CTEs and Recursion* · Difficulty: **Medium** · Full Access · Problem #138

Source: https://algorithmxlr8.io/solve-sql/split-tags-into-rows

## Task

The `Posts` table stores the tags of each post as one text, separated by commas with no spaces. A post can have an empty tag list.

Split the tags so that each tag is its own row. Posts with an empty tag list produce no rows.

Return `post_id` and `tag`, sorted by post_id and then by tag.

## Tables

**Posts**

| Column | Type |
|---|---|
| post_id (PK) | int |
| tags | varchar |

## Example 1

**Input**

**Posts**

| post_id | tags |
|---|---|
| 1 | sql,joins,cte |
| 2 | dsa |
| 3 |  |
| 4 | window,sql |

**Expected output**

**Result**

| post_id | tag |
|---|---|
| 1 | cte |
| 1 | joins |
| 1 | sql |
| 2 | dsa |
| 4 | sql |
| 4 | window |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Add a comma to the end so every tag ends with one.

</details>

<details><summary>Hint 2</summary>

Each step cuts off the text before the first comma.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

