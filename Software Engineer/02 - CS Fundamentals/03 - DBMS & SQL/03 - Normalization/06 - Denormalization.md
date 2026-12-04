# Denormalization

*DBMS & SQL › Normalization*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/denormalization

The last several topics covered normalization in detail, 1NF through BCNF, each removing a specific kind of redundancy. This topic covers the deliberate, opposite decision, denormalization, intentionally accepting some redundancy in exchange for real performance benefits.

Denormalization is not a mistake or a shortcut when applied thoughtfully, it is a genuine, well understood design tool used by real production systems, and knowing when to reach for it is just as important as knowing how to normalize properly.

![A fully normalized schema needing many joins, being deliberately denormalized to accept some redundancy for fewer joins and faster reads](../images/denormalization/1786039403180-908290223.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> An analytics dashboard needed to show total revenue by product category, which required joining orders, order_items, and products together, and this same heavy join ran thousands of times a day as different people opened the dashboard. The team decided to precompute and store category level revenue in a separate, denormalized summary table, refreshed every hour. The dashboard became instantly fast, and the small amount of redundancy, and the fact the numbers were up to an hour old, was a completely acceptable, deliberate tradeoff for this specific use case.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A fully normalized schema, while excellent for correctness and avoiding redundancy, can require expensive joins for certain frequently run, read heavy queries, and running those joins repeatedly at scale can genuinely hurt performance.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Denormalization lets you deliberately trade some redundancy and update complexity for real read performance, in the specific places where that tradeoff genuinely makes sense.

---

## 2. Core Concepts

### 2.1 What denormalization means

Denormalization means deliberately storing some redundant or precomputed data, going against strict normalization rules, in order to make specific reads faster.

### 2.2 When denormalization makes sense

Denormalization tends to make sense when a specific piece of data is read far more often than it is written, and the join required to compute it fresh every time is genuinely expensive.

### 2.3 Keeping denormalized data in sync

When you denormalize, you take on the responsibility of keeping the redundant copy in sync with the source of truth, either through application code, database triggers, or a scheduled refresh process.

### 2.4 Common denormalization techniques

Common approaches include storing a precomputed summary value, like a running total, or duplicating a frequently accessed value, like a category name, directly onto a related table to avoid a join.

### 2.5 Denormalization is deliberate, not accidental

Good denormalization is a conscious, documented decision made after measuring a real performance problem, not an excuse to skip proper normalization from the start.

| Approach | Tradeoff |
|---|---|
| Fully normalized | Less redundancy, safer writes, more joins needed for reads |
| Deliberately denormalized | Some redundancy, faster reads, more care needed to keep data in sync |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, deciding whether to denormalize**
> 
> - Measure an actual, real performance problem caused by a specific, frequently run join.
> - Confirm the underlying data is read far more often than it is written.
> - Design a denormalized structure, like a summary table or a duplicated column, that avoids the expensive join.
> - Decide how the denormalized copy will be kept in sync, on write, on a schedule, or through a trigger.
> - Document the decision clearly, since it is a deliberate exception to normal schema design.

![Data read far more often than written being a good candidate for denormalization, frequently written correctness critical data staying normalized](../images/denormalization/1786039410229-995850131.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A dashboard running the same heavy join thousands of times a day is a strong candidate for precomputing and storing the result instead, accepting some redundancy for real speed.

![A dashboard repeatedly running the same heavy join, fixed by precomputing and storing the result](../images/denormalization/1786039405043-118232636.png)

The core tradeoff is straightforward, a normalized schema favors correctness and safer writes with more joins, a denormalized schema favors faster reads at the cost of some redundancy.

![A normalized schema favoring less redundancy and safer writes, a denormalized schema favoring fewer joins and faster reads](../images/denormalization/1786039406622-920545592.png)

When denormalizing, the normalized data usually remains the actual source of truth, with the denormalized copy kept in sync deliberately.

![A normalized source of truth kept in sync with a denormalized, read optimized copy](../images/denormalization/1786039408671-291561216.png)

---

## 5. Examples

### 5.1 A simple example

Storing a precomputed order_total column directly on the orders table, instead of always summing order_items on every read.

### 5.2 A slightly bigger example

Storing a duplicated product_category_name directly on order_items, avoiding a join to products and then to categories for a frequently run report.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Large e-commerce platforms commonly maintain a denormalized product search index, separate from their fully normalized transactional database, specifically to make product search and filtering extremely fast. The transactional database stays properly normalized for correctness, while the search index is refreshed regularly, a deliberate, well understood tradeoff used at real scale.

---

## 6. Code Implementation

A simple, deliberate denormalization, storing a precomputed order total.

```sql
-- Normalized: order total always computed fresh from order_items.
SELECT o.id, SUM(oi.quantity * oi.unit_price) AS total
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
GROUP BY o.id;
```

```sql
-- Denormalized: order total precomputed and stored directly.
ALTER TABLE orders ADD COLUMN total DECIMAL(10, 2);

-- Keep it in sync whenever order_items change, here shown as a
-- deliberate, explicit update after inserting a new item.
UPDATE orders
SET total = (
    SELECT SUM(quantity * unit_price)
    FROM order_items
    WHERE order_id = orders.id
)
WHERE id = 1;
-- Reading the total is now instant, no join needed at read time.
SELECT total FROM orders WHERE id = 1;
```

---

## 7. Libraries & Ecosystem

- Database triggers, sometimes used to automatically keep a denormalized value in sync on every write.
- Materialized views, in PostgreSQL and similar systems, a structured way to store a precomputed, denormalized query result.
- Scheduled batch jobs and ETL pipelines, commonly used to refresh denormalized summary or reporting tables periodically.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Denormalization can dramatically speed up specific, frequently run, expensive reads.
- It reduces the number of joins needed for common, high traffic queries.
- It is a well understood, deliberate tool, not an anti pattern, when applied thoughtfully.

### 8.2 Limitations

- Denormalized data can drift out of sync if the refresh or update process is not maintained carefully.
- It reintroduces some of the same anomalies normalization was designed to remove.
- Applying it everywhere, without measuring an actual need first, adds real complexity for little real benefit.

### 8.3 Alternatives to consider

Before denormalizing, consider whether proper indexing, covered in the next module, can make the existing normalized query fast enough on its own, without accepting any redundancy at all.

---

## 9. Best Practices

- Only denormalize after measuring a genuine, real performance problem, not preemptively.
- Keep the normalized version as the actual source of truth, and treat the denormalized copy as derived.
- Document every denormalization decision clearly, so future engineers understand why the redundancy exists.

---

## 10. Real Company Usage

E-commerce platforms commonly denormalize product search data into a separate, fast search index.

Analytics dashboards across many companies rely on precomputed, denormalized summary tables refreshed on a schedule.

Companies at scale generally denormalize selectively and deliberately, not by default across their entire schema.

---

## 11. Hands-on Project

Practice applying a deliberate, measured denormalization.

1. Write a normalized query joining orders and order_items to compute a total.
2. Add a denormalized total column directly on orders.
3. Write an update statement that keeps the denormalized column in sync.
4. Compare reading the precomputed column against running the join every time.

---

## 12. Production Tips & Debugging

- If a denormalized value looks wrong or stale, check the sync process first, a trigger, a scheduled job, or application code.
- Measure query performance before and after denormalizing, to confirm it actually solved a real problem.
- Revisit old denormalization decisions periodically, sometimes proper indexing later removes the original need for them.

> **Common mistake**
> 
> Denormalizing a table preemptively, before any real, measured performance problem exists, adding ongoing sync complexity for a benefit that was never actually needed.

---

## 13. Summary

Denormalization is a deliberate, informed decision to accept some redundancy in exchange for faster reads, used selectively where it genuinely solves a measured performance problem.

- It should follow proper normalization, not replace it as a starting point.
- Keeping denormalized data in sync with its source of truth is a real, ongoing responsibility.
- The next and final topic in this module covers common normalization interview questions, tying together everything covered so far.

