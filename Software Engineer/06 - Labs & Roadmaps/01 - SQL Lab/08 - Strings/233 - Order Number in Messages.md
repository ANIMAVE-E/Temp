# Order Number in Messages

*SQL Lab › Strings* · Difficulty: **Hard** · Full Access · Problem #233

Source: https://algorithmxlr8.io/solve-sql/order-number-in-messages

## Task

The `Messages` table stores customer support messages. Some messages mention an order as `#` followed by digits, for example `Order #4521 is late`. The number ends at the next space or at the end of the message. A message mentions at most one order.

Return `msg_id` and `order_no` as a number for the messages that mention an order, sorted by msg_id.

## Tables

**Messages**

| Column | Type |
|---|---|
| msg_id (PK) | int |
| text | varchar |

## Example 1

**Input**

**Messages**

| msg_id | text |
|---|---|
| 1 | Order #4521 is late |
| 2 | Thanks for the quick delivery |
| 3 | Refund for #77 |
| 4 | #1002 delivered |
| 5 | Call me at 5 pm |

**Expected output**

**Result**

| msg_id | order_no |
|---|---|
| 1 | 4521 |
| 3 | 77 |
| 4 | 1002 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Cut the text right after #.

</details>

<details><summary>Hint 2</summary>

Adding a space at the end means the number always ends at a space.

</details>

<details><summary>Hint 3</summary>

CAST(... AS INTEGER) turns the digits into a number.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

