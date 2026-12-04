# Raise Stationery Prices

*SQL Lab › Data Modification* · Difficulty: **Easy** · Full Access · Problem #306

Source: https://algorithmxlr8.io/solve-sql/raise-stationery-prices

## Task

Increase the price of every product in the `stationery` category by 10 percent, rounded to 2 decimal places. Other products keep their price.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |
| category | varchar |
| price | decimal |

## Example 1

**Input**

**Products**

| product_id | name | category | price |
|---|---|---|---|
| 1 | Pen | stationery | 20 |
| 2 | Notebook | stationery | 45.5 |
| 3 | Mug | kitchen | 150 |
| 4 | Eraser | stationery | 5 |

**Expected output**

**Result**

| product_id | name | category | price |
|---|---|---|---|
| 1 | Pen | stationery | 22 |
| 2 | Notebook | stationery | 50.05 |
| 3 | Mug | kitchen | 150 |
| 4 | Eraser | stationery | 5.5 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

The new value can use the old one: SET price = price * 1.1.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT product_id, name, category, price FROM Products ORDER BY product_id;

