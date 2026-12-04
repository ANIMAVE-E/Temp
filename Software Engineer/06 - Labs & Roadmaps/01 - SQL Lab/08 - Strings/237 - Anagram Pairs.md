# Anagram Pairs

*SQL Lab › Strings* · Difficulty: **Hard** · Full Access · Problem #237

Source: https://algorithmxlr8.io/solve-sql/anagram-pairs

## Task

The `Words` table stores different lowercase words.

Two words are anagrams when they use exactly the same letters the same number of times, like `listen` and `silent`. Find every pair of anagrams, with the alphabetically smaller word first.

Return `word_a` and `word_b`, sorted by word_a and then by word_b.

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
| 1 | listen |
| 2 | silent |
| 3 | enlist |
| 4 | google |
| 5 | elgoog |
| 6 | cat |
| 7 | act |
| 8 | dog |

**Expected output**

**Result**

| word_a | word_b |
|---|---|
| act | cat |
| elgoog | google |
| enlist | listen |
| enlist | silent |
| listen | silent |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Anagrams have the same letters once the letters are sorted.

</details>

<details><summary>Hint 2</summary>

Split each word into letters with a recursive CTE, then join them back in sorted order with GROUP_CONCAT(c, '' ORDER BY c).

</details>

## Starter query

```sql
-- Write your SQLite query below
```

