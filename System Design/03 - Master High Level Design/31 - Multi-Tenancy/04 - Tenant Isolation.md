# Tenant Isolation

*Master High Level Design › Multi-Tenancy*

Source: https://algorithmxlr8.io/hld/tenant-isolation

A document software company in Bareilly stores tax papers for 5,000 chartered accountant firms. Files include PAN cards and bank statements and income tax returns for lakhs of clients. Every table has a firm_id column and developers were careful to filter on it.

One Thursday a junior developer added a report that listed documents by client name. The query checked the client name but missed the firm_id filter. Code review missed it too because the query looked normal. For six hours any firm that searched a common name such as Rajesh Kumar could see matching documents from other firms. A partner at one firm noticed a stranger's PAN card and called support.

The company had to tell 212 firms what had happened. Several left and a large client asked for an audit. When engineers looked closer they found more gaps. Redis cache keys used the document id with no firm in them. File links could be guessed. A search index query in another service also lacked a filter.

The team stopped relying on careful developers. They added a separate protection at every layer so that one mistake would no longer expose data. The next forgotten filter returned nothing because the database itself refused to show another firm's rows.

![Six layers of defence from verified identity to API ownership checks to row level security in the data layer then tenant keys and filters in cache and search then scoped file storage and finally sandboxed compute and private network routes](../images/tenant-isolation/overview.png)

*Each layer catches what the one before it missed*

This topic explains **tenant isolation**. You will learn the ways data can leak between tenants and the defences at each layer. You will also learn how to isolate compute and network and how to run customer code safely. Finally you will see how to test isolation and how to detect a leak quickly.

---

## 1. What Is Tenant Isolation?

Tenant isolation means one tenant can never read or change or affect another tenant's data and resources even when a bug occurs. In a shared system the walls are made of software. They must hold against careless code and against attackers who try on purpose.

It has three parts. **Data isolation** keeps records apart. **Compute isolation** keeps running code apart. **Performance isolation** stops one tenant from slowing others. The **Noisy Neighbor Problem** topic covers the third part.

> 💡 **Think of Bank Lockers**
> 
> A bank keeps hundreds of lockers in one strong room. Getting to your locker takes several checks. A guard checks your identity at the door. A register confirms your locker number. Then two keys are needed and the bank holds one of them.
> 
> If the guard makes a mistake your locker is still shut. No single failure opens it. Nobody relies on the guard being perfect every day.
> 
> **Good tenant isolation is built the same way. Several independent checks must all fail before anyone sees another tenant's data.**

---

## 2. How Data Leaks Between Tenants

Most leaks are not clever attacks. They are ordinary bugs in shared paths.

| Leak Path | How It Happens |
|---|---|
| Missing query filter | A new report forgets the tenant condition |
| Object id guessing | Changing an id in the URL opens another tenant's record |
| Cache keys | Two tenants share a key so one gets the other's data |
| Search indexes | A query runs without a tenant filter |
| File links | Predictable paths or public buckets |
| Connection reuse | Tenant settings stay on a pooled connection |
| Exports and logs | A bulk report or error log contains mixed data |
| AI features | A shared embedding index returns another tenant's text |

Object id guessing is known as **Insecure Direct Object Reference** or IDOR. Random ids make guessing harder but they do not fix the problem. Only a real ownership check does. The **Common Web Attacks** topic discusses related risks.

---

## 3. Defence in Depth

No single check is enough because each one can be forgotten or broken. The goal is that a leak needs several independent failures at once.

| Layer | What It Enforces | Who Could Forget It |
|---|---|---|
| Identity | The request has a verified tenant | A new route that skips middleware |
| API | This object belongs to this tenant | A developer in a hurry |
| Data | Rows are filtered by the database | A wrong role with bypass rights |
| Cache and search | Keys and queries include the tenant | A new cache call |
| Storage | Paths and credentials are limited | A broad IAM policy |
| Compute and network | Workloads cannot reach each other | A flat network |

The **Tenant Identification and Context** topic covers the first layer. The sections below go through the others.

### 3.1 How Much Isolation to Offer

Stronger walls cost more so match them to the risk and the plan. The table shows a common approach.

| Plan | Data | Compute | Network |
|---|---|---|---|
| Standard | Shared tables with RLS | Shared pods | Shared network with policies |
| Business | Separate schema | Shared pods with quotas | Shared network with policies |
| Enterprise | Separate database and own keys | Dedicated nodes | Private endpoint |

The floor must stay high for everyone. A small customer's tax papers deserve the same protection against a leak as a large customer's. Paying more should buy stronger guarantees and easier audits and never basic safety.

