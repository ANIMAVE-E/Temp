# Introduction to AgentOps

*AI Engineer › AI Agent Development › Agent Observability and AgentOps* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-introduction-to-agentops

An agent that works on a laptop is only the start. Once real users arrive it runs thousands of times a day with inputs nobody tested. A model provider changes something or a website it depends on changes a form. Costs creep up and answers slowly get worse. A normal web service either works or throws an error. An agent can return a confident wrong answer and still look healthy. **AgentOps** is the practice of running agents in production with eyes open. Every run is recorded as logs and traces. Success and speed and token use and cost are measured as numbers. Alerts call a person when those numbers move. Prompts and models are versioned so changes can be tracked and rolled back.

![The agent runs for real users. Logs and traces and metrics are recorded. Dashboards and alerts are watched. The cause is found and fixed. A new version ships safely](../images/aad-introduction-to-agentops/overview.png)

*Run agents with eyes open.*

This lesson explains what AgentOps covers and how it differs from normal operations work. It also lists the signals worth watching from day one. A Python example then runs a customs help agent for a week with and without basic monitoring.

---

## 1. Understanding AgentOps

These words come up whenever teams talk about agents in production.

- **AgentOps:** The practice of deploying and watching and improving agents in production.
- **Observability:** Being able to tell what an agent did and why from the data it leaves behind.
- **Telemetry:** The logs and traces and metrics a running system sends out.
- **Metric:** A number measured over time such as success rate or cost per day.
- **Baseline:** The normal value of a metric used to spot changes.
- **On call:** The person who responds when an alert fires.

> 💡 **Think of It Like This**
> 
> Think of a busy trading office near the border gate in Moreh. A new clerk fills customs forms for traders all day. The office manager does not stand behind the clerk the whole time.
> 
> Instead the clerk writes each form in a register with the time taken. At the end of the day the manager counts how many forms were rejected. If rejections jump the manager walks over and asks what changed.
> 
> **The register is the log. Counting rejections gives a metric. When the manager walks over that is the alert and the response.**

---

## 2. A Real Story: Nobody Was Watching

Moreh is a town in Tengnoupal district of Manipur on the border with Myanmar. It is a busy point for trade between India and Myanmar.

### 2.1 The Setup

A traders association in Moreh ran an agent that helped members fill customs declarations on the government portal. Secretary Thangboi Haokip wanted forms done in minutes instead of hours. Developer Lalremruati Hmar built and tested the agent on fifty sample forms and switched it on.

### 2.2 What Went Wrong

Four days later the portal added a new field to the declaration. The agent kept submitting the old form and retrying when it was rejected. Each run now took three times longer and used far more tokens. The service never crashed so no error page ever showed.

Traders complained on the seventh day. By then hundreds of forms had failed and the model bill for the week had doubled.

![The customs portal changed a form. The agent failed and looped on retries. Nobody was watching the runs. Traders complained days later](../images/aad-introduction-to-agentops/silent.png)

*Healthy servers can hide a failing agent.*

### 2.3 Adding AgentOps

Lalremruati added basic operations work around the agent.

> 💡 **Step by Step**
> 
> - Every run wrote a structured log line with the trader and form and result.
> - Each step of a run was recorded as a trace with its time and tokens.
> - Success rate and slow runs and daily cost were counted every day.
> - The first three days set the baseline for each number.
> - An alert went to her phone when any number moved far from its baseline.
> - Each prompt and model change got a version number.

---

## 3. What AgentOps Covers

AgentOps rests on a few kinds of work that support each other.

![AgentOps rests on logs and traces and metrics and cost and evaluation in production and versions and alerts](../images/aad-introduction-to-agentops/pillars.png)

*Several kinds of work in one practice.*

| Area | Question It Answers |
|---|---|
| Logs and traces | What did this run do step by step |
| Metrics and cost | How are all runs doing over time |
| Evaluation in production | Are the answers still good |
| Versions | Which prompt and model made this answer |
| Alerts | Who needs to look right now |

> **Golden Rule**
> 
> Start recording runs before the first real user arrives. Data you did not collect cannot help you during the first bad day.

You do not have to build all of this yourself. OpenTelemetry is the open standard for sending logs and traces and metrics and it now has conventions for model calls and agent steps. Tools such as LangSmith and Langfuse and Arize Phoenix collect agent traces and show them as trees with tokens and cost per step. The rest of this module builds each piece by hand first so you know what these tools record and why.

---

## 4. Why Agents Need More Than Normal Ops

Normal operations work watches servers. Agents add new ways to fail.

| Normal Service | Agent |
|---|---|
| Same input gives same output | Same input can give different outputs |
| Errors show as status codes | Wrong answers look like normal answers |
| Cost per request is nearly fixed | Cost depends on tokens and loops |
| Code changes are versioned | Prompts and models change too |
| A request has one path | A run can take many steps and tools |

---

## 5. Signals to Watch From Day One

A small set of numbers catches most early trouble.

- **Task success rate:** The share of runs that reach a good end.
- **Latency:** How long runs take with attention to the slowest ones.
- **Tokens per run:** A sudden rise often means loops or longer prompts.
- **Cost per day:** Money spent on models and tools.
- **Tool errors:** Calls to outside services that fail or time out.
- **User feedback:** Thumbs down and complaints and handoffs to people.

---

## 6. A First Look at AgentOps in Python

This example runs a customs help agent forty times a day for a week. On day four the portal changes and runs start failing and using more tokens. The first version records nothing and the team only hears from traders. The second version counts wins and slow runs and spend each day. It compares each day with the first three days and raises alerts.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The price per thousand tokens is a made up figure and the seed is fixed.

