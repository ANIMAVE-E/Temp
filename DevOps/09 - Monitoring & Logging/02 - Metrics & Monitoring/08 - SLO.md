# SLO

*Monitoring & Logging › Metrics & Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-slo

Samar was a senior SRE at a bill payments app in Gurugram. People used it to pay electricity bills, recharge phones and pay credit card dues over UPI, and the bill pay API served about 1.2 crore requests a month. After a bad outage the previous year, a vice president had announced a goal in an all hands meeting: "99.99% uptime, no excuses."

Nobody had done the maths. A 99.99% target over 30 days allows about 4.3 minutes of full outage. In October alone, three releases caused incidents adding up to 95 minutes. The product team wanted weekly releases for the festive season. The operations team wanted a release freeze until "things were stable". Every Monday meeting turned into an argument, and the pager made it worse: it fired on every small 5xx spike, about 60 times a week, and most of those pages needed no action.

Samar already had good SLIs from the previous topic: the share of bill pay requests that were not 5xx, and the share that finished within 1 second. What was missing was an agreed target and a rule for what happens when the service misses it. That is exactly what a Service Level Objective gives you.

![Map of this topic. A black header node reads SLO and points to six parts in two rows. First row: What an SLO is, a target on an SLI. Error budgets, room to take risks. Target and window, how many nines and how long. Second row: Burn rate alerts, page on real danger. SLOs at work, Samar's release fights end. Interview questions, what they really ask.](../images/monitoring-logging-slo/1796025704905-714070348.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an SLO Actually Is

> 💡 **In one line**
> 
> A Service Level Objective (SLO) is a target value for an SLI over a time window, such as "99.9% of bill pay requests are not 5xx over 30 rolling days", that the team agrees is good enough for its users.

An SLI says what the service is doing. An SLO says what it *should* be doing. It is an internal goal owned by the engineering and product teams together. It is not a contract with customers; that is the SLA, the next topic.

Every SLO has three parts, and leaving out any one makes it useless:

- **The SLI:** exactly what is measured, for example non 5xx requests at the ingress divided by all valid requests.
- **The target:** the percentage you aim for, such as 99.9%.
- **The window:** the period you judge it over, such as the last 30 days.

"Our API should be reliable" is a wish. "99.9% of bill pay requests succeed over 30 rolling days" is an SLO, because anyone can check it with a query and get the same answer.

---

## 2. How Many Nines: Targets and What They Allow

Each extra nine sounds small and costs a lot. This table shows how much full outage each target allows over a 30 day window.

| SLO target | Error budget | Full outage allowed in 30 days | What it usually needs |
|---|---|---|---|
| 99% | 1% | 432 minutes (7.2 hours) | A single server and manual deploys can manage |
| 99.5% | 0.5% | 216 minutes (3.6 hours) | Health checks and basic redundancy |
| 99.9% | 0.1% | 43.2 minutes | Multiple zones, automated rollbacks, good alerts |
| 99.95% | 0.05% | 21.6 minutes | Careful canary releases and fast on call response |
| 99.99% | 0.01% | 4.3 minutes | Multi region design and almost fully automated recovery |

Minutes are just an easy way to picture it. For a request based SLO the budget is really a count of bad requests. With 1.2 crore requests a month, a 99.9% SLO allows 12,000 failed requests, whether they come as one 40 minute outage or as a slow trickle all month.

#### Choosing the target

- **Start from data:** measure the SLI for a few weeks first. If you are at 99.7% today, a 99.99% SLO is a fantasy.
- **Respect your dependencies:** if the payment network you call is often slower or less available than your target, you cannot beat it without fallbacks.
- **Ask what users notice:** a nightly report job can live with 99%; a payment API cannot.
- **Never pick 100%:** it leaves zero room for any deploy, any migration or any bad luck, so every change becomes a violation.

---

## 3. Error Budgets: The Idea That Ends the Argument

The gap between 100% and the SLO is the **error budget**. It is the amount of unreliability the team has agreed is acceptable. The clever part is what you do with it: you spend it.

![Flow of how an error budget drives decisions. A black node at the top shows an SLO of 99.9% over 30 rolling days. It leads to a yellow node, an error budget of 0.1%, or 12,000 failed requests. That leads to a yellow decision node, budget left, checked every day. If yes, the team ships and experiments, with releases, migrations and chaos tests. If no, the team freezes risky changes and fixes reliability first.](../images/monitoring-logging-slo/1796025705753-533663300.png)

*The budget turns a feelings based argument into a number everyone can see.*

While budget remains, the team ships features, runs migrations and tries risky experiments. When the budget is gone, the team slows down and works on reliability until it recovers. Product and operations no longer argue about whether the service is "stable enough". The number answers it.

> **Note**
> 
> A rolling 30 day window means the budget recovers slowly as old bad days drop out of the window. A calendar month window resets on the 1st, which can tempt a team to take big risks on the 28th. Most SRE teams prefer a rolling window for alerting and use calendar months only for reports.

---

## 4. Tracking the Budget in Prometheus

Samar's services expose a standard `http_requests_total` counter with a `code` label. The first step is a set of recording rules that store the error ratio over several windows. The alerts in the next section use them.

```yaml
groups:
  - name: billpay-slo-ratios
    rules:
      - record: job:slo_errors:ratio_rate5m
        expr: |
          sum by (job) (rate(http_requests_total{job="billpay",code=~"5.."}[5m]))
          /
          sum by (job) (rate(http_requests_total{job="billpay"}[5m]))
      - record: job:slo_errors:ratio_rate30m
        expr: |
          sum by (job) (rate(http_requests_total{job="billpay",code=~"5.."}[30m]))
          /
          sum by (job) (rate(http_requests_total{job="billpay"}[30m]))
      - record: job:slo_errors:ratio_rate1h
        expr: |
          sum by (job) (rate(http_requests_total{job="billpay",code=~"5.."}[1h]))
          /
          sum by (job) (rate(http_requests_total{job="billpay"}[1h]))
      - record: job:slo_errors:ratio_rate6h
        expr: |
          sum by (job) (rate(http_requests_total{job="billpay",code=~"5.."}[6h]))
          /
          sum by (job) (rate(http_requests_total{job="billpay"}[6h]))
```

*billpay-slo-ratios.rules.yml: the error ratio, which is 1 minus the availability SLI, over four windows.*

To see how much budget is left in the 30 day window, divide the bad ratio by the allowed ratio (0.001 for 99.9%) and subtract from 1. Samar ran it against Prometheus on its default port 9090:

```bash
curl -s -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=1 - ((sum(increase(http_requests_total{job="billpay",code=~"5.."}[30d])) / sum(increase(http_requests_total{job="billpay"}[30d]))) / 0.001)' \
  | jq -r '.data.result[0].value[1]'
```

The output is the fraction of budget remaining. On the first day Samar ran it, it looked like this; your number will differ.

```plaintext
0.3825
```

So 38% of the budget was left: about 7,400 of the 12,000 allowed failures had already been used in the last 30 days. A negative value would mean the SLO was already missed. Querying 30 days of raw counters is heavy on a big Prometheus, so teams often build this from a recording rule or use a generator such as Sloth or Pyrra, which create all these rules from a short SLO spec.

---

## 5. Burn Rate Alerts: Page When the Budget Is in Danger

Paging on every 5xx spike was why Samar's team got 60 pages a week. An SLO gives a better rule: page only when errors are eating the budget fast enough to matter. That speed is the **burn rate**.

- **Burn rate 1:** you are using the budget at exactly the rate that would finish it at the end of the 30 days.
- **Burn rate 14.4:** you are using it 14.4 times too fast. One hour at this rate eats 2% of a 30 day budget, and the whole budget goes in about two days.
- **Threshold:** burn rate times the allowed error ratio. For 99.9%, a burn rate of 14.4 means an error ratio above 1.44%.

The SRE Workbook recommends checking each burn rate over two windows: a long one so a tiny blip does not page, and a short one so the alert stops soon after the problem is fixed.

![Flow of a multi window burn rate alert in two rows. Top row: errors rise as the 5xx ratio goes up, then the long window check, the 1 hour error ratio is over 1.44 percent, then the short window check, the 5 minute ratio is also over 1.44 percent. Both checks are yellow. Bottom row: the on call engineer is paged in black because 2 percent of the budget is gone, and the alert clears fast once the short window recovers.](../images/monitoring-logging-slo/1796025706492-574393233.png)

*Both windows must agree before anyone is woken up.*

```yaml
groups:
  - name: billpay-slo-alerts
    rules:
      - alert: BillpayErrorBudgetFastBurn
        expr: |
          job:slo_errors:ratio_rate1h{job="billpay"} > (14.4 * 0.001)
          and
          job:slo_errors:ratio_rate5m{job="billpay"} > (14.4 * 0.001)
        labels:
          severity: page
        annotations:
          summary: "Bill pay is burning its 30 day error budget 14x too fast"
      - alert: BillpayErrorBudgetSlowBurn
        expr: |
          job:slo_errors:ratio_rate6h{job="billpay"} > (6 * 0.001)
          and
          job:slo_errors:ratio_rate30m{job="billpay"} > (6 * 0.001)
        labels:
          severity: page
        annotations:
          summary: "Bill pay is burning its 30 day error budget 6x too fast"
```

*billpay-slo-alerts.rules.yml: a fast burn and a slow burn alert, both for a 99.9% SLO.*

| Burn rate | Long window | Short window | Budget used when it fires | Action |
|---|---|---|---|---|
| 14.4 | 1 hour | 5 minutes | 2% | Page |
| 6 | 6 hours | 30 minutes | 5% | Page |
| 1 | 3 days | 6 hours | 10% | Ticket for working hours |

Check both rule files with `promtool check rules` before you load them.

---

## 6. Samar's Error Budget Policy

An SLO without a policy is just a nicer graph. Samar wrote a one page error budget policy and got both the head of product and the head of engineering to sign it. These were the steps that went into it.

1. **Agree the SLOs:** 99.9% of bill pay requests not 5xx, and 99% finishing within 1 second, both over 30 rolling days.
2. **Publish the budget:** a Grafana panel showing budget remaining, visible to everyone including product managers.
3. **Above 25% left:** normal weekly releases.
4. **Below 25% left:** releases need a canary and an on call engineer watching.
5. **Budget gone:** only reliability fixes and security patches ship until the 30 day SLI is back above 99.9%.
6. **One incident eats more than 20%:** a blameless post mortem with at least one action item that is tracked to done.

The policy was tested in December. A database migration and a bad config push used up 91% of the budget in a week. Releases paused for six days while the team added automatic rollback on failed health checks. Nobody argued, because the rule had been agreed in advance. Pages dropped from about 60 a week to 3, and all 3 needed action.

> 💡 **What changed**
> 
> Nobody worked harder and no servers were added. The team replaced an impossible 99.99% wish with a 99.9% target that users were happy with, and turned the gap into a shared budget. Speed and reliability stopped being opinions and became one number.

---

## 7. Common Myths

**✅ Pros**

- Reality: the right target is the lowest one that keeps users happy, because each nine costs far more.
- Reality: an SLO is an internal goal; the customer facing promise is the SLA, and it is usually looser.
- Reality: an unused budget often means the team is moving too slowly or the target is too low.
- Reality: SLOs should be reviewed every quarter as traffic, users and architecture change.

**❌ Cons**

- Myth: a higher SLO is always better, so aim for 99.99% or more.
- Myth: an SLO and an SLA are the same thing.
- Myth: a full error budget at month end is a perfect result.
- Myth: once an SLO is set, it never changes.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Setting a 100% or 99.99% target by feel | Every deploy breaks the SLO and people stop caring | Measure the SLI first, then pick an honest target |
| SLO with no window | Nobody can say whether it was met | Always state the window, such as 30 rolling days |
| No error budget policy | Missing the SLO changes nothing | Write and sign what happens at each budget level |
| Alerting on raw error spikes | Dozens of pages for blips that do not matter | Use multi window burn rate alerts |
| Too many SLOs per service | Nobody watches any of them | Two or three per critical user journey |

---

## 9. Interview Questions on This Topic

SLOs and error budgets are a favourite topic in SRE interviews, and senior DevOps rounds ask about burn rate alerts more and more.

| Question | What a strong answer includes |
|---|---|
| What is an SLO? | A target on an SLI over a window, internal, agreed by product and engineering |
| What is an error budget? | 100% minus the SLO, spent on releases and risk, with a policy when it runs out |
| How much downtime does 99.9% allow? | About 43 minutes in 30 days, or 0.1% of requests for a request based SLO |
| Why not aim for 100%? | Users cannot tell, dependencies are not 100%, and it blocks every change |
| How do you alert on an SLO? | Multi window burn rate alerts, such as 14.4 over 1 hour and 5 minutes |

#### A weak answer and a strong one

> An SLO is our uptime goal. We try to keep it at 100% and alert when errors go above a threshold.

> An SLO is a target on an SLI over a window, for example 99.9% of bill pay requests not 5xx over 30 rolling days. The 0.1% gap is our error budget, about 12,000 failed requests a month for us. We alert with multi window burn rates, 14.4 over 1 hour and 5 minutes, and a signed policy pauses risky releases when the budget runs out. That cut our pages from about 60 a week to 3.

The strong answer states all three parts of an SLO, turns the target into a budget, explains how alerting uses it and closes with a measured result.

---

## 10. Try This Today

Work out error budgets for your own service in 10 minutes with a tiny Python script. It runs anywhere Python 3 is installed and needs no cloud account.

```python
import sys

target = float(sys.argv[1])
days = int(sys.argv[2]) if len(sys.argv) > 2 else 30
requests = int(sys.argv[3]) if len(sys.argv) > 3 else 0

budget = 1 - target / 100
minutes = days * 24 * 60 * budget
print(f"SLO {target}% over {days} days")
print(f"Error budget: {budget:.2%} of events")
print(f"Full outage allowed: {minutes:.1f} minutes")
if requests:
    print(f"Failed requests allowed: {requests * budget:,.0f} of {requests:,}")
```

*Save as budget.py. Arguments: target percentage, window in days and monthly request count.*

```bash
python3 budget.py 99.9 30 12000000
```

```plaintext
SLO 99.9% over 30 days
Error budget: 0.10% of events
Full outage allowed: 43.2 minutes
Failed requests allowed: 12,000 of 12,000,000
```

- **Then:** run it for 99.99% and see the 4.3 minutes Samar's vice president had asked for.
- **Then:** pick one service you know, estimate its monthly requests and write one SLO sentence with all three parts.
- **Bonus:** load the recording and alert rules above into a local Prometheus container and run `promtool check rules` on them.

---

## 11. Key Takeaways

- An SLO is a target on an SLI over a window, and it needs all three parts to mean anything.
- Each extra nine shrinks the budget by ten times: 99.9% allows about 43 minutes in 30 days, 99.99% only about 4.
- The error budget is 100% minus the SLO, and it is meant to be spent on releases and experiments.
- Multi window burn rate alerts page only when the budget is really at risk, which cuts noisy pages.
- A signed error budget policy turns a missed SLO into a clear action instead of an argument.
- Next up is **SLA**, which turns a service level into a contract with customers, with credits and penalties when it is missed.
