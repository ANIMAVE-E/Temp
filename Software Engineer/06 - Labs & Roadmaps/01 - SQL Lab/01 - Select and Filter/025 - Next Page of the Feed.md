# Next Page of the Feed

*SQL Lab › Select and Filter* · Difficulty: **Hard** · Full Access · Problem #25

Source: https://algorithmxlr8.io/solve-sql/next-page-of-the-feed

## Task

The `Posts` table stores posts with the time they were created. The feed shows posts by created_at from newest to oldest, and by post_id from largest to smallest when two posts share the same time.

The app has already shown every post up to and including the post with created_at `2024-05-02 10:00` and post_id 7. Return the next 3 posts of the feed.

Return `post_id` and `created_at` in feed order.

## Tables

**Posts**

| Column | Type |
|---|---|
| post_id (PK) | int |
| author | varchar |
| created_at | datetime |

## Example 1

**Input**

**Posts**

| post_id | author | created_at |
|---|---|---|
| 1 | asha | 2024-05-01 09:00 |
| 2 | bilal | 2024-05-02 10:00 |
| 3 | gopal | 2024-04-30 12:00 |
| 4 | esha | 2024-05-03 08:00 |
| 5 | farah | 2024-05-01 18:00 |
| 7 | charu | 2024-05-02 10:00 |
| 9 | dev | 2024-05-02 10:00 |

**Expected output**

**Result**

| post_id | created_at |
|---|---|
| 2 | 2024-05-02 10:00 |
| 5 | 2024-05-01 18:00 |
| 1 | 2024-05-01 09:00 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Posts with the same time as the last shown post can still come next.

</details>

<details><summary>Hint 2</summary>

Keep rows that are older, or at the same time with a smaller post_id.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

