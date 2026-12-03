# Tenant Provisioning and Migration

*Master High Level Design › Multi-Tenancy*

Source: https://algorithmxlr8.io/hld/tenant-provisioning-and-migration

An attendance and payroll company in Tumakuru serves 1,200 garment factories across Karnataka. For years an engineer set up each new customer by hand. The engineer created a database and added a subdomain and loaded the holiday calendar and typed in the first admin user. A new customer waited about two days.

At a textile trade fair in Bengaluru the sales team collected 300 leads in three days. Most wanted to try the product on the spot. Engineers worked through the weekend and still reached only 80 of them in the first week. Many of the rest never came back. Some setups also failed halfway. One factory had a database but no subdomain and another had a login that pointed at nothing. Nobody knew which tenants were complete.

Upgrades were no better. A schema change ran on all 1,200 databases on one Sunday night. If it failed at number 700 the team had two versions live and no clear record of which tenant had which.

The team built a **control plane**. A signup now starts a workflow that creates everything in about 8 seconds and every step can be safely retried. The system records the status of each tenant and its schema version. Changes roll out in waves starting with staff accounts. A small factory can sign up from a phone at a trade fair and be taking attendance before lunch.

![Six steps from creating the tenant in provisioning status to choosing a shard then creating the data key and first admin then loading sample data and plan limits then adding the subdomain and finally marking it active and sending the welcome](../images/tenant-provisioning-and-migration/overview.png)

*One automated workflow creates a complete tenant*

This topic explains **tenant provisioning and migration**. You will learn what must exist before a tenant can start and how to build a workflow that survives failure. You will also learn the tenant lifecycle and how a control plane helps. Finally you will see how to roll out schema changes across many tenants and how to move a tenant between tiers or import its data from elsewhere.

---

## 1. What Is Tenant Provisioning?

**Provisioning** is the work of creating everything a new tenant needs before it can use the product. **Migration** is the work of changing or moving a tenant later on. Both are operations that happen again and again so both must be automated.

A SaaS system has two halves. The **application plane** is the product that customers use. The **control plane** manages tenants themselves through signup and plans and billing and placement and health. Provisioning lives in the control plane.

> 💡 **Think of Giving a New Flat to a Family**
> 
> When a family moves into a large housing society the office follows a checklist. It records the family and assigns a flat and issues keys and adds a name to the gate register and starts the water and electricity connections.
> 
> If the electricity step fails the family should not get keys to a dark flat. The office knows exactly which steps are done. Later the family may shift to a larger flat and a well run office has a process for that as well.
> 
> **Provisioning is the move in checklist and migration is shifting to another flat. A good society office is the control plane.**

---

## 2. What a New Tenant Needs

Write down every item. Anything left out will be done by hand and forgotten.

| Item | Example | Depends on Model |
|---|---|---|
| Tenant record | Row in the catalog with plan and status | All models |
| Data location | Shard or schema or database | Differs by model |
| Encryption key | A wrapped data key | All models |
| Identity | First admin and login settings | All models |
| Address | Subdomain and certificate | All models |
| Defaults | Roles and templates and holiday calendar | All models |
| Billing | Customer in the billing system | All models |
| Infrastructure | Servers and network for dedicated tenants | Silo only |
| Monitoring | Dashboards and alerts | Silo only |

The model decides the speed. In a shared pool the job is mostly inserting rows and takes seconds. A dedicated stack may need Terraform to build new resources and takes many minutes. The **Tenancy Data Models** topic compares those models.

---

## 3. Designing the Workflow

Provisioning talks to many systems and any of them can fail. A simple script that runs steps in order is not enough.

### 3.1 Make Every Step Idempotent

A step may run twice after a retry. Running it again must be harmless. Create the subdomain only if it is missing. Use the tenant id as an idempotency key with the billing system. The **Idempotency** topic explains the method.

### 3.2 Record Progress

Save each step's result in a durable store. If the worker crashes at step 4 the next worker continues from step 4. Engines such as Temporal and AWS Step Functions handle this for you. A plain table of steps with a worker also works well for simple cases.

### 3.3 Handle Failure Clearly

| Failure | Response |
|---|---|
| Short network error | Retry with backoff |
| Subdomain already taken | Stop and ask the user for another name |
| Billing system down | Finish the rest and retry billing later |
| Repeated failure | Mark the tenant failed and alert a person |
| Abandoned half setup | Compensate by removing what was created |

