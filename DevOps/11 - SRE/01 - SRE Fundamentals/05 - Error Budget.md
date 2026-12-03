# Error Budget

*SRE › SRE Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-error-budget

Ira was an SRE at a stock broking app in Mumbai with about 2.4 million active traders. The busiest minutes of the day were 9:15 to 9:30 AM, when the market opened and the order API took a third of its daily traffic. In October, three releases went out on market days. Each one caused a burst of failed orders at open, adding up to about 61 minutes of errors across the month.

The weekly review turned into the same fight every time. The product head wanted releases every week because a competitor had just launched options baskets. The platform lead wanted a full freeze until January. Both had a point, and neither had a number. One meeting ran for 90 minutes and ended with "let us be careful", which meant nothing to anyone.

Ira had already written an SLO for the order API: 99.9% of requests succeed over a rolling 30 days. What was missing was the step that turns an SLO into decisions. That step is the error budget.

![Map of this topic. A black header node, Error Budget, points to a dashed box of six parts. What it is, the failure you can afford. Calculating the budget, in minutes and requests. Measuring spend with Prometheus queries. Burn rate alerts that page before it is gone. Error budget policy, who ships and who freezes. And interview questions, what they really ask.](../images/sre-error-budget/1796025166066-204347675.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Error Budget Is

> 💡 **In one line**
> 
> An error budget is the amount of unreliability an SLO allows over its window, 100% minus the SLO, and a team spends it on purpose on releases and experiments, then slows down when it runs out.

If the SLO says 99.9% of order requests must succeed, then 0.1% may fail. That 0.1% is not a failure of the team. It is room to move: room to deploy, run migrations, try new features and recover from the occasional bad day. Spending it is expected. Overspending it is the signal that reliability needs attention before new features.

The budget does two jobs. It gives developers and SREs one shared number instead of opinions, and it gives a clear trigger for changing behaviour. Without a budget, an SLO is just a number on a dashboard that nobody acts on.

---

## 2. Calculating the Budget

There are two common ways to express the budget. Both come from the same SLO.

|  | Time based budget | Request based budget |
|---|---|---|
| Question it answers | How many minutes of full outage can we afford? | How many failed requests can we afford? |
| 99.9% over 30 days | 43.2 minutes | 0.1% of all requests in the window |
| Best for | Explaining to managers and customers | Busy APIs where traffic is uneven |
| Weak spot | Treats 3 AM and market open as equal | Needs good request counting |
| Used by Ira | In the weekly review slide | In the alerts and the policy |

The request based view mattered for Ira, because one minute of failure at 9:15 AM hurt far more traders than one minute at midnight. This script works out the budget from the request count.

```bash
#!/usr/bin/env bash
set -euo pipefail
slo="${1:-99.9}"
requests="${2:-48000000}"
failed="${3:-31200}"
awk -v s="$slo" -v r="$requests" -v f="$failed" 'BEGIN {
  allowed = r * (100 - s) / 100
  printf "SLO                : %s%%\n", s
  printf "Requests in window : %d\n", r
  printf "Allowed failures   : %.0f\n", allowed
  printf "Failed so far      : %d\n", f
  printf "Budget spent       : %.1f%%\n", f / allowed * 100
  printf "Budget remaining   : %.1f%%\n", (1 - f / allowed) * 100
}'
```

*Saved as budget.sh and run as `bash budget.sh 99.9 48000000 31200`: SLO, requests in the window and failed requests so far.*

```plaintext
SLO                : 99.9%
Requests in window : 48000000
Allowed failures   : 48000
Failed so far      : 31200
Budget spent       : 65.0%
Budget remaining   : 35.0%
```

With 48 million order requests a month, the order API may fail 48,000 of them. By mid November, 31,200 had already failed, so 65% of the budget was gone with half the month still to come.

> **Note**
> 
> Use a rolling window, such as the last 30 days, rather than a calendar month. With a calendar month the budget resets on the 1st, and a team can be tempted to ship risky changes on the 30th because "it resets tomorrow".

---

## 3. Measuring Spend With Prometheus

In production you do not count by hand. Prometheus records the error ratio over several windows, and alerts and dashboards read those recorded series. The naming style below, `level:metric:operations`, follows the Prometheus recording rule convention.

```yaml
groups:
  - name: orders-slo-recording
    rules:
      - record: job:slo_errors_per_request:ratio_rate5m
        expr: |
          sum by (job) (rate(http_requests_total{job="orders-api",code=~"5.."}[5m]))
          /
          sum by (job) (rate(http_requests_total{job="orders-api"}[5m]))
      - record: job:slo_errors_per_request:ratio_rate1h
        expr: |
          sum by (job) (rate(http_requests_total{job="orders-api",code=~"5.."}[1h]))
          /
          sum by (job) (rate(http_requests_total{job="orders-api"}[1h]))
```

*Two of the recording rules. The 30m, 6h and 3d rules are identical apart from the window.*

To read the remaining budget for the last 30 days, ask the Prometheus HTTP API directly:

```bash
curl -s http://prometheus.internal:9090/api/v1/query \
  --data-urlencode 'query=1 - (sum(increase(http_requests_total{job="orders-api",code=~"5.."}[30d])) / sum(increase(http_requests_total{job="orders-api"}[30d]))) / 0.001' \
  | jq -r '.data.result[0].value[1]'
```

*Failed share of requests in 30 days, divided by the allowed share (0.001), subtracted from 1. The answer is the fraction of budget left.*

```plaintext
0.3502184779
```

That is the value Ira saw on 15 November: about 35% of the budget left. Put the same query on a Grafana stat panel with thresholds at 50% and 25%, and everyone in the review sees the same number.

---

## 4. Burn Rate: How Fast the Budget Is Going

Knowing what is left is useful. Knowing how fast it is disappearing is what lets you act in time. **Burn rate** is the current error ratio divided by the error ratio the SLO allows. A burn rate of 1 spends the budget exactly over the 30 day window. A burn rate of 10 spends it ten times faster.

| Burn rate | Error ratio at a 99.9% SLO | Whole 30 day budget gone in |
|---|---|---|
| 1 | 0.1% | 30 days |
| 2 | 0.2% | 15 days |
| 6 | 0.6% | 5 days |
| 14.4 | 1.44% | about 50 hours |
| 1000 (full outage) | 100% | about 43 minutes |

The Google SRE Workbook recommends alerting on **multiple windows and multiple burn rates**. A long window proves the problem is significant, and a short window proves it is still happening, so the alert also clears quickly after a fix. The usual starting values page at 14.4x over 1 hour (2% of the monthly budget gone) and 6x over 6 hours (5% gone), and open a ticket at 1x over 3 days (10% gone).

![Burn rate alerting from top to bottom. The orders-api error ratio, recorded over five windows, feeds three detectors side by side. Fast burn at 14.4 times, when both the 1 hour and 5 minute windows are high, highlighted yellow. Medium burn at 6 times, when both the 6 hour and 30 minute windows are high, also yellow. Slow burn at 1 times, when both the 3 day and 6 hour windows are high. Fast and medium burn lead to a black Page node, someone acts now. Slow burn leads to a Ticket node, fix this week.](../images/sre-error-budget/1796025167432-779457395.png)

*Each detector needs a long and a short window to agree, which cuts false pages.*

```yaml
groups:
  - name: orders-slo-burn
    rules:
      - alert: OrdersErrorBudgetFastBurn
        expr: |
          (
            job:slo_errors_per_request:ratio_rate1h{job="orders-api"} > (14.4 * 0.001)
            and
            job:slo_errors_per_request:ratio_rate5m{job="orders-api"} > (14.4 * 0.001)
          )
          or
          (
            job:slo_errors_per_request:ratio_rate6h{job="orders-api"} > (6 * 0.001)
            and
            job:slo_errors_per_request:ratio_rate30m{job="orders-api"} > (6 * 0.001)
          )
        labels:
          severity: page
        annotations:
          summary: "orders-api is burning its 30 day error budget fast"
      - alert: OrdersErrorBudgetSlowBurn
        expr: |
          job:slo_errors_per_request:ratio_rate3d{job="orders-api"} > 0.001
          and
          job:slo_errors_per_request:ratio_rate6h{job="orders-api"} > 0.001
        labels:
          severity: ticket
        annotations:
          summary: "orders-api will spend its whole budget if this continues"
```

*0.001 is the allowed error ratio for 99.9%. Multiply it by the burn rate to get each threshold.*

---

## 5. The Error Budget Policy

Numbers only help if everyone agrees in advance what happens at each level. That agreement is the **error budget policy**, a short document signed by engineering and product leaders. Ira's first version fit on one page.

```plaintext
Service: orders-api
SLO: 99.9% of order requests succeed, rolling 30 days
Budget: 0.1% of requests (about 48,000 a month)

1. More than 50% left: normal releases, never between 9:00 and 9:45 AM on market days.
2. 25% to 50% left: every release goes through a canary with a written rollback plan.
3. Under 25% left: only bug fixes, security patches and reliability work ship.
4. Budget exhausted: release freeze until the 30 day SLI is back above 99.9%.
5. Any single incident that spends more than 20% of the budget gets a postmortem
   with at least one high priority action item.
6. Disagreements go to the CTO. The policy is reviewed every quarter.
```

*A policy file kept next to the service code, so changes to it go through review like code.*

![Error budget policy decision from top to bottom. A yellow node, check remaining budget over a rolling 30 days, leads to three outcomes side by side. More than 50 percent, normal releases. 25 to 50 percent, canary and a rollback plan. Under 25 percent, fixes and reliability only. Under 25 percent leads further down to a black node, budget exhausted, freeze until the SLI recovers.](../images/sre-error-budget/1796025168386-130091765.png)

*The policy turns the remaining budget straight into a release rule.*

Two details make a policy work. First, it is written and signed while everyone is calm, not in the middle of an outage. Second, it cuts both ways: when budget is healthy, the SRE team cannot block a release just because it feels nervous.

---

## 6. Generating the Rules With Sloth

Writing recording rules and burn rate alerts by hand for twenty services is slow and easy to get wrong. **Sloth** is an open source tool that reads a short SLO spec and generates all the Prometheus rules for you, using the multiwindow, multi burn rate method above. OpenSLO is a vendor neutral spec format for the same idea, and managed tools such as Google Cloud Monitoring, Datadog and Grafana Cloud have built in SLO and burn rate features.

```yaml
version: "prometheus/v1"
service: "orders-api"
labels:
  owner: "trading-sre"
slos:
  - name: "requests-availability"
    objective: 99.9
    description: "99.9% of order API requests succeed over 30 days"
    sli:
      events:
        error_query: sum(rate(http_requests_total{job="orders-api",code=~"5.."}[{{.window}}]))
        total_query: sum(rate(http_requests_total{job="orders-api"}[{{.window}}]))
    alerting:
      name: OrdersApiHighErrorRate
      labels:
        team: trading-sre
      annotations:
        summary: "orders-api is spending its error budget too fast"
      page_alert:
        labels:
          severity: page
      ticket_alert:
        labels:
          severity: ticket
```

*Sloth fills in {{.window}} for each window it needs. page_alert and ticket_alert set the labels for the paging and ticket alerts.*

```bash
sloth generate -i slos/orders-api.yaml -o rules/orders-api-slo.yaml
```

*Writes a Prometheus rules file with the SLI recording rules for every window, metadata rules for dashboards and the two alerts.*

---

## 7. Ira's Release Fight, Settled by Data

Ira brought the policy and the dashboard to the next review instead of opinions. This is how the rest of November went.

1. **Agree the SLO and policy:** the product head and platform lead signed the one page policy in a 30 minute meeting.
2. **Show the number:** a Grafana panel showed 35% of the budget left, which put the team in the canary band.
3. **Ship with care:** the options basket release went out on a Wednesday afternoon through a 5% canary with a rollback plan.
4. **Let the canary catch it:** the canary pods failed about 40% of their requests, the canary check compared them with the stable pods and rolled back in four minutes, and the whole episode spent well under 1% of the budget.
5. **Fix and retry:** a missing database index was the cause; the fixed release went out two days later with no error spike.
6. **Review the month:** the order API closed November at 99.93%, inside its SLO with budget to spare.

> 💡 **What changed**
> 
> Nobody won the argument, because there was no argument left. The product team shipped the feature it needed in the same month, and the platform team got a hard rule that would have frozen releases if the budget ran out. The weekly review dropped from 90 minutes to 15, mostly spent reading one number.

---

## 8. Common Myths

**✅ Pros**

- Reality: spending the budget on releases and experiments is the point; an unspent budget can mean the team is too cautious.
- Reality: the budget comes from the SLO, which comes from user needs, so it protects users first.
- Reality: burn rate alerts catch both sudden outages and slow leaks long before the budget is gone.
- Reality: the policy binds both sides; SREs cannot block healthy releases either.

**❌ Cons**

- Myth: a good team never uses its error budget.
- Myth: error budgets are an excuse to accept outages.
- Myth: you only need to look at the budget at the end of the month.
- Myth: the error budget gives SREs a veto over every release.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing the policy after the first freeze | The freeze feels personal and gets overruled | Sign the policy before it is ever needed |
| Using a calendar month window | Risky releases cluster before the reset | Use a rolling 30 day window |
| Alerting on budget remaining alone | The page comes when the budget is already gone | Alert on multiwindow burn rates |
| Counting 4xx client errors as failures | Bad user input spends the budget | Count server side failures such as 5xx and timeouts |
| One budget for every service | A noisy service hides a healthy one | Set an SLO and budget per user journey |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an error budget? | 100% minus the SLO over a window, spent on purpose on change |
| How much budget does 99.9% give in 30 days? | 43.2 minutes, or 0.1% of requests in the window |
| What is burn rate? | Current error ratio divided by the allowed ratio; 1 means it lasts exactly the window |
| Why use multiwindow alerts? | Long window shows significance, short window shows it is still happening |
| What happens when the budget is exhausted? | The agreed policy applies, usually a freeze on risky releases until the SLI recovers |

#### A weak answer and a strong one

> An error budget is how much downtime we are allowed. If we go over it, we stop deploying.

> An error budget is 100% minus the SLO, so 99.9% over 30 days allows 0.1% of requests to fail, about 48,000 out of 48 million for our order API. We track it with Prometheus recording rules, alert on multiwindow burn rates such as 14.4x over 1 hour, and follow a signed policy: normal releases above 50%, canaries between 25 and 50%, fixes only below that. It ended our weekly release arguments.

---

## 11. Try This Today

Work out a real budget in about 30 minutes. Everything here is free.

- **Pick a service:** any API you can see request counts for, at work or in a side project behind a free tier load balancer.
- **Calculate:** run the budget script with your SLO, monthly requests and failed requests, and note the percentage left.
- **Burn rate:** take the error ratio for the last hour and divide it by the allowed ratio. Would a 14.4x alert have fired?
- **Draft a policy:** write the four budget bands and the actions for each in five lines, then share it with one developer for feedback.
- **Optional:** install Sloth from its GitHub releases and run `sloth generate` on the spec above to read the rules it creates.

---

## 12. Key Takeaways

- An error budget is 100% minus the SLO, spent on purpose on releases and experiments.
- 99.9% over 30 days allows 43.2 minutes of full outage, or 0.1% of the requests in the window.
- Burn rate shows how fast the budget is going; multiwindow burn rate alerts page in minutes for real problems and stay quiet for blips.
- A signed error budget policy turns the remaining budget into clear release rules for both developers and SREs.
- Tools like Sloth generate the recording rules and alerts from a short SLO spec.
- Next up is **Toil**, which explains how to spot the manual, repetitive work that eats engineering time and how to measure and cut it.
