# Tenancy Data Models

*Master High Level Design › Multi-Tenancy*

Source: https://algorithmxlr8.io/hld/tenancy-data-models

A payroll software company in Hisar serves 3,000 small and mid size companies. Early on the team made a choice that felt very safe. Every company got its own database. Nobody could ever see another company's salaries and a restore for one customer was simple.

At 300 customers it worked well. At 3,000 it hurt in ways nobody had expected. The company ran 30 database servers with 100 databases on each and paid ₹18 lakh a month. Each database held open a few idle connections so every server sat close to its connection limit. A single schema change had to run once per database and took almost 11 hours. If it failed halfway some customers ran the old schema and some ran the new one.

A competitor kept all its customers in shared tables and charged half the price. Yet the Hisar team also had two bank customers whose auditors demanded physical separation. No single answer suited everyone. The team moved small companies into shared tables and mid size ones into separate schemas and left the two banks with their own databases. A small lookup service told the app where each customer lived. Costs fell by two thirds and a schema change now finishes in minutes.

![Three models where shared tables use one schema with a tenant_id in each row and are cheapest to run while separate schemas keep one database with tables such as tenant_12.payslips as a middle ground and separate databases give each customer a database with the strongest isolation and the highest cost](../images/tenancy-data-models/overview.png)

*Three ways to store data for many tenants*

This topic explains the **tenancy data models**. You will learn how shared tables and separate schemas and separate databases work and what each one costs. You will also learn how row level security and a tenant catalog fit in. Finally you will see how to choose a model and how to combine all three in one product.

---

## 1. Why the Data Model Matters Most

App servers are easy to share because they hold no customer data. The database is where tenancy gets hard. Your data model decides five things that are painful to change later.

- **Isolation:** how likely one bug is to expose another tenant's rows.
- **Cost:** how much hardware each tenant needs.
- **Operations:** how long a schema change or a backup takes.
- **Scale:** how many tenants one server can hold.
- **Compliance:** whether you can satisfy an auditor.

> 💡 **Think of Keeping Records in a Clinic**
> 
> One clinic keeps every patient in a single register and writes the patient number on each line. It is cheap and quick to search but a careless clerk can read the wrong line.
> 
> Another clinic keeps one locked drawer per family inside one steel cupboard. A third rents a separate locker room for each family. That is very safe and very costly and every new form must be carried to every room.
> 
> **Shared tables are the register and separate schemas are the drawers. Separate databases are the locker rooms.**

---

## 2. Shared Tables

All tenants live in the same tables. Every table has a **tenant_id** column and every query must filter on it.

| tenant_id | payslip_id | employee | month | net_pay |
|---|---|---|---|---|
| 812 | 90011 | Ritu | March | ₹52,000 |
| 812 | 90012 | Aman | March | ₹47,500 |
| 355 | 90013 | Farah | March | ₹61,000 |

### 2.1 Strengths and Weaknesses

| Strengths | Weaknesses |
|---|---|
| Lowest cost per tenant | One missing filter can leak data |
| A schema change runs once | Restoring one tenant is hard |
| Holds very many tenants | A heavy tenant slows others |
| Reports across tenants are simple | Tables grow very large |
| New tenant is just a new row | Auditors may push back |

### 2.2 Doing It Well

- **Put tenant_id first in every index:** a composite index on tenant_id and month keeps lookups fast.
- **Use composite primary keys or unique rules:** an invoice number needs to be unique within a tenant and not across all tenants.
- **Include tenant_id in foreign keys:** this stops a row from pointing at another tenant's parent.
- **Partition by tenant:** hash partitions keep tables manageable and let you move a tenant later.

Most SaaS products with many small customers use this model. Salesforce famously built its platform this way with shared tables and a metadata layer.

---

## 3. Row Level Security

The great risk with shared tables is a forgotten filter. Asking every developer to remember it in every query will eventually fail. A better idea is to make the database enforce it.

PostgreSQL offers **row level security** or RLS. You write one policy on each table that limits rows to the current tenant. The app sets the current tenant at the start of each transaction. The database then adds the condition to every query by itself.

![The app asks the tenant catalog where tenant 812 lives and is told shared cluster 3 then the app sets the tenant to 812 for the transaction and selects payslips for March while row level security adds tenant_id = 812 and only rows of tenant 812 return](../images/tenancy-data-models/routing.png)

*The catalog finds the tenant and the database enforces the filter*

### 3.1 Using It Safely

- **Set the tenant per transaction:** with a pooled connection a session value can leak into the next request.
- **Use a role that cannot bypass RLS:** table owners and superusers normally skip policies.
- **Fail closed:** if no tenant is set then the query should return no rows.
- **Test it:** run an automatic check that reads as tenant A and proves that tenant B stays hidden.

