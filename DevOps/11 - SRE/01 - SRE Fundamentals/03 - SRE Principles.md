# SRE Principles

*SRE › SRE Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-sre-principles

Riya led a team of four SREs at a quick commerce grocery startup in Hyderabad. The founders had one rule written on the office whiteboard: *100% uptime, always*. In practice that rule produced 140 pages a month, most of them CPU alerts at 3 AM that fixed themselves before anyone logged in. Every release needed a two hour manual checklist, so the product team shipped once every three weeks and blamed the SREs for being slow.

Then on a Sunday evening, right at the 7 PM dinner rush, the checkout service started returning errors for 26 minutes. About 9,000 orders failed. Nobody was paged, because CPU and memory looked perfectly normal. The payment gateway had changed a TLS setting, and the alerts were all watching servers, not customers. The next morning the founders asked Riya a fair question: with so many alerts, how did the one thing that mattered go unnoticed?

Riya realised the team had plenty of effort but no principles. Every decision was an argument and every alert felt equally urgent. Google had faced the same mess years earlier and written down the ideas that fixed it.

![Map of this topic. A black header node, SRE Principles, points to a dashed box of six parts. Embrace risk, 100% is the wrong target. SLOs, reliability users can feel. Error budgets, data settles release fights. Cap toil, at most half ops work. Alert on symptoms, pages that mean pain. And interview questions, what they really ask.](../images/sre-sre-principles/1796024545332-255986466.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What SRE Principles Are

> 💡 **In one line**
> 
> SRE principles are a small set of rules, such as embracing risk, defining reliability with SLOs, spending an error budget, capping toil and alerting on symptoms, that let a team make reliability decisions with data instead of opinions.

The Google SRE book, published in 2016 and free to read online, groups its principles into chapters: embracing risk, service level objectives, eliminating toil, monitoring distributed systems, automation, release engineering and simplicity. You do not need to copy Google. You need the reasoning behind each rule.

| Principle | What it means | What you actually do |
|---|---|---|
| Embrace risk | Perfect reliability costs too much and users cannot notice it | Pick a target below 100% on purpose |
| Service level objectives | Reliability is defined by what users experience | Write SLIs and SLOs for each important user journey |
| Error budgets | The gap below 100% is a budget you can spend | Release fast while budget remains, slow down when it is gone |
| Eliminate toil | Manual, repetitive work does not scale | Keep ops work under about 50% and automate the rest |
| Monitor symptoms | Alerts should fire when users hurt, not when a server looks busy | Page on error rate and latency, ticket the slow problems |
| Release engineering and simplicity | Small, boring, repeatable changes break less | Gradual rollouts, quick rollback, fewer moving parts |
| Blameless learning | People fail because systems let them | Postmortems that fix systems, not people |

---

## 2. Principle One: Embrace Risk

The first principle sounds strange: aim for less than perfect. Here is why. A user on a cheap Android phone on a patchy 4G network already sees failures far more often than 0.01% of the time. If your service goes from 99.99% to 99.999%, that user cannot tell the difference. But you pay for it with extra regions and much slower releases.

Every extra nine shrinks the downtime you are allowed by ten times. This short script prints the allowed downtime for a 30 day month at common targets.

```bash
#!/usr/bin/env bash
set -euo pipefail
minutes=$((30 * 24 * 60))
for slo in 99 99.5 99.9 99.95 99.99 99.999; do
  awk -v s="$slo" -v m="$minutes" 'BEGIN { printf "%-8s %8.2f minutes of downtime a month\n", s "%", (100 - s) / 100 * m }'
done
```

*A 30 day month has 43,200 minutes. The script multiplies that by the allowed failure fraction for each target.*

```plaintext
99%        432.00 minutes of downtime a month
99.5%      216.00 minutes of downtime a month
99.9%       43.20 minutes of downtime a month
99.95%      21.60 minutes of downtime a month
99.99%       4.32 minutes of downtime a month
99.999%      0.43 minutes of downtime a month
```

At 99.99%, a single bad deploy that takes five minutes to roll back already breaks the target. At 99.9%, the same team has 43 minutes to work with. Riya's checkout had been at roughly 99.4% in reality, while the whiteboard said 100%. The honest choice was to pick a target the business needed and could afford, then hold it firmly.

---

## 3. Principle Two: Define Reliability the Way Users Feel It

"Is the server up?" is the wrong question. A server can be up while every checkout fails. SRE defines reliability through two things:

- **SLI (service level indicator):** a measurement of user experience, usually a ratio such as *good requests divided by all requests*, or the share of requests faster than 500 ms.
- **SLO (service level objective):** the target for that SLI over a window, for example *99.9% of checkout requests succeed over a rolling 30 days*.

If your services already export Prometheus metrics, you can read an availability SLI with one query against the Prometheus HTTP API. The `code!~"5.."` filter counts every response that is not a server error as good.

```bash
curl -s http://prometheus.internal:9090/api/v1/query \
  --data-urlencode 'query=sum(rate(http_requests_total{job="checkout",code!~"5.."}[30d])) / sum(rate(http_requests_total{job="checkout"}[30d]))' \
  | jq -r '.data.result[0].value[1]'
```

*Asks Prometheus for the share of successful checkout requests over the last 30 days. jq pulls out just the number.*

```plaintext
0.9938712540113264
```

That number, from Riya's Prometheus server on the Monday after the incident, means 99.39% of checkout requests succeeded. Your value will differ. SLIs and SLOs get their own module later; the key idea here is that reliability is measured at the user, not at the machine.

> **Note**
> 
> Pick SLOs for user journeys that matter, such as login, search, add to cart and checkout. Ten precise SLOs beat a hundred vague ones.

---

## 4. Principle Three: Let an Error Budget Settle the Arguments

If the SLO is 99.9%, then 0.1% of requests are allowed to fail. That 0.1% is the **error budget**. It turns the old fight between developers who want to ship and operations engineers who want stability into a single shared number.

![Decision flow from top to bottom. Measure the SLI, good requests over all requests. Compare with the SLO, how much budget is left, highlighted in yellow. If budget is left, ship features at the normal release pace. If the budget is spent, freeze risky releases and fix reliability first. Both paths lead to the black outcome node, one shared number that dev and ops agree on.](../images/sre-sre-principles/1796024552923-127261494.png)

*The error budget replaces opinions with a number both teams accept in advance.*

The important part is agreeing on the rule *before* an incident. When budget remains, the product team can release as often as it likes and even take calculated risks. When the budget runs out, risky launches pause and engineers work on reliability until the SLI recovers. Nobody has to win an argument, because the rule was signed off when everyone was calm.

---

## 5. Principle Four: Cap Toil and Automate the Rest

Google defines **toil** as work that is manual, repetitive, automatable, tactical, has no lasting value and grows as the service grows. Restarting a stuck worker every morning is toil. Writing the fix so it never gets stuck is engineering.

The principle is a hard cap: SREs should spend no more than about 50% of their time on operational work such as tickets, on call and manual tasks. The rest goes to engineering that makes the system better. If ops work keeps crossing the cap, that is a signal to push work back to the development team or to invest in automation, not to hire more people to click buttons.

| Task in Riya's team | Toil or engineering? | Why |
|---|---|---|
| Clearing the stuck orders queue every morning | Toil | Manual, repeats daily, grows with order volume |
| Running the two hour release checklist by hand | Toil | The same steps every time, fully automatable |
| Building a pipeline that runs the checklist | Engineering | Done once, saves hours every release |
| Writing checkout SLOs and alerts | Engineering | Lasting value that improves every future incident |

---

## 6. Principle Five: Alert on Symptoms, Learn Without Blame

Riya's old alerts watched causes: CPU, memory, disk. Causes are useful for debugging, but they make poor pages. CPU at 85% may hurt nobody, while a TLS change can break every checkout at 20% CPU. The SRE principle is to page on **symptoms**, the things users feel, and to send everything else to tickets or dashboards.

![Alert triage from top to bottom. Something looks wrong, a metric crosses a line. Then the yellow question, are users hurting now, measured by errors, latency and failed orders. Three outcomes side by side. Yes, act now leads to a black Page node where a human wakes up. Yes, but slowly leads to a Ticket node, fix within days. No leads to a grey Log or dashboard node, useful during debugging.](../images/sre-sre-principles/1796024554114-719643217.png)

*Google's monitoring chapter names three outputs: pages, tickets and logs. Only real user pain should wake someone up.*

#### Before: an alert on a cause

```yaml
groups:
  - name: node-causes
    rules:
      - alert: HighCPU
        expr: 100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100) > 80
        for: 2m
        labels:
          severity: page
```

*A Prometheus rule that pages whenever CPU stays above 80% for two minutes, even if every customer is happy.*

#### After: alerts on symptoms

```yaml
groups:
  - name: checkout-symptoms
    rules:
      - alert: CheckoutErrorRateHigh
        expr: |
          sum(rate(http_requests_total{job="checkout",code=~"5.."}[5m]))
            /
          sum(rate(http_requests_total{job="checkout"}[5m])) > 0.02
        for: 5m
        labels:
          severity: page
        annotations:
          summary: "Checkout is failing for more than 2% of requests"
          runbook_url: "https://runbooks.example.internal/checkout-errors"
      - alert: CheckoutSlow
        expr: |
          histogram_quantile(0.99,
            sum by (le) (rate(http_request_duration_seconds_bucket{job="checkout"}[5m]))
          ) > 1.5
        for: 10m
        labels:
          severity: ticket
        annotations:
          summary: "p99 checkout latency above 1.5 seconds for 10 minutes"
```

*The first rule pages when more than 2% of checkout requests fail for five minutes. The second opens a ticket when p99 latency stays above 1.5 seconds.*

Every page links to a runbook, and the `for` clause stops one noisy scrape from waking anyone. The test is simple: if nobody needs to act within minutes, it is not a page.

The same thinking applies after an incident. A **blameless postmortem** asks what in the system allowed the failure, not who to punish. Riya's postmortem for the Sunday outage named no person. It named the gap: nothing alerted on checkout failures.

---

## 7. Riya's Team, Rebuilt on Principles

Over the next three months, Riya's team worked through the principles in order. No new tool was needed.

1. **Replace the slogan:** the founders agreed to a 99.9% SLO for checkout over a rolling 30 days, written down and signed off.
2. **Measure users:** SLIs for checkout success rate and p99 latency went onto one dashboard shown at the weekly review.
3. **Agree the budget rule:** when less than 25% of the monthly budget remains, only fixes and reliability work ship.
4. **Rewrite alerts:** 31 cause based pages became tickets or dashboards, and two symptom based pages replaced them.
5. **Measure toil:** each engineer logged a week of work, which showed 64% toil; the release checklist became a pipeline first.
6. **Write a blameless postmortem** for every incident that spends more than 20% of the monthly budget.

> 💡 **What changed**
> 
> Pages dropped from 140 a month to 18, and every one of them meant real customer pain. Releases went from once in three weeks to twice a week. In the second month the budget ran low after a bad payment change, the freeze kicked in for six days, and nobody argued, because everyone had agreed to the rule in advance. The whiteboard now says 99.9%, and the team actually meets it.

---

## 8. Common Myths

**✅ Pros**

- Reality: the right target is the one users need; above that, extra nines cost a lot and nobody notices.
- Reality: SRE principles work with the tools you already have, such as Prometheus, Grafana or CloudWatch.
- Reality: error budgets often let teams ship faster, because releases stop being a negotiation.
- Reality: blameless does not mean no accountability; owners still fix the system gaps the postmortem finds.

**❌ Cons**

- Myth: a serious company should aim for 100% uptime.
- Myth: you need Google scale tooling before SRE principles apply.
- Myth: SRE principles exist to slow developers down.
- Myth: blameless postmortems let careless people off the hook.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Promising 100% or five nines by default | Every incident breaks the target and the SLO becomes meaningless | Start from user needs and current data, then pick a target you can meet |
| Paging on CPU, memory and disk | Alert fatigue, and real user pain gets missed | Page on error rate and latency; ticket the rest |
| Setting SLOs on servers instead of journeys | Green dashboards while checkout fails | Write SLIs for login, search, checkout and other user flows |
| Agreeing the budget rule after an outage | The freeze feels like punishment and gets ignored | Sign off the error budget policy while things are calm |
| Treating toil as normal work | Ops load grows with traffic until engineering stops | Measure toil and keep it below about 50% |

---

## 10. Interview Questions on This Topic

SRE principles come up in almost every SRE interview, and often in DevOps interviews too.

| Question | What a strong answer includes |
|---|---|
| Why not aim for 100% availability? | Users cannot perceive it, cost rises sharply per nine, and it blocks all change |
| What is the difference between an SLI and an SLO? | SLI is the measurement, SLO is the target over a time window |
| How does an error budget help dev and ops? | Shared number, agreed policy, ship when budget remains, freeze when it is gone |
| What is toil and why cap it? | Manual, repetitive, automatable work; Google caps ops work at about 50% |
| What should page an engineer? | Symptoms users feel that need action within minutes, with a runbook link |

#### A weak answer and a strong one

> SRE principles are about keeping systems up as much as possible and monitoring everything so we catch problems early.

> SRE starts by embracing risk: we pick an SLO below 100% based on what users need, measure it with SLIs like checkout success rate, and treat the gap as an error budget that decides whether we ship or stabilise. We cap toil at about half our time and page only on symptoms. In my last team we turned 140 noisy pages a month into 18 by moving cause based alerts to tickets and paging on checkout error rate.

The strong answer connects several principles and ends with a measurable result.

---

## 11. Try This Today

Apply the principles to one service you know in about 30 minutes. Everything here is free.

- **Pick a journey:** choose one user flow, such as login or checkout, on a project at work or a side project.
- **Write the SLO:** one line, for example *99.5% of login requests succeed over 30 days*, and use the script above to see how many minutes of failure that allows.
- **Audit your alerts:** list every alert that can page you and mark each one as symptom or cause. Count how many causes are paging.
- **Log your toil:** for three days, note every manual repetitive task and its minutes. Add up the share of your week it takes.
- **Read the source:** read the Embracing Risk chapter of the free Google SRE book at sre.google.

---

## 12. Key Takeaways

- SRE principles turn reliability from a slogan into decisions backed by data.
- Embrace risk: each extra nine cuts allowed downtime by ten times, so pick the target users actually need.
- SLIs measure user experience and SLOs set the target; the gap below 100% is an error budget.
- Keep toil under about half of the team's time and automate the rest.
- Page on symptoms users feel, send causes to tickets and dashboards, and run blameless postmortems.
- Next up is **Reliability Engineering**, which shows how to design systems that meet these targets on purpose, with redundancy, timeouts, retries and failure testing.
