# Agent Performance Dashboards

*AI Engineer › AI Agent Development › Agent Observability and AgentOps* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-agent-performance-dashboards

Logs and traces and metrics are only useful if people look at them. Most teams look at a dashboard. Many dashboards are crowded with charts of servers and memory and queue sizes. In a busy hour nobody can tell from them whether the agent is helping users. **An agent performance dashboard** puts the few numbers that matter on one screen. The top row shows task success and slow run time and cost and volume. Each number is compared with last week so a change stands out. Below it the same numbers are split by feature. Every red mark links to sample runs and their traces so a person can move from what is wrong to why within a minute.

![Four headline numbers sit on top. Trends are shown against last week. Numbers are split by feature. Red marks link to sample traces. The team can answer in one minute](../images/aad-agent-performance-dashboards/overview.png)

*One screen that tells you if users are being helped.*

This lesson covers what to put on an agent dashboard and how to lay it out. It also covers comparisons and links that make it useful. A Python example then builds a text dashboard for a dairy agent where one feature is failing.

---

## 1. Understanding Dashboards

These words describe dashboards for agents.

- **Dashboard:** A screen of key numbers and charts about a system.
- **Headline metric:** One of the few numbers shown first.
- **Comparison window:** The earlier period a number is compared with.
- **p95 time:** The time within which 95 percent of runs finish. Only the slowest 5 in 100 take longer.
- **Task success:** The share of runs that did what the user asked. It must be defined per feature before it can be charted.
- **Breakdown:** The same metric split by feature or user group or version.
- **Sparkline:** A tiny trend line shown next to a number.
- **Drill down:** Moving from a summary to the runs behind it.

> 💡 **Think of It Like This**
> 
> Think of the notice board at a dairy cooperative in Saitual. An old board was covered with every circular and form ever printed. Members walked past it.
> 
> A new board shows four things in large writing. These are milk collected and payments made and complaints and the price this week against last week. A red pin marks any line that got worse with a note of whom to ask.
> 
> **The four large numbers are headline metrics. This week against last is the comparison window. The note of whom to ask is the drill down.**

---

## 2. A Real Story: Forty Charts

Saitual is a district headquarters in central Mizoram on the road east from Aizawl. Dairy and farming support many families around it.

### 2.1 The Setup

A dairy cooperative in Saitual ran an agent for members. It gave milk prices and payment status and took cattle feed orders and booked vet visits. Chairman Lalrinawma Hrahsel wanted a weekly view of how the agent was doing. Developer Vanlalruati Pachuau built a dashboard from the default charts of the hosting service.

### 2.2 What Went Wrong

The dashboard had forty charts of processor use and memory and network traffic. None showed whether tasks succeeded. When the vet booking system changed its form many bookings began to fail and take far longer. Every chart stayed calm.

Members told the cooperative office before the team noticed. Some sick cattle waited days for a visit.

![There were forty charts of CPU and memory. No chart showed answer quality. Vet visit bookings were quietly failing. Farmers found out before the team](../images/aad-agent-performance-dashboards/clutter.png)

*Many charts and none that mattered.*

### 2.3 One Useful Screen

Vanlalruati rebuilt the dashboard around users.

> 💡 **Step by Step**
> 
> - The top row showed runs and success and p95 time and cost.
> - Each number was compared with last week and marked when worse.
> - A small trend showed success for each day.
> - A table split the numbers by feature and flagged any below 90 percent.
> - Flagged rows linked to sample failed runs.
> - Server charts moved to a separate page for engineers.

---

## 3. Laying Out the Screen

A good layout reads from top to bottom like a story.

![An agent dashboard has a top row of headline numbers and a middle row of daily trends and a feature table with flags and sample runs with traces](../images/aad-agent-performance-dashboards/layout.png)

*From is it fine to where is it broken.*

| Row | Shows | Question It Answers |
|---|---|---|
| Top | Success and p95 and cost and runs | Is anything wrong |
| Trends | Daily lines for two weeks | When did it start |
| Breakdown | Same numbers per feature | Where is it |
| Samples | Links to failed runs | Why is it |

> **Golden Rule**
> 
> Put user outcomes on top and server health below. A dashboard that starts with memory charts invites people to miss the failing feature.

---

## 4. Making Numbers Readable

Small choices make a big difference to how fast people read.

