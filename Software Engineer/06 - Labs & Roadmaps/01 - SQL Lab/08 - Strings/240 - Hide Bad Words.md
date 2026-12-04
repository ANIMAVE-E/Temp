# Hide Bad Words

*SQL Lab › Strings* · Difficulty: **Hard** · Full Access · Problem #240

Source: https://algorithmxlr8.io/solve-sql/hide-bad-words

## Task

The `BadWords` table lists words to hide, each at most 10 letters long. The `Comments` table stores lowercase comments with single spaces between words, and the same bad word never appears twice in a row.

Replace every whole word in a comment that is a bad word with the same number of asterisks. A bad word inside a longer word, like bad in badminton, stays as it is.

Return `comment_id` and `clean_text`, sorted by comment_id.

## Tables

**BadWords**

| Column | Type |
|---|---|
| word (PK) | varchar |

**Comments**

| Column | Type |
|---|---|
| comment_id (PK) | int |
| text | varchar |

## Example 1

**Input**

**BadWords**

| word |
|---|
| bad |
| ugly |

**Comments**

| comment_id | text |
|---|---|
| 1 | this is bad food |
| 2 | badminton was fun |
| 3 | ugly and bad |
| 4 | bad |

**Expected output**

**Result**

| comment_id | clean_text |
|---|---|
| 1 | this is *** food |
| 2 | badminton was fun |
| 3 | **** and *** |
| 4 | *** |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Pad the comment with a space on each side so every word is surrounded by spaces.

</details>

<details><summary>Hint 2</summary>

Apply one REPLACE per bad word, one recursive step at a time.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

