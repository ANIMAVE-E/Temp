# API Quotas and Usage-Based Limits

*Master High Level Design › Rate Limiting and Traffic Management*

Source: https://algorithmxlr8.io/hld/api-quotas

A small API company in Jalgaon lets businesses verify GST numbers and e-invoices through a simple REST call. Accountants and billing apps across Maharashtra use it. The free plan was meant for 1,000 calls a month and paid plans went up to 5 lakh calls.

The only protection was a limit of 20 requests a second per key. One free user wrote a script with a bug that retried every lookup in a loop. It stayed under 20 a second but ran all day and night. By morning it had made about 17 lakh calls. The company paid its upstream data provider for every one of those lookups and paying customers saw slow responses during the night batch runs.

A per second limit protects servers in the moment. It says nothing about how much a customer may use in a day or a month. The team added **API quotas**. Every plan now has a monthly allowance and a daily cap. Usage is shown on a dashboard and emailed at 80 percent. Free accounts stop at their limit while paid accounts can choose to pay for extra calls.

![An API request reaches the gateway which first checks the per second limit and returns 429 slow down if it is exceeded then checks whether monthly quota is left and returns 429 quota used up with an upgrade link if not and otherwise forwards the call to the invoice lookup service](../images/api-quotas/overview.png)

*A short rate limit and a long quota work together*

This topic explains **API quotas** and usage based limits. You will learn how quotas differ from rate limits and how to design plans around them. You will also learn how to enforce and meter usage and how to tell clients where they stand. Finally you will see overage policies and the trade off between exact counts and fast checks.

---

## 1. Rate Limits and Quotas Are Different

Both count requests but they answer different questions.

| Aspect | Rate Limit | Quota |
|---|---|---|
| Question | How fast may you call right now? | How much may you use in a period? |
| Window | Seconds or minutes | Days or months |
| Purpose | Protect servers from spikes | Match usage to plans and cost |
| Tied to | Capacity | Business and billing |
| When hit | Wait a moment and retry | Wait for the reset or upgrade |

Most public APIs use both. GitHub for example allows authenticated users 5,000 REST requests an hour which behaves like a short quota on top of its other limits. The **Rate Limiting** and **Throttling vs Rate Limiting** topics cover the short window side.

> 💡 **Think of a Mobile Data Pack**
> 
> A prepaid mobile plan gives 2 GB of data a day. You can stream a video at full speed until you cross 2 GB. After that the speed drops or stops until midnight.
> 
> The network also has a top speed for any single phone so one person cannot hog the tower. That limit applies every second whether or not you have data left.
> 
> **The daily data pack is a quota and the top speed is a rate limit. A good API uses both in the same way.**

---

## 2. Designing Quota Plans

Quotas should follow what costs you money and what customers value.

| Plan | Monthly Quota | Daily Cap | Rate Limit | Extra Calls |
|---|---|---|---|---|
| Free | 1,000 | 100 | 2 a second | Not allowed |
| Starter | 50,000 | 5,000 | 10 a second | ₹0.20 each |
| Business | 5 lakh | 50,000 | 50 a second | ₹0.12 each |
| Enterprise | Custom | Custom | Custom | Contract |

- **Unit:** count calls or count credits where heavy endpoints cost more credits.
- **Scope:** per API key or per account across all keys. Per account stops users from creating extra keys to escape limits.
- **Period:** a calendar month that resets on the first or a rolling 30 days.
- **Daily cap:** stops a runaway script from burning a whole month in one night.

### 2.1 Weighted Credits

Not every call costs the same. A single GST number check is cheap. A bulk check of 500 invoices is expensive. Charge one credit for the first and 100 credits for the second. OpenAI and other AI providers go further and count tokens rather than requests because cost follows tokens.

---

## 3. Enforcing Quotas

The gateway checks the quota on every request before forwarding it.

1. Identify the account from the API key.
2. Check the short rate limit first because it is cheapest.
3. Read the account's usage counter for the current period.
4. If the counter plus the cost of this call exceeds the quota then reject it.
5. Otherwise add the cost to the counter and forward the call.

