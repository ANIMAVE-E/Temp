# Median Salary per Company

*SQL Lab › Advanced Interview Problems* · Difficulty: **Hard** · Full Access · Problem #353

Source: https://algorithmxlr8.io/solve-sql/median-salary-per-company

## Task

The `Employee` table stores the company and salary of every employee.

Find the rows that hold the median salary of each company. Sort a company's employees by salary and then by id. When a company has an odd number of employees the middle row is the median, and when it has an even number both middle rows are medians.

Return `id`, `company` and `salary`. The rows can be in any order.

## Tables

**Employee**

| Column | Type |
|---|---|
| id (PK) | int |
| company | varchar |
| salary | int |

## Example 1

**Input**

**Employee**

| id | company | salary |
|---|---|---|
| 1 | Zoho | 2341 |
| 2 | Zoho | 341 |
| 3 | Zoho | 15 |
| 4 | Zoho | 15314 |
| 5 | Zoho | 451 |
| 6 | Zoho | 513 |
| 7 | Infosys | 15 |
| 8 | Infosys | 13 |
| 9 | Infosys | 1154 |
| 10 | Infosys | 1345 |
| 11 | Infosys | 1221 |
| 12 | Infosys | 234 |
| 13 | TCS | 2345 |
| 14 | TCS | 2645 |
| 15 | TCS | 2645 |
| 16 | TCS | 2652 |
| 17 | TCS | 65 |

**Expected output**

**Result**

| id | company | salary |
|---|---|---|
| 12 | Infosys | 234 |
| 9 | Infosys | 1154 |
| 14 | TCS | 2645 |
| 5 | Zoho | 451 |
| 6 | Zoho | 513 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Number the rows of each company with ROW_NUMBER and count them with COUNT(*) OVER.

</details>

<details><summary>Hint 2</summary>

The medians are the rows whose number is between cnt / 2 and cnt / 2 + 1.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