This is a saga as described in the **Database per Service** topic. A tenant in provisioning status must not accept logins. Marking it active is always the last step.

### 3.4 Reply Fast and Finish Later

For a pool tenant the workflow can finish while the user waits. For slower models accept the request and show progress. Send an email when it is ready. A **warm pool** of stacks that are already built can turn a 14 minute wait into about 30 seconds because a new customer simply takes the next ready stack.

### 3.5 Create Expensive Things Later

Many signups never become real customers. Creating costly resources for each trial wastes money. Use **lazy provisioning** and build the expensive parts on first use. A search index can wait until the tenant uploads a document. Keep the steps that everyone needs and defer the rest.

### 3.6 Protecting the Signup Flow

Automation also helps abusers. A script can create thousands of trial tenants that send spam or run up your costs. Verify the email or phone first. Add a rate limit by IP address and a CAPTCHA. Give new tenants low limits until they pay or until a review passes. Removing stale trials on a schedule keeps the system tidy.

---

## 4. The Tenant Lifecycle

A tenant is more than a signup. It moves through states and each state decides what is allowed.

![States flow from provisioning to trial to active to suspended to offboarding to deleted and a suspended tenant returns to active when payment is received](../images/tenant-provisioning-and-migration/lifecycle.png)

*A tenant moves through clear states*

| State | What Is Allowed | What Triggers It |
|---|---|---|
| Provisioning | Nothing yet | Signup |
| Trial | Full use with limits | Setup finished |
| Active | Normal use | First payment |
| Suspended | Read only or blocked | Unpaid bills or abuse |
| Offboarding | Export only | Cancellation |
| Deleted | Nothing and data removed | Retention period ends |

Keep the status in the tenant catalog so that every request can check it. Never delete a suspended tenant quickly because a failed card should not destroy a customer's data. The **Tenant Data Export and Deletion** topic covers the final stages.

---

## 5. Dedicated Tenants as Code

Dedicated stacks must come from the same templates every time. A hand built stack drifts away and becomes a special case that nobody understands.

- **Use infrastructure as code:** one Terraform module with tenant values as inputs.
- **Keep state per tenant:** a failed change affects only one stack.
- **Run from a pipeline:** the control plane starts the job and records the result.
- **Check for drift:** compare real resources against the code on a schedule.
- **Use the same build:** dedicated stacks run the same version as the pool.

---

## 6. Rolling Out Schema Changes

With shared tables a schema change runs once. With separate schemas or databases it runs once per tenant so it needs a plan.

![A timeline where a canary of 5 staff tenants runs first for 30 minutes then wave 1 with 1 percent of tenants then wave 2 with 10 percent and finally wave 3 with all other tenants](../images/tenant-provisioning-and-migration/waves.png)

*A schema change reaches tenants in waves*

1. **Make the change backward compatible:** app version N and N+1 must both work with the old and new schema during the rollout.
2. **Track a schema version per tenant:** the catalog always shows who has what.
3. **Start with staff tenants:** then move to small waves.
4. **Run jobs in limited parallel:** perhaps 10 at a time so that the database stays healthy.
5. **Stop on errors:** a failed wave halts the rollout and the rest stay safe.
6. **Retry failed tenants:** each step can be repeated because the job is idempotent.

The expand and contract method from the **Database Migrations** topic is what makes this safe. The old and new versions live side by side for as long as the rollout takes.

---

## 7. Moving Tenants

Tenants move for many reasons.

| Move | Reason | Main Concern |
|---|---|---|
| Between shards | Rebalancing load | Short write pause |
| Pool to dedicated | Plan upgrade or compliance | Data copy and new routing |
| Dedicated to pool | Cost cutting or plan downgrade | Id collisions in shared tables |
| Between regions | Data residency rules | Latency during the move |
| Old version to new | Platform replacement | Mapping old data to new models |

The core method never changes. Copy the data and stream changes and pause briefly and update the catalog and keep the old copy for some days. Set the tenant to a moving status so that heavy jobs wait. The **Tenant-Aware Caching and Sharding** topic walks through one move in detail.

### 7.1 Testing a Move

- Compare row counts and checksums for each table.
- Run a practice move on a copy of the data.
- Prepare a way back and test that too.
- Tell the customer the time window for large moves.

---

## 8. Importing Customer Data

