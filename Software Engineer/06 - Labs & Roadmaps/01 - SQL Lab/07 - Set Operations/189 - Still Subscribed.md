# Still Subscribed

*SQL Lab › Set Operations* · Difficulty: **Easy** · Full Access · Problem #189

Source: https://algorithmxlr8.io/solve-sql/still-subscribed

## Task

`Subscribers` lists everyone who ever joined a newsletter and `Unsubscribed` lists everyone who left. Some people in Unsubscribed were never subscribers.

Find the emails that are still subscribed.

Return `email`, sorted alphabetically.

## Tables

**Subscribers**

| Column | Type |
|---|---|
| email (PK) | varchar |

**Unsubscribed**

| Column | Type |
|---|---|
| email (PK) | varchar |

## Example 1

**Input**

**Subscribers**

| email |
|---|
| asha@mail.in |
| bilal@mail.in |
| charu@mail.in |

**Unsubscribed**

| email |
|---|
| bilal@mail.in |
| zara@mail.in |

**Expected output**

**Result**

| email |
|---|
| asha@mail.in |
| charu@mail.in |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Subscribers EXCEPT Unsubscribed.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

