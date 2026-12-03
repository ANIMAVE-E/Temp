# Single-Tenant vs Multi-Tenant

*Master High Level Design › Multi-Tenancy*

Source: https://algorithmxlr8.io/hld/single-tenant-vs-multi-tenant

A school software company in Tirupati sells attendance and fees and exam software to 400 schools across Andhra Pradesh. It started by giving every school its own server and its own database. That felt safe and simple. A school's data sat in its own box and a bad day for one school could not touch another.

Then the numbers caught up. Each stack cost about ₹2,500 a month and most schools paid only ₹3,000. A fix had to be rolled out to 400 servers one at a time and it took three weeks of evenings. Some schools stayed on old versions for months. Support staff had to remember which school ran which version. Setting up a new school took two days by hand.

The team rebuilt the product so that all schools share one set of app servers and one database. Every row now carries a school id. Cost per school fell to about ₹300 and a release takes 20 minutes. It also brought new risk. In the first month a missing filter briefly showed one school's fee list to another. So the team added strict checks and later gave its two largest customers a separate stack.

![Schools A and B each have their own app and database in the single tenant model while schools C and D and E share one app and database with a tenant id on every row in the multi tenant model](../images/single-tenant-vs-multi-tenant/overview.png)

*Separate stacks compared with one shared stack*

This topic explains **single tenancy and multi tenancy**. You will learn what each model means and what it costs. You will also learn the spectrum between them and how to offer different tiers to different customers. Finally you will see how to choose and how to move from one model to the other.

---

## 1. What Is a Tenant?

A **tenant** is a customer organisation that uses your software with its own users and its own data. A school and a company and a hospital are all tenants. A tenant may have thousands of users but it counts as one tenant.

In a **single tenant** system each tenant gets a separate copy of the application and database. In a **multi tenant** system many tenants share one running application and often one database while the software keeps their data apart.

> 💡 **Think of Houses and an Apartment Building**
> 
> Single tenancy is like owning an independent house. You have your own walls and water tank and generator. Nobody can disturb you. You also pay for all of it and repairs are your own problem.
> 
> Multi tenancy is like a flat in a large apartment building. Families share the lift and the water tank and the security guard. Each family pays far less. The building can be repaired once for everyone. Good walls and locks matter a lot and a noisy neighbour can spoil your evening.
> 
> **Most software companies are builders who must decide between selling houses and selling flats.**

---

## 2. Single Tenant in Detail

Every customer has an isolated stack. It may run in your cloud account or the customer's own.

| Strengths | Weaknesses |
|---|---|
| Strong isolation of data and performance | High cost per customer |
| A failure stays with one customer | Every release must reach every stack |
| Easy to customise for one client | Versions drift apart |
| Simple compliance story | Slow onboarding |
| Each stack can sit in a chosen region | Idle capacity at most small customers |

This model suits a few large customers who pay well and have strict rules such as banks or government departments. It rarely suits thousands of small customers.

### 2.1 Where a Dedicated Stack Can Run

| Option | Who Operates It | Typical Buyer |
|---|---|---|
| Vendor cloud account | The vendor | Most dedicated customers |
| Customer cloud account | The vendor or the customer | Firms that must hold their own data |
| Customer data centre | The customer | Government and defence |

Each step away from your own account makes upgrades and support harder. A stack inside a customer's data centre may need approval for every release. So charge for that effort and automate as much as you can.

---

## 3. Multi Tenant in Detail

All customers share one system. A **tenant id** attached to each request and each row tells the software whose data it is handling.

| Strengths | Weaknesses |
|---|---|
| Low cost per customer | A code bug can expose data across tenants |
| One version for everyone | A bad release affects everyone |
| Onboarding in minutes | One heavy tenant can slow others |
| Capacity is shared across time zones and peaks | Custom features are harder |
| Central monitoring and support | Per tenant backup and restore is harder |

Most modern SaaS products use this model because it allows low prices and a free tier. The challenge moves from operations into software design. The later topics in this section handle each weakness one by one such as **Tenant Isolation** and the **Noisy Neighbor Problem**.

### 3.1 What Changes for Engineers

Tenancy touches every part of the code once data is shared.

- **Queries:** each one must be limited to the current tenant.
- **Cache keys:** each key needs a tenant prefix.
- **Background jobs:** each job must carry its tenant with it.
- **Logs and metrics:** each line needs a tenant label for support.
- **Backups:** restoring one tenant from a shared backup needs special tooling.

---

## 4. Comparing the Two

