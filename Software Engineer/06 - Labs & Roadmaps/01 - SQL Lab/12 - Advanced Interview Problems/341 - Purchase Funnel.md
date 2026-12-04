# Purchase Funnel

*SQL Lab › Advanced Interview Problems* · Difficulty: **Medium** · Full Access · Problem #341

Source: https://algorithmxlr8.io/solve-sql/purchase-funnel

## Task

The `Events` table logs what users did on a shopping site. `event_type` is `view`, `cart` or `purchase`, and `event_time` uses the format `YYYY-MM-DD HH:MM`.

The funnel has three steps in this order: view, cart, purchase. A user reaches the cart step only with a cart event after their first view, and reaches the purchase step only with a purchase event after their first such cart event.

Report how many users reached each step. Return `step` and `users`, with the rows in the order view, cart, purchase.

## Tables

**Events**

| Column | Type |
|---|---|
| user_id | int |
| event_type | varchar |
| event_time | datetime |

- This table has no primary key.

## Example 1

**Input**

**Events**

| user_id | event_type | event_time |
|---|---|---|
| 1 | view | 2024-05-01 10:00 |
| 1 | cart | 2024-05-01 10:05 |
| 1 | purchase | 2024-05-01 10:09 |
| 2 | view | 2024-05-01 11:00 |
| 2 | cart | 2024-05-01 11:02 |
| 3 | cart | 2024-05-01 09:00 |
| 3 | view | 2024-05-01 09:30 |
| 4 | view | 2024-05-02 08:00 |
| 4 | purchase | 2024-05-02 08:10 |

**Expected output**

**Result**

| step | users |
|---|---|
| view | 4 |
| cart | 2 |
| purchase | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Build one CTE per step, each one joining the previous step.

</details>

<details><summary>Hint 2</summary>

Times in the format YYYY-MM-DD HH:MM compare correctly as text.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

