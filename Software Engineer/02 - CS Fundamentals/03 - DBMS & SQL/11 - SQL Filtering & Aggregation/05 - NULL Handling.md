# NULL Handling

*DBMS & SQL › SQL Filtering & Aggregation*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/null-handling

The last two topics touched on NULL values being skipped by aggregate functions. This topic covers NULL handling directly and in full, since NULL behaves differently from every other value in SQL, and misunderstanding it causes genuinely common, confusing bugs.

Getting comfortable with NULL is essential, it shows up constantly in real, everyday SQL work, from WHERE clauses to joins covered in a later module.

![NULL representing unknown or missing data, genuinely different from zero or an empty piece of text](../images/null-handling/1786041720068-34173163.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer wrote WHERE phone equals NULL, trying to find every customer with no phone number on file, and the query returned zero rows, even though they could see NULL phone values sitting right there in the table. This confused them until they learned that NULL represents an unknown value, and SQL correctly refuses to say an unknown value equals anything, even another NULL. Switching to WHERE phone IS NULL fixed it immediately, using the correct, dedicated syntax for checking NULL.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Treating NULL like a regular value, using equals to check for it, silently produces wrong results, since standard equality comparisons genuinely do not work the way most people initially expect with NULL.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding that NULL means unknown or missing, not zero or empty text, and that it needs special syntax like IS NULL, avoids a whole category of confusing, silent SQL bugs.

---

## 2. Core Concepts

### 2.1 What NULL actually means

NULL represents an unknown, missing, or not applicable value, it is genuinely different from zero, an empty string, or any other real, concrete value.

### 2.2 Why equals does not work with NULL

Comparing anything to NULL using equals, including NULL itself, returns unknown rather than true, which is why WHERE column equals NULL never actually matches any row.

### 2.3 IS NULL and IS NOT NULL

IS NULL and IS NOT NULL are the correct, dedicated way to check for NULL, specifically designed to handle this unknown comparison behavior correctly.

### 2.4 NULL in calculations

Any arithmetic expression involving NULL, like a number plus NULL, results in NULL, since the result of combining a known value with an unknown one is itself unknown.

### 2.5 COALESCE, providing a fallback

COALESCE returns the first non NULL value from a list, commonly used to substitute a sensible default value wherever a column might genuinely be NULL.

| Expression | Result |
|---|---|
| column = NULL | Never true, even for a NULL row |
| column IS NULL | Correctly true for a NULL row |
| 5 + NULL | NULL |
| COALESCE(column, 0) | The column value, or 0 if it is NULL |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, handling NULL correctly**
> 
> - Recognize NULL means unknown or missing, not zero or empty text.
> - Use IS NULL or IS NOT NULL to check for NULL, never equals or not equals.
> - Remember any calculation involving NULL produces NULL as its result.
> - Use COALESCE to substitute a sensible default value wherever NULL would otherwise appear.

![WHERE column equals NULL never matching even a NULL row, WHERE column IS NULL correctly matching NULL rows](../images/null-handling/1786041722127-419978201.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Any arithmetic expression combining a real value with NULL produces NULL as its result, since the outcome of combining a known value with an unknown one is itself genuinely unknown.

![Any value combined with NULL in an expression producing a NULL result](../images/null-handling/1786041723755-238767787.png)

COALESCE lets you substitute a sensible, chosen default value anywhere a column might genuinely be NULL, avoiding NULL quietly propagating through further calculations or display.

![A column that might be NULL, with COALESCE returning a fallback default value instead](../images/null-handling/1786041725446-920270412.png)

---

## 5. Examples

### 5.1 A simple example

WHERE phone IS NULL, correctly finding every customer with no phone number recorded.

### 5.2 A slightly bigger example

SELECT name, COALESCE phone, No phone on file AS phone_display FROM customers, showing a friendly fallback message instead of a blank value.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A billing system calculating a customer total discount uses COALESCE discount_percent, 0 to safely handle customers with no discount configured, treating a missing, NULL discount as exactly zero rather than letting NULL silently propagate through the entire billing calculation and produce a NULL final total, a genuinely serious bug in a billing context.

---

## 6. Code Implementation

Correct NULL handling using IS NULL and COALESCE.

```sql
-- Correctly finding rows with a NULL phone value.
SELECT * FROM customers WHERE phone IS NULL;

-- Correctly finding rows with a non NULL phone value.
SELECT * FROM customers WHERE phone IS NOT NULL;

-- Using COALESCE to provide a sensible fallback value.
SELECT name, COALESCE(phone, 'No phone on file') AS phone_display
FROM customers;

-- Safely handling a possibly NULL value in a calculation.
SELECT name, price * COALESCE(discount_percent, 0) AS discount_amount
FROM products;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both following this same standard NULL comparison and COALESCE behavior.
- ORMs, providing dedicated .whereNull() and .whereNotNull() style helper methods for correct NULL handling.
- Database constraints, like NOT NULL, covered in an earlier module, preventing NULL values from being stored at all where they should never occur.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Understanding NULL correctly avoids a genuinely common, confusing class of SQL bugs.
- IS NULL and IS NOT NULL give you a reliable, correct way to check for missing data.
- COALESCE lets you handle NULL gracefully, substituting a sensible default wherever needed.

### 8.2 Limitations

- NULL behavior, especially in comparisons and calculations, is genuinely easy to get wrong at first.
- NULL can silently propagate through a chain of calculations if not handled deliberately with COALESCE.
- Some NULL related behavior can differ subtly between different database systems.

### 8.3 Alternatives to consider

Where a column should genuinely never be missing, adding a NOT NULL constraint, covered in an earlier module, prevents this entire category of confusion at the schema level.

---

## 9. Best Practices

- Always use IS NULL or IS NOT NULL to check for NULL, never equals or not equals.
- Use COALESCE deliberately anywhere a NULL value should be replaced with a sensible default.
- Add NOT NULL constraints on columns that should genuinely never be missing.

---

## 10. Real Company Usage

Billing and financial systems use COALESCE carefully, to avoid NULL silently breaking a calculation chain.

Data quality reports rely on IS NULL to accurately identify missing, incomplete records.

This exact NULL behavior is a genuinely common, frequently tested SQL interview topic.

---

## 11. Hands-on Project

Practice handling NULL correctly across a few common scenarios.

1. Create a customers table with a phone column, and insert rows including some with a NULL phone value.
2. Try WHERE phone equals NULL, and observe it returns nothing, even for NULL rows.
3. Fix it using WHERE phone IS NULL, and confirm it now works correctly.
4. Use COALESCE to display a fallback value for any NULL phone entries.

---

## 12. Production Tips & Debugging

- If a WHERE clause checking for NULL returns unexpectedly zero rows, check whether it is using equals instead of IS NULL.
- Watch for NULL silently propagating through a calculation, use COALESCE deliberately wherever that risk exists.
- Add NOT NULL constraints during schema design for any column that should genuinely never be missing.

> **Common mistake**
> 
> Writing WHERE column equals NULL to find missing values, and being confused when it returns zero rows every single time, not realizing NULL requires the dedicated IS NULL syntax rather than a standard equality comparison.

---

## 13. Summary

NULL represents an unknown or missing value, genuinely different from zero or an empty string, and requires IS NULL and IS NOT NULL for correct comparisons, along with COALESCE for providing sensible fallback values.

- Standard equality comparisons never correctly match NULL, even against another NULL.
- Any calculation involving NULL produces NULL as its result, unless handled deliberately with COALESCE.
- The final topic in this module covers common SQL aggregation interview problems, tying this entire module together.

