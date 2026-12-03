# Tenant Identification and Context

*Master High Level Design › Multi-Tenancy*

Source: https://algorithmxlr8.io/hld/tenant-identification-and-context

A restaurant software company in Kollam serves 900 restaurants across Kerala. Each restaurant has its own address such as spice.dineflow.in where staff take orders and see daily sales. One shared set of app servers handles all of them.

The app read the subdomain from each request and stored the restaurant id in a thread local variable. Every query used that value. It worked for a year. One Friday a manager at a Kochi restaurant saw sales figures from a restaurant in Kannur.

The cause was small. App servers reuse threads across requests. When a request threw an exception the cleanup step was skipped and the old restaurant id stayed on that thread. The next request on the same thread started with the wrong id if its own lookup also failed. About 40 requests a day ran as the wrong tenant. A second problem appeared the same week. Nightly billing jobs ran with no tenant at all and one job sent a bill to the wrong owner.

The team rebuilt how tenancy flows through the system. The tenant is now found once at the edge and checked against the user's membership. It then travels with every call and every queued job in a form that cannot be forged. Code that has no tenant refuses to touch data.

![A request from spice.dineflow.in is resolved to find the tenant and then verified to confirm the user is a member and then context is set for the request so that services and the database can use it](../images/tenant-identification-and-context/overview.png)

*Every request resolves and verifies a tenant before it touches data*

This topic explains **tenant identification and context**. You will learn the ways to work out which tenant a request belongs to and which of them you can trust. You will also learn how to carry that tenant through code and services and background jobs. Finally you will see how to handle users in many tenants and support staff who need temporary access.

---

## 1. Two Separate Questions

Every request to a shared system must answer two questions before it may touch any data.

- **Identification:** which tenant is this request for?
- **Authorisation:** is this user allowed in that tenant?

**Tenant context** is the verified answer that stays with the request for its whole life. All later code reads it from one place instead of working it out again.

> 💡 **Think of an Office Visitor Pass**
> 
> A large office building holds many companies. At the front desk you say which company you are visiting. That is identification. The guard then calls that company to confirm you are expected. That is verification.
> 
> You get a pass with the company name on it. Every door and lift inside reads the pass and you never explain yourself again. When you leave you hand it back so the next visitor cannot use it.
> 
> **Tenant context is that visitor pass. It is issued once at the door and read everywhere and returned at the end.**

---

## 2. Ways to Identify a Tenant

A request can carry the tenant in several places. Most products use more than one.

| Method | Example | Good For |
|---|---|---|
| Subdomain | spice.dineflow.in | Web apps with a branded address |
| Custom domain | orders.spicehouse.com | Larger customers |
| URL path | dineflow.in/t/spice | Simple setups with no DNS work |
| Token claim | tenant_id inside a JWT | APIs and mobile apps |
| API key | A key mapped to one tenant | Machine to machine calls |
| Client certificate | A certificate issued per tenant | Strict partner integrations |
| Request header | X-Tenant-Id | Internal calls only |

### 2.1 Comparing the Web Options

| Point | Subdomain | URL Path | Custom Domain |
|---|---|---|---|
| Setup | Wildcard DNS and certificate | Nothing extra | Customer DNS change and a certificate |
| Branding | Good | Weak | Best |
| Cookie isolation | Strong | Weak | Strong |
| Routing at the edge | Easy | Easy | Needs a domain lookup |

Cookies matter here. A cookie set for spice.dineflow.in is not sent to mint.dineflow.in if you scope it to the host. With URL paths all tenants share one origin so a script bug in one tenant's custom page could read another tenant's session.

---

## 3. Which Sources Can You Trust?

A value that the client can change freely is only a claim. Treat it as a hint until something you trust confirms it.

| Source | Trust Level | Why |
|---|---|---|
| X-Tenant-Id header from the internet | None | Anyone can type any value |
| Subdomain | Hint only | It names a tenant but proves nothing about the user |
| Signed token claim | High | Your auth service issued and signed it |
| API key looked up on the server | High | The mapping lives on your side |

### 3.1 The Golden Check

Whatever the source you must confirm that the signed in user belongs to the tenant. Suppose a user of spice logs in and then changes the address to mint.dineflow.in with the same token. If the app trusts the subdomain alone that user now reads another restaurant's data. So compare the tenant from the address with the tenant inside the token and reject any mismatch with a 403.

This class of bug is called broken object level or tenant level authorisation. It sits at the top of the OWASP API Security list. The **Tenant Isolation** topic shows the other layers of defence.

