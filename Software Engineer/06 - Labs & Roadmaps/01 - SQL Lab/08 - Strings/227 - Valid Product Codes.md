# Valid Product Codes

*SQL Lab › Strings* · Difficulty: **Medium** · Full Access · Problem #227

Source: https://algorithmxlr8.io/solve-sql/valid-product-codes

## Task

The `Products` table stores product codes typed by hand.

A valid code is exactly two capital letters, a hyphen, and four digits, for example `AB-1234`.

Return `product_id` and `code` of the products with a valid code, sorted by product_id.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| code | varchar |

## Example 1

**Input**

**Products**

| product_id | code |
|---|---|
| 1 | AB-1234 |
| 2 | ab-1234 |
| 3 | ABC-123 |
| 4 | XY-12345 |
| 5 | MN-0001 |
| 6 | P1-2345 |

**Expected output**

**Result**

| product_id | code |
|---|---|
| 1 | AB-1234 |
| 5 | MN-0001 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

GLOB is case sensitive and supports character ranges like [A-Z].

</details>

<details><summary>Hint 2</summary>

LIKE ignores case, so it would accept ab-1234.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

