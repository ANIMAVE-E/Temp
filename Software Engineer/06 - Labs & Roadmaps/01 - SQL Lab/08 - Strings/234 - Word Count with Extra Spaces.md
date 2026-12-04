# Word Count with Extra Spaces

*SQL Lab › Strings* · Difficulty: **Hard** · Full Access · Problem #234

Source: https://algorithmxlr8.io/solve-sql/word-count-with-extra-spaces

## Task

The `Reviews` table stores reviews made only of letters and spaces. Reviews can have extra spaces at the start, at the end and between words.

Count the words in each review. A review that is empty or has only spaces has 0 words.

Return `review_id` and `words`, sorted by review_id.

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
| 1 | great food |
| 2 |   very   tasty  biryani  |
| 3 |     |
| 4 | ok |

**Expected output**

**Result**

| review_id | words |
|---|---|
| 1 | 2 |
| 2 | 3 |
| 3 | 0 |
| 4 | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

With single spaces, words = spaces + 1.

</details>

<details><summary>Hint 2</summary>

Squeeze runs of spaces into one first. One trick is to replace ' ' with ' ~', then remove '~ ', then remove '~'.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