A Redis counter per account per month works well. The key includes the month such as usage account 812 for 2026 10. Redis INCRBY adds the cost atomically and the key expires after the month ends. The check adds well under a millisecond.

### 3.1 Resetting at the Period End

Putting the period inside the counter key means no reset job is needed. On the first of the month requests simply start writing to a new key and the old one expires. Decide the time zone clearly. A customer in India expects the month to reset at midnight in India and not at 5:30 in the morning when UTC rolls over. Some APIs reset on each customer's own billing date instead.

### 3.2 Soft and Hard Limits

| Limit Type | Behaviour | Good For |
|---|---|---|
| Hard limit | Reject once the quota is reached | Free plans and prepaid credits |
| Soft limit | Allow and record overage for billing | Paid plans where outages hurt more than surprise bills |
| Grace margin | Allow a few percent over before rejecting | Avoid cutting off a customer mid batch |
| Spend cap | Customer sets a maximum they are willing to pay | Protect customers from runaway bills |

---

## 4. Telling Clients Where They Stand

Clients behave better when they can see their limits.

- **Headers:** many APIs return X-RateLimit-Limit and X-RateLimit-Remaining and X-RateLimit-Reset. An IETF draft defines standard RateLimit headers for the same purpose.
- **Status code:** 429 Too Many Requests with a Retry-After header for rate limits.
- **Clear message:** say whether the rate limit or the monthly quota was hit and when it resets.
- **Dashboard:** a usage graph per day and per key.
- **Alerts:** emails or webhooks at 80 percent and 100 percent.

A good error body names the limit that was hit and the current usage and the reset time. It also links to the upgrade page. Developers reading logs at night should know within seconds whether to wait or to pay.

