# Members of Both Clubs

*SQL Lab › Set Operations* · Difficulty: **Easy** · Full Access · Problem #184

Source: https://algorithmxlr8.io/solve-sql/members-of-both-clubs

## Task

`ChessClub` and `MusicClub` list the students in each club.

Find the students who are in both clubs.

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
| Asha |
| Charu |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

INTERSECT keeps rows found in both results.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