Databases without RLS need the same rule in a shared data access layer. An ORM global filter can add the condition to every query. The **Tenant Isolation** topic covers these defences in depth.

---

## 4. Separate Schemas

Each tenant gets its own schema inside one database. Table names repeat in each schema such as tenant_12.payslips and tenant_13.payslips. The app selects the right schema at the start of each request.

| Strengths | Weaknesses |
|---|---|
| No tenant_id filter to forget | Schema changes run once per tenant |
| Easy to dump or restore one tenant | Thousands of schemas strain the catalog |
| Allows small custom tables | Reports across tenants need unions |
| Clearer story for an auditor | All tenants still share one server |

### 4.1 Where It Starts to Hurt

PostgreSQL keeps metadata for every table and index. At 10,000 schemas with 200 tables each the system holds 2 million table entries. Planning and backup tools slow down and tools such as pg_dump take far longer. A common rule is to stay in the hundreds or low thousands of schemas per database.

Pooling needs care too. Setting the search path on a shared connection can leak across requests if the pool is in transaction mode. Set it inside each transaction. Apartment for Rails became a well known library for this model and its later history shows how operations grew harder as tenant counts rose.

---

## 5. Separate Databases

Each tenant gets its own database and the data is physically apart. Tenants may share a server or have their own.

| Strengths | Weaknesses |
|---|---|
| Strongest isolation | Highest cost per tenant |
| One tenant can be restored in minutes | Connections do not pool across databases |
| Per tenant encryption keys are simple | Schema changes multiply |
| Can sit in a chosen region | Monitoring must cover every database |
| A heavy tenant is easy to move | New tenants take longer to create |

### 5.1 The Connection Problem

A PostgreSQL connection belongs to one database. So a pool cannot share connections across 100 databases on one server. If each database keeps 5 idle connections then the server holds 500 connections doing nothing. Each one uses memory. Tools such as PgBouncer help a little and a shared pool model avoids the problem completely.

---

## 6. Comparing the Three

The table below compares the models on the points that usually decide the choice.

| Point | Shared Tables | Separate Schemas | Separate Databases |
|---|---|---|---|
| Isolation | Logical | Stronger logical | Physical |
| Tenants per server | Many thousands | Hundreds to thousands | Tens to hundreds |
| Cost per tenant | Lowest | Low | High |
| Schema change | Once | Once per tenant | Once per tenant |
| Restore one tenant | Hard | Fairly easy | Easy |
| Reports across tenants | Easy | Harder | Hardest |
| Noisy neighbour risk | High | High | Lower |
| Custom tables | Hard | Possible | Possible |

---

## 7. The Tenant Catalog

Once tenants can live in different places the app needs a map. A **tenant catalog** is a small and highly available store that records where each tenant lives.

| Field | Example | Purpose |
|---|---|---|
| Tenant id | 812 | Stable identifier |
| Plan | Standard | Decides limits and placement |
| Model | Shared tables | Tells the app how to query |
| Location | Cluster 3 | Which database to reach |
| Status | Active | Blocks access during a move |

Cache the catalog in every app server because each request needs it. Keep it small and protect it well. If the catalog fails then no tenant can be found. The **Tenant Identification and Context** topic explains how a request learns its tenant in the first place.

---

## 8. Combining the Models

The best answer is often all three at once. Small tenants share and large tenants pay for isolation. AWS calls this mixture a tiered or hybrid model.

![Three thousand companies pass through a tenant catalog that sends 2,960 small companies to shared tables and 38 mid size companies to separate schemas and 2 banks to separate databases](../images/tenancy-data-models/hybrid.png)

*A catalog places each tenant in the model that suits it*

### 8.1 Keeping Code Simple

Application code should not care where a tenant lives. A small connection layer reads the catalog and returns the right connection. Tables stay identical in all models so one set of queries works everywhere. Shared tables simply carry the tenant_id column and every model keeps it. That way a tenant can move between models without code changes.

### 8.2 Moving a Tenant

Tenants will outgrow their home. Keep the tenant_id column even in a dedicated database. Copy rows to the new place and keep them in sync with CDC. Pause writes for a moment and update the catalog and then resume. The **Tenant Provisioning and Migration** topic gives the full method.

---

## 9. Scaling Shared Tables

One server cannot hold every tenant forever. Sharding spreads shared tables across clusters and tenant_id is the natural shard key.

