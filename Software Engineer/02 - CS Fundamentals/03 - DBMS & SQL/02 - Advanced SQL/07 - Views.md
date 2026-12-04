# Views

*DBMS & SQL › Advanced SQL*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/views

This module has covered subqueries, CTEs, window functions, ranking functions, and CASE statements, each adding real power to a single query. This final topic covers views, saving a query definition permanently, so it can be reused simply, like querying a regular table.

Views are genuinely useful for simplifying access to complex logic, and for controlling exactly what data different people or systems can see.

![A complex query saved once using CREATE VIEW, then reused simply, like querying a regular table](../images/views/1786042608820-404273841.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team had a genuinely complex query joining five tables together, with several CASE statements computing labels, that multiple different reports all needed to reuse. Instead of copying and pasting that same complex query into every single report, risking it drifting out of sync over time, they saved it once as a view, active_customer_summary. Every report could then simply run SELECT star FROM active_customer_summary, getting the exact same, always consistent, correct logic every time.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Copying and pasting the same complex query logic into many different places creates real risk, if the logic ever needs to change, every single copy has to be found and updated correctly, and it is easy to miss one.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A view saves a query definition once, under a clear name, letting it be reused simply and consistently everywhere, and updated in exactly one place whenever the underlying logic genuinely needs to change.

---

## 2. Core Concepts

### 2.1 What a view is

A view is a saved, named query definition that can be queried just like a regular table, using CREATE VIEW view_name AS, followed by the actual query.

### 2.2 A view has no data of its own

A regular view does not store any data itself, it simply saves the query definition, and runs that underlying query fresh, every single time it is queried.

### 2.3 Views always reflect current data

Because a regular view re-runs its underlying query every time, it always reflects the current, live state of the underlying tables, never stale or out of date.

### 2.4 Simplifying and securing access

Views can simplify complex logic behind a simple name, and can also be used to expose only specific columns or rows, controlling exactly what different people or systems can see.

### 2.5 Materialized views

A materialized view, unlike a regular view, actually stores its result data, making reads faster, but needing a manual or scheduled refresh to stay up to date, a genuinely different tradeoff worth understanding.

| View Type | Stores Data | Freshness |
|---|---|---|
| Regular view | No | Always current, recalculated every query |
| Materialized view | Yes | Only as fresh as its last refresh |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, creating and using a view**
> 
> - Write and fully test the complex query you want to reuse.
> - Wrap it with CREATE VIEW, giving it a clear, descriptive name.
> - Query the view afterward, exactly like a regular table, using SELECT.
> - Update the view definition in one place, using CREATE OR REPLACE VIEW, whenever the underlying logic genuinely needs to change.

![A genuinely complex join and CASE query saved once as a view, queried simply afterward by others](../images/views/1786042613312-212941097.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Because a regular view has no stored data of its own, it always reflects the current, live state of the underlying tables, recalculating its result fresh on every single query.

![Underlying table data changing, with a regular view having no data of its own, so querying it always reflects the current, live data](../images/views/1786042611679-195355091.png)

A materialized view trades that always fresh guarantee for faster reads, storing its result data directly, but needing a manual or scheduled refresh to stay genuinely up to date.

![A regular view with no stored data, always live, compared with a materialized view storing data for faster reads but needing a refresh](../images/views/1786042615068-748489229.png)

---

## 5. Examples

### 5.1 A simple example

CREATE VIEW active_customers AS SELECT star FROM customers WHERE status equals active, simplifying a common filter into a reusable, named view.

### 5.2 A slightly bigger example

A view joining orders, customers, and order_items together, computing an order_size label with CASE, reused consistently across several different reports.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A company restricts direct access to its raw employees table, which contains sensitive salary data, and instead grants most engineers access only to a public_employee_directory view, exposing just name, department, and email, deliberately hiding salary and other sensitive columns entirely, using a view specifically as a genuine, practical access control mechanism.

---

## 6. Code Implementation

Creating, querying, and updating a view.

```sql
-- Create a view simplifying a common, reusable filter.
CREATE VIEW active_customers AS
SELECT id, name, email FROM customers WHERE status = 'active';

-- Query the view exactly like a regular table.
SELECT * FROM active_customers WHERE name = 'Priya';

-- Update the view definition in one place, if the logic changes.
CREATE OR REPLACE VIEW active_customers AS
SELECT id, name, email FROM customers
WHERE status = 'active' AND email IS NOT NULL;
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both fully supporting regular views with CREATE VIEW.
- PostgreSQL, additionally supporting materialized views directly, with a REFRESH MATERIALIZED VIEW command.
- Access control and permission systems, often granting access to a view rather than the underlying raw table directly.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Views centralize complex query logic in one place, avoiding risky, duplicated copies elsewhere.
- They simplify access for other people or systems, hiding complexity behind a simple, named query.
- They can restrict access to sensitive columns or rows, a genuine, practical security tool.

### 8.2 Limitations

- A regular view recalculates its underlying query every single time, adding no inherent performance benefit on its own.
- Some views, especially complex ones, cannot be directly updated through INSERT or UPDATE without extra configuration.
- A materialized view can become stale between refreshes, a genuine tradeoff to actively manage.

### 8.3 Alternatives to consider

If you specifically need faster reads and can tolerate periodically stale data, a materialized view, refreshed on a schedule, may fit better than a regular, always live view.

---

## 9. Best Practices

- Use views to centralize genuinely complex, frequently reused query logic in one place.
- Use views deliberately to restrict access to sensitive columns or rows where appropriate.
- Consider a materialized view specifically when read performance genuinely matters more than perfectly live data.

---

## 10. Real Company Usage

Companies use views to expose simplified, consistent data access to reporting tools and less technical stakeholders.

Security and access control policies frequently grant permission to a view rather than the underlying raw table.

Data teams use materialized views for genuinely expensive, frequently run analytical queries, trading some freshness for real speed.

---

## 11. Hands-on Project

Practice creating and using both a regular and a materialized view.

1. Create a customers table with a status column, and insert sample rows.
2. Create a view showing only active customers.
3. Query the view, and confirm it reflects a status change made directly to the underlying table.
4. If your database supports it, create a materialized view instead, and observe it does not reflect a change until refreshed.

---

## 12. Production Tips & Debugging

- If a view seems slow, remember it recalculates its underlying query every time, consider a materialized view if that becomes a genuine problem.
- Update a view definition in one place using CREATE OR REPLACE VIEW, rather than duplicating the logic elsewhere.
- Use views deliberately for access control, granting permission to the view rather than the sensitive, underlying raw table.

> **Common mistake**
> 
> Copying and pasting the same complex query logic into several different reports instead of saving it once as a view, and later having that duplicated logic drift out of sync when it needed to change in only some, but not all, of the copies.

---

## 13. Summary

A view saves a query definition once, under a clear name, letting it be reused simply, consistently, and updated in exactly one place whenever the logic genuinely needs to change.

- A regular view has no stored data of its own, always reflecting current, live data.
- A materialized view trades that freshness for faster reads, needing a manual or scheduled refresh.
- This closes out the Advanced SQL module. The next module covers SQL optimization, starting with reading execution plans.

