# Shared Prefix Length

*SQL Lab › Strings* · Difficulty: **Hard** · Full Access · Problem #239

Source: https://algorithmxlr8.io/solve-sql/shared-prefix-length

## Task

The `Pairs` table stores pairs of lowercase words.

For each pair, find the length of the longest prefix the two words share, comparing letter by letter from the start. For example `interview` and `internet` share `inter`, so the answer is 5.

Return `pair_id` and `prefix_len`, sorted by pair_id.

## Tables

**Pairs**

| Column | Type |
|---|---|
| pair_id (PK) | int |
| a | varchar |
| b | varchar |

## Example 1

**Input**

**Pairs**

| pair_id | a | b |
|---|---|---|
| 1 | interview | internet |
| 2 | sql | sqlite |
| 3 | apple | banana |
| 4 | data | data |

**Expected output**

**Result**

| pair_id | prefix_len |
|---|---|
| 1 | 5 |
| 2 | 3 |
| 3 | 0 |
| 4 | 4 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Start at length 0 and keep going while the next letters match.

</details>

<details><summary>Hint 2</summary>

The answer is the largest length reached for each pair.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

