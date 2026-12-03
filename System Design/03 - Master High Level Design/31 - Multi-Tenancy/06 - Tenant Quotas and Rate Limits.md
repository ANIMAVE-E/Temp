# Tenant Quotas and Rate Limits

*Master High Level Design › Multi-Tenancy*

Source: https://algorithmxlr8.io/hld/tenant-quotas-and-rate-limits

A GST invoice API company in Bilaspur serves 2,000 accounting software vendors. Each vendor sends invoices through a shared API that can handle about 3,000 requests a second. For two years nobody thought about limits because nobody came close.

Then one vendor shipped a bug on a Tuesday. A failed call retried at once in a tight loop and its servers began sending 2,600 requests a second. For 40 minutes the shared API was almost full and every other customer saw timeouts. The same month a free trial account generated 9 lakh invoices for testing and cost the company real money in government portal fees.

The team rushed out a hard limit of 100 requests a second for everyone. On the 20th of that month when GST returns were due the largest vendor hit the limit in the middle of its filing run and its customers could not file. A limit meant to protect the system had just hurt its best customer on its most important day.

The team sat down and designed limits properly. Each plan now has a rate limit and a concurrency limit and a monthly quota. Customers can see their usage and get a warning at 80 percent. A short burst is allowed and going over the monthly quota costs a small fee instead of stopping work. Runaway bugs are stopped within a second and no customer has been cut off on filing day since.

![An incoming request passes a rate limit of 50 per second then a concurrency limit of 20 running at once then a monthly quota of 1 lakh invoices before the handler runs and a request over the rate limit gets 429 with Retry-After](../images/tenant-quotas-and-rate-limits/overview.png)

*A request passes several limits before any work starts*

This topic explains **tenant quotas and rate limits**. You will learn the difference between them and what to limit. You will also learn where to enforce limits and how to count across many servers. Finally you will see how to tell customers about limits and how to link them to plans and billing.

---

## 1. Quotas and Limits Are Different Tools

Several kinds of limit look alike but protect different things.

| Type | Measures | Window | Protects Against |
|---|---|---|---|
| Rate limit | Requests over a short time | Seconds or minutes | Sudden bursts |
| Concurrency limit | Requests running at once | Right now | Slow calls that hold resources |
| Quota | Total usage | Days or months | Overuse and cost |
| Storage limit | Data held | Ongoing | Unbounded growth |
| Entitlement | Which features are allowed | Per plan | Access beyond the plan |

A rate limit stops a tenant from hurting others right now. A quota stops a tenant from using more than its plan allows. You usually need both. A tenant can stay under 50 requests a second all month and still use far more than its plan.

> 💡 **Think of a Prepaid Mobile Plan**
> 
> A plan gives you 2 GB of data a day. That is a quota. Your speed is also capped by the network at any moment so a single download cannot take over the tower. That is a rate limit.
> 
> You get a message at 90 percent of your data. When it runs out speed falls to a low level so you can still send a message. You can also buy a small top up.
> 
> **Good tenant limits work the same way. They warn first and slow down gently and offer a way to get more.**

---

## 2. What to Limit

Limit whatever is scarce or expensive and not simply request counts.

| Resource | Example Limit | Reason |
|---|---|---|
| API requests | 50 per second | Shared capacity |
| Concurrent requests | 20 at once | Threads and connections |
| Bulk jobs | 2 imports at a time | Heavy background load |
| Records | 1 lakh invoices a month | Plan value |
| Storage | 50 GB of documents | Direct cost |
| Users | 25 seats | Plan value |
| Third party cost | Portal calls per day | Fees you pay others |
| AI tokens | 1 lakh tokens a minute | Model cost and capacity |

### 2.1 Counting by Cost

All requests are not equal. A single lookup is cheap and a report across five years is not. **Cost based limits** give each call a weight. Shopify's GraphQL API works this way. A query is scored by the fields it asks for and a tenant has a budget of points. This stops one huge query from passing as one request.

---

## 3. Levels of Limits

Tenancy adds layers because a tenant holds many users and keys. One user should not spend the whole tenant's allowance.

| Level | Example | Purpose |
|---|---|---|
| Global | 3,000 per second | Protects the whole platform |
| Per tenant | 50 requests a second | Fair share between customers |
| Per user or key | 10 requests a second | One script cannot use it all |
| Per endpoint | 2 report exports a minute | Protects expensive paths |

A request must pass all the levels that apply. If tenant limits add up to more than your capacity that is normal since tenants rarely peak together. Yet the global limit must still exist as the last line of defence. The **Noisy Neighbor Problem** topic explains why fair sharing matters.

---

## 4. Where to Enforce Limits