The table below compares both models on the points that matter most.

| Point | Single Tenant | Multi Tenant |
|---|---|---|
| Cost per tenant | High | Low |
| Data isolation | Physical | Logical unless designed otherwise |
| Blast radius of a failure | One tenant | Possibly all tenants |
| Release effort | Once per tenant | Once for all |
| Version control | Many versions live | One version |
| Onboarding | Hours or days | Seconds to minutes |
| Customisation | Deep | Through configuration |
| Scaling | Per tenant | Shared pool |
| Compliance audits | Simple | Needs more evidence |

---

## 5. Why Sharing Is Cheaper

Small tenants use their servers lightly. A school uses the system mostly for a few hours in the morning. A dedicated stack sits idle the rest of the time and still costs the same. Shared systems add up all that spare capacity.

![Bars show multi tenant monthly cost per school falling from 2,000 rupees at 10 schools to 700 at 50 and 450 at 100 and 300 at 400 and 220 at 1,000 while a red line shows single tenant cost flat at 2,500 rupees](../images/single-tenant-vs-multi-tenant/cost.png)

*Shared cost per tenant falls with scale while dedicated cost stays flat*

With only 10 tenants the saving is small because the shared system has a base cost. Beyond about 50 tenants sharing wins clearly. Peaks also rarely line up across all tenants so the combined load is much smoother than any single tenant's load. Statisticians call this the effect of pooling.

The bigger saving is often human. One release and one monitoring dashboard need far less engineering time than 400 separate stacks.

---

## 6. A Spectrum and Not a Switch

Real systems sit somewhere between the two extremes. AWS uses the words silo and pool and bridge for these options.

| Model | What Is Shared | Example |
|---|---|---|
| Silo | Nothing | One full stack per tenant |
| Bridge | Some layers | Shared app servers with one database per tenant |
| Pool | Everything | Shared app and shared tables |

You can also choose per layer. Web servers are usually easy to share because they hold no tenant data. Databases need more thought. The **Tenancy Data Models** topic compares a shared table with a schema per tenant and a database per tenant.

---

## 7. Offering Tiers

You do not have to pick one model for all customers. Many products place tenants by plan. Small customers share and big customers pay for more isolation.

![A tenant router sends basic and standard plans to a shared pool of 380 schools and premium plans to a shared app with own database for 18 schools and enterprise plans to a dedicated stack for 2 university groups](../images/single-tenant-vs-multi-tenant/tiers.png)

*A router places each tenant in the right tier*

| Tier | Placement | Price Reason |
|---|---|---|
| Basic and Standard | Shared pool | Lowest cost to serve |
| Premium | Shared app and own database | Stronger isolation and own backups |
| Enterprise | Dedicated stack | Compliance and custom regions |

### 7.1 Keeping One Codebase

The danger of tiers is drifting into separate products. Keep one codebase and one release. The same build runs in the pool and in dedicated stacks with only configuration changing. Salesforce and others have long argued that this single version is what makes the SaaS model work.

### 7.2 Moving Between Tiers

Tenants grow. A small school group may start in the pool and later need its own database. If every row is clearly marked with its tenant then the data can be copied to a new home and the router can be pointed at it. Make this a routine and tested operation so that upgrading a customer is a sales win and not an engineering project.

---

## 8. Customising Without Forking

Customers always ask for changes. Forking the code for one customer is how a multi tenant product turns into many single tenant products.

- **Settings:** each tenant stores its own limits and rules and options.
- **Feature flags:** turn features on per plan or per tenant.
- **Custom fields:** let tenants add fields without schema changes.
- **Branding:** logos and colours and custom domains.
- **Webhooks and APIs:** customers build their own logic outside your code.
- **Plugins:** the **Plugin Architecture** topic explains safe extension points.

Say no to anything that needs a code branch for one customer. It may win one deal and slow every release after it.

---

## 9. Choosing a Model

Ask these questions in order.

1. **How many customers and how large?** Thousands of small customers point to multi tenancy.
2. **Are there strict data rules?** Banks and government often need separation.
3. **What can customers pay?** Dedicated stacks must be priced to cover their cost.
4. **How similar are their needs?** Very different needs push toward isolation.
5. **Can your team run many stacks?** Without strong automation single tenancy will not scale.

| Situation | Sensible Choice |
|---|---|
| Consumer or SMB SaaS | Pool |
| B2B with a few large clients | Bridge or silo |
| Mixed customer sizes | Tiers on one codebase |
| Regulated data with audits | Silo for those tenants |
| Early stage startup | Pool with a tenant id from day one |

