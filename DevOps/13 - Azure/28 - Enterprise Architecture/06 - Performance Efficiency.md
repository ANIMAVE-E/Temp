# Performance Efficiency

*Azure › Enterprise Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-performance-efficiency

Vanya was a cloud engineer at an event ticketing startup in Pune. The app ran on Azure App Service with an Azure SQL database behind it, and on a normal day about 2,000 people used it at once. Then a big concert went on sale at 10 AM on a Saturday. By 10:03 there were 31,000 users in the queue, the checkout page took 9 seconds to load, and the error rate crossed 18%. The team watched seats sell out on a competitor's site while their own dashboard turned red.

The post incident review was uncomfortable. The App Service plan had autoscale switched on, but the rule needed 10 minutes of high CPU before adding one instance, and the maximum was 4. Nobody had load tested beyond 5,000 users. Every seat map request hit the database directly, even though the map changed only when a seat was sold. Vanya was asked to fix it properly before the next big sale, which was six weeks away.

![Map of this topic. A black header node, Performance Efficiency, points to six parts. Targets first, p95 latency and throughput. Load testing, Azure Load Testing in CI. Four design principles from the Azure framework. Caching and data tier, Front Door, Redis and replicas. Autoscale, rules, profiles and limits. And interview questions, what they really ask.](../images/azure-performance-efficiency/1796033413262-894305123.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Performance Efficiency Means on Azure

> 💡 **In one line**
> 
> Performance Efficiency is the pillar of the Azure Well-Architected Framework about a workload meeting agreed speed and capacity targets as demand changes, by scaling and optimising instead of simply buying the biggest machines.

The word *efficiency* matters. A fast app that needs 40 large VMs running all night for 200 users also fails this pillar, because capacity does not match demand. The goal is the speed users need, at the load they bring, without waste.

It is one of the five pillars, next to Reliability, Security, Cost Optimization and Operational Excellence, and it overlaps with all of them. Vanya's sale failed on this pillar first, and that became a reliability and revenue problem.

---

## 2. The Four Design Principles

Microsoft groups the pillar into four design principles. Each one maps to concrete work a DevOps engineer does.

| Principle | What it asks | What it looks like in practice |
|---|---|---|
| Negotiate realistic performance targets | Agree numbers with the business before building | p95 checkout under 400 ms at 30,000 concurrent users |
| Design to meet capacity requirements | Pick services and scale units that can reach the target | App Service plan that scales out, cache for hot reads, partitioned data |
| Achieve and sustain performance | Prove it and keep proving it as code changes | Load tests in the pipeline, alerts on p95 latency |
| Improve efficiency through optimization | Keep finding and fixing the slowest parts | Query tuning, smaller payloads, removing chatty calls |

The framework also has a checklist numbered PE:01 to PE:12. You do not need to memorise the numbers, but each principle should have an owner and evidence.

![The performance loop from top to bottom. Agree targets, for example p95 under 400 ms at 30,000 users, highlighted in yellow. Then design for capacity with scale units, cache and partitions. Then load test to prove it before the sale. Then observe production with Application Insights and metrics. Then optimise the hot path by fixing the slowest operation. A dotted arrow goes back from optimise to agree targets, because targets change. Observe production also leads to the black outcome, a fast and steady app at a sensible cost.](../images/azure-performance-efficiency/1796033418904-884951989.png)

*Performance work is a loop. Targets drive design, tests prove it, and production data feeds the next round.*

---

## 3. Set Targets You Can Measure

"The app should be fast" is not a target. A useful target names an operation, a percentile, a number and a load. A 200 ms average can hide 5% of users waiting 6 seconds, so teams use the 95th or 99th percentile.

Vanya first found which operations were actually slow, with one query in the Logs page of the Application Insights resource.

```plaintext
requests
| where timestamp > ago(24h)
| summarize calls = count(), p50_ms = percentile(duration, 50), p95_ms = percentile(duration, 95) by name
| top 4 by p95_ms desc
```

*A KQL query that ranks operations by their 95th percentile duration over the last day.*

On the ticketing app the result looked like this on a normal weekday; your operations and numbers will differ.

```plaintext
name                          calls     p50_ms    p95_ms
GET /api/events/{id}/seatmap  184,220   212       1,940
POST /api/checkout            12,904    388       1,215
GET /api/events               96,410    74        301
GET /api/user/bookings        22,118    61        190
```

The seat map was the clear hot path: high volume and a p95 close to 2 seconds even on a quiet day. Vanya wrote three targets with the product manager and got them signed off: seat map p95 under 300 ms, checkout p95 under 400 ms, both at 30,000 concurrent users with an error rate under 1%.

---

## 4. Scale Out With Autoscale

Scaling **up** means a bigger instance. Scaling **out** means more instances. Web tiers on Azure should scale out, because it has no restart and no hard ceiling of one machine. Azure Monitor autoscale works on App Service plans, Virtual Machine Scale Sets and several other resources.

![Autoscale flow in two rows. Top row: users, 30,000 at sale time, go to Azure Front Door, which caches static files at the edge, which forwards to the App Service plan with 2 to 10 instances, highlighted yellow. The plan sends metrics down to the second row: Azure Monitor takes the CPU average over 5 minutes, then the autoscale rule, above 70 percent add 2, highlighted yellow, then new instances, shown in black, which join the plan.](../images/azure-performance-efficiency/1796033420621-17555356.png)

*Autoscale watches a metric over a time window and changes the instance count within the limits you set.*

```bash
az monitor autoscale create \
  --resource-group rg-tickets-prod \
  --resource asp-tickets-prod \
  --resource-type Microsoft.Web/serverfarms \
  --name autoscale-tickets \
  --min-count 2 --max-count 10 --count 2

az monitor autoscale rule create \
  --resource-group rg-tickets-prod \
  --autoscale-name autoscale-tickets \
  --condition "CpuPercentage > 70 avg 5m" \
  --scale out 2

az monitor autoscale rule create \
  --resource-group rg-tickets-prod \
  --autoscale-name autoscale-tickets \
  --condition "CpuPercentage < 30 avg 10m" \
  --scale in 1
```

*Create the autoscale setting with limits, then one rule to scale out fast and one to scale in slowly.*

- **--min-count 2 and --max-count 10:** survive one instance failing, and cap the budget and the load on the database.
- **CpuPercentage > 70 avg 5m:** the App Service plan metric, averaged over five minutes, so one spike does not trigger it.
- **--scale out 2 and --scale in 1:** add capacity quickly, remove it slowly. This avoids flapping between counts.

Reactive rules need a few minutes to notice load and more minutes for new instances to warm up. For a sale with a known start time, Vanya added a scheduled profile that raises the floor before the doors open.

```bash
az monitor autoscale profile create \
  --resource-group rg-tickets-prod \
  --autoscale-name autoscale-tickets \
  --name concert-sale \
  --start 2026-12-05T09:30 --end 2026-12-05T13:00 \
  --timezone "India Standard Time" \
  --min-count 8 --max-count 20 --count 8 \
  --copy-rules default

az monitor autoscale show \
  --resource-group rg-tickets-prod \
  --name autoscale-tickets \
  --query "profiles[].{name:name, min:capacity.minimum, max:capacity.maximum}" -o table
```

*A fixed date profile keeps eight instances warm from 9:30 AM, then the normal profile takes over again.*

Run against the plan after both commands, the table looks like this. The maximum of 20 needs a plan tier that allows that many instances, such as Premium v3.

```plaintext
Name          Min    Max
------------  -----  -----
default       2      10
concert-sale  8      20
```

> **Note**
> 
> Scaling the web tier only moves the bottleneck if the database cannot keep up. Always check the next tier down before raising a maximum.

---

## 5. Load Test Before Your Users Do

Azure Load Testing is a managed service that runs Apache JMeter or Locust scripts from Azure at high scale, then shows client side results next to server side metrics from the resources under test. A YAML file describes the test and its pass or fail rules.

```yaml
version: v0.1
testId: checkout-sale
displayName: Concert sale checkout
testPlan: checkout.jmx
testType: JMX
description: Seat map and checkout at 30000 users
engineInstances: 10
failureCriteria:
  - p95(response_time_ms) > 400
  - percentage(error) > 1
autoStop:
  errorPercentage: 50
  timeWindow: 60
```

*loadtest.yaml: ten engines run the JMeter plan, and the run fails if p95 crosses 400 ms or errors pass 1%.*

The `failureCriteria` lines turn the targets from section 3 into automatic checks. `autoStop` ends a run early if half the requests fail for a minute, which saves money when something is clearly broken. The same test runs from a pipeline on every release branch with the official GitHub Action.

```yaml
name: load-test
on:
  workflow_dispatch:
  push:
    branches: [release/*]
permissions:
  id-token: write
  contents: read
jobs:
  load-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: azure/login@v2
        with:
          client-id: ${{ secrets.AZURE_CLIENT_ID }}
          tenant-id: ${{ secrets.AZURE_TENANT_ID }}
          subscription-id: ${{ secrets.AZURE_SUBSCRIPTION_ID }}
      - uses: azure/load-testing@v1
        with:
          loadTestConfigFile: loadtest.yaml
          loadTestResource: lt-tickets
          resourceGroup: rg-tickets-perf
```

*A GitHub Actions workflow that signs in with OpenID Connect and runs the load test. A failed criterion fails the job.*

The first full test repeated the sale failure on a quiet Tuesday, with nobody losing money. The test run dashboard summary read like this:

```plaintext
Test run: checkout-sale  run-0412
Virtual users: 30,000   Duration: 20 min   Engines: 10
Result: FAILED
  p95(response_time_ms) > 400     actual 2,870   FAILED
  percentage(error) > 1           actual 6.4     FAILED
Server side: Azure SQL DTU 100% from minute 3, App Service CPU 54%
```

The web tier was not the problem any more. The database was saturated by repeated seat map reads.

---

## 6. Caching, Edge and the Data Tier

Most performance wins come from not doing work twice.

| Problem | Azure service or pattern | What it does |
|---|---|---|
| Images, JS and CSS fetched from origin | Azure Front Door with caching | Serves static files from edge locations close to users |
| Same data read thousands of times | Azure Managed Redis (cache aside) | Keeps hot reads in memory with a short expiry |
| Read heavy relational database | Read replicas or read scale out | Sends reporting and listing queries away from the primary |
| Huge, spiky NoSQL traffic | Azure Cosmos DB with a good partition key | Spreads load evenly across physical partitions |
| Slow work inside a request | Azure Service Bus queue plus a worker | Returns quickly and finishes heavy work in the background |

Vanya put the seat map behind a cache aside pattern. The API reads the seat map from Redis first. On a miss it loads from Azure SQL and stores it for 5 seconds. When a seat is sold, the checkout code deletes that event's key so the next read is fresh. Five seconds of staleness was acceptable to the product team, because checkout still confirms the seat against the database.

> 💡 **Why this one change mattered**
> 
> During a sale, one event's seat map was read about 4,000 times a second. With a 5 second cache, the database served one read per event every 5 seconds instead.

---

## 7. Vanya's Sale, Replayed Properly

Six weeks later, a bigger artist went on sale. This is the order Vanya worked in, and it suits any performance project.

1. **Agree targets:** p95 under 300 ms for the seat map and 400 ms for checkout at 30,000 users, signed off by product.
2. **Measure today:** the KQL query showed the seat map as the hot path with a p95 of 1.9 seconds.
3. **Fix the design:** cache aside in Azure Managed Redis for seat maps, Front Door caching for static files, a read replica for event listings.
4. **Tune autoscale:** minimum 2, maximum 10, scale out by 2 after 5 minutes over 70% CPU, plus a scheduled profile of 8 to 20 instances for sale day.
5. **Prove it:** Azure Load Testing at 30,000 virtual users in the release pipeline until both criteria passed three runs in a row.
6. **Watch live:** an alert on checkout p95 above 400 ms for 5 minutes, routed to the on call channel.

On sale day, 38,000 people joined in the first five minutes. Checkout p95 stayed at 310 ms, the error rate was 0.2%, and autoscale peaked at 14 instances before settling back to 2 by evening. The extra Redis and instance hours cost about ₹18,000 for the day, far less than one failed sale.

---

## 8. Common Myths

**✅ Pros**

- Reality: scale out with more instances first; a bigger SKU only hides a design limit.
- Reality: percentiles like p95 show what slow users feel; averages hide them.
- Reality: autoscale reacts in minutes, so known peaks need a scheduled profile.
- Reality: caching and fewer round trips often beat any hardware change.

**❌ Cons**

- Myth: when the app is slow, the fix is always a bigger VM or plan.
- Myth: average response time is a good enough target.
- Myth: once autoscale is on, sudden traffic spikes are handled automatically.
- Myth: performance tuning is about servers, not about code and data.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No written target | Nobody knows when performance is good enough | Agree operation, percentile, number and load |
| Scale in as fast as scale out | Instance count flaps up and down every few minutes | Scale in by 1 over a longer window |
| Load testing only the web tier | The database falls over first in production | Test the full path and watch server side metrics |
| Testing once before launch | A later release quietly doubles latency | Run the load test in the pipeline with failure criteria |
| Caching without an expiry or invalidation | Users see sold seats as available | Short expiry plus deleting the key on writes |

---

## 10. Interview Questions on This Topic

Performance Efficiency questions usually come as a scenario: something is slow, what do you do?

| Question | What a strong answer includes |
|---|---|
| What does the Performance Efficiency pillar cover? | Targets, capacity design, testing, ongoing optimisation, matching capacity to demand |
| Why p95 instead of average latency? | Averages hide the slow tail; percentiles show what real users feel |
| Scale up vs scale out? | Bigger instance vs more instances; scale out has no single machine ceiling or restart |
| How do you prepare for a known traffic spike? | Scheduled autoscale profile, load test at expected peak, check downstream limits |
| The app is slow after scaling out. Why? | The bottleneck moved to the database or a shared dependency; check server side metrics |

#### A weak answer and a strong one

> I would turn on autoscale and increase the App Service plan size so it can handle more users.

> First I would agree a target, say checkout p95 under 400 ms at 30,000 users. Then I would find the hot path with Application Insights, load test the whole flow with Azure Load Testing, and check whether the limit is the web tier or the database. In my last project the database was the real limit, so a cache aside layer in Redis and a scheduled autoscale profile fixed it, and the load test now runs in the pipeline.

---

## 11. Try This Today

You can practise the core loop for free in about an hour.

- **Create a small app:** deploy any sample web app to an App Service Free (F1) plan, or to a Container Apps app on the consumption free grant.
- **Measure it:** enable Application Insights and run the KQL query from section 3 after clicking around for a few minutes.
- **Load test it:** create an Azure Load Testing resource and run a quick URL based test with 5 virtual users for 2 minutes. The service bills per virtual user hour, so keep it tiny or use the credit that comes with a new Azure free account.
- **Write targets:** for your two busiest operations, write a p95 target and a load, then add them as `failureCriteria` in a `loadtest.yaml`.

---

## 12. Key Takeaways

- Performance Efficiency means meeting agreed speed and capacity targets as demand changes, without waste.
- Targets name an operation, a percentile, a number and a load; p95 beats averages.
- Scale out fast and scale in slowly, and use scheduled profiles for known peaks.
- Azure Load Testing with failure criteria in the pipeline keeps performance from slipping.
- Caching, edge delivery and a healthy data tier usually matter more than bigger machines.
- Next up is **Azure Landing Zones**, which shows how enterprises set up subscriptions, networks and guardrails so every workload starts on a well architected foundation.
