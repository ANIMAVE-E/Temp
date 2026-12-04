# Monitoring Deployed Agents

*AI Engineer › AI Agent Development › Deploying AI Agents to Production* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-monitoring-deployed-agents

A deployed agent is more than one program. It is an API and workers and queues and a database and a model provider all working together. Each can look healthy on its own while the whole system fails users. A deploy is the most common moment for such quiet breakage. Earlier lessons on observability covered logs and traces and metrics inside agent runs. This lesson looks at the deployed system as a whole. **Monitoring deployed agents** means watching every service and queue with a few key signals. Each deploy is marked on the charts and metrics are split by version. Synthetic tasks run end to end from outside. Alerts fire on what users feel such as old jobs and failed tasks and not only on servers being up.

![Signals come from the API and workers and queues and the database. Deploy markers and a version split are added. Synthetic tasks run from outside. Alerts fire on user facing symptoms. The team rolls back or fixes within minutes](../images/aad-monitoring-deployed-agents/overview.png)

*Watch the whole system and not one server.*

This lesson covers what to watch at each layer and how to tie problems to deploys. It also covers synthetic tasks and alerts built on user pain. A Python example then replays a bad deploy and shows which alert rules catch it.

---

## 1. Understanding Deployment Monitoring

These words describe watching a live system.

- **Golden signals:** Traffic and errors and latency and saturation for each service.
- **Deploy marker:** A line on charts showing when a release went out.
- **Synthetic task:** A fake but realistic task run on a schedule from outside.
- **Symptom alert:** An alert on a problem users notice such as failed tasks.
- **SLO:** A service level objective such as 99 percent of documents ready within 15 minutes.
- **Error budget:** The amount of failure the SLO allows in a period.

> 💡 **Think of It Like This**
> 
> Think of a cashew export unit in Kottarakkara. The supervisor checks that machines are running. Yet the owner also sends a dummy order through the whole line every morning and times it from start to packed carton.
> 
> One day every machine is running but the dummy carton never arrives. A belt was rerouted to the wrong bay after a repair.
> 
> **Machines running are health checks. The dummy order is a synthetic task. Noticing it right after the repair is using a deploy marker.**

---

## 2. A Real Story: Green Lights and a Missed Ship

Kottarakkara is a town in Kollam district of Kerala. Kollam is a centre of the cashew processing trade.

### 2.1 The Setup

A cashew exporter in Kottarakkara used an agent to answer buyers and an agent worker to prepare shipping documents. Export manager Thomas Varghese wanted documents ready the same day as each order. Developer Neethu Joseph watched CPU and health checks and API errors on a dashboard.

### 2.2 What Went Wrong

A deploy changed a setting and the workers began reading a queue with a slightly different name. The API still took orders and placed documents on the right queue. Health checks stayed green and the API had no errors. Documents piled up for two days and nobody noticed.

Two containers missed their export ship and the buyer charged a late fee.

![A deploy changed the worker queue name. The API and health checks stayed green. Shipping documents piled up unseen. Containers missed the export ship](../images/aad-monitoring-deployed-agents/silent.png)

*Every part looked healthy while the whole failed.*

### 2.3 Watching the Whole System

Neethu added monitoring that matched what users needed.

> 💡 **Step by Step**
> 
> - Every queue reported its depth and the age of its oldest job.
> - Each deploy drew a marker on every chart.
> - Metrics were split by release version.
> - A synthetic order ran every five minutes and checked its document appeared.
> - An SLO said documents must be ready within fifteen minutes.
> - Alerts fired on old documents and failed synthetic orders.

---

## 3. What to Watch at Each Layer

Each layer has a few signals that matter most.

![Deployment monitoring covers the platform with copies and restarts and services with latency and errors and queues with depth and oldest age and end to end synthetic tasks](../images/aad-monitoring-deployed-agents/layers.png)

*Four layers to watch.*

| Layer | Key Signals |
|---|---|
| Platform | Running copies and restarts and failed deploys |
| API | Requests and errors and slow responses |
| Workers | Jobs done per minute and failures |
| Queues | Depth and oldest job age and dead letters |
| Database | Connections and slow queries and storage |
| Model provider | Errors and rate limits and latency |

> **Golden Rule**
> 
> Watch the age of the oldest job in every queue. It is often the only signal that shows workers have quietly stopped.

