# Rank Change between Years

*SQL Lab › Window Functions* · Difficulty: **Hard** · Full Access · Problem #179

Source: https://algorithmxlr8.io/solve-sql/rank-change-between-years

## Task

The `RegionSales` table stores the sales of each region for 2023 and 2024. Every region has both years.

Rank the regions by sales in each year separately, highest first. Ties share a rank and the next rank skips, for example 1, 1, 3. The change is the 2023 rank minus the 2024 rank, so a positive number means the region moved up.

Return `region`, `rank_2023`, `rank_2024` and `rank_change`, sorted by rank_2024 and then by region.

## Tables

**RegionSales**

| Column | Type |
|---|---|
| region (PK) | varchar |
| year (PK) | int |
| amount | int |

## Example 1

**Input**

**RegionSales**

| region | year | amount |
|---|---|---|
| North | 2023 | 500 |
| North | 2024 | 400 |
| South | 2023 | 300 |
| South | 2024 | 600 |
| East | 2023 | 500 |
| East | 2024 | 200 |
| West | 2023 | 100 |
| West | 2024 | 400 |

**Expected output**

**Result**

| region | rank_2023 | rank_2024 | rank_change |
|---|---|---|---|
| South | 3 | 1 | 2 |
| North | 1 | 2 | -1 |
| West | 4 | 2 | 2 |
| East | 1 | 4 | -3 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Rank within each year using PARTITION BY year.

</details>

<details><summary>Hint 2</summary>

Join the 2023 ranks to the 2024 ranks by region.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