---

## 4. Isolating Data in the Database

Shared tables are the most common place for a leak. Make the safe path the default one.

### 4.1 Let the Database Enforce It

With row level security a query that forgets the filter still returns only the current tenant's rows.

![A user of firm A asks for document 7781 of firm B and the API handler forgot the ownership check so it selects the document as firm A but row level security adds the filter for firm A and the database returns no rows so the user sees 404 Not Found](../images/tenant-isolation/attempt.png)

*The database stops a leak even when the API check is missing*

Notice the 404 reply. A 403 would confirm that the document exists. Saying not found gives an attacker nothing.

### 4.2 Make the App Layer Hard to Misuse

- **One data access layer:** repositories add the tenant automatically and raw queries need a review.
- **Tenant scoped lookups:** a method takes tenant and id together so that fetching by id alone is impossible.
- **Lint rules:** CI fails if a query on a tenant table has no tenant condition.
- **Least privilege roles:** the app connects with a role that cannot bypass security policies.
- **Separate admin role:** cross tenant jobs use a different and audited login.

The **Tenancy Data Models** topic explains how separate schemas and separate databases add stronger walls for customers who pay for them.

### 4.3 Reports and Analytics

Data warehouses often copy tables from production and leave the protections behind. A shared dashboard or a badly joined report can then mix tenants. Keep the tenant column in the warehouse and apply row filters there too. Customer facing reports should run through the same tenant checks as any other API.

---

## 5. Cache and Search and Files

Teams protect the main database and forget every other place data lives.

### 5.1 Cache

Put the tenant first in every cache key such as t812:doc:7781. A shared helper should build keys so that nobody writes them by hand. A forgotten prefix is a silent leak because the wrong data looks perfectly valid. The **Tenant-Aware Caching and Sharding** topic goes deeper.

### 5.2 Search

Elasticsearch and OpenSearch need extra setup for row level rules. Use a filtered alias per tenant or a required filter added by one shared query builder. For large tenants use a separate index. Vector databases need the same care since an AI search over a shared index can quote another tenant's documents.

### 5.3 File Storage

Keep each tenant's files under a prefix such as firms/812/. Keep buckets private and hand out short lived signed URLs after an ownership check. The **Signed URLs and Signed Cookies** topic explains how those work.

### 5.4 Tenant Scoped Credentials

A strong pattern on AWS is to give each request temporary credentials limited to one tenant. A service calls STS with a session policy that allows only the prefix firms/812/. Even a bug that builds the wrong path is refused by IAM. AWS documents this as dynamic policy generation for SaaS. The same idea can apply to DynamoDB keys through IAM conditions.

---

## 6. Isolating Compute

If all code is your own then shared processes are normally fine. The picture changes when customers can run code such as plugins and formulas and scripts.

![A spectrum from shared process for trusted code only to V8 isolate or Wasm which is light and fast to containers with a shared kernel to Firecracker microVMs and finally dedicated hosts which are strongest and costliest](../images/tenant-isolation/compute.png)

*Stronger compute isolation costs more*

| Option | Isolation | Start Time | Used By |
|---|---|---|---|
| V8 isolate | Language runtime | Under 5 ms | Cloudflare Workers |
| WebAssembly | Sandboxed runtime | Milliseconds | Fastly Compute and Shopify Functions |
| Container | Linux namespaces with a shared kernel | Seconds | Most Kubernetes workloads |
| gVisor | A user space kernel in front of the host | Seconds | Google Cloud Run |
| MicroVM | A small virtual machine | About 125 ms | AWS Lambda through Firecracker |
| Dedicated host | Separate hardware | Minutes | Regulated customers |

Plain containers are not a strong wall for untrusted code because all of them share one kernel. A kernel bug can break out. That is why AWS built Firecracker for Lambda. Add CPU and memory limits and block access to cloud metadata addresses.

---

## 7. Isolating the Network

Network rules limit the damage if a workload is taken over.

- **Kubernetes network policies:** pods for one tenant cannot reach pods of another.
- **Separate namespaces or clusters:** for premium tenants that pay for stronger walls.
- **Private endpoints:** enterprise tenants connect through PrivateLink or a VPN.
- **Service identity:** mTLS shows which service is calling.
- **Egress control:** customer code should reach only approved addresses.

The **Zero Trust Architecture** topic explains why being inside the network should earn no trust by itself.

---

## 8. Testing Isolation

Isolation fails silently. Nothing crashes when one tenant reads another's data so you must test for it on purpose.

