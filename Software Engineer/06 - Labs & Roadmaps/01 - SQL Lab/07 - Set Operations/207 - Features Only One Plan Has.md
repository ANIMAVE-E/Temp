# Features Only One Plan Has

*SQL Lab › Set Operations* · Difficulty: **Hard** · Full Access · Problem #207

Source: https://algorithmxlr8.io/solve-sql/features-only-one-plan-has

## Task

The `PlanFeatures` table lists the features included in each subscription plan.

Find the features that exactly one plan includes, together with that plan.

Return `plan` and `feature`, sorted by plan and then by feature.

## Tables

**PlanFeatures**

| Column | Type |
|---|---|
| plan (PK) | varchar |
| feature (PK) | varchar |

## Example 1

**Input**

**PlanFeatures**

| plan | feature |
|---|---|
| Basic | DSA |
| Basic | LLD |
| Pro | DSA |
| Pro | LLD |
| Pro | HLD |
| Max | DSA |
| Max | AI |
| Max | HLD |
| Basic | Notes |

**Expected output**

**Result**

| plan | feature |
|---|---|
| Basic | Notes |
| Max | AI |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

For one plan, its features EXCEPT the features of all other plans are the exclusive ones.

</details>

<details><summary>Hint 2</summary>

GROUP BY feature HAVING COUNT(*) = 1 is another way.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

