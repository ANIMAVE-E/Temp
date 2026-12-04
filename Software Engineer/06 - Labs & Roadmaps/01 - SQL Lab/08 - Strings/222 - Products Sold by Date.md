# Products Sold by Date

*SQL Lab › Strings* · Difficulty: **Medium** · Full Access · Problem #222

Source: https://algorithmxlr8.io/solve-sql/products-sold-by-date

## Task

The `Activities` table stores every product sold and its date. The same product can be sold many times on one date.

For each date, report the number of different products sold and their names, sorted alphabetically and joined with commas (no spaces).

Return `sell_date`, `num_sold` and `products`, sorted by sell_date.

## Tables

**Activities**

| Column | Type |
|---|---|
| sell_date | date |
| product | varchar |

- This table has no primary key and can contain duplicate rows.

## Example 1

**Input**

**Activities**

| sell_date | product |
|---|---|
| 2024-05-30 | Headphone |
| 2024-06-01 | Pencil |
| 2024-06-02 | Mask |
| 2024-05-30 | Basketball |
| 2024-06-01 | Bible |
| 2024-06-02 | Mask |
| 2024-05-30 | T-Shirt |

**Expected output**

**Result**

| sell_date | num_sold | products |
|---|---|---|
| 2024-05-30 | 3 | Basketball,Headphone,T-Shirt |
| 2024-06-01 | 2 | Bible,Pencil |
| 2024-06-02 | 1 | Mask |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

GROUP_CONCAT joins the values of a group.

</details>

<details><summary>Hint 2</summary>

SQLite lets you write GROUP_CONCAT(DISTINCT product ORDER BY product).

</details>

## Starter query

```sql
-- Write your SQLite query below
```

