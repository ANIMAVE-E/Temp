# Fix Product Names

*SQL Lab › Strings* · Difficulty: **Medium** · Full Access · Problem #230

Source: https://algorithmxlr8.io/solve-sql/fix-product-names

## Task

The `Products` table stores product names made of exactly two lowercase words separated by one space.

Write each name with a capital first letter in both words, for example `green tea` becomes `Green Tea`.

Return `product_id` and `name`, sorted by product_id.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |

## Example 1

**Input**

**Products**

| product_id | name |
|---|---|
| 1 | green tea |
| 2 | basmati rice |
| 3 | mango pickle |

**Expected output**

**Result**

| product_id | name |
|---|---|
| 1 | Green Tea |
| 2 | Basmati Rice |
| 3 | Mango Pickle |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Build the result from four pieces: first letter, rest of the first word with the space, first letter of the second word, and the rest.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

