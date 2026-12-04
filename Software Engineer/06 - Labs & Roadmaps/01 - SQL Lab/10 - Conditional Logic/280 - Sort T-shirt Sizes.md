# Sort T-shirt Sizes

*SQL Lab › Conditional Logic* · Difficulty: **Easy** · Full Access · Problem #280

Source: https://algorithmxlr8.io/solve-sql/sort-tshirt-sizes

## Task

The `Shirts` table stores T-shirts with a size of `XS`, `S`, `M`, `L` or `XL`.

List the shirts in size order from XS to XL. Shirts of the same size are sorted by shirt_id.

Return `shirt_id` and `size` in that order.

## Tables

**Shirts**

| Column | Type |
|---|---|
| shirt_id (PK) | int |
| size | varchar |

## Example 1

**Input**

**Shirts**

| shirt_id | size |
|---|---|
| 1 | L |
| 2 | S |
| 3 | XL |
| 4 | M |
| 5 | XS |
| 6 | S |

**Expected output**

**Result**

| shirt_id | size |
|---|---|
| 5 | XS |
| 2 | S |
| 6 | S |
| 4 | M |
| 1 | L |
| 3 | XL |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Sorting the text alphabetically gives L, M, S, XL, XS.

</details>

<details><summary>Hint 2</summary>

Map each size to a number with CASE inside ORDER BY.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

