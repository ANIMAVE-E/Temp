# Daily Leads and Partners

*SQL Lab › Advanced Interview Problems* · Difficulty: **Easy** · Full Access · Problem #339

Source: https://algorithmxlr8.io/solve-sql/daily-leads-and-partners

## Task

Each row of `DailySales` is a sale of a car make, with the lead and the partner involved. Rows can repeat.

For each date and make, count the different leads and the different partners.

Return `date_id`, `make_name`, `unique_leads` and `unique_partners`, sorted by date_id and then make_name.

## Tables

**DailySales**

| Column | Type |
|---|---|
| date_id | date |
| make_name | varchar |
| lead_id | int |
| partner_id | int |

## Example 1

**Input**

**DailySales**

| date_id | make_name | lead_id | partner_id |
|---|---|---|---|
| 2024-12-08 | tata | 0 | 1 |
| 2024-12-08 | tata | 1 | 0 |
| 2024-12-08 | tata | 1 | 2 |
| 2024-12-07 | tata | 0 | 2 |
| 2024-12-07 | tata | 0 | 1 |
| 2024-12-08 | mahindra | 1 | 2 |
| 2024-12-08 | mahindra | 2 | 1 |
| 2024-12-07 | mahindra | 0 | 1 |
| 2024-12-07 | mahindra | 1 | 2 |
| 2024-12-07 | mahindra | 2 | 1 |

**Expected output**

**Result**

| date_id | make_name | unique_leads | unique_partners |
|---|---|---|---|
| 2024-12-07 | mahindra | 3 | 2 |
| 2024-12-07 | tata | 1 | 2 |
| 2024-12-08 | mahindra | 2 | 2 |
| 2024-12-08 | tata | 2 | 3 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

COUNT(DISTINCT column) counts different values only.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

