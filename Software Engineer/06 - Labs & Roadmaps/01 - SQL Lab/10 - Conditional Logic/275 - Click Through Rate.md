# Click Through Rate

*SQL Lab › Conditional Logic* · Difficulty: **Easy** · Full Access · Problem #275

Source: https://algorithmxlr8.io/solve-sql/click-through-rate

## Task

The `Ads` table stores how many times each ad was shown and clicked.

The click through rate is clicks divided by impressions, in percent, rounded to 2 decimal places. An ad that was never shown has a NULL rate instead of a division by zero.

Return `ad_id` and `ctr`, sorted by ad_id.

## Tables

**Ads**

| Column | Type |
|---|---|
| ad_id (PK) | int |
| impressions | int |
| clicks | int |

## Example 1

**Input**

**Ads**

| ad_id | impressions | clicks |
|---|---|---|
| 1 | 1000 | 25 |
| 2 | 0 | 0 |
| 3 | 300 | 7 |

**Expected output**

**Result**

| ad_id | ctr |
|---|---|
| 1 | 2.5 |
| 2 | NULL |
| 3 | 2.33 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

NULLIF(x, 0) returns NULL when x is 0, and dividing by NULL gives NULL.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