An agent also has signals that a normal web service does not have. The observability lessons collected these inside each run. After a deploy you watch them as totals and split them by version so a prompt or model change shows up as a step on the chart.

| Agent Signal | What a Bad Deploy Looks Like |
|---|---|
| Tokens and cost per task | A new prompt doubles input tokens and the daily bill jumps |
| Steps per task | The agent loops and takes 12 steps where it took 4 |
| Tool call failure rate | A renamed tool argument makes one tool fail on every call |
| Model fallback rate | The main model is rate limited and most calls go to the backup |
| Sampled quality score | An eval on a small sample of live tasks drops from 0.9 to 0.7 |

---

## 4. Tying Problems to Deploys

Most incidents start with a change.

- **Deploy markers:** See at a glance whether a problem began with a release.
- **Version labels:** Split errors and success by version during canaries.
- **Config changes too:** Mark setting and prompt changes and not only code.
- **Quick rollback:** If a signal turns right after a deploy roll back first and study later.

---

## 5. Synthetic Tasks and Symptom Alerts

Test what users do and alert on what users feel.

- **Synthetic tasks:** Place a test order or ask a known question from outside.
- **Mark them clearly:** So they never trigger real shipments or messages.
- **Alert on symptoms:** Old jobs and failed tasks and slow answers.
- **Use causes for diagnosis:** CPU and memory help find why but rarely need a page.
- **Track SLOs:** Alert when the error budget burns fast.

Burn rate makes the error budget useful for alerts. Take the SLO from the story. 99 percent of documents must be ready within 15 minutes over 30 days. If the exporter makes 3000 documents a month the budget is 30 late documents. Burn rate compares how fast the budget is being used with an even pace. A burn rate of 1 uses the whole budget in exactly 30 days. A burn rate of 14.4 uses 2 percent of the monthly budget in a single hour.

A common pattern from the Google SRE Workbook pages someone when the burn rate stays above 14.4 over both the last hour and the last five minutes. A slower burn such as 6 over six hours also pages. A burn near 1 over a few days only opens a ticket. The short window makes the alert stop quickly once a rollback fixes the problem.

---

## 6. Catching a Bad Deploy in Python

This example replays an hour of metrics for the cashew exporter. At minute 30 a deploy sends workers to the wrong queue. API latency and errors and health stay normal. Documents pile up and a synthetic order placed every five minutes stops completing. Five alert rules watch the metrics and the script prints when each one first fires.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The seed is fixed so the numbers are the same on every run.

```python
import random

DEPLOY_AT = 30
MINUTES = 60


def metrics(minute, rng, state):
    api_p95 = round(rng.uniform(2.0, 3.0), 1)
    api_errors = rng.choice([0.0, 0.2, 0.4])
    new_docs = rng.randint(2, 4)
    state["waiting"] += new_docs
    if minute <= DEPLOY_AT:
        state["waiting"] = 0
        state["oldest"] = 0
    else:
        state["oldest"] += 1
    synthetic = None
    if minute % 5 == 0:
        synthetic = minute - 5 < DEPLOY_AT
    return {
        "api_p95_s": api_p95,
        "api_error_pct": api_errors,
        "health": "ok",
        "docs_waiting": state["waiting"],
        "oldest_doc_min": state["oldest"],
        "synthetic_ok": synthetic,
    }


RULES = [
    ("health check failing", lambda m: m["health"] != "ok"),
    ("API p95 over 8 s", lambda m: m["api_p95_s"] > 8),
    ("API errors over 2 percent", lambda m: m["api_error_pct"] > 2),
    ("oldest document over 10 min", lambda m: m["oldest_doc_min"] > 10),
    ("synthetic order failed", lambda m: m["synthetic_ok"] is False),
]


def main():
    rng = random.Random(4)
    state = {"waiting": 0, "oldest": 0}
    first = {}
    print(f"Deploy v3.2 at minute {DEPLOY_AT}  workers now read the queue docs-export instead of doc-export")
    print(f"{'min':>4} {'p95 s':>6} {'err %':>6} {'health':>7} {'waiting':>8} {'oldest':>7} {'synthetic':>10}")
    for minute in range(MINUTES):
        m = metrics(minute, rng, state)
        for name, rule in RULES:
            if rule(m) and name not in first:
                first[name] = minute
        if minute % 5 == 0:
            syn = "-" if m["synthetic_ok"] is None else ("pass" if m["synthetic_ok"] else "FAIL")
            marker = "  <- deploy" if minute == DEPLOY_AT else ""
            print(f"{minute:>4} {m['api_p95_s']:>6} {m['api_error_pct']:>6} {m['health']:>7} {m['docs_waiting']:>8} {m['oldest_doc_min']:>7} {syn:>10}{marker}")
    print()
    print("When each alert rule first fired")
    for name, _ in RULES:
        when = first.get(name)
        print(f"  {name:<30} {'never' if when is None else f'minute {when}  ({when - DEPLOY_AT} min after deploy)'}")


main()
```

