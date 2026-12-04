# Cost Monitoring

*AI Engineer › Deployment & LLMOps › Monitoring & Observability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/cost-monitoring

Latency Monitoring covered in the previous lesson tracked how fast the system responds. This lesson covers Cost Monitoring which tracks how much every request and feature and customer costs you. In LLM applications cost moves with every token so a prompt change or an agent stuck in a loop can double the bill in a day. Cost monitoring catches that while it is still small.

![A model running continuously consuming real compute resources cost monitoring tracking exactly what that consumption actually costs a clear ongoing picture of spending broken down by where it goes](../images/cost-monitoring/1785947921255-779253647.png)

*This is exactly what cost monitoring provides: a clear continuous broken-down picture of what a running model actually costs.*

---

## 1. Introduction

### 1.1 What is it?

Cost Monitoring continuously measures spending and attributes it to the thing that caused it. For LLM apps there are two main sources. Hosted model APIs bill per token with separate prices for input and output tokens and often a lower price for cached input. Self hosted models bill by the hour for GPUs and other infrastructure whether they are busy or not.

Good cost monitoring answers four questions at any time. How much are we spending today. Which model and feature and customer is it going to. What does one request or one conversation cost on average. Is anything spending much more than usual.

### 1.2 Why does it exist?

Cloud invoices arrive monthly and show totals by service. They do not say that the document summary feature for one customer used 60 percent of your tokens. LLM costs also change without any infrastructure change. A longer system prompt or a switch to a larger model or retries after timeouts all raise spend silently. Cost monitoring exists to connect spend to causes quickly enough to act.

### 1.3 Why should you learn it?

For many AI products model spend is the largest cost after salaries. Pricing a plan or deciding whether a feature is worth it or choosing between a hosted API and your own GPUs all need reliable cost per request numbers. Engineers who can produce those numbers become part of business decisions.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A household electricity bill only shows total units at the end of the month. A smart meter shows which appliance is using power right now. If the geyser was left on all day you find out that evening instead of when the bill arrives. Cost monitoring is a smart meter for your AI system.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Mumbai startup offered a flat price plan for its AI writing assistant. One enterprise customer started pasting entire contracts into every request. Within two weeks that single customer cost more in tokens than they paid for the year. The team only noticed when the provider invoice came in. After adding per tenant token and cost tracking with daily alerts they introduced fair use limits and a higher plan for heavy users.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Metrics and Latency Monitoring covered earlier tell you whether the system works well. Cost Monitoring tells you whether it works affordably. A system can be fast and error free and still lose money on every request.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Input and output tokens | Tokens sent to the model and tokens it generates. Output tokens usually cost several times more |
| Cached input | Prompt tokens the provider has seen recently and bills at a discount when prompt caching applies |
| Cost attribution | Assigning spend to a model or feature or tenant or user |
| Unit cost | Cost per request or per conversation or per resolved ticket. The number that connects spend to value |
| Cost allocation tags | Labels on cloud resources such as team or service that let the bill be split |
| Budget alert | A notification when spend crosses a set amount or is forecast to |
| Cost anomaly | Spend far above the recent normal for a feature or tenant |

### 3.2 Fundamental principles

Measure cost where it happens. For API models every response includes a usage field with token counts. Multiply by your price table and record the result with labels for model and feature. Do not wait for the invoice. For self hosted models divide the hourly infrastructure cost by the tokens or requests served in that hour. An idle GPU still costs money so low utilisation raises your cost per token.

Then normalise. Total spend grows as your product grows which is good. Cost per request or per successful outcome should stay flat or fall. A rise in unit cost is the signal that something changed.

![No cost visibility meaning a surprising bill arrives at the end of the month compared with cost monitoring meaning spending tracked continuously with no end-of-month surprise](../images/cost-monitoring/1785947923302-297038918.png)

*This comparison shows exactly why continuous cost monitoring matters more than only reviewing a bill after the fact.*

### 3.3 Important components

- Usage capture from every model call including input and output and cached tokens.
- A versioned price table per model since prices change.
- Attribution labels for model and feature and tenant on every recorded cost.
- Infrastructure cost data from cloud billing exports and allocation tags for GPU and other resources.
- Dashboards for spend and unit cost over time and alerts for budgets and anomalies.
- Guardrails such as per user or per tenant budgets and maximum output tokens.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Each model call returns token usage.
> - The application multiplies usage by the current price table to estimate cost.
> - The cost is recorded as a metric and in the request log with model and feature and tenant.
> - Cloud billing data is exported daily and joined by tags for infrastructure costs.
> - Dashboards show spend and cost per request by feature and tenant.
> - Alerts fire when daily spend or unit cost jumps above its normal range.

