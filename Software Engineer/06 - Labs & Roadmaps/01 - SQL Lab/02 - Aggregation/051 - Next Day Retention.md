# Next Day Retention

*SQL Lab › Aggregation* · Difficulty: **Hard** · Full Access · Problem #51

Source: https://algorithmxlr8.io/solve-sql/first-day-retention

## Task

The `Activity` table logs the days each player logged in to a game.

Report the fraction of players who logged in again on the day right after their first login, rounded to 2 decimal places. Divide by the total number of players.

Return a single column `fraction`.

## Tables

**Activity**

| Column | Type |
|---|---|
| player_id (PK) | int |
| device_id | int |
| event_date (PK) | date |
| games_played | int |

## Example 1

**Input**

**Activity**

| player_id | device_id | event_date | games_played |
|---|---|---|---|
| 1 | 2 | 2024-03-01 | 5 |
| 1 | 2 | 2024-03-02 | 6 |
| 2 | 3 | 2024-06-25 | 1 |
| 3 | 1 | 2024-03-02 | 0 |
| 3 | 4 | 2024-07-03 | 5 |

**Expected output**

**Result**

| fraction |
|---|
| 0.33 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Find each player's first login with MIN.

</details>

<details><summary>Hint 2</summary>

Join back to Activity and look for a row exactly one day later.

</details>

<details><summary>Hint 3</summary>

In SQLite, julianday(b) - julianday(a) gives the number of days between two dates.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

