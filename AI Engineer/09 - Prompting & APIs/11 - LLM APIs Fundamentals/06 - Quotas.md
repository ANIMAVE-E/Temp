# Quotas

*AI Engineer › Prompting & APIs › LLM APIs Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/quotas

The previous lessons covered authentication API keys and rate limiting all controlling access to an LLM API. This lesson covers quotas a related but distinct concept: the total usage allotment an account is limited to over a longer billing or plan period.

![An account with a set usage allotment usage tracked against that allotment over time resulting in access restricted once the quota is reached](../images/quotas/1785909872502-464044703.png)

*This is exactly what a quota controls: the total usage an account can consume over a longer period before access gets restricted.*

---

## 1. Introduction

### 1.1 What is it?

A quota is the total amount of usage an account or project is allowed over a longer period such as a day or a month. It can be counted in tokens or requests or money. Rate limits from the previous lesson control how fast you can go. Quotas control how far you can go in total.

Quotas show up in three common forms. Prepaid credits that run out. Spending limits or budgets that you or the provider set. And daily or monthly usage allowances on free tiers and cloud platforms.

### 1.2 Why does it exist?

Providers use quotas to manage risk and capacity on each account. Users rely on them to keep spending predictable. A monthly budget means a bug or a leaked key cannot quietly cost more than you planned.

### 1.3 Why should you learn it?

When a quota runs out every request fails until someone adds credits or raises the limit. Unlike a rate limit this does not fix itself in a few seconds. Knowing how quotas work helps you set alerts early and tell a quota error apart from a rate limit error.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A mobile phone plan with a monthly data allotment limits total usage over the whole month separate from any short-term speed throttling during peak hours. A quota plays that same monthly total-usage role for an LLM API account.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's application unexpectedly stopped working mid-month and they discovered they had hit their account's monthly quota without realizing it. Monitoring quota usage proactively would have let them upgrade or adjust before the interruption.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Rate limiting from the previous lesson controls short term pacing. Quotas control the bigger picture which is total usage over a much longer period. You need both to keep an LLM app running and its costs under control.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Quota | A total usage allotment permitted over a longer period such as a day or a month |
| Prepaid credits | Money added to an account in advance. Usage is deducted until the balance reaches zero |
| Spend limit or budget | A cap on how much an organisation or project can spend in a month |
| Daily allowance | A requests per day limit common on free tiers that resets once a day |
| Usage tracking | Monitoring cumulative usage against the quota over time |
| Quota exhaustion | Reaching the full quota so requests are rejected until it resets or is raised |
| insufficient_quota | The error code OpenAI returns with a 429 when an account has no credits left or has hit its limit |

### 3.2 Fundamental principles

Rate limiting controls requests over a short time window. Quotas instead cap total usage over a longer billing or plan period.

![Rate limiting controlling requests over a short time window compared with quotas capping total usage over a longer billing or plan period](../images/quotas/1785909874668-210507983.png)

*This comparison shows exactly why quotas and rate limiting are distinct concepts each addressing a different scale of usage control.*

### 3.3 Important components

- An allotted amount like prepaid credits or a monthly spend limit or a daily request allowance.
- Usage tracking on the provider side shown in the usage dashboard and in the usage field of each response.
- Alerts at chosen thresholds such as 50 and 80 and 95 percent.
- A restriction that rejects requests once the quota is exhausted.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - An account gets assigned a usage quota for a period.
> - Every request consumes against that quota.
> - The provider tracks cumulative usage over time.
> - Requests get blocked or throttled once the quota is reached.

### 4.2 Internal processing

Every successful request reports how many tokens it used. Providers multiply those tokens by the model's price and add the result to your running total for the period. When the total reaches the limit or the credit balance hits zero new requests are refused.

![Account assigned a usage quota for a period every request consuming against that quota provider tracking cumulative usage over time requests blocked or throttled once quota reached](../images/quotas/1785909876334-700398915.png)

*This flow is exactly how quotas govern an account's total usage over a longer period distinct from moment-to-moment rate limiting.*

The confusing part is the error. OpenAI returns HTTP 429 for both rate limits and an exhausted quota. The error code insufficient_quota tells you it is a quota problem. Retrying a quota error will never succeed until you add credits or raise the limit. Other providers describe the cause in the error message.

