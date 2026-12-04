# Palindrome Words

*SQL Lab › Strings* · Difficulty: **Hard** · Full Access · Problem #232

Source: https://algorithmxlr8.io/solve-sql/palindrome-words

## Task

The `Words` table stores lowercase words without spaces.

Find the words that read the same backwards as forwards, like `level`. SQLite has no built in function to reverse text.

Return `word`, sorted alphabetically.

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
| 1 | level |
| 2 | madam |
| 3 | sql |
| 4 | noon |
| 5 | racecar |
| 6 | data |

**Expected output**

**Result**

| word |
|---|
| level |
| madam |
| noon |
| racecar |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Build the reversed word one character at a time with a recursive CTE.

</details>

<details><summary>Hint 2</summary>

Start from the last character and move to the first.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

