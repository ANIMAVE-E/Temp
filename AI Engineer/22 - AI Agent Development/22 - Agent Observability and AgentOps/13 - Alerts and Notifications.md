# Alerts and Notifications

*AI Engineer › AI Agent Development › Agent Observability and AgentOps* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-alerts-and-notifications

Nobody watches a dashboard all day and night. Alerts tell a person when something needs them. Bad alerts do more harm than none. If a phone buzzes for every noisy minute the team soon mutes it. Then a real outage at night goes unanswered. **Alerts and notifications** for agents need care because agent metrics are noisy. A single minute with two failures out of five runs means little. Good alert rules look at a window of time and need the problem to last before calling anyone. They send urgent problems as phone pages and slow problems as tickets for working hours. They group repeats and wait before sending the same alert again.

![Metrics arrive every minute. The rate is worked out over a short window. A breach must last for some minutes. Alerts are routed by severity. Urgent problems page a person and slow ones become tickets](../images/aad-alerts-and-notifications/overview.png)

*Wake people only for things that need them.*

This lesson covers how to write alert rules that catch real problems without noise. It also covers routing and what a good alert message holds. A Python example then runs a week of complaint agent metrics through a naive rule and a better one.

---

## 1. Understanding Alerts

These words describe how alerts reach people.

- **Alert rule:** A condition on metrics that triggers a notification.
- **Page:** An urgent alert that calls or buzzes the person on call.
- **Ticket:** A non urgent alert handled in working hours.
- **Alert fatigue:** When too many alerts make people ignore them.
- **Cooldown:** A wait before the same alert is sent again.
- **Runbook:** Written steps for what to do when an alert fires.

> 💡 **Think of It Like This**
> 
> Think of the fire station siren in Khawzawl town. If it sounded every time someone burned leaves people would stop running. So it sounds only for a real fire that keeps burning.
> 
> Smaller matters such as a broken hydrant go into the station diary for the morning shift.
> 
> **The siren is a page. The diary entry is a ticket. People ignoring a siren that sounds too often is alert fatigue.**

---

## 2. A Real Story: The Muted Channel

Khawzawl is a hill town in eastern Mizoram and the headquarters of Khawzawl district. It sits on the road between Aizawl and Champhai.

### 2.1 The Setup

The power department in Khawzawl used an agent to take complaints about outages and send them to line crews. Executive engineer Lalchhuanawma Khiangte wanted no complaint to go unseen. Developer Esther Lalmuanpuii set an alert that called the on call phone whenever more than a fifth of runs failed in any minute.

### 2.2 What Went Wrong

With only a few runs each minute two failures were enough to trigger it. The phone buzzed hundreds of times a week. The team muted the alert channel after the first few days.

One night the ticketing system broke and most complaints failed for ninety minutes. The phone buzzed into a muted channel and nobody answered until morning.

![There were hundreds of pages a week. The team muted the alert channel. A real outage came at night. Nobody answered for hours](../images/aad-alerts-and-notifications/fatigue.png)

*Too many alerts became no alerts.*

### 2.3 Alerts That Mean Something

Esther rewrote the rules.

> 💡 **Step by Step**
> 
> - The failure rate was worked out over a fifteen minute window.
> - A page fired only if the rate stayed above a quarter for ten minutes.
> - The same page waited two hours before firing again.
> - Days with a high failure rate but no page created a ticket.
> - Each alert carried a link to the dashboard and a runbook.
> - The team checked every page later to see if it was worth it.

---

## 3. Routing by Severity

Not every problem deserves a phone call.

![A big sudden failure rise sends a phone page now. A slow rise over a day creates a ticket for the morning. Any small blip in one minute shows on the dashboard only](../images/aad-alerts-and-notifications/routes.png)

*Match the noise to the need.*

| Severity | Example | Channel |
|---|---|---|
| Critical | Most runs failing for ten minutes | Phone page |
| High | Cost over the daily budget | Chat message in hours |
| Medium | Failure rate up all day | Ticket |
| Low | One noisy minute | Dashboard only |

