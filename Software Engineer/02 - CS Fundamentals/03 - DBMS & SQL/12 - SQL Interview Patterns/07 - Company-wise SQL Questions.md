# Company-wise SQL Questions

*DBMS & SQL › SQL Interview Patterns*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/company-wise-sql-questions

The last several topics covered specific, named SQL patterns, Top-N, running totals, gaps and islands, and duplicate detection. This topic covers company-wise SQL questions, real, practical scenarios grouped by the kind of business asking them, e-commerce, fintech, and social platforms, showing how the exact same underlying patterns show up dressed up in different, real-world contexts.

Recognizing that a genuinely new looking question is actually a familiar pattern in disguise is one of the most valuable interview skills this entire module has been building toward.

![Company-wise SQL question themes, e-commerce, fintech, and social platforms, each with their own common, real question types](../images/company-wise-sql-questions/1786043384792-673454241.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A candidate interviewing at a fintech company was asked to find customers whose account balance had genuinely never gone negative across their entire transaction history, a question that sounded completely unfamiliar at first. Breaking it down, they realized it was really a running total question, exactly the pattern covered earlier in this module, calculating a running balance per customer and then checking whether the minimum value across that running total ever dropped below zero. Recognizing the underlying pattern turned an intimidating, unfamiliar question into a genuinely solvable one.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Real interview questions are often dressed up in unfamiliar, company specific language, which can make a genuinely familiar underlying pattern feel intimidating or completely new at first glance.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Practicing how real, company specific questions map back to the patterns already covered in this module builds the genuine confidence to recognize and solve an unfamiliar looking question quickly, under real interview pressure.

---

## 2. Core Concepts

### 2.1 E-commerce style questions

E-commerce interview questions commonly involve orders, customers, and revenue, like finding top spending customers, best selling products per category, or customers with no orders at all, directly reusing joins, GROUP BY, HAVING, and Top-N patterns.

### 2.2 Fintech style questions

Fintech interview questions commonly involve transactions and balances, like calculating a running account balance, detecting suspicious duplicate transactions, or finding accounts with a genuine gap in their transaction history.

### 2.3 Social platform style questions

Social platform interview questions commonly involve engagement and activity, like finding users with the longest login streak, the most followers, or mutual friend connections, using self joins, consecutive records, and ranking patterns.

### 2.4 The translation skill

The genuinely important skill is translating an unfamiliar, business specific question into one of the named patterns already covered, Top-N, running totals, gaps and islands, or duplicate detection.

### 2.5 Clarifying questions matter here too

Exactly as covered in the database interview questions topic in an earlier module, asking a clarifying question first, what exactly counts as an active customer, or a suspicious transaction, often reveals which specific pattern actually applies.

| Business Domain | Common Question Types | Underlying Pattern |
|---|---|---|
| E-commerce | Top spending customers, best sellers | Joins, GROUP BY, Top-N |
| Fintech | Running balance, suspicious duplicates | Running totals, duplicate detection |
| Social platforms | Login streaks, follower rankings | Consecutive records, ranking functions |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, translating a company specific question into a known pattern**
> 
> - Read the question carefully, and ask a clarifying question about exactly what it is asking for.
> - Strip away the business specific language, and identify the underlying, general shape of the question.
> - Match that shape to a pattern already covered, Top-N, running total, gaps and islands, or duplicate detection.
> - Apply the specific, known technique, adapting column and table names to the actual scenario.

![A company-specific question almost always mapping back to a pattern already covered, Top-N, running totals, gaps, duplicates, or joins](../images/company-wise-sql-questions/1786043387355-732985080.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Clarifying the exact definition of a business term, like an active customer or a suspicious transaction, before writing any SQL, is what actually reveals which specific pattern genuinely applies.

![A real, given business question being clarified first, then translated into the right, matching SQL pattern](../images/company-wise-sql-questions/1786043389115-82852603.png)

A typical e-commerce question, like finding top spending customers, flows directly through joining orders to customers, then GROUP BY and HAVING, arriving at the answer using patterns covered across several earlier modules.

![Orders joined to customers, followed by GROUP BY and HAVING, arriving at the top spending customers](../images/company-wise-sql-questions/1786043390649-149252836.png)

---

## 5. Examples

### 5.1 A simple example

An e-commerce question, find the top 5 customers by total spend, solved directly using JOIN, GROUP BY, ORDER BY, and LIMIT.

### 5.2 A slightly bigger example

A fintech question, find accounts where a deposit was immediately followed by a withdrawal of the exact same amount within one minute, twice, solved by adapting the duplicate detection pattern to a self join on the transactions table.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A social platform interview question, find users who have logged in every single day for the past 30 days, is genuinely the exact same consecutive records pattern covered earlier in this module, applied specifically to login dates instead of generic dates, a clear, real example of how a seemingly new question is really a familiar pattern wearing different, business specific clothing.

---

## 6. Code Implementation

An e-commerce style question and a fintech style question, each solved using patterns from this module.

```sql
-- E-commerce: top 5 customers by total spend.
SELECT c.name, SUM(o.total) AS total_spent
FROM customers c
JOIN orders o ON o.customer_id = c.id
GROUP BY c.name
ORDER BY total_spent DESC
LIMIT 5;
```

```sql
-- Fintech: running account balance per account, per transaction.
SELECT account_id, transaction_date, amount,
       SUM(amount) OVER (PARTITION BY account_id ORDER BY transaction_date) AS running_balance
FROM transactions;
```

---

## 7. Libraries & Ecosystem

- Practice platforms with SQL interview question sets, organized by real company and by question theme.
- Whiteboard or a simple text editor, most company specific questions are answered by writing SQL directly.
- A personal reference sheet of the named patterns covered in this module, genuinely useful to review before an interview.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Recognizing familiar patterns inside unfamiliar questions builds genuine, transferable interview confidence.
- These same patterns apply directly to real, everyday production work, not just interview scenarios.
- Practicing across different business domains, e-commerce, fintech, social, broadens genuine pattern recognition.

### 8.2 Limitations

- Some genuinely novel questions do not map cleanly onto a single, known pattern, and need original, first principles thinking.
- Business specific terminology can occasionally be genuinely ambiguous, making a clarifying question essential, not optional.
- Memorizing company specific questions without the underlying pattern rarely transfers well to a slightly different, unfamiliar variant.

### 8.3 Alternatives to consider

If a question genuinely does not map to any pattern covered in this module, fall back to first principles, breaking it into smaller, individually solvable pieces, joins, filters, and aggregates, rather than forcing it into a pattern that does not actually fit.

---

## 9. Best Practices

- Always ask a clarifying question first, before writing any SQL for an ambiguous, real-world scenario.
- Practice actively translating unfamiliar sounding questions back into the named patterns covered in this module.
- Study across multiple business domains, not just one, to build genuinely broad, transferable pattern recognition.

---

## 10. Real Company Usage

E-commerce, fintech, and social platform companies each ask SQL interview questions reflecting their own real, everyday data challenges.

Interviewers commonly present a business specific scenario deliberately, to see whether a candidate can genuinely translate it into a known technique.

Strong candidates are usually the ones who ask a clarifying question and then confidently name the underlying pattern they plan to use.

---

## 11. Hands-on Project

Practice translating business specific questions into the patterns covered in this module.

1. Write a fintech style question yourself, based on a running total or duplicate detection pattern.
2. Write a social platform style question based on consecutive records or ranking.
3. Solve both, explicitly naming which pattern from this module you are applying.
4. Practice explaining your translation process out loud, as if in a real interview.

---

## 12. Production Tips & Debugging

- When facing an unfamiliar question, actively ask yourself which pattern from this module it might actually be.
- Always clarify ambiguous business terms, like active or suspicious, before writing any SQL.
- Keep a personal, reviewed list of the patterns covered in this module, and practice mapping new questions onto it regularly.

> **Common mistake**
> 
> Treating every new, business specific sounding question as something genuinely novel, without pausing to check whether it actually maps to one of the well known patterns, Top-N, running totals, gaps and islands, or duplicate detection, already covered in this module.

---

## 13. Summary

Company-wise SQL questions from e-commerce, fintech, and social platforms almost always map back to the named patterns already covered in this module, dressed up in different, business specific language.

- Clarifying ambiguous business terms first is essential for correctly translating a question.
- Practicing across multiple business domains builds genuinely broad, transferable pattern recognition.
- The final topic in this course pulls everything together into a complete SQL cheat sheet.

