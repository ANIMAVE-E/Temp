# Most Used Words

*SQL Lab › CTEs and Recursion* · Difficulty: **Hard** · Full Access · Problem #149

Source: https://algorithmxlr8.io/solve-sql/most-used-words

## Task

The `Reviews` table stores restaurant reviews. Every review is in lowercase and its words are separated by single spaces.

Split every review into words and find the words used at least twice across all reviews.

Return `word` and `uses`, sorted by uses from highest to lowest and then by word.

## Tables

**Reviews**

| Column | Type |
|---|---|
| review_id (PK) | int |
| text | varchar |

## Example 1

**Input**

**Reviews**

| review_id | text |
|---|---|
| 1 | great food great service |
| 2 | food was cold |
| 3 | great place |

**Expected output**

**Result**

| word | uses |
|---|---|
| great | 3 |
| food | 2 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Split the text one word at a time with a recursive CTE.

</details>

<details><summary>Hint 2</summary>

Then group the words and count them.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

