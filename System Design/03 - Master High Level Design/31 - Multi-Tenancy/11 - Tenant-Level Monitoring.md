# Tenant-Level Monitoring

*Master High Level Design › Multi-Tenancy*

Source: https://algorithmxlr8.io/hld/tenant-monitoring

A field service software company in Karimnagar helps 1,000 businesses manage technicians who repair ACs and solar panels and water purifiers. The operations dashboard showed 99.9 percent success week after week. The team was proud of it.

One Monday the owner of a large solar company called the founder directly. Their technicians had been unable to close jobs since Friday. It turned out that a change had broken a tax calculation for customers with a certain setting. One in five requests from that tenant had failed for three days. That tenant was only half a percent of traffic so its failures moved the platform number by a tiny 0.1 percent. No alert fired because the average looked healthy.

The team reacted by adding a tenant label to every metric. Within a week the monitoring bill jumped from ₹40,000 to ₹6 lakh a month and dashboards became too slow to open. A finance review then asked a simple question nobody could answer. Which customers are costing us more than they pay?

The team designed monitoring for tenancy. Metrics now use plan tier and a list of top tenants. Details for all tenants live in wide events that can be searched. Every tenant has its own health page and alerts fire when one tenant suffers. The next broken tenant was found in ten minutes and the bill settled at about ₹85,000.

![A horizontal bar chart where the whole platform and tenants 88 and 205 and 730 fail 0.1 percent of requests while tenant 412 fails 20 percent](../images/tenant-monitoring/overview.png)

*The average looks healthy while one tenant suffers*

This topic explains **tenant level monitoring**. You will learn why platform averages hide problems and what to measure for each tenant. You will also learn how to avoid the cardinality trap and how to set alerts per tenant. Finally you will see how to work out the cost of each tenant and how to use all this data to help customers.

---

## 1. Why Platform Numbers Mislead

A shared system serves many customers and each one lives through its own experience. An average across all of them hides the worst of those experiences.

The arithmetic is simple. If a tenant sends 0.5 percent of all traffic and 20 percent of its requests fail then the platform error rate rises by only 0.1 percent. For that tenant the product is badly broken. For your dashboard nothing happened.

> 💡 **Think of a School Average**
> 
> A school reports an average of 82 percent in the board exams. The principal is happy. But one section of class 10 had a bad teacher and scored 45 percent.
> 
> The average did not show that section because the other sections pulled it up. Parents of those students do not care about the school average. They care about their own children.
> 
> **Each tenant is that section. Your customers judge you on their own numbers and never on the platform average.**

---

## 2. What to Measure for Each Tenant

Group tenant signals into four areas.

| Area | Signals | Question It Answers |
|---|---|---|
| Experience | Errors and p95 latency and queue wait | Is this customer having a good day? |
| Usage | Requests and active users and storage | How much are they using? |
| Limits | Quota used and 429 count | Are they close to a limit? |
| Cost | CPU seconds and rows read and bytes | What do they cost to serve? |

The **Golden Signals** apply here too. Errors and latency per tenant are the most valuable signals of all. A sudden fall in usage matters as well. If a tenant's traffic drops to zero on a working day then something is wrong even with no errors at all.

---

## 3. The Cardinality Trap

**Cardinality** means the number of unique combinations of label values. Each combination is a separate time series that the metrics system must store. Adding tenant_id to everything multiplies them.

| Labels on One Histogram | Count | Running Total |
|---|---|---|
| Endpoints | 30 | 30 |
| Status codes | 5 | 150 |
| Latency buckets | 12 | 1,800 |
| Tenants | 1,000 | 18 lakh |

One metric with one extra label became 18 lakh time series. Multiply that by dozens of metrics and Prometheus runs out of memory while a hosted vendor sends a huge bill. The solution is to keep tenant detail where it is cheap.

### 3.1 A Layered Design

![Each request with a tenant id feeds metrics by plan tier with few time series and full detail for the top 50 tenants which go to platform dashboards while wide events and logs for every tenant feed a tenant health page and support search](../images/tenant-monitoring/pipeline.png)

*Use each tool for what it does cheaply*

| Layer | Holds | Cost |
|---|---|---|
| Metrics by tier | Rates by plan and endpoint | Very low |
| Top tenants | Full detail for the biggest 50 | Low and bounded |
| Per tenant counters | A few numbers per tenant | Low |
| Wide events | One record per request with many fields | Medium with sampling |
| Traces | Full paths for selected requests | Medium with sampling |

