# Most Vowels

*SQL Lab › Strings* · Difficulty: **Hard** · Full Access · Problem #235

Source: https://algorithmxlr8.io/solve-sql/most-vowels

## Task

The `Words` table stores lowercase words.

Find the word with the most vowels (a, e, i, o, u). If several words tie, return all of them.

Return `word` and `vowels`, sorted by word.

## Tables

**Words**

| Column | Type |
|---|---|
| word_id (PK) | int |
| word | varchar |

## Example 1

**Input**

**Words**

| word_id | word |
|---|---|
| 1 | education |
| 2 | queue |
| 3 | rhythm |
| 4 | sequoia |

**Expected output**

**Result**

| word | vowels |
|---|---|
| education | 5 |
| sequoia | 5 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Remove all five vowels with nested REPLACE calls and compare lengths.

</details>

<details><summary>Hint 2</summary>

Then keep the words with the largest count.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

