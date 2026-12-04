# Mutual Friend Counts

*SQL Lab › Joins* · Difficulty: **Hard** · Full Access · Problem #82

Source: https://algorithmxlr8.io/solve-sql/mutual-friend-counts

## Task

The `Friends` table stores friendships. Each friendship is stored once with the smaller user id in `user1`, and it works both ways.

For every friendship, count the mutual friends of the two users. A mutual friend is a third user who is friends with both of them. Report every friendship, including those with 0 mutual friends.

Return `user1`, `user2` and `mutual_friends`, sorted by user1 and then by user2.

## Tables

**Friends**

| Column | Type |
|---|---|
| user1 (PK) | int |
| user2 (PK) | int |

- user1 is always smaller than user2.

## Example 1

**Input**

**Friends**

| user1 | user2 |
|---|---|
| 1 | 2 |
| 1 | 3 |
| 2 | 3 |
| 1 | 4 |
| 3 | 4 |
| 4 | 5 |

**Expected output**

**Result**

| user1 | user2 | mutual_friends |
|---|---|---|
| 1 | 2 | 1 |
| 1 | 3 | 2 |
| 1 | 4 | 1 |
| 2 | 3 | 1 |
| 3 | 4 | 1 |
| 4 | 5 | 0 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Store every friendship in both directions first, for example with UNION ALL.

</details>

<details><summary>Hint 2</summary>

Two users share a friend when both have an edge to the same third user.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