Each layer can see different things. Use several.

![The gateway takes a token for tenant 812 from Redis and is allowed with 37 left then forwards the request to the invoice service which checks the monthly quota and creates the invoice while a later request finds the bucket empty and gets a refusal with a one second wait](../images/tenant-quotas-and-rate-limits/enforce.png)

*The gateway checks rate and the service checks the quota*

| Layer | Good For | Weakness |
|---|---|---|
| API gateway | Rate limits by key or tenant | Cannot see business meaning |
| Service | Quotas and plan rules | Work has already reached the service |
| Queue | Pacing bulk jobs | Delay instead of refusal |
| Database | Statement timeouts and pool limits | The last resort |

Reject early because a refused request should cost almost nothing. Tenant identity is needed before a tenant limit can apply so limits run after the **Tenant Identification and Context** step. A simple limit by IP address can sit in front of that to stop floods.

---

## 5. Algorithms in Brief

The main algorithms are covered in the **Rate Limiting** topics. Here is how they fit tenancy.

| Algorithm | Behaviour | Fits |
|---|---|---|
| Token bucket | Allows short bursts up to the bucket size | Most tenant API limits |
| Leaky bucket | Smooth constant output | Pacing calls to a vendor |
| Fixed window | Simple counter per period | Monthly quotas |
| Sliding window | Fairer around window edges | Strict per minute limits |
| Semaphore | Counts work in progress | Concurrency limits |

A token bucket suits tenants well. A bucket of 100 tokens refilled at 50 a second lets a tenant burst to 100 requests at once and then settle at 50. Real traffic comes in bursts so this feels natural to customers while the long run rate stays controlled.

### 5.1 Picking the Numbers

Do not guess limits. Start from real usage so that normal customers never notice them.

1. Measure each tenant's peak over the last 90 days.
2. Set the limit at two or three times the normal peak for that plan.
3. Run in **shadow mode** first. Log what would have been refused and refuse nothing.
4. Contact any tenant who would have been hit and agree on a plan.
5. Turn on enforcement slowly and start with free plans.

Shadow mode takes a week or two and saves you from a day like the one in Bilaspur. Review the numbers every few months since usage and capacity both change.

---

## 6. Counting Across Many Servers

With many gateways no single server sees all of a tenant's traffic. Counts must be shared.

### 6.1 Common Designs

| Design | How It Works | Trade Off |
|---|---|---|
| Central Redis | Each request updates a counter with a Lua script | Accurate but adds a network call |
| Local reservation | Each gateway takes a batch of tokens | Fewer calls with a small overshoot |
| Local limits only | Divide the limit by server count | Simple but rough when traffic is uneven |
| Gossip counters | Servers share counts every few moments | No central store and slightly stale |

Local reservation is a good middle path. A gateway takes 20 tokens from Redis and spends them locally. It calls Redis about once per 20 requests and any overshoot is small. Per tenant keys spread well across a Redis cluster.

### 6.2 When the Counter Fails

If Redis is down should requests pass or fail? Most teams **fail open** for rate limits because a limiter should not cause an outage. They fall back to rough local limits. For money related quotas you may **fail closed** or allow a small amount and reconcile later. Decide this ahead of time and test it.

---

## 7. Talking to Customers

A limit that surprises a customer feels like an outage. Tell them clearly and early.

- **Return 429 Too Many Requests:** and never a 500.
- **Send Retry-After:** so clients know how long to wait.
- **Add usage headers:** RateLimit-Limit and RateLimit-Remaining and RateLimit-Reset show the current state.
- **Explain the error:** say which limit was hit and how to raise it.
- **Show a usage dashboard:** customers can see their own numbers.
- **Publish limits in the docs:** so developers can plan.
- **Advise backoff with jitter:** so that retries do not all arrive together.

---

## 8. Soft and Hard Limits

Cutting someone off at exactly 100 percent is rarely right for a monthly quota. A staged approach keeps customers working and gives them time to act.

![Four stages where at 80 percent the owner gets an email and at 100 percent a banner shows and overage starts and at 120 percent support calls and at 150 percent a hard stop applies](../images/tenant-quotas-and-rate-limits/stages.png)

*Warn early and stop only as a last step*

### 8.1 Handling Overage

| Option | How It Works | Good For |
|---|---|---|
| Hard stop | Refuse more work | Free plans |
| Overage billing | Charge a small fee per unit | Paid plans |
| Slower service | Drop to a lower rate | Consumer plans |
| Automatic upgrade | Move to the next plan with consent | Fast growing customers |

Free plans deserve firm limits since they carry the most abuse. Paid customers on critical work should almost never be stopped without warning. Protect a business day by treating short overage as a sales conversation.