---

## 10. Moving From Single to Multi

Many products begin as single tenant and must change later. Retrofitting a tenant id is painful so plan it step by step.

1. Put a tenant id column on every table and fill it in.
2. Pass tenant context through every request and background job.
3. Enforce the filter in one central place such as row level security.
4. Make configuration per tenant instead of per deployment.
5. Move a few small tenants into the shared stack and watch closely.
6. Move the rest in batches and retire old stacks.

The **Tenant Provisioning and Migration** topic covers how to move tenants safely. If you are building something new add a tenant id to every table on day one. It costs almost nothing early and a great deal later.

---

## 11. A Worked Example

Here is the Tirupati company in numbers.

> 💡 **Dry Run**
> 
> - **Before:** 400 schools at ₹2,500 of infrastructure each is ₹10 lakh a month.
> - **Revenue:** 400 schools at ₹3,000 is ₹12 lakh a month so only ₹2 lakh is left before salaries.
> - **Release effort:** 400 stacks at about 10 minutes each is about 66 hours or three weeks of evenings.
> - **After:** one shared stack costs about ₹1.2 lakh a month which is ₹300 per school.
> - **New margin:** ₹12 lakh minus ₹1.2 lakh leaves ₹10.8 lakh a month before salaries.
> - **Release effort now:** one rollout in about 20 minutes with a canary on 10 schools.
> - **Onboarding:** a new school signs up in 5 minutes.
> - **Tiers:** 380 schools share everything and 18 pay more for their own database and 2 university groups have dedicated stacks at ₹2 lakh each per month.
> - **New risk:** a missing filter can expose data so row level security and tests guard every query.

| Measure | Single Tenant Everywhere | Multi Tenant With Tiers |
|---|---|---|
| Infrastructure per school | ₹2,500 | About ₹300 in the pool |
| Release time | Three weeks | About 20 minutes |
| Onboarding | Two days | 5 minutes |
| Versions in production | Many | One |
| Blast radius | One school | Needs careful design |

---

## 12. Real World Examples

These companies show the range of options.

| Company | Approach |
|---|---|
| Salesforce | A well known metadata driven multi tenant platform |
| Shopify | Merchants share pods that each hold many shops |
| Zoho | Business apps offered as multi tenant SaaS |
| GitLab | Offers shared SaaS and a dedicated single tenant option and self managed installs |
| Slack | Workspaces share infrastructure with enterprise options for key management |

---

## 13. Common Mistakes

These mistakes come up again and again in SaaS products.

- **No tenant id from the start:** adding it later touches every query.
- **Forks for big customers:** one codebase becomes many.
- **Relying on developers to add filters:** one forgotten condition leaks data.
- **Pricing that ignores cost:** a dedicated stack sold at the shared price loses money.
- **Treating all tenants the same:** one huge tenant needs limits or a separate place.
- **Global releases with no canary:** a bad build reaches every customer at once.
- **Choosing silo for comfort:** operating hundreds of stacks without automation fails.

---

## 14. Questions Interviewers Ask

Tenancy questions come up in any SaaS design. These answers cover the usual follow ups.

- **What is a tenant?** A customer organisation with its own users and data.
- **What is the main difference between the models?** Separate stacks for each tenant or one shared system.
- **Why choose multi tenancy?** Lower cost and one version and fast onboarding.
- **What is the biggest risk?** Data leaking between tenants through a software bug.
- **What do silo and pool and bridge mean?** Nothing shared and everything shared and some layers shared.
- **Can you mix models?** Yes through tiers on one codebase.
- **How do you serve a client who needs customisation?** Configuration and flags and APIs and not code forks.
- **How do you limit the blast radius in a pool?** Canary releases and cells and strong tenant isolation.

> **Golden Rule**
> 
> Share everything you safely can and isolate only what customers will pay for or the law requires. Keep one codebase whatever you choose.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Tenant | A customer organisation |
| Single tenant | One stack per customer |
| Multi tenant | One shared system with a tenant id |
| Silo | Nothing is shared |
| Pool | Everything is shared |
| Bridge | Some layers are shared |
| Cost | Shared cost per tenant falls with scale |
| Risk | Cross tenant data leaks |
| Tiers | Small tenants share and big ones pay for isolation |
| Customisation | Settings and flags and never forks |
| Rule | Tenant id on every table from day one |
| Examples | Salesforce and Shopify and Zoho |
