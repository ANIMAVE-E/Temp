# Region Sales with Gaps

*SQL Lab › Joins* · Difficulty: **Hard** · Full Access · Problem #85

Source: https://algorithmxlr8.io/solve-sql/region-sales-with-gaps

## Task

The `Regions` table lists sales regions, `Salespeople` stores the region of each salesperson and `Sales` stores their sales.

Report total sales for every salesperson in every region. A salesperson without sales has a total of 0. A region without any salesperson still appears once, with a NULL salesperson and a total of 0.

Return `region`, `salesperson` and `total_sales`, sorted by region and then by salesperson.

## Tables

**Regions**

| Column | Type |
|---|---|
| region (PK) | varchar |

**Salespeople**

| Column | Type |
|---|---|
| person_id (PK) | int |
| name | varchar |
| region | varchar |

**Sales**

| Column | Type |
|---|---|
| sale_id (PK) | int |
| person_id | int |
| amount | int |

## Example 1

**Input**

**Regions**

| region |
|---|
| North |
| South |
| East |

**Salespeople**

| person_id | name | region |
|---|---|---|
| 1 | Asha | North |
| 2 | Bilal | North |
| 3 | Charu | South |

**Sales**

| sale_id | person_id | amount |
|---|---|---|
| 1 | 1 | 500 |
| 2 | 1 | 300 |
| 3 | 3 | 700 |
| 4 | 3 | 100 |

**Expected output**

**Result**

| region | salesperson | total_sales |
|---|---|---|
| East | NULL | 0 |
| North | Asha | 800 |
| North | Bilal | 0 |
| South | Charu | 800 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Start from Regions so empty regions survive.

</details>

<details><summary>Hint 2</summary>

Chain two LEFT JOINs and turn a NULL sum into 0.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

