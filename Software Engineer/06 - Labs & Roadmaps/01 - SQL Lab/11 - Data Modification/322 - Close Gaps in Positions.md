# Close Gaps in Positions

*SQL Lab › Data Modification* · Difficulty: **Hard** · Full Access · Problem #322

Source: https://algorithmxlr8.io/solve-sql/close-gaps-in-positions

## Task

Some songs were removed from playlists, so the `position` values have gaps.

Renumber the songs of every playlist as 1, 2, 3 and so on, keeping their current order.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**PlaylistSongs**

| Column | Type |
|---|---|
| playlist_id (PK) | int |
| song (PK) | varchar |
| position | int |

## Example 1

**Input**

**PlaylistSongs**

| playlist_id | song | position |
|---|---|---|
| 1 | Morning Raga | 9 |
| 1 | Monsoon | 2 |
| 1 | Long Drive | 5 |
| 2 | Focus | 4 |
| 2 | Night Walk | 10 |
| 1 | Old Letters | 12 |

**Expected output**

**Result**

| playlist_id | song | position |
|---|---|---|
| 1 | Monsoon | 1 |
| 1 | Long Drive | 2 |
| 1 | Morning Raga | 3 |
| 1 | Old Letters | 4 |
| 2 | Focus | 1 |
| 2 | Night Walk | 2 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Compute the new numbers with ROW_NUMBER() before changing anything.

</details>

<details><summary>Hint 2</summary>

A subquery on the same table inside SET can see rows that were already renumbered.

</details>

<details><summary>Hint 3</summary>

WITH ... UPDATE ... FROM joins the table to the new numbers.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT playlist_id, song, position FROM PlaylistSongs ORDER BY playlist_id, position;