---

## 9. Plans and Overrides

Limits should live in configuration and never in code.

- **Store limits per plan:** a tenant inherits them from its plan.
- **Allow overrides:** a big customer may need a higher number for a month.
- **Give overrides an expiry date:** temporary changes tend to stay for ever otherwise.
- **Apply changes quickly:** a plan upgrade should take effect within a minute.
- **Log every change:** support needs to know who raised a limit and why.

Plan limits link closely to the billing system. Usage should be recorded as events with unique ids so that a retried event is not counted twice. Decide the reset time and the time zone of each quota. A quota that resets at midnight UTC resets at 5:30 AM in India. The **Tenant Configuration and Encryption** topic covers how settings reach each service.

---

## 10. A Worked Example

Here is the Bilaspur system in numbers.

> 💡 **Dry Run**
> 
> - **Capacity:** 3,000 calls a second across 2,000 tenants.
> - **The bug:** one tenant sent 2,600 a second which left 400 for the other tenants.
> - **New plans:** Starter 10 a second and 10,000 invoices a month. Growth 50 a second and 1 lakh. Scale 200 a second and 10 lakh.
> - **Bucket:** a Growth tenant has a bucket of 100 tokens that refills at 50 a second.
> - **Same bug now:** the tenant gets about 150 in the first second and then 50 a second. It receives 2,550 refusals a second and others feel nothing.
> - **Refusal cost:** a 429 at the gateway takes about 1 ms.
> - **Redis load:** with 6 gateways reserving 20 tokens each 3,000 requests a second need about 150 Redis calls a second.
> - **Overshoot:** at most 6 times 20 which is 120 extra requests.
> - **Filing day:** the largest vendor reaches 112 percent of its quota. It pays ₹0.20 per extra invoice and nothing stops.

| Measure | No Limits | Designed Limits |
|---|---|---|
| Effect of a runaway client | All tenants time out | Only that tenant slows down |
| Time to contain it | 40 minutes | Under 1 second |
| Free plan abuse | 9 lakh invoices | 10,000 then stop |
| Filing day for a large vendor | Cut off by the rushed limit | Keeps working with overage |
| Customer view | Sudden errors | Warning at 80 percent |

---

## 11. Real World Examples

Most public APIs publish their limits.

| Platform | Approach |
|---|---|
| GitHub | 5,000 requests an hour for a signed in user with reset headers |
| Stripe | Rate limits plus concurrency limiters on the API |
| Shopify | Cost points for GraphQL queries with a restoring budget |
| Salesforce | Daily API request limits based on edition and licences |
| OpenAI | Requests and tokens per minute that rise by usage tier |

---

## 12. Common Mistakes

These mistakes turn protection into a new source of outages.

- **One limit for everyone:** a small tenant and a large one need different numbers.
- **Counting requests only:** one expensive call slips through as a single request.
- **No concurrency limit:** slow requests still fill every thread.
- **Hard stops with no warning:** a customer finds out during a critical run.
- **Limiter as a single point of failure:** a Redis outage takes down the API.
- **Generic error replies:** clients cannot tell a limit from a bug.
- **Overrides with no expiry:** temporary limits become permanent.
- **Limits in code:** each change needs a deployment.

---

## 13. Questions Interviewers Ask

Limits come up in API and SaaS design rounds. These answers cover the usual follow ups.

- **What is the difference between a rate limit and a quota?** A rate limit controls speed while a quota controls total usage.
- **Why add a concurrency limit?** Slow requests hold resources even at a low rate.
- **Which algorithm suits tenants?** Token bucket because it allows short bursts.
- **Where do you enforce limits?** Rate at the gateway and quotas in the service and timeouts at the database.
- **How do you count across servers?** A shared store such as Redis often with local token batches.
- **What if Redis fails?** Usually fail open with rough local limits.
- **What status code do you return?** HTTP 429 plus a Retry-After header.
- **What happens when a paid customer crosses a quota?** Warn early and allow overage instead of a sudden stop.

> **Golden Rule**
> 
> Limit speed to protect others and limit totals to protect the business. Warn before you stop and never let a limit surprise a good customer on its busiest day.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Rate limit | Speed over seconds |
| Quota | Total over days or months |
| Concurrency | Requests running at once |
| Cost based | Weigh expensive calls more |
| Levels | Global and tenant and user and endpoint |
| Algorithm | Token bucket for bursts |
| Counting | Redis with local token batches |
| Counter failure | Fail open for rate limits |
| Reply | HTTP 429 and when to retry |
| Stages | Warn then overage then stop |
| Configuration | Per plan with expiring overrides |
| Billing | Usage events with unique ids |
