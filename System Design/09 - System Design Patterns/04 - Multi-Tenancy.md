# Multi-Tenancy

Difficulty: **Hard** · Plan: algorithmxlr8+ · By Himanshu Singour

> Serve multiple customers from one deployment while keeping their data strictly isolated.

Source: https://algorithmxlr8.io/system-design/interview-pattern/multi-tenancy

The story begins with a single question nobody thought to ask until it was too late.

You've built a beautiful SaaS product. One company signs up. Everything works perfectly. Then ten companies sign up.

Then a hundred. Then a company says:

*"**We need our data completely separate from other customers. We need our own custom branding. We need to be sure nobody else can see our records**."*

This is the Multi-Tenancy problem. And the decision you make here early, before you have enough customers to feel the pain will determine whether your architecture scales gracefully to a thousand tenants or collapses under its own complexity.

Multi-tenancy means one software system serving many different customers (tenants) simultaneously, with each tenant believing they have their own private, isolated environment. The art is making one system behave like many.

![](images/multi-tenancy/1778657055159-21627011.png)

The central tension: sharing saves money, isolation buys trust.** Every decision in multi-tenancy is about where you sit on that spectrum.

---

## 1. The three models

Let's walk through the three fundamental approaches, starting with the question every engineer asks first: *"**Can we just give each customer their own database?**"*

## 2. Silo model

***One database per tenant***

You sign up Acme Corp. You spin up a database just for them. Their data never touches anyone else's.

When they ask *"**Is our data completely separate?**"*, you can say yes with total confidence.

![](images/multi-tenancy/1778657056208-552647720.png)

This is what companies like Salesforce's enterprise customers pay a premium for. It's the gold standard for data isolation. But imagine having 10,000 customers.

That's 10,000 databases to keep alive, back up, migrate, and monitor. The operational cost explodes. Most teams can't afford this below the enterprise tier.

---

## 3. Bridge model

***One schema per tenant, shared database server***

******

***A middle ground: one database server, but each tenant lives in their own schema* (or their own set of tables with a prefix).   
***

- Acme Corp has `acme.users`, `acme.orders`.
- Globex has `globex.users`, `globex.orders`.

They share iron, but their data never mingles in the same tables.

---

## 4. Pool model

***One shared table, tenant ID column***

******

***Everyone lives in the same tables.   
***

A column called `tenant_id` (or `org_id`) on every row is the only thing separating Acme's data from Globex's.

This is how most early-stage SaaS companies actually work it's the simplest to build and cheapest to run.

---

## 5. Imagine you are building a SaaS product like Shopify, Slack, or Notion.

Many companies use your app. Now you must decide:

> “How do I store each company’s data?”

There are 3 main ways.

## 6. Silo Architecture

In Silo, every customer gets their own separate database.

**Example**:

![](images/multi-tenancy/1778657058780-46158275.png)

Nothing is shared.

Think of it like this: Every customer gets their own private house. If one house has a problem, the other houses are safe.

That means:

- Very strong security
- Very strong isolation
- Customers cannot affect each other easily

This is why banks, hospitals, and enterprise software often use Silo.

But there is a downside. If you have 10,000 customers, you now have 10,000 databases to manage. Updating all of them becomes difficult.

So Silo is:

- Very safe
- Very expensive
- Hard to manage at huge scale

> Best for: Enterprise customers with high security needs.

---

## 7. Bridge Architecture

In Bridge, all customers share one database server, but each customer gets their own schema.

A schema is like a separate folder inside the database.

**Example**:

![](images/multi-tenancy/1778657059560-213627944.png)

*Think of it like:***

One apartment building, but every customer gets their own apartment. So customers are still separated, but not as completely as Silo.

This gives a balance:

- Cheaper than Silo
- Easier to manage
- Better isolation than Pool

But if one customer runs very heavy queries, others can still slow down because they share the same database server.

So Bridge is:

- Medium security
- Medium cost
- Medium complexity

> Best for: Mid-sized SaaS companies.

---

## 8. Pool Architecture

In Pool, everyone shares the same tables.

**Example**:

![](images/multi-tenancy/1778657060266-89270970.png)

The only thing separating customers is the `tenant_id`.

***Think of it like:***

Everyone living in one giant hostel. This is the cheapest and easiest model. You only manage one database and one schema.

It scales very well.

But there is risk.

If a developer forgets:

```sql
SELECT * FROM users WHERE name = ?
```

then one customer might see another customer’s data.

That is dangerous.

Modern databases like Postgres use RLS (Row Level Security) to help prevent this.

Pool is:

- Cheapest
- Easiest to scale
- Lowest isolation

> Best for: Startups and large-scale B2C apps.

---

## 9. Which One Should You Choose?

- **If you are building an early startup with thousands of small users** → Pool is usually best.
- **If you have medium-sized business customers and need better separation** → Bridge is good.
- **If customers demand maximum security and compliance** → Silo is best.

---

## 10. how real systems prevent it

Here's the most important conversation in **multi-tenancy**. It happens at 2am, in a Slack channel, after a developer ships a query that forgot the tenant filter.

A real company let's call them BuildFast has 400 customers. They're on the pool model. A new engineer adds a feature: "search users by name." The query they write is:

```sql
SELECT * FROM users WHERE name LIKE ?
```

They forgot `AND tenant_id = ?`. Every matching name across all 400 tenants floods back. Alice from Acme Corp can now see Alice from Globex, Alice from StartupCo, every Alice in the system.

This is a **tenant data leak**, and it's one of the most common security failures in SaaS. The fix isn't just "be more careful." You need the system to make it *impossible* to forget.

![](images/multi-tenancy/1778657060925-422519600.png)

The three layers work together like a castle with a moat, a wall, and a locked door:

