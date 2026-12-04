# Insurance Investments in 2016

*SQL Lab › Advanced Interview Problems* · Difficulty: **Medium** · Full Access · Problem #346

Source: https://algorithmxlr8.io/solve-sql/insurance-investments-2016

## Task

Sum the 2016 investment (`tiv_2016`) of every policyholder who meets both rules:

- their `tiv_2015` is the same as at least one other policyholder's
- no other policyholder has the same location (`lat`, `lon`)

Return the sum as `tiv_2016`, rounded to 2 decimal places.

## Tables

**Insurance**

| Column | Type |
|---|---|
| pid (PK) | int |
| tiv_2015 | decimal |
| tiv_2016 | decimal |
| lat | decimal |
| lon | decimal |

## Example 1

**Input**

**Insurance**

| pid | tiv_2015 | tiv_2016 | lat | lon |
|---|---|---|---|---|
| 1 | 10 | 5 | 10 | 10 |
| 2 | 20 | 20 | 20 | 20 |
| 3 | 10 | 30 | 20 | 20 |
| 4 | 10 | 40 | 40 | 40 |

**Expected output**

**Result**

| tiv_2016 |
|---|
| 45 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Check each rule with a correlated EXISTS against another row (j.pid <> i.pid).

</details>

## Starter query

```sql
-- Write your SQLite query below
```