- **Shard by tenant:** all rows for one tenant live together so joins stay simple.
- **Use a catalog instead of plain hashing:** you can then place a huge tenant on its own shard.
- **Watch for whales:** one tenant with half the data breaks even shards.
- **Tools:** Citus for PostgreSQL and Vitess for MySQL both support tenant based sharding.

The **Tenant-Aware Caching and Sharding** topic goes further into these choices.

---

## 10. Choosing a Model

Work through these questions.

1. **How many tenants?** Tens of thousands point to shared tables.
2. **What do auditors require?** Physical separation needs its own database.
3. **How large is the biggest tenant?** A whale deserves its own home.
4. **How much can each tenant pay?** A ₹500 plan cannot fund a dedicated database.
5. **How often does the schema change?** Frequent changes favour shared tables.
6. **How often must you restore one tenant?** Frequent restores favour separation.

For a new product start with shared tables and RLS and a catalog from day one. Moving out is easier than moving in.

---

## 11. A Worked Example

Here is the Hisar company in numbers.

> 💡 **Dry Run**
> 
> - **Data:** 3,000 companies with about 40 staff and 12 payslips a year for 5 years make about 72 million payslip rows.
> - **Before:** 30 servers at ₹60,000 each cost ₹18 lakh a month.
> - **Schema change:** 3,000 databases at 13 seconds each is 39,000 seconds or about 10.8 hours.
> - **Connections:** 100 databases with 5 idle connections each hold 500 connections on every server.
> - **After:** 2,960 companies move to shared tables on 6 servers. Another 38 use separate schemas on 2 servers and the 2 banks keep 2 servers.
> - **New cost:** 10 servers at ₹60,000 is ₹6 lakh a month.
> - **New schema change:** about 4 minutes for shared tables and 38 schemas at 13 seconds is about 8 minutes. The total is about 13 minutes.
> - **Query speed:** a composite index on tenant_id and month finds one company's payslips in about 4 ms.
> - **Trade off:** restoring one company from shared tables takes about 40 minutes instead of 5.

| Measure | Separate Databases for All | Mixed Model |
|---|---|---|
| Monthly cost | ₹18 lakh | ₹6 lakh |
| Servers | 30 | 10 |
| Schema change | About 10.8 hours | About 13 minutes |
| Restore one small company | About 5 minutes | About 40 minutes |
| Bank audit | Passes | Passes |

---

## 12. Real World Examples

Public engineering writing shows a range of choices.

| Company | Model |
|---|---|
| Salesforce | Shared tables with an org id and heavy use of metadata |
| Notion | Shared Postgres split into many shards by workspace |
| Shopify | Shared tables with shop id and pods that group shops |
| Slack | Workspaces sharded and later moved to Vitess |
| Atlassian | Shared and dedicated options by product and plan |

---

## 13. Common Mistakes

These mistakes are costly to undo.

- **Relying on developers for filters:** one forgotten condition is a data breach.
- **Global unique keys in shared tables:** two tenants cannot both use invoice number 1001.
- **Setting tenant context on a pooled session:** the value leaks to another request.
- **Thousands of schemas without testing:** tooling slows down badly.
- **No plan to restore one tenant:** an accidental deletion becomes a crisis.
- **Business logic that depends on the model:** moving a tenant then needs code changes.
- **No tenant_id in dedicated databases:** moving back to a shared home gets harder.

---

## 14. Questions Interviewers Ask

Data model questions come up in every SaaS design. These answers cover the usual follow ups.

- **What are the main tenancy data models?** Shared tables and separate schemas and separate databases.
- **Which is cheapest?** Shared tables because many tenants fit on one server.
- **Which is safest?** Separate databases because data is physically apart.
- **How do you stop a missing filter?** Row level security or one shared data access layer.
- **What goes wrong with many schemas?** Catalog size and slow tools and repeated migrations.
- **Why index tenant_id first?** Almost every query filters on it.
- **What is a tenant catalog?** A small store that maps each tenant to its location.
- **How do you handle a very large tenant?** Give it a dedicated shard or its own database through the catalog.

> **Golden Rule**
> 
> Start shared and let the database enforce the tenant filter. Keep tenant_id on every row and a catalog in front so that any tenant can move when it needs to.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Shared tables | A tenant_id column in each table |
| Separate schemas | One schema per tenant in one database |
| Separate databases | Physical isolation |
| Cheapest | Shared tables |
| Safest | Separate databases |
| RLS | The database adds the tenant filter |
| Indexes | tenant_id comes first |
| Schema limit | Hundreds to low thousands |
| Connection trap | Pools do not cross databases |
| Catalog | Maps tenants to locations |
| Mixed model | Small tenants share and large ones pay |
| Shard key | tenant_id |
