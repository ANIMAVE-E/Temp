# Store Post Tags

*SQL Lab › Data Modification* · Difficulty: **Hard** · Full Access · Problem #330

Source: https://algorithmxlr8.io/solve-sql/store-post-tags

## Task

Each post stores its tags as one comma separated string, typed by hand. `PostTags` is empty.

Fill PostTags with one row per post and tag. Trim the spaces around each tag, store it in lowercase, skip empty tags, and store each tag only once per post. A post with NULL tags gets no rows.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Posts**

| Column | Type |
|---|---|
| post_id (PK) | int |
| title | varchar |
| tags | varchar |

- tags can be NULL.

**PostTags**

| Column | Type |
|---|---|
| post_id (PK) | int |
| tag (PK) | varchar |

## Example 1

**Input**

**Posts**

| post_id | title | tags |
|---|---|---|
| 1 | Joins explained | sql, Joins,SQL ,  ctes |
| 2 | Intro | python |
| 3 | Empty | NULL |
| 4 | Commas | ,,web, , |
| 5 | Design | System Design,sql |

**PostTags**

| post_id | tag |
|---|---|


**Expected output**

**Result**

| post_id | tag |
|---|---|
| 1 | ctes |
| 1 | joins |
| 1 | sql |
| 2 | python |
| 4 | web |
| 5 | sql |
| 5 | system design |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

A recursive CTE can cut one tag off the front of the string at each step.

</details>

<details><summary>Hint 2</summary>

Add a trailing comma so the last tag ends with a comma too.

</details>

<details><summary>Hint 3</summary>

WITH ... INSERT INTO ... SELECT works in SQLite.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT post_id, tag FROM PostTags ORDER BY post_id, tag;