**Wide events** are structured records with many fields such as tenant and route and status and time taken. Column stores such as ClickHouse can group them by any field at query time. So high cardinality costs little because nothing is counted in advance. The **Metrics and Instrumentation** topic covers metric types.

### 3.2 Choosing the Top Tenants

A list of 50 tenants must be kept up to date. Build it each day from two views. Take the tenants with the most traffic and add the tenants who pay the most since a quiet bank may matter more than a busy free account. Add any tenant on a watch list after a recent incident. Keep the list fixed during the day so that series counts stay stable.

### 3.3 Sampling Fairly

Sampling 1 percent of all requests would keep plenty from big tenants and almost nothing from small ones. Sample by tenant instead. Keep a fixed number per tenant each minute and keep all errors. A small tenant's rare failure then still leaves a trace.

---

## 4. Tagging Everything With a Tenant

Data without a tenant label is useless for this purpose. Add it automatically and never by hand.

- **Logs:** middleware puts tenant_id on every log line from context.
- **Traces:** set it as a span attribute and carry it as OpenTelemetry baggage.
- **Database queries:** add a comment with the tenant so slow logs can be grouped.
- **Background jobs:** workers add the tenant from the message.
- **Billing data:** cloud resources for dedicated tenants carry cost tags.

The **Tenant Identification and Context** topic explains how that context reaches every service. The **Correlation IDs** topic shows how to follow one request across them.

---

## 5. Alerts per Tenant

Alerting on the platform average misses single tenant pain. Alerting on each tenant carelessly creates noise.

### 5.1 Avoiding Alert Noise

| Problem | Answer |
|---|---|
| Tiny tenants have too little traffic | Require a minimum request count |
| One bad deploy fires 1,000 alerts | Group alerts into one incident |
| A tenant's own bad data causes errors | Separate client errors from server errors |
| Each tenant has its own normal | Compare with its own recent baseline |

Here is an example of a good alert. Tenant 412 has served more than 500 requests in 10 minutes and over 5 percent were server errors while the platform is healthy. That last part matters since a problem across all tenants needs a different response.

![Monitoring tells the on call engineer that tenant 412 has errors at 20 percent for 10 minutes and the tenant page shows a failing webhook then the engineer asks customer success to warn the tenant and the customer is informed and the alert closes after the fix](../images/tenant-monitoring/alert.png)

*A tenant alert brings in both engineers and customer success*

### 5.2 Synthetic Tenants

Real traffic can be thin at night and for small customers. A **synthetic tenant** is a fake customer that runs key journeys every minute on each shard and plan tier. It tells you a shard is broken before a real user arrives. It also confirms that a new deploy works for every model of tenant. Mark these tenants clearly so that they stay out of billing and reports.

### 5.3 Tenant SLOs

Plan tiers can carry their own targets. Enterprise customers may have a contract that promises 99.95 percent each month. Measure **per tenant** and not across the platform or a credit could be owed without anyone noticing. Track the error budget for each paying contract. The topic on service level objectives explains these terms.

---

## 6. A Health Page for Each Tenant

Support needs one place to answer the question what is happening with this customer.

| Section | Shows |
|---|---|
| Identity | Plan and shard and region and schema version |
| Health | Errors and latency over the last 24 hours |
| Usage | Requests and quota and storage |
| Changes | Recent deploys and setting changes |
| Failures | Webhook and job failures |
| Links | Logs and traces filtered to this tenant |

This page cuts support time a great deal. Instead of asking engineers to search logs an agent opens one screen and can see that the customer's webhook has returned 500 since Friday. Keep access controlled and audited since the page reveals customer activity.

---

## 7. Cost per Tenant

Multi tenancy hides who uses what. Without measuring you may price some customers at a loss for years.

1. **Measure drivers:** requests and CPU time and rows read and storage and emails sent.
2. **Tag direct costs:** dedicated databases belong to one tenant.
3. **Split shared costs:** divide a shared database bill by each tenant's share of its load.
4. **Add per unit vendor costs:** SMS and AI tokens are easy to count.
5. **Compare with revenue:** find customers with thin or negative margins.

Precision is not the goal. A rough number within 20 percent is enough to spot a customer paying ₹30,000 who costs ₹2.6 lakh to serve. This practice is often called **FinOps** or unit economics. The **Cost vs Performance Tradeoffs** topic discusses related choices.

---

## 8. Using the Data With Customers

Tenant data helps more than engineers.