- **Compare every number:** Show the change against last week.
- **Say which way is good:** Higher success is good but higher cost is bad.
- **Use fixed scales:** Auto scaled charts make noise look like a crisis.
- **Flag with rules:** Mark rows that break a set limit.
- **Show the count next to every rate:** 40 percent success on 5 runs means little. 40 percent on 500 runs is an incident.
- **Use percentiles for time:** An average hides the slow tail. p95 shows what the unluckiest users feel.
- **Keep it short:** If it does not fit on one screen cut it down.

---

## 5. Dashboards for Different People

Different readers need different views.

| Reader | Main Need |
|---|---|
| On call engineer | What is broken now and where to look |
| Product owner | Success and cost trends by feature |
| Leaders | Weekly outcomes and spend |
| Prompt authors | Results by prompt version |

---

## 6. Where the Numbers Come From

A dashboard is only as good as the records behind it. Every agent run should write one summary row when it ends. Traces hold the detail but the dashboard reads these rows.

| Field | Why the Dashboard Needs It |
|---|---|
| run id and trace id | The drill down link from a red row to the full trace |
| feature or intent | The breakdown by feature |
| outcome | Task success. Set by a tool result check or an evaluator score or user feedback |
| duration | p95 time |
| input and output tokens and cost | Cost per run and per feature |
| model and prompt version | The split that catches a bad release |
| timestamp | Trends and comparison windows |

Defining **outcome** is the hard part. For a booking the booking id coming back is a clear success. For an answer about milk prices you may need an evaluator score or a thumbs up. Write the rule down for each feature so the success number means the same thing every week.

Tracing platforms such as Langfuse and LangSmith and Arize Phoenix come with dashboards for cost and latency and scores. Many teams also send the summary rows to a normal database or metrics store and build the screen in Grafana or Metabase. The query below is the feature breakdown in plain SQL.

```python
import sqlite3

db = sqlite3.connect(":memory:")
db.execute("CREATE TABLE runs (run_id TEXT, day INTEGER, feature TEXT, ok INTEGER, secs REAL, cost REAL)")
db.executemany(
    "INSERT INTO runs VALUES (?, ?, ?, ?, ?, ?)",
    [
        ("r1", 9, "vet visit", 1, 2.1, 0.5),
        ("r2", 10, "vet visit", 0, 9.8, 0.6),
        ("r3", 11, "vet visit", 0, 8.7, 0.7),
        ("r4", 11, "milk price", 1, 1.9, 0.4),
        ("r5", 12, "milk price", 1, 2.4, 0.3),
    ],
)

query = """
SELECT feature,
       COUNT(*) AS runs,
       ROUND(AVG(ok) * 100) AS success_pct,
       ROUND(SUM(cost), 2) AS cost
FROM runs
WHERE day BETWEEN 8 AND 14
GROUP BY feature
ORDER BY success_pct
"""
for row in db.execute(query):
    print(row)
```

It prints the weakest feature first.

```text
('vet visit', 3, 33.0, 1.8)
('milk price', 2, 100.0, 0.7)
```

---

## 7. A Dashboard in Python

This example makes fourteen days of runs for a dairy agent with four features. From day ten vet visit bookings fail more often and take longer. The script prints a text dashboard. The top row compares this week with last week. A trend shows success by day on a fixed scale. A feature table flags vet visits and the last line lists sample failed runs.

### 7.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. A real dashboard would draw charts but the layout is the same.

