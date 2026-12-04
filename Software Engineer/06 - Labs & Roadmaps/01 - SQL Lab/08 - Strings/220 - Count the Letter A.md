# Count the Letter A

*SQL Lab › Strings* · Difficulty: **Easy** · Full Access · Problem #220

Source: https://algorithmxlr8.io/solve-sql/count-the-letter-a

## Task

The `Words` table stores words in lowercase.

Count how many times the letter `a` appears in each word.

Return `word` and `a_count`, sorted by word_id.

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
| 1 | banana |
| 2 | kiwi |
| 3 | papaya |
| 4 | mango |

**Expected output**

**Result**

| word | a_count |
|---|---|
| banana | 3 |
| kiwi | 0 |
| papaya | 3 |
| mango | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Remove every a with REPLACE and compare the lengths.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