---

## 4. Where to Resolve the Tenant

Resolve once and as early as possible. A single piece of code at the edge is easy to test and hard to forget.

1. The request reaches the gateway or a shared middleware.
2. It reads the host name or token or API key.
3. It looks up the tenant in the **tenant catalog** and checks that the status is active.
4. It verifies that the user is a member of that tenant.
5. It sets the context and passes the request along.

The catalog lookup happens on every request so cache it in memory for a short time. Also cache negative answers so that random subdomains from scanners do not hammer the catalog. Reject unknown tenants before any business code runs. The **Tenancy Data Models** topic explains what the catalog stores.

---

## 5. Holding Context Inside a Service

Once verified the tenant must be reachable from any line of code without being passed through every function. Each language has its own tool.

| Language | Tool | Note |
|---|---|---|
| Java | ThreadLocal or ScopedValue | Must be cleared because threads are reused |
| Node.js | AsyncLocalStorage | Follows async calls automatically |
| Go | context.Context | Passed explicitly as the first argument |
| Python | contextvars | Works with asyncio tasks |
| C# | AsyncLocal | Flows across await |

### 5.1 Avoiding the Leak

The Kollam bug came from a value that outlived its request. These rules prevent that.

- **Clear in a finally block:** cleanup must run even when an exception is thrown.
- **Prefer scoped APIs:** ScopedValue and AsyncLocalStorage end by themselves when the scope ends.
- **Fail closed:** reading context when none is set should throw an error and never return a fallback tenant.
- **Watch thread hand offs:** a task passed to another thread pool does not carry a ThreadLocal unless you copy it.
- **Set the database context in the same transaction:** a connection pool reuses connections just as a server reuses threads.

---

## 6. Passing Context Between Services

A request may cross several services. Each one needs the tenant and must be able to trust it.

![The gateway verifies the token and finds tenant 812 then sends a signed internal token to Orders which checks the signature and sets context and passes the same token to Kitchen which also checks it and sets context before replying](../images/tenant-identification-and-context/propagate.png)

*A signed token carries the tenant from service to service*

| Approach | How It Works | Trade Off |
|---|---|---|
| Plain header | Gateway adds X-Tenant-Id | Simple but any internal caller can fake it |
| Signed internal token | Gateway issues a short lived JWT with the tenant | Each service verifies it |
| Original user token | Services pass the user's token along | Simple but ties services to the login token |
| Mesh identity plus token | mTLS proves the caller and a token proves the tenant | Strong but more moving parts |

A plain header is acceptable only if no service can be reached from outside and the gateway strips any such header that arrives from the internet. A signed token is safer because a compromised service cannot simply claim to be another tenant. The **JWT** topic explains how those tokens work.

---

## 7. Background Jobs and Events

A queued job has no incoming request so it has no subdomain and no token. Context must travel inside the message.

![A request with tenant 812 places a message containing tenant_id on a queue and a worker sets context from the message and sends the bill for tenant 812 while a nightly scheduler adds one job per tenant to the same queue](../images/tenant-identification-and-context/jobs.png)

*Jobs carry the tenant and workers set context before they start*

- **Every message carries tenant_id:** make it a required field of the envelope.
- **Workers set context first:** a shared wrapper does this so handlers cannot forget.
- **Scheduled work runs per tenant:** a nightly job loops over active tenants and queues one small job each.
- **Events carry the tenant:** the **Domain Events** topic lists it with the other standard fields.
- **Logs carry the tenant:** add it to every log line and trace so support can find one customer's activity.

Some jobs must touch all tenants such as a platform wide report. Mark them clearly as system work and use a separate role that is audited. Never let a job run with no tenant by accident.

---

## 8. Users in Many Tenants

One person can belong to several tenants. An accountant may look after 12 restaurants.

| Design | How It Works | Example |
|---|---|---|
| One account per tenant | The same email signs up separately for each | Older Slack workspaces |
| One account with memberships | A global user links to many tenants with a role in each | GitHub organisations |

With memberships the login token should hold the currently selected tenant and not a long list of all tenants. Switching tenants issues a new token after checking the membership. This keeps one token tied to one tenant and limits the damage if it is stolen. Roles belong to the membership because a person can be an owner in one tenant and a viewer in another.

---

## 9. Support Staff and Custom Domains

Two special cases need their own care. Both bend the normal path that a request follows.

### 9.1 Support Access

Support engineers sometimes need to see a customer's data. Never share a master login. Use a controlled **impersonation** flow.