> **Golden Rule**
> 
> Page only for problems that need action now. Everything else belongs in a ticket or on the dashboard.

---

## 4. Writing Good Alert Rules

A few rules cut most of the noise.

- **Use windows:** Rates over minutes and not single points.
- **Require duration:** The problem must last before an alert fires.
- **Set minimum volume:** Ignore rates from very few runs.
- **Add cooldowns:** Do not repeat the same alert every minute.
- **Alert on what users feel:** Failure rate and p95 time and cost per run matter more than processor use. For agents also watch tool error rates and provider rate limit errors such as HTTP 429.
- **Review alerts:** Remove rules that page without need.

---

## 5. What an Alert Should Say

The message should let a sleepy person act fast.

| Part | Example |
|---|---|
| What | Complaint agent failures at 58 percent |
| Since when | Started 20:13 and still going |
| Where | Feature create ticket |
| Links | Dashboard and sample traces |
| Next step | Runbook section on ticket system down |

---

## 6. Error Budgets and Real Tools

Picking 25 percent by feel works but many teams tie alerts to a target instead. Say the target is 95 percent of complaint runs succeeding. The **error budget** is then 5 percent failures. The **burn rate** is the current failure rate divided by that budget. A failure rate of 25 percent is a burn rate of 5 because it spends the budget five times faster than allowed.

| Burn Rate | What It Means | Typical Action |
|---|---|---|
| Below 1 | Within target | Nothing |
| 1 to 2 for a day | Budget will run out slowly | Ticket |
| 5 or more for 10 minutes | Budget is going fast | Phone page |

The Google SRE Workbook describes this method in detail and suggests checking a long window and a short window together. The long window proves the problem is real. The short window proves it is still happening so the page stops soon after a fix.

In production you rarely write the alert loop yourself. Metrics go to a system such as Prometheus and a rule file holds the condition. The rule below is the better rule from this lesson. The `for: 10m` line is the duration and the volume check skips quiet periods.

```yaml
groups:
  - name: complaint-agent
    rules:
      - alert: ComplaintAgentFailing
        expr: |
          (
            sum(rate(agent_runs_total{status="failed"}[15m]))
              / sum(rate(agent_runs_total[15m]))
          ) > 0.25
          and sum(increase(agent_runs_total[15m])) > 30
        for: 10m
        labels:
          severity: page
        annotations:
          summary: "Complaint agent failures above 25 percent"
          runbook_url: "https://wiki.example.in/runbooks/complaint-agent"
```

Alertmanager then groups related alerts and sends them to a pager or chat tool. Its `repeat_interval` setting plays the role of the cooldown. The Python code below shows the same logic in a form you can run and change.

---

## 7. Alerts in Python

This example makes a week of per minute numbers for a complaint agent. Each minute has three to twelve runs and normally five percent fail. On day three the failure rate sits at thirteen percent for the whole day. That is a slow problem and not an outage. On day six a ninety minute outage makes most runs fail. A naive rule pages on any bad minute. A better rule uses a window and duration and cooldown and files tickets for slow problems.

### 7.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The seed is fixed.

