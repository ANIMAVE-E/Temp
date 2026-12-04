# Duplicate Detection

*DBMS & SQL › SQL Interview Patterns*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/duplicate-detection

The previous topic covered gaps and islands. This topic covers duplicate detection, a genuinely common, practical SQL interview pattern, finding rows that are unintended duplicates of each other, and safely removing the extras while keeping exactly one.

This pattern combines GROUP BY, HAVING, and ROW_NUMBER, all covered in earlier modules, into one of the most immediately useful real-world SQL skills.

![A table containing duplicate rows, found through duplicate detection, then the extras safely removed](../images/duplicate-detection/1786043317101-221728521.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A data import script accidentally ran twice, inserting every single customer record into the database two separate times, with only the auto incrementing id column actually differing between each duplicate pair. Simply deleting the entire table and starting over risked losing genuinely new, real customer signups that had happened in between the two import runs. Using GROUP BY on email, combined with HAVING COUNT star greater than 1, revealed exactly which customers were genuinely duplicated, and ROW_NUMBER let the team keep exactly one copy of each while safely deleting only the true extras.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Real data occasionally ends up with unintended duplicate rows, from a bug, a retry, or a bad import, and safely finding and removing exactly the extras, without losing any genuinely unique data, needs a careful, deliberate approach.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A reliable, repeatable pattern for finding duplicate rows, and safely removing only the extras while keeping exactly one copy, is a genuinely essential, practical data cleanup skill.

---

## 2. Core Concepts

### 2.1 Defining what counts as a duplicate

Before finding duplicates, you need to define exactly which columns determine a genuine duplicate, like email, since two rows might share an email but have different, unrelated ids.

### 2.2 Finding duplicates with GROUP BY and HAVING

GROUP BY the columns that define a duplicate, combined with HAVING COUNT star greater than 1, covered in an earlier module, directly reveals every group that is genuinely duplicated.

### 2.3 Choosing which copy to keep

Once duplicates are found, you need a clear, deliberate rule for which one to keep, commonly the earliest one, by the smallest id or earliest created date.

### 2.4 The ROW_NUMBER deletion pattern

Assigning ROW_NUMBER, covered in the ranking functions topic, partitioned by the duplicate-defining columns, ordered by id, lets you keep row number 1 and safely delete every row with a number greater than 1.

### 2.5 Always verify before deleting

Before running an actual DELETE, always run the equivalent SELECT first, confirming exactly which rows would be removed, since a deletion mistake here is genuinely hard to undo.

| Step | Purpose |
|---|---|
| GROUP BY, HAVING COUNT > 1 | Find which groups are genuinely duplicated |
| ROW_NUMBER, PARTITION BY | Number each duplicate within its group |
| DELETE WHERE row number > 1 | Remove every extra, keeping exactly one |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, finding and safely removing duplicates**
> 
> - Define exactly which columns determine a genuine duplicate, like email.
> - Run GROUP BY those columns, with HAVING COUNT star greater than 1, to confirm duplicates genuinely exist.
> - Use ROW_NUMBER, partitioned by those same columns, ordered by id, to number each duplicate within its group.
> - Run a SELECT first, confirming exactly which rows have row number greater than 1, before ever running an actual DELETE.

![GROUP BY the duplicate-defining columns, combined with HAVING COUNT star greater than 1, revealing every genuinely duplicated group](../images/duplicate-detection/1786043319118-834331866.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Once duplicates are found, a clear, deliberate rule is needed for which copy to genuinely keep, most commonly the earliest one, by the smallest id or earliest created date.

![Duplicates found, then a deliberate choice made for which one to keep, usually the earliest by id or created date](../images/duplicate-detection/1786043320826-312310652.png)

The standard, reliable deletion pattern numbers each duplicate within its group using ROW_NUMBER, keeps row number 1, and deletes every row numbered higher than that.

![ROW_NUMBER partitioned by the duplicate-defining columns, keeping row number 1, deleting every row numbered higher](../images/duplicate-detection/1786043322519-896125972.png)

---

## 5. Examples

### 5.1 A simple example

SELECT email, COUNT star FROM customers GROUP BY email HAVING COUNT star greater than 1, finding every duplicated email.

### 5.2 A slightly bigger example

Using ROW_NUMBER partitioned by email, ordered by id, to identify exactly which specific rows are the extra, removable duplicates.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A data engineering team cleaning up a customers table after a botched migration ran the full GROUP BY, HAVING, and ROW_NUMBER pattern together, first as a SELECT to review and confirm the exact rows that would be affected, then, only after careful review, as an actual DELETE, safely removing exactly the unintended duplicate rows while keeping every genuinely unique customer record fully intact.

---

## 6. Code Implementation

Finding duplicates, then safely removing them using ROW_NUMBER.

```sql
-- Step 1: confirm duplicates genuinely exist.
SELECT email, COUNT(*) AS duplicate_count
FROM customers
GROUP BY email
HAVING COUNT(*) > 1;

-- Step 2: number each duplicate, keeping the earliest (smallest id).
WITH numbered AS (
    SELECT id, email,
           ROW_NUMBER() OVER (PARTITION BY email ORDER BY id) AS rn
    FROM customers
)
-- Step 3: ALWAYS review with SELECT first before deleting.
SELECT * FROM numbered WHERE rn > 1;

-- Step 4: only after confirming, delete the genuine extras.
DELETE FROM customers
WHERE id IN (
    SELECT id FROM (
        SELECT id, ROW_NUMBER() OVER (PARTITION BY email ORDER BY id) AS rn
        FROM customers
    ) t
    WHERE t.rn > 1
);
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL (recent versions), both supporting ROW_NUMBER for this exact deletion pattern.
- Database backup tools, essential to run before any real, production duplicate cleanup, as a genuine safety net.
- Data quality monitoring tools, sometimes proactively flagging duplicate rows before they accumulate further.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- This pattern reliably finds and safely removes exactly the intended duplicate rows, keeping one copy of each.
- Reviewing with SELECT before DELETE genuinely protects against an irreversible mistake.
- It directly reuses GROUP BY, HAVING, and ROW_NUMBER, all covered earlier in this course.

### 8.2 Limitations

- Defining what genuinely counts as a duplicate can be a real, non-trivial judgment call, worth getting right before proceeding.
- A DELETE mistake here can be genuinely difficult, or impossible, to fully undo without a proper backup.
- Duplicate detection alone does not fix the underlying cause, like a retry-prone import script, that created the duplicates in the first place.

### 8.3 Alternatives to consider

For preventing duplicates going forward, a UNIQUE constraint, covered in an earlier module, is the more appropriate, proactive fix, rather than only cleaning up after duplicates have already occurred.

---

## 9. Best Practices

- Always run the equivalent SELECT first, and review it carefully, before running any actual DELETE.
- Take a genuine backup before any large scale, production duplicate cleanup.
- Add a UNIQUE constraint, covered in an earlier module, to prevent the same duplicates from recurring in the future.

---

## 10. Real Company Usage

Data engineering teams routinely clean up duplicate records after migrations, imports, or integration bugs.

This exact pattern, GROUP BY, HAVING, and ROW_NUMBER, is a genuinely common, practical SQL interview question.

Companies add UNIQUE constraints proactively after a real duplicate incident, to prevent it recurring in the future.

---

## 11. Hands-on Project

Practice finding and safely removing duplicates.

1. Create a customers table and insert several genuinely duplicated email rows, with different ids.
2. Write a GROUP BY and HAVING query confirming the duplicates exist.
3. Use ROW_NUMBER to identify exactly which specific rows are the extra duplicates.
4. Review the result carefully with SELECT, then write the corresponding DELETE, keeping exactly one row per email.

---

## 12. Production Tips & Debugging

- Never run a duplicate cleanup DELETE without first reviewing the exact same logic as a SELECT.
- Take a genuine, verified backup before any large scale, production duplicate removal.
- Add a UNIQUE constraint afterward, to prevent the exact same duplicates from recurring again.

> **Common mistake**
> 
> Running a DELETE based on duplicate detection logic directly in production without first reviewing it as a SELECT, and discovering only after the fact that the logic was subtly wrong, permanently removing rows that were never actually meant to be deleted.

---

## 13. Summary

Duplicate detection combines GROUP BY with HAVING to find duplicated groups, and ROW_NUMBER to safely identify and remove the extras while keeping exactly one copy of each.

- Always review with SELECT before running an actual DELETE, this is a genuinely irreversible operation.
- Add a UNIQUE constraint afterward to prevent the same duplicates from recurring.
- The next topic covers company-wise SQL questions, a curated set of real, practical interview scenarios.

