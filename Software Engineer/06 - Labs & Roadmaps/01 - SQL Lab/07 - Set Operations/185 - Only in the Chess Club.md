# Only in the Chess Club

*SQL Lab › Set Operations* · Difficulty: **Easy** · Full Access · Problem #185

Source: https://algorithmxlr8.io/solve-sql/only-in-the-chess-club

## Task

`ChessClub` and `MusicClub` list the students in each club.

Find the students who are in the chess club but not in the music club.

Return `student`, sorted alphabetically.

## Tables

**ChessClub**

| Column | Type |
|---|---|
| student (PK) | varchar |

**MusicClub**

| Column | Type |
|---|---|
| student (PK) | varchar |

## Example 1

**Input**

**ChessClub**

| student |
|---|
| Asha |
| Bilal |
| Charu |

**MusicClub**

| student |
|---|
| Charu |
| Dev |
| Asha |

**Expected output**

**Result**

| student |
|---|
| Bilal |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

EXCEPT removes the rows that appear in the second result.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