```python
import random

RNG = random.Random(31)
FEATURES = ["milk price", "payment status", "cattle feed order", "vet visit"]
BARS = " .:-=+*#"


def make_runs(day):
    runs = []
    for _ in range(300):
        f = RNG.choice(FEATURES)
        ok = RNG.random() < (0.55 if f == "vet visit" and day >= 10 else 0.95)
        secs = RNG.uniform(1.5, 4.0) + (RNG.uniform(3, 8) if f == "vet visit" and day >= 10 else 0)
        cost = RNG.uniform(0.3, 0.8)
        runs.append({"feature": f, "ok": ok, "secs": secs, "cost": cost, "id": f"run-{day:02d}-{len(runs):03d}"})
    return runs


def p95(values):
    values = sorted(values)
    return values[int(0.95 * (len(values) - 1))]


def summary(runs):
    return {
        "runs": len(runs),
        "success": sum(r["ok"] for r in runs) / len(runs),
        "p95": p95([r["secs"] for r in runs]),
        "cost": sum(r["cost"] for r in runs),
    }


def spark(values, lo=0.80, hi=1.0):
    values = [min(max(v, lo), hi) for v in values]
    span = hi - lo
    return "".join(BARS[round((v - lo) / span * (len(BARS) - 1))] for v in values)


def arrow(now, before, higher_is_good):
    change = (now - before) / before
    good = change >= 0 if higher_is_good else change <= 0
    sign = "+" if change >= 0 else ""
    return f"{sign}{change:.0%} {'ok' if good or abs(change) < 0.05 else 'WORSE'}"


def main():
    days = {d: make_runs(d) for d in range(1, 15)}
    this_week = [r for d in range(8, 15) for r in days[d]]
    last_week = [r for d in range(1, 8) for r in days[d]]
    now, before = summary(this_week), summary(last_week)
    print("Dairy agent  this week vs last week")
    print("=" * 58)
    print(f"  Runs      {now['runs']:>7}        {arrow(now['runs'], before['runs'], True)}")
    print(f"  Success   {now['success']:>7.1%}        {arrow(now['success'], before['success'], True)}")
    print(f"  p95 time  {now['p95']:>6.1f}s        {arrow(now['p95'], before['p95'], False)}")
    print(f"  Cost      Rs {now['cost']:>5.0f}       {arrow(now['cost'], before['cost'], False)}")
    print()
    print("  Success by day  " + spark([summary(days[d])["success"] for d in range(1, 15)]) + "   day 1 to 14  scale 80 to 100 percent")
    print()
    print("  feature            runs  success  p95 s")
    for f in FEATURES:
        rs = [r for r in this_week if r["feature"] == f]
        s = summary(rs)
        mark = "  <-" if s["success"] < 0.9 else ""
        print(f"  {f:<17} {s['runs']:>5}  {s['success']:>7.0%}  {s['p95']:>5.1f}{mark}")
    print()
    failed = [r["id"] for r in this_week if r["feature"] == "vet visit" and not r["ok"]][:3]
    print("  sample failed vet visit runs:", ", ".join(failed))


main()
```

### 7.2 What You Will See

Save the file as dashboard.py and run `python dashboard.py`.

```text
Dairy agent  this week vs last week
==========================================================
  Runs         2100        +0% ok
  Success     87.5%        -7% WORSE
  p95 time     9.4s        +142% WORSE
  Cost      Rs  1155       -1% ok

  Success by day  +*=+*++++::: -   day 1 to 14  scale 80 to 100 percent

  feature            runs  success  p95 s
  milk price          536      94%    3.9
  payment status      548      94%    3.9
  cattle feed order   512      95%    3.9
  vet visit           504      66%   10.6  <-

  sample failed vet visit runs: run-08-087, run-08-122, run-09-045
```

### 7.3 How the Code Works

1. **make_runs.** Makes three hundred runs a day with a vet visit problem from day ten.
2. **summary.** Works out runs and success and p95 and cost.
3. **arrow.** Shows the change against last week and whether it is worse.
4. **spark.** Draws a tiny trend on a fixed scale.
5. **main.** Prints the top row and trend and feature table and sample runs.

Look at the top row. Success fell 7 percent and p95 time rose 142 percent and both are marked WORSE. Cost and volume stayed flat. The trend drops from day ten. The feature table shows vet visits at 66 percent with a p95 of 10.6 seconds while the others stay near 94 percent. Those sample run ids lead straight to traces.

### 7.4 Try These Changes Yourself

1. Add a row for thumbs down counts.
2. Split the table by prompt version.
3. Use an auto scale for the trend and see how it misleads.

---

## 8. Common Mistakes

These mistakes make dashboards ignored or misleading.

### 8.1 Mistakes Teams Make

- Only server charts and no user outcomes.
- Too many charts on one screen.
- Numbers without comparisons.
- Auto scaled charts that exaggerate noise.
- No split by feature.
- No links from a red mark to runs.

> **Golden Rule**
> 
> Link every flagged number to sample runs. A dashboard that shows a problem but not its runs leaves people guessing.

---

## 9. Interview Questions

These questions check whether you understand agent dashboards.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What goes on the top row? | Success and slow run time and cost and volume. |
| Why compare with last week? | So changes stand out. |
| Why split by feature? | A failing feature hides in the total. |
| Why use fixed scales? | Auto scales make noise look serious. |
| What is a drill down? | Moving from a number to the runs behind it. |
| Where do server charts go? | On a separate page for engineers. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- User outcomes on top.
- Compare with last week.
- Split by feature.
- Fixed scales and clear flags.
- Link to sample runs.

### 10.2 What Comes Next

Nobody watches a dashboard all day. The next lesson **Alerts and Notifications** covers telling people when something needs them.