### 4.2 Internal processing

Application side estimates are available in seconds while provider and cloud bills arrive hours or a day later. Teams use the fast estimate for dashboards and alerts and reconcile it against the actual bill each week. A gap between the two usually means some calls are not being recorded such as retries or background jobs or a script someone runs with a shared key.

![Compute storage and API usage accumulating continuously each resource's cost tracked and attributed to its specific source costs aggregated into a dashboard broken down by service teams seeing exactly where money is being spent in near real time](../images/cost-monitoring/1785947924966-102523871.png)

*This flow is exactly the practical process behind giving a team continuous actionable visibility into real spending.*

### 4.3 Data flow

Token usage flows from the provider response into your application. The application emits a cost counter for monitoring and writes cost fields into the request log for detailed analysis. Billing exports from the cloud flow into a warehouse such as BigQuery or Athena. A daily job joins both and produces cost per feature and per tenant tables for finance and product teams.

![Why cost monitoring matters for sustainable model operations including preventing a surprising unexpectedly large bill at month end revealing exactly which model or service is actually driving spend and supporting alerting before spending crosses a planned budget](../images/cost-monitoring/1785947926702-89669973.png)

*Recognizing these benefits together is exactly why cost monitoring is treated as essential not optional for running models sustainably.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Application services call model APIs through a shared client or LLM gateway that records usage and cost per call. Self hosted GPU pods carry cost allocation labels. Prometheus holds real time cost counters and a data warehouse holds billing exports and request logs. Grafana shows spend panels and budget and anomaly alerts go to the team channel.

![Multiple model deployments consuming compute storage and API usage each resource's cost tracked continuously and attributed to its source a cost monitoring system aggregating spending across every deployment a dashboard showing total and per-service spend supporting proactive budget management](../images/cost-monitoring/1785947928335-199014693.png)

*This end-to-end view is exactly how cost monitoring gives a team clear actionable visibility across every deployment's spending.*

### 5.2 Component interaction

- This builds on Metrics from this module since cost is recorded as counters with labels.
- Serverless Deployment and GPU Deployment from the Deployment module decide whether your infrastructure costs follow usage or run all the time.
- Caching and Quantization from the earlier Inference Optimization module are two of the strongest ways to cut cost.
- The next lesson covers Error Monitoring. Errors and retries are also a hidden source of wasted spend.

### 5.3 Scalability considerations

At scale record cost per request in logs and aggregate in the warehouse rather than adding a tenant label to metrics for thousands of tenants which would explode metric cardinality. Keep metrics labels to model and feature and do per tenant analysis in the warehouse.

### 5.4 Where it fits in production

Every LLM feature should have a cost per request number from the first week in production. Products with pay as you go pricing also need accurate per tenant cost for billing. Platform teams usually route all model calls through one gateway so cost is captured once for every team.

---

## 6. Examples

### 6.1 Beginner example

Compute cost per request from token usage. Prices here are example values per million tokens. Always use your provider's current price page. The second half compares a self hosted GPU at full and low load.

```python
PRICES_PER_MILLION = {
    "small-model": {"input": 0.15, "cached_input": 0.075, "output": 0.60},
    "large-model": {"input": 2.50, "cached_input": 1.25, "output": 10.00},
}


def request_cost(model, input_tokens, output_tokens, cached_tokens=0):
    p = PRICES_PER_MILLION[model]
    fresh = input_tokens - cached_tokens
    return (fresh * p["input"] + cached_tokens * p["cached_input"] + output_tokens * p["output"]) / 1_000_000


chat = request_cost("large-model", input_tokens=3_000, output_tokens=500)
cached = request_cost("large-model", input_tokens=3_000, output_tokens=500, cached_tokens=2_000)
small = request_cost("small-model", input_tokens=3_000, output_tokens=500)
print(f"large model:          ${chat:.5f} per request, ${chat * 100_000:,.0f} per 1 lakh requests")
print(f"large model + cache:  ${cached:.5f} per request, ${cached * 100_000:,.0f} per 1 lakh requests")
print(f"small model:          ${small:.5f} per request, ${small * 100_000:,.0f} per 1 lakh requests")

gpu_per_hour = 1.20
tokens_per_second = 1_500
per_million = gpu_per_hour / (tokens_per_second * 3600) * 1_000_000
print(f"self hosted GPU at full load: ${per_million:.3f} per million output tokens")
print(f"same GPU at 20% load:         ${per_million / 0.2:.3f} per million output tokens")
```

Output:

```text
large model:          $0.01250 per request, $1,250 per 1 lakh requests
large model + cache:  $0.01000 per request, $1,000 per 1 lakh requests
small model:          $0.00075 per request, $75 per 1 lakh requests
self hosted GPU at full load: $0.222 per million output tokens
same GPU at 20% load:         $1.111 per million output tokens

```

Three lessons sit in these numbers. Model choice changes cost by more than ten times. Prompt caching cuts the bill when a long system prompt is reused. A self hosted GPU is only cheap when it is busy because at 20 percent load each token costs five times more.

### 6.2 Intermediate example

Attribution and anomaly detection go together. This example sums spend by feature and then compares the latest day with the average of earlier days.

```python
import pandas as pd

usage = pd.DataFrame([
    {"day": "2026-11-23", "feature": "support_bot", "tenant": "acme", "cost": 41.0},
    {"day": "2026-11-23", "feature": "doc_summary", "tenant": "acme", "cost": 12.0},
    {"day": "2026-11-24", "feature": "support_bot", "tenant": "acme", "cost": 39.5},
    {"day": "2026-11-24", "feature": "doc_summary", "tenant": "zenith", "cost": 13.0},
    {"day": "2026-11-25", "feature": "support_bot", "tenant": "acme", "cost": 42.0},
    {"day": "2026-11-25", "feature": "doc_summary", "tenant": "zenith", "cost": 11.5},
    {"day": "2026-11-26", "feature": "support_bot", "tenant": "acme", "cost": 40.0},
    {"day": "2026-11-26", "feature": "doc_summary", "tenant": "zenith", "cost": 58.0},
])

print(usage.groupby("feature")["cost"].sum().sort_values(ascending=False).to_string())
print()

daily = usage.pivot_table(index="day", columns="feature", values="cost", aggfunc="sum")
baseline = daily.iloc[:-1].mean()
today = daily.iloc[-1]
ratio = (today / baseline).round(2)
print(ratio.to_string())
for feature, r in ratio.items():
    if r > 1.5:
        print(f"ALERT: {feature} spent {r}x its usual daily cost")
```

Output:

```text
feature
support_bot    162.5
doc_summary     94.5

feature
doc_summary    4.77
support_bot    0.98
ALERT: doc_summary spent 4.77x its usual daily cost

```

Totals alone show support_bot as the biggest spender which is normal. The ratio shows that doc_summary suddenly spent almost five times its usual amount and the data points to one tenant. That is the kind of change you want to hear about the same day.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A B2B SaaS team routes every model call through an internal gateway. The gateway records tokens and estimated cost with model and feature labels and logs tenant ID with each request. A daily job joins this with cloud billing exports. Alerts fire when any feature's daily cost is more than double its 7 day average. One alert caught an agent that retried a failing tool call 30 times per request and the fix saved a large share of that month's bill.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small cost tracker for an application. It records estimated spend as a Prometheus counter by model and feature and enforces a daily budget per user. In production the per user totals would live in a shared store such as Redis so all replicas see the same numbers.

```python
from collections import defaultdict

from prometheus_client import CollectorRegistry, Counter, disable_created_metrics, generate_latest

PRICES_PER_MILLION = {"small-model": {"input": 0.15, "output": 0.60}}
DAILY_BUDGET_PER_USER = 0.001

disable_created_metrics()
registry = CollectorRegistry()
COST = Counter("llm_cost_usd_total", "Estimated LLM spend in US dollars", ["model", "feature"], registry=registry)
spent_today = defaultdict(float)


class BudgetExceeded(Exception):
    pass


def check_budget(user_id):
    if spent_today[user_id] >= DAILY_BUDGET_PER_USER:
        raise BudgetExceeded(f"{user_id} reached the daily AI budget")


def record_usage(user_id, model, feature, usage):
    p = PRICES_PER_MILLION[model]
    cost = (usage["input_tokens"] * p["input"] + usage["output_tokens"] * p["output"]) / 1_000_000
    COST.labels(model=model, feature=feature).inc(cost)
    spent_today[user_id] += cost
    return cost


if __name__ == "__main__":
    calls = [("u1", 2_000, 400)] * 3 + [("u2", 1_000, 200)]
    for user, inp, out in calls:
        try:
            check_budget(user)
            cost = record_usage(user, "small-model", "support_bot", {"input_tokens": inp, "output_tokens": out})
            print(f"{user}: charged ${cost:.6f}, total today ${spent_today[user]:.6f}")
        except BudgetExceeded as error:
            print("blocked:", error)
    for line in generate_latest(registry).decode().splitlines():
        if not line.startswith("#"):
            print(line)
```

Output:

```text
u1: charged $0.000540, total today $0.000540
u1: charged $0.000540, total today $0.001080
blocked: u1 reached the daily AI budget
u2: charged $0.000270, total today $0.000270
llm_cost_usd_total{feature="support_bot",model="small-model"} 0.00135

```

A useful dashboard query is spend per feature per hour.

```text
sum by (feature) (increase(llm_cost_usd_total[1h]))

```

### 7.2 Code explanation

- record_usage turns token counts from the response usage field into dollars using the price table.
- The cost counter has only model and feature labels so it stays low cardinality. User level totals are kept separately.
- check_budget runs before the call. The user can go slightly over budget on the last allowed call which is usually acceptable. Enforce a hard cap by estimating cost before the call if you need one.
- u1 is blocked on the third call while u2 is unaffected which is how per user limits stop one heavy user from draining the budget.
- The total of 0.00135 dollars covers only the three calls that ran. Blocked calls cost nothing.

### 7.3 Best coding practices

- Record cost for every model call including retries and background jobs.
- Keep the price table in configuration with a date so old costs can be recomputed.
- Use separate API keys or projects per environment and team so provider dashboards can split spend.
- Set maximum output tokens on every call.
- Tag every cloud resource with team and service and environment.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Provider usage fields in the OpenAI and Anthropic and Google SDK responses which give exact token counts.
- tiktoken and provider token counting endpoints for estimating tokens before a call.
- LLM gateways such as LiteLLM which track spend per key and team and can enforce budgets.
- LLM observability tools such as Langfuse and LangSmith and Helicone which show cost per trace and per user.

### 8.2 Frameworks

For cloud infrastructure AWS Cost Explorer and AWS Budgets and Cost Anomaly Detection and Google Cloud billing export to BigQuery and Azure Cost Management are the standard tools. For Kubernetes OpenCost and Kubecost split cluster spend by namespace and workload including GPU nodes.

### 8.3 Tools

Provider consoles show usage by project or key and let you set spend limits or alerts. Grafana dashboards can show real time estimates from Prometheus next to daily billing data. The FinOps Foundation publishes practices and the FOCUS specification for a common billing data format across clouds.

### 8.4 When to use each

| Need | Use |
|---|---|
| Real time spend by model and feature | Cost counters from the application or gateway |
| Spend by tenant or user | Cost fields in request logs analysed in a warehouse |
| GPU and cluster spend | Cloud billing with allocation tags plus OpenCost or Kubecost |
| Hard protection against runaway spend | Per user budgets and maximum tokens and provider spend limits |
| Monthly finance reporting | Billing exports reconciled with application estimates |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches runaway spend within hours instead of at month end.
- Shows which features and customers are profitable.
- Gives unit costs for pricing and model choice decisions.
- Makes the impact of optimisations measurable.

### 9.2 Drawbacks

- Application estimates can drift from the real bill when prices change or some calls are missed.
- Shared infrastructure such as a GPU used by several features is hard to split fairly.
- Billing data from clouds arrives with a delay.
- Per user tracking adds storage and privacy considerations.

### 9.3 Trade-offs

Fine grained attribution by tenant and user gives the most insight but needs more data work. Strict budgets protect margins but can block legitimate heavy users. Many teams start with model and feature level tracking and add tenant level analysis when pricing decisions need it.

### 9.4 Common mistakes

- Waiting for the monthly invoice to understand spend.
- Tracking total spend but not cost per request.
- Forgetting that output tokens usually cost several times more than input tokens.
- Ignoring retries and agent loops which multiply token use.
- Sharing one API key across all apps so spend cannot be split.

---

## 10. Best Practices

### 10.1 Industry standards

FinOps practice brings engineering and finance together around shared cost data. Teams tag resources consistently and review unit costs regularly and give each team visibility of its own spend.

### 10.2 Optimization techniques

Route simple tasks to smaller models. Shorten system prompts and retrieved context. Use prompt caching for repeated prefixes. Cache full responses for repeated questions. Cap output length. Use batch APIs for work that can wait since providers often price batch requests lower.

### 10.3 Performance recommendations

Check that cost cuts do not hurt quality or latency. Track cost per request next to evaluation scores and P95 latency so a cheaper model that answers worse is caught.

---

## 11. Real Company Usage

### 11.1 OpenAI and Anthropic

Both providers return token usage with every API response and publish separate input and output and cached input prices. Their consoles show usage by project or workspace and support spend limits.

### 11.2 AWS

AWS provides Cost Explorer and AWS Budgets and Cost Anomaly Detection and cost allocation tags which are standard tools for attributing and alerting on infrastructure spend including GPU instances.

### 11.3 Google Cloud

Google Cloud can export detailed billing data to BigQuery where teams join it with application logs to compute cost per feature.

### 11.4 OpenCost

OpenCost is a CNCF project that measures Kubernetes cost by namespace and workload so GPU heavy model servers can be charged to the right team.

### 11.5 LiteLLM

LiteLLM is an open source LLM gateway that tracks spend per key and team and can enforce budgets across many model providers.

### 11.6 FinOps Foundation

The FinOps Foundation publishes cloud cost management practices and the FOCUS specification which gives billing data from different clouds a common format.

### 11.7 Production architecture

A typical setup sends all model calls through a gateway that records usage and cost and enforces budgets. Infrastructure is tagged and billing exports land in a warehouse. Real time cost panels and daily unit cost reports are reviewed by engineering and finance together.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add cost tracking to an LLM feature so you can answer what one request costs and which feature spends most and whether today is unusual.

### 12.2 Step-by-step implementation

1. Read token usage from each model response in your app.
2. Create a dated price table and compute cost per call as in section 6.1.
3. Record a cost counter by model and feature as in section 7.1 and write cost and tenant into request logs.
4. Build a Grafana panel for spend per feature per hour and a table of cost per request.
5. Add a daily anomaly check like section 6.2 that alerts when a feature spends more than twice its weekly average.
6. Compare one week of estimates with the provider invoice and explain any gap.

### 12.3 Production-ready approach

A production ready setup captures cost for every call through a shared client or gateway and reconciles estimates with bills weekly. It enforces per tenant limits that match pricing plans and alerts on both budget thresholds and sudden anomalies.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include using an outdated price table and counting only successful calls while failed calls that still consumed tokens are ignored. Another is double counting when both the gateway and the application record the same call.

### 13.2 Debugging techniques

When cost jumps split it by model and feature and tenant first. Then compare average input and output tokens per request before and after the jump. A rise in input tokens points to prompt or retrieval changes. A rise in requests per user session points to loops or retries.

### 13.3 Monitoring

Watch total spend per day and cost per request by feature and tokens per request. Treat a sustained rise in cost per request as seriously as a rise in error rate.

### 13.4 Logging

Log model and token counts and estimated cost and tenant with each request. Log deploys and prompt version changes so cost changes can be matched to them.

### 13.5 Security

Leaked API keys are a direct cost risk because anyone can spend on your account. Store keys in a secrets manager and rotate them and use per project keys with spend limits. Rate limits and per user budgets also stop abuse from draining your budget.

### 13.6 Cost optimization

Use the numbers to decide. Move features with high volume and simple tasks to smaller models. Self host only when your GPUs will stay busy. Revisit choices when providers change prices.

---

## 14. Summary

### 14.1 Key takeaways

- LLM cost moves with every token so measure it per call and not from the monthly bill.
- Attribute spend to model and feature and tenant and track cost per request.
- Self hosted GPUs are cheap per token only when well utilised.
- Budgets and anomaly alerts catch runaway spend early.

### 14.2 Important points to remember

- Output tokens usually cost more than input tokens.
- Keep tenant and user IDs out of metric labels and analyse them from logs.
- Reconcile estimates with real bills regularly.
- The next lesson covers Error Monitoring which catches failures quickly and reveals retries that waste money.

### 14.3 Quick revision

Cost Monitoring turns token usage and infrastructure bills into spend per model and feature and tenant and watches cost per request for jumps. Budgets and alerts stop surprises. The next lesson covers Error Monitoring which catches failures quickly and reveals retries that waste money.