```python
import random

RNG = random.Random(41)
MINUTES = 7 * 24 * 60
OUTAGE_START = 5 * 24 * 60 + 20 * 60
OUTAGE_LEN = 90


def minute_stats(m):
    runs = RNG.randint(3, 12)
    fail_p = 0.05
    if 2 * 24 * 60 <= m < 3 * 24 * 60:
        fail_p = 0.13
    if OUTAGE_START <= m < OUTAGE_START + OUTAGE_LEN:
        fail_p = 0.6
    fails = sum(RNG.random() < fail_p for _ in range(runs))
    return runs, fails


def naive(stream):
    pages = []
    for m, (runs, fails) in enumerate(stream):
        if fails / runs > 0.2:
            pages.append(m)
    return pages, []


def better(stream, window=15, need=10, cooldown=120):
    pages, tickets = [], []
    hist = []
    breach_run = 0
    last_page = -10_000
    for m, (runs, fails) in enumerate(stream):
        hist.append((runs, fails))
        hist = hist[-window:]
        rate = sum(f for _, f in hist) / sum(r for r, _ in hist)
        breach_run = breach_run + 1 if rate > 0.25 else 0
        if breach_run >= need and m - last_page > cooldown:
            pages.append(m)
            last_page = m
        if m % (24 * 60) == 24 * 60 - 1:
            day = stream[m - 24 * 60 + 1:m + 1]
            day_rate = sum(f for _, f in day) / sum(r for r, _ in day)
            if 0.10 < day_rate and not any(p > m - 24 * 60 for p in pages):
                tickets.append(m // (24 * 60) + 1)
    return pages, tickets


def show(name, pages, tickets):
    real = [p for p in pages if OUTAGE_START <= p < OUTAGE_START + OUTAGE_LEN]
    delay = (real[0] - OUTAGE_START) if real else None
    print(f"{name}")
    print(f"  phone pages in a week {len(pages)}  about the real outage {len(real)}  false pages {len(pages) - len(real)}")
    print(f"  tickets for slow problems {len(tickets)} on days {tickets}")
    print(f"  minutes from outage start to first page {delay}")


def main():
    stream = [minute_stats(m) for m in range(MINUTES)]
    show("Naive rule: page on any minute over 20 percent failures", *naive(stream))
    print()
    show("Better rule: 15 minute window over 25 percent for 10 minutes with a 2 hour cooldown", *better(stream))


main()
```

### 7.2 What You Will See

Save the file as alerts.py and run `python alerts.py`.

```text
Naive rule: page on any minute over 20 percent failures
  phone pages in a week 956  about the real outage 90  false pages 866
  tickets for slow problems 0 on days []
  minutes from outage start to first page 0

Better rule: 15 minute window over 25 percent for 10 minutes with a 2 hour cooldown
  phone pages in a week 1  about the real outage 1  false pages 0
  tickets for slow problems 1 on days [3]
  minutes from outage start to first page 13
```

### 7.3 How the Code Works

1. **minute_stats.** Makes runs and failures for one minute with the slow day and the outage.
2. **naive.** Pages whenever one minute is over twenty percent.
3. **better.** Uses a fifteen minute window and ten minutes of breach and a cooldown.
4. **tickets.** Filed at day end when the daily rate is high and no page fired.
5. **show.** Counts pages and false pages and the delay to the first real page.

Look at the naive rule. It sent 956 pages in a week and 866 of them were false alarms. The better rule sent one page and it was about the real outage. That page came 13 minutes after the outage began which is a fair price for silence the rest of the week. The slow problem on day three became one ticket instead of a page.

### 7.4 Try These Changes Yourself

1. Lower the duration to five minutes and count false pages.
2. Ignore minutes with fewer than five runs in the naive rule.
3. Print an alert message with what and since when and links.

---

## 8. Common Mistakes

These mistakes turn alerts into noise.

### 8.1 Mistakes Teams Make

- Paging on single data points.
- Every alert sent as a page.
- No cooldown so one problem pages many times.
- Alerts with no link or runbook.
- Never reviewing which pages were useful.
- No alert for slow problems at all.

> **Golden Rule**
> 
> Review every page after it fires. A page that needed no action should change or go away.

---

## 9. Interview Questions

These questions check whether you understand alerting.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is alert fatigue? | Ignoring alerts because there are too many. |
| Why use a window? | Single minutes are noisy. |
| Why require duration? | To skip short blips. |
| What is a cooldown? | A wait before repeating an alert. |
| Page or ticket for a slow rise? | A ticket. |
| What should an alert include? | What and since when and where and links and next step. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Use windows and duration.
- Route by severity.
- Add cooldowns.
- Include links and runbooks.
- Review pages often.

### 10.2 What Comes Next

An alert says something is wrong. The next lesson **Root-Cause Analysis** covers finding out why.

