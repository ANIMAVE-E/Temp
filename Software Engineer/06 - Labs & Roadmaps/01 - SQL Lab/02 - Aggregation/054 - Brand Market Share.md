# Brand Market Share

*SQL Lab › Aggregation* · Difficulty: **Hard** · Full Access · Problem #54

Source: https://algorithmxlr8.io/solve-sql/brand-market-share

## Task

The `Sales` table stores phone sales with the brand and amount.

Report each brand's share of total revenue in percent. Brands with a share below 10 percent are combined into a single row named `Others`. If no brand is below 10 percent, there is no Others row. Round shares to 2 decimal places.

Return `brand` and `share_pct`, sorted by share_pct from highest to lowest and then by brand.

## Tables

**Sales**

| Column | Type |
|---|---|
| sale_id (PK) | int |
| brand | varchar |
| amount | int |

## Example 1

**Input**

**Sales**

| sale_id | brand | amount |
|---|---|---|
| 1 | Samsung | 5000 |
| 2 | Apple | 3000 |
| 3 | Xiaomi | 1200 |
| 4 | Nokia | 300 |
| 5 | Lava | 200 |
| 6 | Samsung | 300 |

**Expected output**

**Result**

| brand | share_pct |
|---|---|
| Samsung | 53 |
| Apple | 30 |
| Xiaomi | 12 |
| Others | 5 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Work out each brand's share first.

</details>

<details><summary>Hint 2</summary>

Then relabel small brands as Others and group again.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

