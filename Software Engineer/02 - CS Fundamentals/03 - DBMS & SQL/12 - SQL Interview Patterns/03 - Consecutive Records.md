# Consecutive Records

*DBMS & SQL › SQL Interview Patterns*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/consecutive-records

The previous topic covered second highest salary, a classic ranking question. This topic covers a genuinely different classic pattern, consecutive records, finding a run of rows that are truly unbroken, like a user logging in on three consecutive days in a row.

This pattern uses a clever, well known trick, subtracting a row number from a date, that is worth understanding deeply, since it comes up in several different, related interview questions.

![Rows in order being searched by the consecutive records pattern for a genuine, unbroken run matching a condition](../images/consecutive-records/1786043130276-687407367.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A habit tracking app wanted to award a badge to any user who logged an activity on three genuinely consecutive days in a row, not just three days total scattered across a month. Finding three matching rows alone was not enough, the app specifically needed to confirm those three days were truly back to back, with no gap at all. A well known trick, subtracting a sequential row number from each date, made rows in the same unbroken streak land on the exact same calculated value, letting a simple GROUP BY find every genuine streak directly.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Simply counting how many matching rows exist does not tell you whether they are genuinely consecutive, or scattered with gaps in between, and many real questions specifically care about that unbroken, consecutive property.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> The row number subtraction trick turns a genuinely tricky consecutive-detection problem into a simple GROUP BY, since rows in the same unbroken run always produce the exact same calculated value.

---

## 2. Core Concepts

### 2.1 What makes this pattern tricky

Consecutive records questions need you to detect an unbroken run, not just count matching rows, which a simple COUNT or GROUP BY alone genuinely cannot express.

### 2.2 The row number subtraction trick

Assigning a sequential ROW_NUMBER, covered in the ranking functions topic, ordered by date, and subtracting it from the actual date, produces the exact same result for every row within one genuine, unbroken consecutive run.

### 2.3 Why the subtraction works

Within a truly consecutive run, both the date and the row number increase by exactly one each step, so their difference stays perfectly constant, but that difference genuinely changes the moment a gap breaks the run.

### 2.4 Grouping to find each run

Once every row has this calculated grouping value, a simple GROUP BY on it directly finds every distinct, genuine consecutive run, with COUNT giving the length of each one.

### 2.5 The LAG and LEAD alternative

LAG and LEAD, other window functions, can compare each row directly against the row before or after it, offering a different, equally valid way to detect exactly where a run breaks.

| Row | Date | ROW_NUMBER | Date Minus ROW_NUMBER |
|---|---|---|---|
| 1 | Day 1 | 1 | Constant, same run |
| 2 | Day 2 | 2 | Constant, same run |
| 3 | Day 5 (a gap) | 3 | Different, a new run begins |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, finding consecutive runs using the subtraction trick**
> 
> - Assign a ROW_NUMBER to each row, ordered by the date or sequence column.
> - Calculate date minus that row number, as a new grouping value, for every row.
> - GROUP BY that calculated grouping value, every row sharing the same value belongs to one genuine, unbroken run.
> - Use COUNT within each group to find the length of that specific run.

![The actual date minus a ROW_NUMBER ordered by date, with rows in the same unbroken run landing on the exact same result](../images/consecutive-records/1786043132542-599017191.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Once every row has the date minus row number value calculated, a simple GROUP BY on that result directly finds every genuine, distinct consecutive run in the data.

![The date minus row number trick, followed by GROUP BY on that result, with each group representing one genuine, consecutive run](../images/consecutive-records/1786043134267-747067396.png)

LAG, comparing the current row against the immediately previous one, offers a different, equally valid technique for detecting exactly where a run breaks.

![LAG providing the previous row value, compared against the current row to detect exactly where a run breaks](../images/consecutive-records/1786043136080-68885233.png)

---

## 5. Examples

### 5.1 A simple example

Finding users who logged in on at least three genuinely consecutive days, using the row number subtraction trick grouped by user and that calculated value.

### 5.2 A slightly bigger example

Finding the longest consecutive streak of days with sales above a target, for each individual store location.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A fitness app awarding a seven day streak badge runs exactly this row number subtraction pattern nightly, grouped by user id and the calculated grouping value, directly identifying every user who has genuinely logged an activity on seven truly consecutive days, rather than mistakenly rewarding a user with seven scattered activities spread loosely across a whole month.

---

## 6. Code Implementation

Finding consecutive login streaks using the row number subtraction trick.

```sql
-- Find every genuine, consecutive streak of login dates, per user.
WITH numbered_logins AS (
    SELECT user_id, login_date,
           ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) AS rn
    FROM logins
),
grouped AS (
    SELECT user_id, login_date,
           login_date - rn * INTERVAL '1 day' AS streak_group
    FROM numbered_logins
)
SELECT user_id, MIN(login_date) AS streak_start, COUNT(*) AS streak_length
FROM grouped
GROUP BY user_id, streak_group
HAVING COUNT(*) >= 3
ORDER BY streak_length DESC;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL (recent versions), both supporting ROW_NUMBER, LAG, and LEAD, the tools this pattern depends on.
- Practice platforms with SQL interview question sets, frequently featuring this exact consecutive detection pattern.
- Habit tracking and gamification systems, commonly implementing streak detection using exactly this technique.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- The row number subtraction trick elegantly turns a tricky detection problem into a simple GROUP BY.
- It works reliably at scale, using only standard window functions and aggregation.
- It generalizes to any sequential column, not just dates, like consecutive numeric ids.

### 8.2 Limitations

- The trick itself is genuinely clever but not immediately obvious, it takes real practice to internalize.
- It assumes no duplicate values in the ordering column for a given group, worth confirming for your actual data.
- LAG and LEAD based alternatives can sometimes be more intuitive to read, at a small added complexity cost.

### 8.3 Alternatives to consider

For a genuinely small dataset, or a one-off analysis, a simpler LAG based comparison, checking whether each row date is exactly one day after the previous row, can be more directly readable than the subtraction trick.

---

## 9. Best Practices

- Practice the row number subtraction trick until it feels natural, it is a genuinely reusable, well known pattern.
- Always PARTITION BY the relevant grouping column, like user_id, when looking for consecutive runs per entity.
- Test your consecutive detection logic explicitly against data containing both a genuine run and a broken one.

---

## 10. Real Company Usage

Habit tracking and fitness apps rely on this exact pattern for streak detection and badge awarding.

Retail analytics use consecutive detection to find sustained sales trends, not just isolated spikes.

This pattern is a genuinely common, frequently asked advanced SQL interview question at many companies.

---

## 11. Hands-on Project

Practice finding consecutive runs using the row number subtraction trick.

1. Create a logins table with user_id and login_date, including one user with a genuine three day streak and another with scattered, non-consecutive logins.
2. Apply the row number subtraction trick, and group by the result.
3. Confirm the streak user correctly groups together, while the scattered user does not.
4. Filter using HAVING to find only streaks of three or more consecutive days.

---

## 12. Production Tips & Debugging

- If the subtraction trick produces unexpected groupings, check for duplicate date values within the same partition first.
- Always PARTITION BY the correct grouping entity, like user_id, before applying ROW_NUMBER.
- Test explicitly with both a genuine consecutive run and a deliberately broken one in your sample data.

> **Common mistake**
> 
> Forgetting to PARTITION BY the correct grouping entity, like user_id, when calculating ROW_NUMBER, causing streaks from completely different users to be incorrectly merged together into one, mixed up calculation.

---

## 13. Summary

Consecutive records questions need detecting a genuine, unbroken run, solved elegantly using the row number subtraction trick, which turns the detection problem into a simple, direct GROUP BY.

- LAG and LEAD offer an alternative, equally valid technique for detecting exactly where a run breaks.
- Always PARTITION BY the correct grouping entity when looking for consecutive runs per user or item.
- The next topic covers running totals, a related pattern also built on window functions.

