# Ticket Queue Order

*SQL Lab › Select and Filter* · Difficulty: **Hard** · Full Access · Problem #24

Source: https://algorithmxlr8.io/solve-sql/ticket-queue-order

## Task

The `Tickets` table stores support tickets. `priority` is `high`, `medium` or `low`. `status` is `open` or `closed`, and NULL also means open.

Show the open tickets in the order the team should handle them: high priority first, then medium, then low. Within the same priority, older tickets come first, and then the smaller ticket_id.

Return `ticket_id`, `priority` and `created_at` in that order.

## Tables

**Tickets**

| Column | Type |
|---|---|
| ticket_id (PK) | int |
| priority | varchar |
| status | varchar |
| created_at | datetime |

- status can be NULL.

## Example 1

**Input**

**Tickets**

| ticket_id | priority | status | created_at |
|---|---|---|---|
| 1 | low | open | 2024-05-01 09:00 |
| 2 | high | closed | 2024-05-01 08:00 |
| 3 | medium | NULL | 2024-05-01 10:00 |
| 4 | high | open | 2024-05-02 11:00 |
| 5 | high | NULL | 2024-05-01 12:00 |
| 6 | medium | open | 2024-05-01 09:30 |

**Expected output**

**Result**

| ticket_id | priority | created_at |
|---|---|---|
| 5 | high | 2024-05-01 12:00 |
| 4 | high | 2024-05-02 11:00 |
| 6 | medium | 2024-05-01 09:30 |
| 3 | medium | 2024-05-01 10:00 |
| 1 | low | 2024-05-01 09:00 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Sorting by the priority text gives high, low, medium.

</details>

<details><summary>Hint 2</summary>

ORDER BY can use a CASE expression that maps each priority to a number.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