### 4.3 Data flow

Common types of quota include prepaid credit balances and monthly spend limits per organisation or project and daily request allowances on free tiers. Cloud platforms such as Amazon Bedrock and Azure OpenAI also assign per model quotas for each region.

![Common types of API quotas including monthly token or request allotment a spending cap limiting total dollar cost and per-model or per-feature allotment](../images/quotas/1785909878337-285048104.png)

*Recognizing these common types is exactly what helps plan and monitor an application's total resource usage against its actual account limits.*

| Rate limit | Quota |
|---|---|
| Counts usage per minute or per day | Counts total usage per month or until credits run out |
| Recovers on its own within seconds or minutes | Recovers only when the period resets or someone adds credits or raises the limit |
| Fix with backoff and pacing | Fix with budgets and alerts and billing changes |
| HTTP 429 with a rate limit message | Often HTTP 429 too but with a quota or billing message such as insufficient_quota |

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application making ongoing API requests has its cumulative usage tracked against the account's quota by the provider. A usage dashboard shows remaining quota available letting the application adjust behavior or upgrade before hitting the limit.

![An application making ongoing API requests provider tracking cumulative usage against the account's quota usage dashboard showing remaining quota application adjusting or upgrading before hitting the limit](../images/quotas/1785909880396-543191605.png)

*This end-to-end view is exactly how a well-managed application avoids being unexpectedly interrupted by hitting an account quota.*

### 5.2 Component interaction

- The previous lesson Rate Limiting covered the short term speed limits that sit alongside quotas.
- The next lesson SDKs covers the official libraries that make calling an LLM API easier and expose usage and errors in a structured way.
- Cost Optimization in Module 6 Prompt Optimization showed how shorter prompts and smaller models stretch the same quota further.

### 5.3 Scalability considerations

Quotas do not grow automatically with your traffic. A launch that doubles your users can double your spend in a week. Plan budgets per month and per project and review them before big launches. On cloud platforms request quota increases early because approvals can take time.

### 5.4 Where it fits in production

Production applications monitor quota usage continuously alerting well before exhaustion to avoid an unplanned service interruption.

---

## 6. Examples

### 6.1 Beginner example

A free tier Gemini key with a small requests per day allowance stops working in the afternoon because a test script ran in a loop all morning. Nothing is wrong with the code. The daily allowance is used up and resets the next day. The same thing happens on a paid OpenAI account when prepaid credits run out.

The code below shows how to tell a quota error from a normal rate limit error with the OpenAI SDK. It needs a real key so no output is shown.

```python
from openai import OpenAI, RateLimitError

client = OpenAI()

try:
    response = client.responses.create(model="gpt-5-mini", input="Explain quotas in two lines")
    print(response.output_text)
except RateLimitError as error:
    if error.code == "insufficient_quota":
        print("Out of credits or over the budget. Add credits or raise the limit. Retrying will not help.")
    else:
        print("Too many requests this minute. Wait and retry with backoff.")
```

error.code is filled in from the error body returned by the API. A plain rate limit error has a different code so the else branch handles it.

### 6.2 Intermediate example

Every response includes a usage field. Reading it lets you track spend in your own code without waiting for the dashboard. The prices below are example values per million tokens. Always check the provider's pricing page for the model you use.

```python
from openai import OpenAI

PRICE_PER_MILLION = {"input": 0.25, "output": 2.00}

client = OpenAI()
response = client.responses.create(model="gpt-5-mini", input="Explain quotas in two lines")

usage = response.usage
cost = (usage.input_tokens * PRICE_PER_MILLION["input"] + usage.output_tokens * PRICE_PER_MILLION["output"]) / 1_000_000
print("input tokens:", usage.input_tokens)
print("output tokens:", usage.output_tokens)
print(f"cost: ${cost:.6f}")
```

Store these numbers per user or per feature in your database and you can see exactly where your quota is going.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production team sets a monthly budget on each provider project with email alerts at 50 and 80 percent. Inside the app a budget guard tracks spend per feature from the usage field of each response. When a feature crosses its share the app switches it to a cheaper model or pauses non urgent jobs so the main product keeps working until the month resets.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a budget guard that tracks spend from token usage and blocks a job before it would cross the monthly budget. It also fires each alert level once. The prices are example values.

```python
PRICE_PER_MILLION = {"input": 0.25, "output": 2.00}


class BudgetGuard:
    def __init__(self, monthly_budget_usd, alert_levels=(0.5, 0.8, 0.95)):
        self.budget = monthly_budget_usd
        self.spent = 0.0
        self.pending_alerts = list(alert_levels)

    def cost(self, input_tokens, output_tokens):
        return (input_tokens * PRICE_PER_MILLION["input"] + output_tokens * PRICE_PER_MILLION["output"]) / 1_000_000

    def allow(self, input_tokens, max_output_tokens):
        return self.spent + self.cost(input_tokens, max_output_tokens) <= self.budget

    def record(self, input_tokens, output_tokens):
        self.spent += self.cost(input_tokens, output_tokens)
        crossed = [level for level in self.pending_alerts if self.spent >= level * self.budget]
        self.pending_alerts = [level for level in self.pending_alerts if level not in crossed]
        return crossed


if __name__ == "__main__":
    guard = BudgetGuard(monthly_budget_usd=1.00)
    for job in range(1, 6):
        if not guard.allow(input_tokens=400_000, max_output_tokens=60_000):
            print(f"job {job} blocked: would exceed the ${guard.budget:.2f} budget")
            continue
        alerts = guard.record(input_tokens=400_000, output_tokens=60_000)
        print(f"job {job} ran, spent ${guard.spent:.2f}")
        for level in alerts:
            print(f"  alert: crossed {level:.0%} of the monthly budget")
```

Output:

```text
job 1 ran, spent $0.22
job 2 ran, spent $0.44
job 3 ran, spent $0.66
  alert: crossed 50% of the monthly budget
job 4 ran, spent $0.88
  alert: crossed 80% of the monthly budget
job 5 blocked: would exceed the $1.00 budget
```

### 7.2 Code explanation

- cost converts input and output tokens into dollars using prices per million tokens. Output tokens usually cost several times more than input tokens.
- allow checks the worst case cost before a job starts using max_output_tokens so a job cannot push spend past the budget.
- record adds the real cost after the job and returns any alert levels that were just crossed. Each level fires only once.
- Each job costs $0.22. After job 4 the spend is $0.88 so job 5 would reach $1.10 and is blocked before it runs.

### 7.3 Best coding practices

- Set spend limits and alerts in the provider console as well as in your code. The console limit still protects you if your code has a bug.
- Handle quota errors separately from rate limit errors and never retry them in a loop.
- Record token usage from every response with the user and feature that caused it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Provider usage dashboards and usage APIs such as the OpenAI Usage and Costs API give accurate spend data.
- The official SDKs expose a usage object on every response with input and output token counts.
- LLM gateways such as LiteLLM Proxy can enforce budgets per team or per virtual key.

### 8.2 Frameworks

Observability platforms such as Langfuse and LangSmith record token usage and cost per request. Monitoring and observability are covered later in Module 19 API Production Concepts.

### 8.3 Tools

Cloud budget tools such as AWS Budgets and Google Cloud budget alerts and Azure Cost Management send alerts when spending on Bedrock or Vertex AI or Azure OpenAI crosses a threshold.

### 8.4 When to use each

Monitor quota usage for any production application with meaningful ongoing API usage especially those on a fixed or capped plan.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Quotas give predictable bounded control over total usage and cost for both providers and users.
- Monitoring quota usage proactively prevents unplanned service interruptions.

### 9.2 Drawbacks

- A quota that is too restrictive for actual usage needs can interrupt a growing application unexpectedly.
- Tracking quota usage accurately requires ongoing monitoring effort.

### 9.3 Trade-offs

Quotas trade some flexibility for predictable bounded control over total usage and cost a trade-off worth actively managing rather than ignoring.

### 9.4 Common mistakes

- Not monitoring quota usage until requests unexpectedly start failing.
- Retrying insufficient_quota errors as if they were rate limits.
- Running test scripts against the production project so they eat the production budget.
- Underestimating quota needs before a launch or a large batch job.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice monitors quota usage continuously with proactive alerting well before an account approaches its limit.

### 10.2 Optimization techniques

Make a fixed quota go further with the techniques from Cost Optimization in Module 6. Use shorter prompts and smaller models for simple tasks. Cache repeated answers. Send offline work through the Batch API which costs less per token.

### 10.3 Performance recommendations

Plan quota needs ahead of expected growth requesting an increase proactively rather than reactively after hitting a limit.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini API free tier has requests per day limits that reset daily. Paid usage is billed to a Google Cloud project where you can set budget alerts.

### 11.2 OpenAI

OpenAI accounts usually run on prepaid credits. Organisation owners can set monthly budgets and alert thresholds and projects can have their own budgets. When credits run out the API returns 429 with the code insufficient_quota.

### 11.3 Meta

When you use open Llama models through a host such as Groq or Together AI the quota and billing are set by that host. If you self host Llama there is no provider quota but your own GPU budget becomes the limit.

### 11.4 Anthropic

Anthropic sets a monthly spend limit for each usage tier and organisations can set lower limits for each workspace. Credits are prepaid and usage stops when the balance or the limit is reached.

### 11.5 Amazon

Amazon Bedrock manages per model quotas for each account and region through AWS Service Quotas. You can view them and request increases there.

### 11.6 Microsoft

Azure OpenAI gives each subscription a tokens per minute quota per model and region. You split that quota across your deployments so one deployment can be given more capacity than another.

### 11.7 Production architecture

A typical production setup has separate projects for development and production. Each has its own spend limit and alerts at several thresholds. The app tracks usage per feature and has a clear plan for what to switch off or downgrade if a budget runs low.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small quota tracking tool that monitors cumulative usage and warns when approaching a defined threshold.

### 12.2 Step-by-step implementation

1. Set a small monthly budget for a sample application.
2. Use the BudgetGuard from section 7 and feed it the usage from real or simulated responses.
3. Add alerts at 50 and 80 and 95 percent and print or email them.
4. Run jobs until the guard blocks one and confirm the alert levels fire once each.
5. Set a matching budget and alert in the provider console and compare its numbers with yours after a day.

### 12.3 Production-ready approach

A production-ready approach uses the provider's official usage tracking sets proactive alert thresholds and plans quota increases ahead of expected growth.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is treating every 429 the same way. The app retries an insufficient_quota error forever and fills the logs while users see spinners. Another is an app that fails with a vague message so the team spends hours debugging code when the real cause was an empty credit balance.

### 13.2 Debugging techniques

When requests suddenly start failing read the error code and message first. Then check the billing page for the credit balance and the limits page for the monthly spend limit. Quota exhaustion is common and easy to overlook.

### 13.3 Monitoring

Monitor quota usage as a first-class metric with proactive alerts at meaningful thresholds like 50 80 and 95 percent of the allotment.

### 13.4 Logging

Log quota-related errors distinctly from other API failures making it clear when an issue stems from exhaustion rather than a genuine service problem.

### 13.5 Security

Be aware that a compromised API key can rapidly exhaust a quota through unauthorized use making key security directly relevant to quota management.

### 13.6 Cost optimization

Quotas often directly correspond to spending limits making quota monitoring an essential part of overall cost management.

---

## 14. Summary

### 14.1 Key takeaways

- A quota caps total usage or spending over a longer period such as a day or a month.
- Rate limits control speed while quotas control the total.
- OpenAI signals an exhausted quota with a 429 whose code is insufficient_quota. Retrying will not help.
- Budgets and alerts in the provider console plus usage tracking in code prevent surprise outages.

### 14.2 Important points to remember

- Monitor quota usage continuously with proactive alerts.
- Plan quota needs ahead of expected application growth.
- The next lesson covers SDKs official libraries that make calling an LLM API easier.

### 14.3 Quick revision

A quota is the total usage allotment an account is permitted over a longer period distinct from short-term rate limiting requiring proactive monitoring to avoid unplanned interruptions. The next lesson covers SDKs official libraries that make calling an LLM API easier.

