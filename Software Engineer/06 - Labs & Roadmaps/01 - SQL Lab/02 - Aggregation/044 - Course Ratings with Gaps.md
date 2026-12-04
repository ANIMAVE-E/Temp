# Course Ratings with Gaps

*SQL Lab › Aggregation* · Difficulty: **Medium** · Full Access · Problem #44

Source: https://algorithmxlr8.io/solve-sql/course-ratings-with-gaps

## Task

The `Feedback` table stores course feedback. Students can send feedback without a rating, stored as NULL.

For each course, report the average rating using only the rated feedback, rounded to 2 decimal places, the number of rated feedback and the total number of feedback. A course without any rating has a NULL average.

Return `course`, `avg_rating`, `rated` and `total`, sorted by course.

## Tables

**Feedback**

| Column | Type |
|---|---|
| feedback_id (PK) | int |
| course | varchar |
| rating | int |

- rating can be NULL.

## Example 1

**Input**

**Feedback**

| feedback_id | course | rating |
|---|---|---|
| 1 | SQL | 5 |
| 2 | SQL | NULL |
| 3 | SQL | 4 |
| 4 | DSA | 3 |
| 5 | Java | NULL |
| 6 | DSA | 4 |
| 7 | DSA | 4 |

**Expected output**

**Result**

| course | avg_rating | rated | total |
|---|---|---|---|
| DSA | 3.67 | 3 | 3 |
| Java | NULL | 0 | 1 |
| SQL | 4.5 | 2 | 3 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

AVG ignores NULL values.

</details>

<details><summary>Hint 2</summary>

COUNT(rating) counts only rated feedback.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