1. **Cross tenant tests:** create two tenants and call every endpoint as A with B's object ids. Each call must fail.
2. **Generate tests from the API schema:** a new endpoint is then covered without anyone remembering.
3. **Policy tests:** confirm every tenant table has row level security turned on.
4. **Fail closed tests:** a request with no tenant context must return nothing.
5. **Penetration tests:** outside experts try to cross the walls every year.

Add these to CI so that a new route without a check fails the build. The **Microservices Testing** topic describes where such checks fit in a pipeline.

### 8.1 Detecting a Leak in Production

- **Compare tenants at the edge:** log an alert if a response holds a tenant id that differs from the request.
- **Canary tenants:** a fake tenant holds marked records and any access by anyone else raises an alarm.
- **Audit logs:** record who read which sensitive object. The **Audit Logging** topic gives the details.
- **Prepare a response:** know how to find affected tenants and notify them. India's DPDP Act and CERT-In rules set reporting duties.

---

## 9. A Worked Example

Here is the Bareilly company after its rebuild.

> 💡 **Dry Run**
> 
> - **Scale:** 5,000 firms and about 40 million documents and 600 API endpoints.
> - **The incident:** one missing filter exposed documents for 6 hours and touched 212 firms.
> - **First audit:** a generated cross tenant test suite found 11 endpoints with missing ownership checks.
> - **Row level security:** added to 84 tables. Typical query cost rose by about 3 percent.
> - **Cache:** a key helper replaced 140 hand written keys.
> - **Files:** signed URLs last 5 minutes and each is issued only after an ownership check.
> - **Test cost:** 600 endpoints with 2 tenants run in about 4 minutes in CI.
> - **Next mistake:** three months later a new endpoint forgot the check. CI failed it and even if it had shipped RLS would have returned no rows.
> - **Canary:** 5 fake firms hold marked PAN numbers and no alert has fired since launch.

| Measure | Careful Developers | Layered Isolation |
|---|---|---|
| Checks between a bug and a leak | One | Several |
| Endpoints with missing checks | 11 unknown | 0 and tested in CI |
| Cache keys with a tenant | Some | All through one helper |
| File access | Guessable paths | Signed URLs |
| Query overhead | None | About 3 percent |

---

## 10. Real World Examples

Public cases show what is at stake and how leaders respond.

| Case | Lesson |
|---|---|
| AWS Lambda | Firecracker gives each tenant's function a microVM |
| Cloudflare Workers | V8 isolates run thousands of tenants in one process with heavy hardening |
| Azure Cosmos DB ChaosDB in 2021 | A flaw in a notebook feature let researchers reach other customers' keys |
| Supabase | Row level security is the main tool for securing data in apps |
| Salesforce | Every row carries an org id and the platform adds the filter itself |

---

## 11. Common Mistakes

These mistakes appear again and again in incident reports.

- **Relying on one check:** one forgotten line becomes a breach.
- **Random ids as security:** they hide objects and do not protect them.
- **App role that bypasses RLS:** the policies never apply.
- **Cache keys without a tenant:** one tenant sees another's data.
- **Containers for untrusted code:** a shared kernel is a thin wall.
- **Broad cloud credentials:** a single service can read every tenant's files.
- **Testing only happy paths:** nobody checks that A cannot reach B.
- **Skipping logs and exports:** a support report mixes tenants.

---

## 12. Questions Interviewers Ask

Isolation questions come up in every SaaS security discussion. These answers cover the usual follow ups.

- **What is tenant isolation?** One tenant cannot read or change or affect another tenant's resources.
- **What are its types?** Data and compute and performance isolation.
- **What is IDOR?** Changing an object id to reach data with no ownership check.
- **Why use row level security if the app filters already?** It still protects data when one query forgets.
- **Should you return 403 or 404 for another tenant's object?** Usually 404 so existence stays hidden.
- **Are containers enough for customer code?** Usually no because they share a kernel. Use microVMs or isolates.
- **How do you test isolation?** Call every endpoint as one tenant with another tenant's ids.
- **How do you detect a leak?** Canary tenants and response checks and audit logs.

> **Golden Rule**
> 
> Assume every developer will forget a filter one day. Build the walls so that one mistake finds another wall behind it.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | No tenant can touch another's resources |
| Types | Data and compute and performance |
| Approach | Defence in depth |
| IDOR | Guessable object with no ownership check |
| Database | Row level security with a limited role |
| Cache | Tenant first in every key |
| Search | Required filter or separate index |
| Files | Prefixes and signed URLs |
| Cloud access | Tenant scoped temporary credentials |
| Untrusted code | MicroVM or isolate |
| Reply | 404 hides existence |
| Testing | Generated cross tenant tests in CI |