![A chart shows a customer's cumulative usage in thousands of calls rising from 8 on day 1 to 41 on day 10 to 80 on day 20 and 100 on day 30 against a flat quota line at 100](../images/api-quotas/usage.png)

*Cumulative usage climbing toward the monthly quota line*

The 80 percent alert in this chart fires around day 20. That gives the customer ten days to upgrade or slow down. A surprise cut off on day 25 is what makes customers angry.

---

## 5. Metering for Billing

Enforcement needs speed. Billing needs exact numbers. Most systems keep two paths.

![The gateway checks and adds one to a Redis counter per account per month and also sends a usage event to an event stream which a usage aggregator reads to build a usage table per account per day that feeds billing and the usage dashboard](../images/api-quotas/metering.png)

*A fast counter enforces limits and an event pipeline produces exact bills*

- **Fast path:** the Redis counter decides allow or reject in real time.
- **Exact path:** every call emits a usage event with a unique id.
- **Aggregation:** a job sums events for each account and day into a usage table.
- **Deduplication:** event ids stop retries from being billed twice.
- **Reconciliation:** compare counter totals with event totals daily and investigate gaps.

The **Inbox Pattern** topic explains how to process each usage event once. Bills should come from the event path because it can be audited.

---

## 6. Overage Policies

Decide in advance what happens when a customer runs out.

| Policy | What Happens | Trade Off |
|---|---|---|
| Hard stop | Calls fail until reset or upgrade | Simple but can break a customer's product |
| Pay as you go | Extra calls billed at a set price | No outage but bills can surprise |
| Throttle down | Rate limit drops to a low level | Service continues slowly |
| Auto upgrade | Move to the next plan automatically | Needs clear consent |
| Prepaid top up | Buy more credits in advance | Customer controls spending |

Many APIs use a hard stop for free plans and pay as you go with a customer chosen spend cap for paid plans.

---

## 7. Exact or Fast

With many gateway servers one shared counter can become a bottleneck.

| Approach | Accuracy | Speed |
|---|---|---|
| One central Redis counter | Exact | One network call per request |
| Local counters synced every few seconds | Small overshoot possible | Very fast |
| Reserve blocks of quota per server | Overshoot bounded by block size | Fast with rare syncs |

A small overshoot is usually fine for monthly quotas. Letting a customer make 50,020 calls on a 50,000 plan costs almost nothing. Rate limits and money movements need tighter control. The **Distributed Counters** topic explains these designs in depth.

---

## 8. Abuse and Fairness

Free quotas attract people who try to get more than their share.

- **Many free accounts:** require email and phone checks or a card on file.
- **Key sharing:** count quota per account and watch for keys used from many networks.
- **Free tier per IP limits:** add a second limit on traffic from one address.
- **Noisy neighbours:** per account limits keep one customer from slowing others.

Large customers sometimes need temporary boosts. A billing app may expect ten times its normal traffic during the GST filing deadline. Let support raise a quota for a fixed window and return it to normal automatically afterwards. This is better than a permanent increase that nobody remembers to undo.

The **Noisy Neighbor Problem** and **Tenant Quotas and Rate Limits** topics apply the same ideas inside multi tenant systems.

---

## 9. A Worked Example

Here is the Jalgaon GST API after the change.

> 💡 **Dry Run**
> 
> - **Accounts:** about 2,200 free and 340 paid.
> - **Before:** only 20 requests a second per key. One buggy free script made about 17 lakh calls in a night.
> - **Upstream cost:** about ₹0.05 per lookup so that night cost about ₹85,000.
> - **Now:** free accounts get 1,000 a month and 100 a day with a hard stop.
> - **Paid accounts:** soft limits with overage billing and a spend cap chosen by the customer.
> - **Enforcement:** Redis counters for each account by day and by month checked at the gateway.
> - **Metering:** usage events into a stream and a nightly aggregate for billing.
> - **Alerts:** email at 80 percent and 100 percent and a webhook for paid plans.
> - **Result:** the same buggy script would now stop after 100 calls. Overage revenue from paid plans covers about 12 percent of server costs.

| Measure | Rate Limit Only | Rate Limit and Quotas |
|---|---|---|
| Max calls by one free account per day | About 17 lakh | 100 |
| Night slowdowns for paid users | Common | None |
| Customer visibility | None | Dashboard and alerts |
| Overage billing | Not possible | Automatic |

---

## 10. Real World Examples

Quotas appear in almost every public API.

| Example | Practice |
|---|---|
| GitHub REST API | 5,000 requests an hour for authenticated users and 60 for anonymous ones |
| Google Maps Platform | Billing per 1,000 requests with monthly free usage |
| OpenAI API | Usage tiers with limits on requests and tokens per minute |
| Twilio | Pay as you go messaging with account level limits |
| AWS API Gateway | Usage plans with quotas and throttling per API key |

---

## 11. Common Mistakes

These mistakes cost money or customers.

- **Rate limits without quotas:** slow steady loops run up huge bills.
- **Per key quotas only:** users create many keys to escape.
- **No daily cap:** a whole month is burnt in one night.
- **Silent cut offs:** customers find out when their product breaks.
- **Billing from fast counters:** numbers cannot be audited.
- **No spend cap:** a bug on the customer side becomes a huge invoice.
- **Same error for every limit:** clients cannot tell slow down from upgrade.

---

## 12. Questions Interviewers Ask

Quotas come up in public API and multi tenant design questions.

- **How is a quota different from a rate limit?** A quota limits total usage over a long period while a rate limit controls speed.
- **Where are quotas enforced?** At the gateway before the request reaches the service.
- **How do you store usage counters?** Redis counters per account per period with expiry.
- **How do you bill accurately?** Usage events with unique ids aggregated separately from enforcement.
- **What is a soft limit?** Allowing usage past the quota and billing the extra.
- **How do you tell clients about limits?** Headers and 429 responses and dashboards and alerts.
- **How do you handle expensive endpoints?** Weighted credits.
- **How exact must quota counts be?** Small overshoot is fine for monthly quotas.

> **Golden Rule**
> 
> Use rate limits to protect capacity and quotas to match usage to plans. Enforce with fast counters and bill from an exact event pipeline.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Rate limit | Speed over seconds |
| Quota | Total over days or months |
| Scope | Per account across keys |
| Daily cap | Stops runaway scripts |
| Credits | Heavy calls cost more |
| Enforcement | Redis counter at the gateway |
| Soft limit | Allow and bill overage |
| Hard limit | Reject at the quota |
| Headers | Limit and remaining and reset |
| Alerts | At 80 and 100 percent |
| Billing | Exact usage events |
| Overshoot | Small is acceptable for quotas |
