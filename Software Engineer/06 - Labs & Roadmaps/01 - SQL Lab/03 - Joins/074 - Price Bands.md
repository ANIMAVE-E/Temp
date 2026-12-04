# Price Bands

*SQL Lab › Joins* · Difficulty: **Medium** · Full Access · Problem #74

Source: https://algorithmxlr8.io/solve-sql/price-bands

## Task

The `Bands` table defines price bands with a minimum and a maximum price, both included. Bands never overlap.

Put every product in its band. A product whose price is outside every band has a NULL band.

Return `name`, `price` and `band`, sorted by product_id.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |
| price | int |

**Bands**

| Column | Type |
|---|---|
| band (PK) | varchar |
| min_price | int |
| max_price | int |

## Example 1

**Input**

**Products**

| product_id | name | price |
|---|---|---|
| 1 | Earbuds | 999 |
| 2 | Watch | 4999 |
| 3 | Phone | 15000 |
| 4 | Laptop | 55000 |
| 5 | Cable | 1000 |

**Bands**

| band | min_price | max_price |
|---|---|---|
| Budget | 0 | 999 |
| Mid | 1000 | 4999 |
| Premium | 5000 | 20000 |

**Expected output**

**Result**

| name | price | band |
|---|---|---|
| Earbuds | 999 | Budget |
| Watch | 4999 | Mid |
| Phone | 15000 | Premium |
| Laptop | 55000 | NULL |
| Cable | 1000 | Mid |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

A join condition does not have to be an equality.

</details>

<details><summary>Hint 2</summary>

Use BETWEEN in the ON clause and keep every product with LEFT JOIN.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