| Team | Use |
|---|---|
| Customer success | A usage drop can warn of a customer about to leave |
| Sales | A tenant near its quota is ready for an upgrade |
| Product | See which features each plan really uses |
| Finance | Spot accounts that lose money |
| Customers | A usage page and a status page |

Public status pages can also be made specific. Salesforce shows status by instance so that each customer sees the part that serves them.

### 8.1 Privacy in Monitoring

- Use tenant ids in metrics and never names or emails.
- Keep logs free of personal data. The **Data Masking and PII Protection** topic shows how.
- Limit who can search tenant logs and record each search.
- Delete tenant labels and logs as part of offboarding as the **Tenant Data Export and Deletion** topic describes.

---

## 9. A Worked Example

Here is the Karimnagar system in numbers.

> 💡 **Dry Run**
> 
> - **Traffic:** 2,000 requests a second across 1,000 tenants.
> - **The hidden tenant:** 0.5 percent of traffic is 10 requests a second. At 20 percent failure the platform shows only 0.1 percent errors.
> - **Tenant label on everything:** 18 lakh series for one histogram and a bill of ₹6 lakh.
> - **New metrics:** 3 plan tiers times 30 endpoints times 5 statuses times 12 buckets is 5,400 series.
> - **Top 50 tenants:** 50 times 1,800 is 90,000 series which is a fixed and known cost.
> - **All tenants:** 3 counters each make 3,000 series.
> - **Total:** about 1 lakh series and a bill near ₹60,000.
> - **Wide events:** a 5 percent sample with all errors kept for 14 days costs about ₹25,000 a month in ClickHouse.
> - **Detection:** the same fault is now caught in about 10 minutes instead of 3 days.
> - **Cost view:** one tenant uses 22 percent of a ₹12 lakh bill. That is about ₹2.6 lakh against ₹30,000 of revenue so its plan is renegotiated.

| Measure | Platform Metrics Only | Tenant Level Monitoring |
|---|---|---|
| Time to find a broken tenant | 3 days | About 10 minutes |
| Who found it | The customer | An alert |
| Time series | A few thousand | About 1 lakh |
| Monitoring bill | ₹40,000 | About ₹85,000 including events |
| Cost per tenant known | No | Yes within about 20 percent |

---

## 10. Real World Examples

These tools and companies show the approach.

| Company or Tool | Approach |
|---|---|
| Honeycomb | Built around wide events and high cardinality queries |
| ClickHouse | Column store often used for tenant level logs |
| Grafana Mimir | Metrics store with limits for each tenant |
| Salesforce Trust | Status shown per instance |
| AWS Cost Allocation Tags | Assign cloud costs to tenants or teams |

---

## 11. Common Mistakes

These mistakes hide problems or waste money.

- **Watching only averages:** one suffering tenant stays invisible.
- **Adding tenant_id to every metric:** the bill explodes.
- **Uniform sampling:** small tenants vanish from your data.
- **Alerting with no minimum volume:** one failed request wakes someone up.
- **One alert per tenant during an outage:** a thousand pages at once.
- **Ignoring low traffic:** silence can be the failure.
- **Personal data in labels:** a privacy problem in your monitoring store.
- **Never measuring cost:** your largest customer may lose you money.

---

## 12. Questions Interviewers Ask

These questions come up in SaaS and observability rounds.

- **Why monitor per tenant?** Averages hide a single tenant's bad experience.
- **What is cardinality?** The number of unique label combinations and so of time series.
- **Why not label every metric with tenant_id?** The series count multiplies and cost explodes.
- **How do you see detail for all tenants then?** Wide events in a column store plus metrics by tier.
- **How do you sample fairly?** By tenant and keep all errors.
- **How do you avoid alert storms?** Minimum volume and grouping and tenant baselines.
- **How do you work out the cost of a tenant?** Measure usage and split shared bills by share.
- **What else can usage data do?** Warn of churn and show upgrade chances.

> **Golden Rule**
> 
> Your customers live on their own numbers and never on your average. Measure each tenant cheaply and alert when one suffers even while the platform looks fine.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Problem | Averages hide one tenant's pain |
| Signals | Experience and usage and limits and cost |
| Cardinality | Labels multiply into time series |
| Design | Tiers and top tenants and wide events |
| Wide events | Group by any field at query time |
| Sampling | Per tenant with all errors kept |
| Tagging | Added automatically from context |
| Alerts | Minimum volume and grouped |
| Tenant SLO | Measured per contract |
| Health page | One screen for support |
| Cost | Split shared bills by usage |
| Bonus | Usage drops warn of churn |
