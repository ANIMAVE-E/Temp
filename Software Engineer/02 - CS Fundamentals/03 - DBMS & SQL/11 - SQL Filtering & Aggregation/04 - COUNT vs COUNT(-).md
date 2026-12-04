# COUNT vs COUNT(*)

*DBMS & SQL › SQL Filtering & Aggregation*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/count-vs-count-star

The previous topic covered aggregate functions broadly, including COUNT. This topic focuses specifically on a subtle but genuinely important distinction, COUNT star versus COUNT of a specific column, which behave differently once NULL values are involved.

This specific difference trips up a lot of people at first, and it is a genuinely common interview question, so it deserves focused, dedicated attention.

![COUNT star counting every row regardless of NULLs, COUNT of a column counting only rows where that column is not NULL](../images/count-vs-count-star/1786041660664-887470372.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team needed to know how many customers had actually provided a phone number, out of their full customer base. Running COUNT star FROM customers returned the total number of customers overall, including those who had never entered a phone number at all, not what they actually needed. Switching to COUNT phone FROM customers returned exactly the right number, only counting rows where the phone column genuinely had a real, non NULL value.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Using COUNT star when you actually need to count only rows with a real value in a specific column gives a misleadingly larger number, silently including rows where that column is genuinely empty.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding that COUNT star counts every row, while COUNT of a column counts only non NULL values in that specific column, lets you pick the genuinely correct one for your actual question.

---

## 2. Core Concepts

### 2.1 COUNT star

COUNT star counts every single row matching the query, completely regardless of whether any specific column is NULL or not.

### 2.2 COUNT of a column

COUNT of a specific column name counts only the rows where that particular column has a real, non NULL value, silently skipping any row where it is NULL.

### 2.3 COUNT DISTINCT

COUNT DISTINCT of a column counts how many unique, non NULL values exist in that column, combining the DISTINCT idea, covered in an earlier module, directly with COUNT.

### 2.4 When each one is the right choice

Use COUNT star when you want the total row count, no matter what. Use COUNT of a column when you specifically want to know how many rows have real data in that column.

### 2.5 A common, genuine interview question

Explaining this exact difference clearly, with a concrete example involving NULL values, is a genuinely common interview question that directly tests real, practical SQL understanding.

| Expression | Counts |
|---|---|
| COUNT(*) | Every row, regardless of any NULL values |
| COUNT(column) | Only rows where that column is not NULL |
| COUNT(DISTINCT column) | Unique, non NULL values in that column |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, choosing between COUNT star and COUNT column**
> 
> - Ask exactly what you are trying to count, every row, or only rows with real data in a specific column.
> - If you want the total row count regardless of any NULLs, use COUNT star.
> - If you want to know how many rows actually have a real value in a specific column, use COUNT of that column.
> - If you want unique values specifically, use COUNT DISTINCT of that column.

![A column with 3 real values and 2 NULLs, with COUNT of that column returning 3, skipping the NULLs](../images/count-vs-count-star/1786041662633-235822604.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

COUNT star counts every single row in the result set, treating NULL values in any specific column as completely irrelevant to the count itself.

![Five total rows, some with NULL columns, with COUNT star returning 5, every row counted regardless](../images/count-vs-count-star/1786041664245-591072951.png)

COUNT DISTINCT specifically answers how many unique values exist, genuinely different from a plain row count.

![COUNT DISTINCT city answering how many unique cities exist, not how many rows exist](../images/count-vs-count-star/1786041665936-920840770.png)

---

## 5. Examples

### 5.1 A simple example

COUNT star FROM customers returns every customer, COUNT phone FROM customers returns only customers with a real phone number on file.

### 5.2 A slightly bigger example

COUNT DISTINCT city FROM customers returns how many unique cities customers actually live in, not how many customer rows exist.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A data quality report checking profile completeness runs SELECT COUNT star AS total_users, COUNT phone AS users_with_phone, COUNT email AS users_with_email FROM users, directly comparing the total user count against how many actually filled in each specific optional field, immediately revealing exactly which fields need better prompting during signup.

---

## 6. Code Implementation

Comparing COUNT star, COUNT of a column, and COUNT DISTINCT directly.

```sql
-- Total number of customers, regardless of any NULL columns.
SELECT COUNT(*) AS total_customers FROM customers;

-- Only customers who actually have a phone number on file.
SELECT COUNT(phone) AS customers_with_phone FROM customers;

-- How many unique cities customers actually live in.
SELECT COUNT(DISTINCT city) AS unique_cities FROM customers;

-- Comparing all three together in one query.
SELECT
  COUNT(*) AS total_customers,
  COUNT(phone) AS with_phone,
  COUNT(DISTINCT city) AS unique_cities
FROM customers;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both following this same standard COUNT behavior around NULL values.
- ORMs, providing separate .count() and .countDistinct() style helper methods.
- Data quality and profile completeness tools, commonly relying on exactly this COUNT star versus COUNT column pattern.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Understanding this distinction clearly avoids a genuinely common, easy to make counting mistake.
- COUNT of a specific column gives a direct, accurate answer to how many rows have real data there.
- COUNT DISTINCT directly answers a different, equally common, uniqueness related question.

### 8.2 Limitations

- The similarity between COUNT star and COUNT of a column makes this an easy detail to overlook.
- COUNT DISTINCT can be more expensive to calculate than a plain COUNT, on a very large table.
- Some newcomers assume COUNT column would error or behave oddly on NULL values, rather than simply skipping them cleanly.

### 8.3 Alternatives to consider

If you need to explicitly count how many rows have a NULL value in a column, rather than how many do not, combine COUNT star and COUNT of that column and subtract, or filter directly with WHERE column IS NULL.

---

## 9. Best Practices

- Use COUNT star specifically when you want the total row count, no matter what.
- Use COUNT of a specific column when you genuinely want to know how many rows have real data there.
- Use COUNT DISTINCT specifically for counting unique values, a different question entirely from a plain row count.

---

## 10. Real Company Usage

Data quality reports rely on this exact COUNT star versus COUNT column comparison to measure field completeness.

Analytics teams use COUNT DISTINCT constantly to answer how many unique users, cities, or categories genuinely exist.

This exact distinction is a standard, frequently asked SQL interview question at many companies.

---

## 11. Hands-on Project

Practice observing the real difference between COUNT star and COUNT of a column.

1. Create a customers table with a phone column, and insert rows where some have a NULL phone value.
2. Run COUNT star and compare it against COUNT phone on the same table.
3. Confirm the difference exactly matches the number of rows with a NULL phone value.
4. Add a city column with some repeated values, and compare COUNT city against COUNT DISTINCT city.

---

## 12. Production Tips & Debugging

- If a count seems unexpectedly lower than the total row count, check whether COUNT of a specific column, rather than COUNT star, is being used.
- Use COUNT DISTINCT deliberately, and be aware it can be more expensive than a plain COUNT on very large tables.
- Be ready to explain this exact distinction clearly, it is a genuinely common interview question.

> **Common mistake**
> 
> Using COUNT of a specific column when the actual intent was a total row count, silently under-counting rows where that particular column happens to be NULL, without realizing the discrepancy.

---

## 13. Summary

COUNT star counts every row regardless of NULL values, while COUNT of a specific column counts only rows where that column has a real, non NULL value, a subtle but genuinely important difference.

- COUNT DISTINCT answers a different question entirely, how many unique values exist.
- Choosing the right one depends entirely on exactly what question you are actually trying to answer.
- The next topic covers NULL handling directly, going deeper into how NULL behaves across SQL more broadly.