### 6.2 What You Will See

Save the file as deploy_monitoring.py and run `python deploy_monitoring.py`.

```text
Deploy v3.2 at minute 30  workers now read the queue docs-export instead of doc-export
 min  p95 s  err %  health  waiting  oldest  synthetic
   0    2.2    0.0      ok        0       0       pass
   5    2.8    0.0      ok        0       0       pass
  10    2.8    0.2      ok        0       0       pass
  15    2.7    0.2      ok        0       0       pass
  20    3.0    0.4      ok        0       0       pass
  25    2.4    0.4      ok        0       0       pass
  30    2.3    0.0      ok        0       0       pass  <- deploy
  35    2.8    0.2      ok       15       5       FAIL
  40    2.0    0.0      ok       32      10       FAIL
  45    2.2    0.4      ok       45      15       FAIL
  50    3.0    0.2      ok       59      20       FAIL
  55    2.3    0.0      ok       73      25       FAIL

When each alert rule first fired
  health check failing           never
  API p95 over 8 s               never
  API errors over 2 percent      never
  oldest document over 10 min    minute 41  (11 min after deploy)
  synthetic order failed         minute 35  (5 min after deploy)
```

### 6.3 How the Code Works

1. **metrics.** Produces API numbers and queue numbers and synthetic results for each minute.
2. **state.** Tracks waiting documents and the age of the oldest.
3. **RULES.** Five alert rules from health to synthetic orders.
4. **first.** Records the minute each rule first fires.
5. **main.** Prints every fifth minute and then the alert times.

Look at the alert times. Health and API rules never fired because those parts were fine. The synthetic order failed five minutes after the deploy and the oldest document rule fired at eleven minutes. Either would have led to a rollback long before the ship sailed.

### 6.4 Try These Changes Yourself

1. Run the synthetic order every minute and see when it fires.
2. Add a rule on documents waiting over 30.
3. Make the deploy also raise API errors and compare alert times.

---

## 7. Common Mistakes

These mistakes hide failures in plain sight.

### 7.1 Mistakes Teams Make

- Watching only CPU and health checks.
- No queue age metrics.
- No deploy markers on charts.
- No synthetic tasks from outside.
- Alerts on causes that page people at night for nothing.
- Synthetic tasks that trigger real actions.
- Ignoring token cost and steps per task after a prompt or model change.

> **Golden Rule**
> 
> Run a synthetic task through the whole system every few minutes. It is the simplest way to know that users can actually finish their tasks.

---

## 8. Interview Questions

These questions check whether you can monitor a deployed agent.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why can health checks miss a failure? | Each part can be up while the whole flow is broken. |
| What is a synthetic task? | A realistic test task run from outside on a schedule. |
| Why add deploy markers? | To see if a problem began with a release. |
| What queue signal matters most? | The age of the oldest job. |
| What should alerts be based on? | Symptoms that users feel. |
| What is an error budget? | The failure an SLO allows in a period. |
| What is a burn rate? | How fast the error budget is used compared with an even pace over the SLO period. |
| Which agent signals should be split by version? | Tokens per task and steps per task and tool failures and quality scores. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Watch every layer with a few signals.
- Mark deploys and split by version.
- Track queue age.
- Run synthetic tasks end to end.
- Watch agent signals such as tokens and steps and tool failures per version.
- Alert on symptoms tied to SLOs and page on a fast burn rate.

### 9.2 What Comes Next

Sometimes a whole region or database is lost. The next lesson **Disaster Recovery** covers getting an agent back after the worst day.