```python
import random
import statistics

DAYS = 7
RUNS_PER_DAY = 40
PRICE_PER_1K = 1.5
PORTAL_CHANGE_DAY = 4


def run_agent(day, rng):
    tokens = rng.randint(1800, 2600)
    latency = rng.uniform(2.0, 5.0)
    ok = rng.random() > 0.05
    if day >= PORTAL_CHANGE_DAY:
        tokens += rng.randint(2500, 4000)
        latency += rng.uniform(4.0, 8.0)
        ok = rng.random() > 0.35
    return {"ok": ok, "tokens": tokens, "latency": latency}


def day_runs(day, rng):
    return [run_agent(day, rng) for _ in range(RUNS_PER_DAY)]


def p95(values):
    values = sorted(values)
    return values[int(0.95 * (len(values) - 1))]


def metrics(runs):
    tokens = sum(r["tokens"] for r in runs)
    return {
        "success": sum(r["ok"] for r in runs) / len(runs),
        "p95": p95([r["latency"] for r in runs]),
        "tokens": tokens,
        "cost": tokens / 1000 * PRICE_PER_1K,
    }


def check_alerts(m, baseline):
    alerts = []
    if m["success"] < baseline["success"] - 0.10:
        alerts.append("success rate dropped")
    if m["p95"] > baseline["p95"] * 1.5:
        alerts.append("p95 latency up")
    if m["cost"] > baseline["cost"] * 1.5:
        alerts.append("daily cost up")
    return alerts


def without_ops():
    rng = random.Random(7)
    print("Without AgentOps")
    total_cost = 0.0
    for day in range(1, DAYS + 1):
        runs = day_runs(day, rng)
        total_cost += metrics(runs)["cost"]
    print("  nobody looks at the runs")
    print("  traders complain on day 7")
    print(f"  week cost Rs {total_cost:.0f} found only on the bill")


def with_ops():
    rng = random.Random(7)
    print("With AgentOps")
    print("  day  success  p95 s  tokens  cost     alerts")
    history = []
    first_alert = None
    for day in range(1, DAYS + 1):
        runs = day_runs(day, rng)
        m = metrics(runs)
        alerts = []
        if len(history) >= 3:
            baseline = {
                k: statistics.mean(h[k] for h in history[:3])
                for k in ("success", "p95", "cost")
            }
            alerts = check_alerts(m, baseline)
        history.append(m)
        if alerts and first_alert is None:
            first_alert = day
        print(
            f"  {day:>3}  {m['success']:>6.0%}  {m['p95']:>5.1f}  {m['tokens']:>6}"
            f"  Rs {m['cost']:>4.0f}  {', '.join(alerts) or '-'}"
        )
        if first_alert == day:
            print("       on call engineer finds the portal change and rolls out a fix")
            break
    print(f"  problem caught on day {first_alert}")


def main():
    without_ops()
    print()
    with_ops()


main()
```

### 6.2 What You Will See

Save the file as agentops_intro.py and run `python agentops_intro.py`.

```text
Without AgentOps
  nobody looks at the runs
  traders complain on day 7
  week cost Rs 1682 found only on the bill

With AgentOps
  day  success  p95 s  tokens  cost     alerts
    1    100%    4.8   86715  Rs  130  -
    2     95%    4.6   88749  Rs  133  -
    3     98%    4.8   87264  Rs  131  -
    4     65%   12.1  219205  Rs  329  success rate dropped, p95 latency up, daily cost up
       on call engineer finds the portal change and rolls out a fix
  problem caught on day 4
```

### 6.3 How the Code Works

1. **run_agent.** Returns success and tokens and time for one run with worse values after the portal change.
2. **metrics.** Turns a day of runs into the share of good runs plus slow run time and tokens and cost.
3. **p95.** Finds the time that 95 out of 100 runs finish within.
4. **check_alerts.** Compares a day with the baseline and names what moved.
5. **with_ops.** Prints the daily numbers and stops when the first alert fires.

Look at day four. Success fell from about 98 percent to 65 percent. The slowest runs went from under 5 seconds to 12 seconds and the cost more than doubled. All three alerts fired on the same day. Without any monitoring the same problem ran for a full week and showed up only on the bill.

### 6.4 Try These Changes Yourself

1. Move the portal change to day six and see when the alert fires.
2. Make the cost alert fire at 1.2 times the baseline and count false alarms.
3. Add a tool error count to each run and an alert for it.

---

## 7. Common Mistakes

These mistakes leave teams blind once the agent is live.

### 7.1 Mistakes Teams Make

- Treating a server that is up as an agent that works.
- Recording nothing until the first complaint.
- Watching only averages and missing slow runs.
- No baseline so no way to tell normal from bad.
- Changing prompts and models with no version record.
- Alerts that go to an inbox nobody reads.

> **Golden Rule**
> 
> Measure answer quality and not only uptime. An agent can stay online all week while giving wrong answers to every user.

---

## 8. Interview Questions

These questions check whether you understand AgentOps.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is AgentOps? | Deploying and watching and improving agents in production. |
| Why is a healthy server not enough? | Agents can give wrong answers without any error. |
| What is a baseline? | The normal value of a metric used to spot change. |
| Name three signals to watch early. | Success rate and latency and cost per day. |
| Why version prompts? | To know which prompt made an answer and roll back. |
| Why watch slow runs and not averages? | Averages hide the runs that frustrate users most. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Record every run from the first day.
- Measure success and speed and tokens and cost.
- Set baselines and alert on big changes.
- Version prompts and models.
- Judge answers and not just uptime.

### 9.2 What Comes Next

Good records start with good log lines. The next lesson **Structured Logging** covers how to write logs that machines and people can search.