- Require a ticket number and a reason.
- Issue a short lived token for that one tenant.
- Show a clear banner so staff know they are acting as a customer.
- Record every action in an audit log that the tenant can read.

### 9.2 Custom Domains

When a customer brings a domain such as orders.spicehouse.com your edge must map it to a tenant and serve a valid certificate. The customer adds a CNAME record and proves ownership with a TXT record. A certificate is issued automatically through ACME from a provider such as Let's Encrypt. The server picks the right certificate through SNI during the TLS handshake. Services such as Cloudflare for SaaS handle much of this at scale.

---

## 10. A Worked Example

Here is the Kollam system in numbers.

> 💡 **Dry Run**
> 
> - **Traffic:** 900 restaurants and about 120 requests per second at dinner.
> - **The leak:** about 40 exceptions a day each left a stale tenant on a thread. So about 40 requests a day could run as the wrong tenant.
> - **Catalog cost:** a database lookup takes about 8 ms. At 120 requests per second that is about 120 queries a second just to find tenants.
> - **Cache:** 900 entries at about 100 bytes each is about 90 KB in memory. With a 60 second lifetime each server makes at most 15 lookups a second.
> - **Resolved cost:** an in memory lookup takes under 1 ms for almost every request.
> - **Token check:** verifying a JWT signature takes about 1 ms and the tenant must match the subdomain.
> - **Forged requests:** about 300 mismatches a day are rejected with a 403 and most come from scanners.
> - **Nightly billing:** 900 small jobs instead of one large job. A failure now affects one restaurant and can be retried alone.
> - **Result:** no wrong tenant requests in six months and every log line can be searched by tenant.

| Measure | Before | After |
|---|---|---|
| Requests with a stale tenant | About 40 a day | Zero |
| Tenant lookup time | About 8 ms | Under 1 ms |
| Trust in the subdomain | Trusted alone | Checked against the token |
| Jobs without a tenant | Common | Refused |
| Support access | Shared login | Short lived and audited |

---

## 11. Real World Examples

Common products show these patterns clearly.

| Product | How Tenants Are Identified |
|---|---|
| Shopify | Each shop has a myshopify.com subdomain and can add a custom domain |
| Slack | Workspace addresses such as acme.slack.com |
| Zendesk | Each customer has a subdomain |
| GitHub | Organisation name in the URL path with memberships for users |
| Auth0 Organizations | A login token can carry an org_id claim |

---

## 12. Common Mistakes

These mistakes turn a simple idea into a data breach.

- **Trusting a client header:** anyone can claim to be any tenant.
- **Skipping the membership check:** a valid token for one tenant works on another.
- **Not clearing thread locals:** the next request inherits an old tenant.
- **Falling back to a default tenant:** a missing value quietly becomes someone's data.
- **Jobs without tenant_id:** workers guess or run across everyone.
- **Caching catalog entries too long:** a suspended tenant keeps working for hours.
- **Shared cookies across subdomains:** a session can leak between tenants.
- **Unaudited support access:** nobody can prove who looked at what.

---

## 13. Questions Interviewers Ask

Tenant context comes up in every multi tenant design. These answers cover the usual follow ups.

- **How do you identify a tenant?** From the subdomain or a custom domain or a token claim or an API key.
- **Can you trust the subdomain?** Only as a hint. It must match a tenant in the verified token.
- **Where should resolution happen?** Once at the gateway or a shared middleware.
- **How do you carry context inside a service?** ThreadLocal or AsyncLocalStorage or a context argument.
- **What is the main risk with thread locals?** Reused threads keep old values unless they are cleared.
- **How does context cross services?** A signed short lived token.
- **How do background jobs know the tenant?** The message carries it and the worker sets context.
- **How do you let support see customer data?** Short lived impersonation with a reason and an audit log.

> **Golden Rule**
> 
> Find the tenant once and verify it against the user. Carry it in a form nobody can forge and let code with no tenant refuse to run.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Identification | Which tenant is this request for |
| Context | The verified tenant for the whole request |
| Sources | Subdomain and domain and token and API key |
| Subdomain | A hint and never proof |
| Golden check | User must belong to the tenant |
| Where | Once at the edge |
| In code | ThreadLocal or AsyncLocalStorage or context |
| Leak risk | Clear in a finally block |
| Between services | Signed short lived token |
| Jobs | tenant_id inside every message |
| Many tenants | Memberships with one tenant per token |
| Support | Impersonation with an audit log |
