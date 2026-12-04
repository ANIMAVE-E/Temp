# Gaps & Islands

*DBMS & SQL › SQL Interview Patterns*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/gaps-and-islands

The previous two topics covered consecutive records and running totals. This topic covers gaps and islands, a genuinely well known, named pattern for finding both unbroken runs, islands, and the missing values between them, gaps, within a sequence.

This pattern directly reuses the row number subtraction trick from the consecutive records topic, and adds a genuinely new technique for finding the gaps themselves.

![A sequence with breaks, analyzed for islands, unbroken runs, and gaps, the missing values in between](../images/gaps-and-islands/1786043250634-691759965.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> An accounting team needed to find missing invoice numbers, since invoice numbers should genuinely be sequential, one through however many exist, with absolutely no gaps allowed for audit compliance. Simply looking at the existing invoices table alone could not reveal what was missing, since a missing row is, by definition, not there to look at directly. Comparing the actual invoice numbers against the full, expected sequence, one through the current maximum, revealed exactly which specific numbers were genuinely missing.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Finding what is missing from a sequence is genuinely harder than finding what unbroken runs exist, since a missing row simply is not present in the table at all, requiring a comparison against the full, expected sequence.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> The gaps and islands pattern gives you two complementary, well known techniques, one for finding unbroken runs, islands, and a different one for finding missing values, gaps, in a sequence.

---

## 2. Core Concepts

### 2.1 Islands, unbroken runs

An island is a genuine, unbroken run of consecutive values, found using the exact same row number subtraction trick covered in the consecutive records topic.

### 2.2 Gaps, missing values

A gap is a value genuinely missing from an otherwise expected sequence, found by comparing the actual data against a full, generated sequence of every expected value.

### 2.3 Generating a full expected sequence

Databases like PostgreSQL provide a generate_series function, producing a complete sequence of numbers or dates, which can then be compared against your actual data using a LEFT JOIN, covered in an earlier module, to reveal exactly what is missing.

### 2.4 Finding gaps with LEFT JOIN

LEFT JOIN from the full, generated sequence to your actual table, then filtering WHERE the actual table column IS NULL, exactly the pattern covered in the LEFT JOIN topic, reveals every genuinely missing value.

### 2.5 Islands and gaps are genuinely complementary

Islands describe what is present and unbroken, gaps describe what is genuinely missing, and together they give a complete, two sided picture of a sequence.

| Concept | Finds | Technique |
|---|---|---|
| Islands | Unbroken, consecutive runs | Row number subtraction trick |
| Gaps | Missing values in a sequence | Generated sequence, LEFT JOIN, filter NULL |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, finding gaps in a sequence**
> 
> - Determine the full, expected range of the sequence, like invoice numbers one through the current maximum.
> - Generate that complete, full sequence, using a tool like generate_series.
> - LEFT JOIN from that full, generated sequence to your actual table.
> - Filter WHERE the actual table column IS NULL, revealing exactly which values are genuinely missing.

![Islands being found using the exact same row number subtraction trick already covered in the consecutive records topic](../images/gaps-and-islands/1786043253246-897112994.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Finding gaps requires comparing the actual data in a table against a complete, full expected sequence, with the missing values revealed directly by that comparison.

![Every actual id in a table compared against a full, expected sequence, with the missing ids revealing the actual gaps](../images/gaps-and-islands/1786043255183-133677180.png)

This gaps and islands pattern shows up in several genuinely real, practical use cases, missing invoice numbers, active subscription periods, and attendance streaks.

![Real gaps and islands use cases, missing invoice numbers, active subscription periods, and attendance streaks](../images/gaps-and-islands/1786043257320-769649745.png)

---

## 5. Examples

### 5.1 A simple example

Finding missing invoice numbers between 1 and the current maximum, using generate_series compared with a LEFT JOIN.

### 5.2 A slightly bigger example

Finding islands, genuine unbroken streaks of active subscription days, using the row number subtraction trick from the consecutive records topic.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A billing system audit specifically checks for gaps in invoice numbering, using the generate_series and LEFT JOIN technique, as a required, standard compliance check, since a missing invoice number could genuinely indicate a serious data integrity problem, like a deleted or improperly voided invoice that was never accounted for correctly.

---

## 6. Code Implementation

Finding gaps using generate_series and LEFT JOIN, and islands using the row number subtraction trick.

```sql
-- Finding gaps: missing invoice numbers.
SELECT s.n AS missing_invoice_number
FROM generate_series(1, (SELECT MAX(invoice_number) FROM invoices)) AS s(n)
LEFT JOIN invoices i ON i.invoice_number = s.n
WHERE i.invoice_number IS NULL;
```

```sql
-- Finding islands: consecutive active subscription day streaks.
WITH numbered AS (
    SELECT user_id, active_date,
           ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY active_date) AS rn
    FROM subscription_activity
),
grouped AS (
    SELECT user_id, active_date,
           active_date - rn * INTERVAL '1 day' AS island_group
    FROM numbered
)
SELECT user_id, MIN(active_date) AS island_start, MAX(active_date) AS island_end,
       COUNT(*) AS island_length
FROM grouped
GROUP BY user_id, island_group;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL generate_series, a genuinely convenient tool for producing a full, complete sequence to compare against.
- MySQL, requiring a workaround like a numbers table or recursive CTE, since it lacks a direct generate_series equivalent.
- Data quality and compliance auditing tools, commonly built around exactly this gaps detection pattern.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- This pattern reliably finds genuinely missing values, something that cannot be spotted just by looking at the existing rows alone.
- Islands and gaps together give a genuinely complete, two-sided picture of a sequence.
- It reuses the row number subtraction trick already covered, reinforcing that technique further.

### 8.2 Limitations

- Generating a very large full sequence for comparison can be computationally expensive on a genuinely huge range.
- MySQL lacks a direct generate_series function, requiring a more involved workaround.
- This pattern needs a clear, correct understanding of the full, expected range before it can even be applied correctly.

### 8.3 Alternatives to consider

For a genuinely small, known range, manually listing expected values in a VALUES clause can be simpler than generate_series for a quick, one-off check.

---

## 9. Best Practices

- Confirm the correct, full expected range before generating a sequence to compare against.
- Use the row number subtraction trick for islands, and generate_series with LEFT JOIN for gaps.
- Run gaps and islands checks as a routine, scheduled audit for genuinely sequential, compliance sensitive data.

---

## 10. Real Company Usage

Billing and accounting systems run gap detection audits routinely, as a required, standard compliance check.

Subscription and attendance platforms use island detection for streak and engagement based features.

This combined pattern, gaps and islands, is a genuinely well known, named advanced SQL interview topic.

---

## 11. Hands-on Project

Practice finding both gaps and islands in a sample dataset.

1. Create an invoices table with an invoice_number column, deliberately skipping a few numbers.
2. Use generate_series and LEFT JOIN to find the missing invoice numbers.
3. Create a subscription_activity table with some genuine, consecutive active day streaks.
4. Use the row number subtraction trick to find each island, its start, end, and length.

---

## 12. Production Tips & Debugging

- Double check the full expected range before generating a sequence, an incorrect range produces a genuinely misleading gap detection result.
- For MySQL without generate_series, consider a recursive CTE or a pre-built numbers table as a reliable workaround.
- Run gap detection audits on a regular, scheduled basis for genuinely compliance sensitive, sequential data.

> **Common mistake**
> 
> Assuming the existing rows in a table tell the complete story, without generating and comparing against a full, expected sequence, and therefore never actually noticing a genuinely missing value that was silently absent the entire time.

---

## 13. Summary

The gaps and islands pattern finds both unbroken runs, islands, using the row number subtraction trick, and missing values, gaps, using a generated full sequence compared with a LEFT JOIN.

- These two techniques together give a genuinely complete, two-sided picture of any sequence.
- This pattern shows up in real, practical use cases, invoice audits, subscription periods, and attendance streaks.
- The next topic covers duplicate detection, another genuinely common, practical SQL interview pattern.

