# RIGHT JOIN

*DBMS & SQL › SQL Joins*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/right-join

The previous topic covered LEFT JOIN, keeping every row from the left table. This topic covers RIGHT JOIN, its mirror image, keeping every row from the right table instead, regardless of whether a match exists in the left table.

RIGHT JOIN is used far less often in practice than LEFT JOIN, and this topic explains exactly why, along with when it genuinely still makes sense.

![Customers and orders, with RIGHT JOIN keeping every order, the right table, matched to a customer or not](../images/right-join/1786041975098-168533030.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer inherited a query using RIGHT JOIN, and found it genuinely harder to read at a glance than an equivalent LEFT JOIN would have been, since RIGHT JOIN is used far less often, and most people mentally parse LEFT JOIN more naturally. Rewriting the exact same logic as a LEFT JOIN, simply by swapping the table order, produced an identical result that was noticeably easier for the rest of the team to review and understand.

### 1.2 The business problem

> 💡 **The business problem**
> 
> RIGHT JOIN and LEFT JOIN can express the exact same logical result, just with the tables swapped, and using the less common one purely by habit can make a query genuinely harder for others to read.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding RIGHT JOIN, and recognizing it can always be rewritten as an equivalent LEFT JOIN by swapping table order, helps you write and read joins more confidently either way.

---

## 2. Core Concepts

### 2.1 The basic RIGHT JOIN structure

RIGHT JOIN uses the same FROM and ON syntax as LEFT JOIN, but keeps every row from the right, second named table, regardless of whether a match exists in the left table.

### 2.2 RIGHT JOIN is the mirror of LEFT JOIN

A RIGHT JOIN can always be rewritten as a logically identical LEFT JOIN, simply by swapping the order the two tables are written in.

### 2.3 Why RIGHT JOIN is used less often

Since RIGHT JOIN can always be rewritten as an equivalent LEFT JOIN, and most people find LEFT JOIN more intuitive to read, many style guides and teams prefer LEFT JOIN by default, using RIGHT JOIN sparingly.

### 2.4 When RIGHT JOIN can still be useful

RIGHT JOIN can occasionally avoid reordering an already long, complex query, when the table you want every row from happens to already be listed second.

### 2.5 Unmatched rows get NULL, on the left side

Just like LEFT JOIN fills in NULL for unmatched right table columns, RIGHT JOIN fills in NULL for unmatched left table columns instead.

| Query | Equivalent To |
|---|---|
| A RIGHT JOIN B ON condition | B LEFT JOIN A ON the same condition |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, converting a RIGHT JOIN to an equivalent LEFT JOIN**
> 
> - Identify the table currently listed after RIGHT JOIN, this is the table you want every row from.
> - Rewrite the query with that table listed first, right after FROM.
> - Change RIGHT JOIN to LEFT JOIN, and list the other table second.
> - Confirm the ON condition stays logically the same, just referencing the tables in their new order.

![A LEFT JOIN B producing the exact same result as B RIGHT JOIN A](../images/right-join/1786041979678-216937856.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Because RIGHT JOIN is logically identical to swapping table order with LEFT JOIN, most style guides prefer rewriting it as LEFT JOIN for consistency and readability.

![RIGHT JOIN being logically identical to swapping table order with LEFT JOIN, with most style guides preferring the LEFT JOIN rewrite](../images/right-join/1786041981297-298426904.png)

RIGHT JOIN can still occasionally be genuinely convenient, specifically when a query is already structured with the table you need every row from listed second.

![A query already structured with the right table listed first, where RIGHT JOIN can avoid reordering the whole query](../images/right-join/1786041982920-34222418.png)

---

## 5. Examples

### 5.1 A simple example

SELECT star FROM customers RIGHT JOIN orders ON customers.id equals orders.customer_id, keeping every order regardless of whether the customer record still exists.

### 5.2 A slightly bigger example

Rewriting that exact same query as SELECT star FROM orders LEFT JOIN customers ON orders.customer_id equals customers.id, producing an identical, but arguably more readable, result.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A code review at a company flagged a RIGHT JOIN in a pull request, not because it was incorrect, but purely for consistency with the team preferred style of always using LEFT JOIN, rewritten with the appropriate table listed first. This kind of style consistency, while not affecting correctness, genuinely helps a team read and maintain a shared codebase of SQL queries over time.

---

## 6. Code Implementation

A RIGHT JOIN and its logically identical LEFT JOIN equivalent.

```sql
-- Using RIGHT JOIN: every order, whether or not the customer matches.
SELECT c.name, o.id AS order_id
FROM customers AS c
RIGHT JOIN orders AS o ON c.id = o.customer_id;

-- The same result, rewritten as LEFT JOIN with tables swapped.
SELECT c.name, o.id AS order_id
FROM orders AS o
LEFT JOIN customers AS c ON o.customer_id = c.id;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both supporting RIGHT JOIN with the same standard behavior.
- SQL style guides and linters at many companies, often flagging RIGHT JOIN in favor of an equivalent LEFT JOIN.
- ORMs, sometimes not even exposing a direct right join helper, favoring left join by default.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- RIGHT JOIN can occasionally avoid reordering an already structured, complex query.
- Understanding it clearly rounds out a genuinely complete understanding of how joins work.
- It behaves with the exact same, predictable logic as LEFT JOIN, just mirrored.

### 8.2 Limitations

- It is used far less often in practice, making queries using it potentially less familiar to some readers.
- Since it is always equivalent to a LEFT JOIN rewrite, it rarely offers anything a LEFT JOIN could not also achieve.
- Mixing RIGHT JOIN and LEFT JOIN inconsistently within the same codebase can hurt overall readability.

### 8.3 Alternatives to consider

In almost every real case, rewriting a RIGHT JOIN as an equivalent LEFT JOIN, with the tables reordered, is the generally preferred, more readable choice.

---

## 9. Best Practices

- Prefer LEFT JOIN over RIGHT JOIN by default, for consistency and general readability.
- Reserve RIGHT JOIN for the rare case where it genuinely avoids reordering an already complex query.
- Keep join style consistent across your team codebase, whichever convention you settle on.

---

## 10. Real Company Usage

Most production codebases favor LEFT JOIN consistently, using RIGHT JOIN only rarely, if at all.

SQL style guides at many companies explicitly recommend LEFT JOIN over RIGHT JOIN for consistency.

Understanding RIGHT JOIN still matters for reading legacy queries or working with a codebase that used it historically.

---

## 11. Hands-on Project

Practice converting between RIGHT JOIN and LEFT JOIN.

1. Create customers and orders tables, with orders referencing customers.
2. Write a query using RIGHT JOIN to keep every order regardless of a customer match.
3. Rewrite the exact same query using LEFT JOIN instead, with tables reordered.
4. Confirm both queries return identical results.

---

## 12. Production Tips & Debugging

- When reviewing a RIGHT JOIN in someone else code, consider suggesting the equivalent LEFT JOIN rewrite for consistency.
- Remember RIGHT JOIN and LEFT JOIN are logically interchangeable, just with table order swapped.
- Keep your team join style consistent, to make queries easier for everyone to read and review.

> **Common mistake**
> 
> Assuming RIGHT JOIN does something fundamentally different from LEFT JOIN, rather than recognizing it is simply the mirror image, logically identical once the table order is swapped.

---

## 13. Summary

RIGHT JOIN keeps every row from the right table, regardless of a match in the left table, the exact mirror image of LEFT JOIN.

- Any RIGHT JOIN can be rewritten as a logically identical LEFT JOIN by swapping table order.
- Most teams prefer LEFT JOIN by default, for consistency and general readability.
- The next topic covers FULL JOIN, keeping every row from both tables, matched or not, at the same time.

