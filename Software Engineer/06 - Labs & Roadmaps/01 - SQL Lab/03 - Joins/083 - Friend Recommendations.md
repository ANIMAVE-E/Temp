# Friend Recommendations

*SQL Lab › Joins* · Difficulty: **Hard** · Full Access · Problem #83

Source: https://algorithmxlr8.io/solve-sql/friend-recommendations

## Task

The `Friends` table stores friendships. Each friendship is stored once with the smaller user id in `user1`, and it works both ways.

Recommend two users to each other when they are not friends yet and they have at least 2 mutual friends. Report each pair once, with the smaller id first, along with the number of mutual friends.

Return `user_a`, `user_b` and `mutual_friends`, sorted by user_a and then by user_b.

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

| user_a | user_b | mutual_friends |
|---|---|---|
| 2 | 4 | 2 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Join the two way friend list with itself on the shared friend.

</details>

<details><summary>Hint 2</summary>

Drop pairs that are already friends, then count the shared friends.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