New customers usually arrive with history in spreadsheets or a rival product. Import is a common form of migration and often decides whether a customer stays.

1. **Upload and validate:** check every row and show clear errors.
2. **Dry run:** show what would be created before anything is saved.
3. **Run in the background:** use a queue with a tenant limit so that the **Noisy Neighbor Problem** does not appear.
4. **Make it repeatable:** running a file twice must not create duplicates.
5. **Offer a rollback:** mark imported rows with a batch id so they can be removed.

---

## 9. A Worked Example

Here is the Tumakuru system in numbers.

> 💡 **Dry Run**
> 
> - **Before:** about 2 days of waiting per tenant and about 4 hours of engineer time.
> - **Trade fair:** 300 leads at 4 hours each is 1,200 engineer hours which is about 7 months for one person.
> - **New pool signup:** 6 steps with sample data taking about 3 seconds finish in about 8 seconds.
> - **Dedicated stack:** Terraform takes about 14 minutes. A warm pool of 5 stacks cuts that to about 30 seconds.
> - **Failures:** about 1 in 200 signups hits a short error and retries succeed without help.
> - **Schema change:** 40 separate schemas at about 20 seconds each and 10 at a time finish in about 80 seconds.
> - **Bad change caught:** a slow index shows up on the 5 staff tenants and the rollout stops there.
> - **Import:** 12 years of attendance for 800 workers is about 28 lakh rows and finishes in about 20 minutes in the background.
> - **Cost:** about 3 engineer months to build the control plane.

| Measure | By Hand | Control Plane |
|---|---|---|
| Time to a working account | About 2 days | About 8 seconds |
| Half built tenants | Unknown | Visible and retried |
| Schema version per tenant | Not recorded | Shown in the catalog |
| Bad schema change | Reaches everyone | Stops at the canary |
| Trade fair leads served | 80 in a week | All 300 at once |

---

## 10. Real World Examples

Several companies have shared their approach.

| Company or Tool | Approach |
|---|---|
| AWS SaaS Builder Toolkit | Separates control plane and application plane |
| Shopify | Ghostferry moves shops between databases with little downtime |
| Salesforce | Moves orgs between instances in planned windows |
| Temporal | Workflow engine used for long running provisioning |
| Terraform | Common tool for building dedicated tenant stacks |

---

## 11. Common Mistakes

These mistakes cost hours of support time.

- **Manual steps left in the flow:** a person becomes the bottleneck.
- **Scripts with no retry safety:** a rerun creates duplicates.
- **Marking active too early:** users land in a half built account.
- **No record of schema versions:** nobody knows who has what.
- **Changing all tenants at once:** a bad migration hits everyone.
- **Hand built dedicated stacks:** each one drifts apart.
- **Deleting suspended tenants quickly:** a late payment finds no data.
- **Imports without limits:** one upload slows the whole platform.

---

## 12. Questions Interviewers Ask

These questions test whether you have run a real SaaS system.

- **What is a control plane in SaaS?** The system that manages tenants through signup and plans and placement.
- **What does provisioning create?** A tenant record and data location and keys and an admin and a subdomain.
- **How do you survive a failed step?** Durable progress and idempotent steps and compensation.
- **How do you speed up dedicated tenants?** A warm pool of stacks that are already built.
- **What states does a tenant pass through?** Provisioning and trial and active and suspended and offboarding and deleted.
- **How do you change the schema for 5,000 tenants?** Backward compatible changes rolled out in waves with versions tracked per tenant.
- **How do you move a tenant to a dedicated stack?** Copy and stream changes and pause briefly and update the catalog.
- **What makes an import safe?** Validation and a dry run and background jobs and a rollback.

> **Golden Rule**
> 
> Treat a tenant as something your software creates and moves and retires on its own. If a person must touch it each time then the system cannot grow.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Provisioning | Create all a tenant needs |
| Control plane | Manages tenants and not product features |
| Workflow | Durable and idempotent and retried |
| Active | Always the last step |
| Warm pool | Ready stacks for instant setup |
| Lifecycle | Trial and active and suspended and deleted |
| Dedicated stacks | Same Terraform module for all |
| Schema rollout | Waves with version tracking |
| Compatibility | Old and new app work together |
| Tenant move | Copy then stream then brief pause |
| Imports | Validate and dry run and queue |
| Rule | No manual steps |