- Layer 1: Middleware:** Every HTTP request hits middleware that reads the tenant identity from the JWT token (or subdomain, or header). It sets `current_tenant` on the request context. From this moment, the application knows who it's serving.
- Layer 2: ORM global scope:** Every database query automatically gets `WHERE tenant_id = current_tenant` appended. In Rails this is a default scope. In Django it's a custom manager. In any ORM worth using, you can make this invisible and automatic developers can't forget what isn't their responsibility to add.
- Layer 3: Postgres Row-Level Security (RLS):** This is the nuclear option and arguably the most important one. RLS is a policy enforced at the database engine level*. Even if your application code has a bug and sends a raw SQL query with no tenant filter, PostgreSQL itself will refuse to return rows that don't match the current tenant's policy. It's a guarantee, not a convention.

---

## 11. The noisy neighbour problem

Even with perfect isolation at the data level, there's a subtler problem that haunts the pool model and even the bridge model: **one tenant's behaviour affecting another tenant's performance.**

Globex runs a massive report at 9am every Monday, scanning millions of rows. During that window, every other tenant on the shared database server experiences higher query latency.

Acme Corp's engineers see their app slow down. They didn't do anything wrong. They're being hit by their neighbour's workload.

**See what happens to everyone else's latency.**

![](images/multi-tenancy/1778657061572-488131407.png)

The solutions to noisy neighbours** are:

- Rate limiting per tenant:** cap how many DB connections or query time any one tenant can consume. Implemented at the connection pooler level (PgBouncer per-tenant pools) or at the application level.
- Async job isolation:** heavy report queries don't run on the main database at all. They run on a replica, or on a separate analytics database (a data warehouse), leaving the transactional database untouched.
- Tenant tiering:** enterprise customers who pay for a premium SLA get dedicated resources. You give Globex their own read replica. The pool-model tenants share everything; the silo-model tenants are isolated.

---

## 12. Tenant onboarding

The *running* of a multi-tenant system is only half the story. The other half is what happens when a new tenant signs up.

**In a silo model**, signing up a new customer means provisioning a new database, running migrations on it, setting up backups, adding it to your monitoring a process that might take 10 minutes and require automation to not become a burden.

![](images/multi-tenancy/1778657062101-556159332.png)

The entire provisioning flow should be automated and idempotent if it fails halfway through, running it again shouldn't create duplicate resources or corrupt state.

Teams often use a "**tenant registry**" table in a master database that tracks the state of each tenant's provisioning, so you can always see whether Globex's database was created, whether migrations ran, and whether their billing subscription is active.

---

## 13. What Shopify, GitHub, and Notion actually do

Here's the uncomfortable truth: almost every successful multi-tenant system eventually becomes a ***hybrid***.

Pure pool at the start, then a bridge layer for high-value enterprise customers, then silo for the biggest customers who sign a contract demanding it.

---

This **tiering approach** is used by Shopify (small merchants are pooled, Shopify Plus customers get dedicated resources), by Heroku (shared dynos vs private spaces), and by most mature B2B SaaS companies.

> The key insight is that you charge enterprise customers enough to cover the operational cost of their isolation.

The margin on a $5,000/month contract easily pays for a dedicated database.

---

## 14. The hardest part: schema migrations across all tenants

Say you need to add a `phone_number` column to the `users` table. In a single-tenant app, one migration, done. In a multi-tenant app:

**Pool model:** One migration, affects all tenants at once. Simple but if the migration is slow (say, adding an index to a billion-row table), it blocks every tenant simultaneously.

**Bridge model:** Run the migration once per schema. If you have 500 tenants, that's 500 sequential migrations. Modern tools automate this, but you still have a window where some tenants are on the old schema and some are on the new one. Your application code must handle both.

**Silo model:** Full automation required. You need a migration runner that iterates over every tenant's database, running the migration, logging success/failure, and alerting on any that fail. GitHub's internal tooling for this is legendary in the database community their migration safety checks automatically detect dangerous operations (adding a non-nullable column, dropping an index) and refuse to run them without a safety override.

The practical answer is to make all migrations **backward compatible**: never drop a column in the same deploy that removes code using it, always add nullable columns before making them required, and deploy changes in two phases.

---

## 15. The complete mental model

![](images/multi-tenancy/1778657063194-334147255.png)

---

## 16. Interview Tips

When an interviewer says *"**Design a multi-tenant SaaS system**"*,

**Name the three models and their trade-offs immediately.** "There are three fundamental models pool, bridge, and silo. Pool is cheapest but requires rigorous application-level scoping. Silo is strongest isolation but operationally expensive. Most systems end up as hybrids."

**Bring up tenant data leaks before they do.** "The scariest failure mode is a missing tenant filter in a query. I'd defend against this in three layers: middleware that sets the tenant context on every request, ORM global scopes that auto-append the filter, and Postgres Row-Level Security as a database-enforced backstop."

**Mention the noisy neighbour.** "Shared infrastructure creates noisy-neighbour problems. I'd mitigate this with per-tenant connection pool limits, read replicas for heavy analytics queries, and async job queues isolated by tenant tier."

**Talk about migrations.** "Schema migrations across thousands of tenants are where things get operationally complex. All migrations need to be backward compatible, deployed in phases, and run with automation that tracks success per tenant."

**Give them the hybrid tier model.** "In practice, you'd start with pool for SMB customers, add bridge or silo isolation as a paid upgrade, and let enterprise contracts dictate the specific isolation requirements. The pricing should absorb the operational cost of stronger isolation."

The single insight that separates strong answers from average ones: **multi-tenancy is not one decision, it's a spectrum that maps directly to your pricing tiers.**

The isolation a customer gets should match what they pay. That alignment is both good business and good architecture.
