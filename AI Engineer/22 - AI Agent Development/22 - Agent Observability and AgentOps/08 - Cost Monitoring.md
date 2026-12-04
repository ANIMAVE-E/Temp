# Cost Monitoring

*AI Engineer › AI Agent Development › Agent Observability and AgentOps* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-cost-monitoring

Every agent run spends money. Model calls are billed by input and output tokens at prices that differ by model. Many tools are paid too such as search or market data or maps. On top come hosting and storage. A small change can multiply the cost. A new default model or a loop or a chatty prompt may do it and the first sign is often the monthly invoice. **Cost monitoring** puts a price on each call to a model or tool as it happens. It sums the cost per run and per feature and per day. Daily spend is compared with a budget and an alert goes out on the first bad day instead of at month end. It also reports cost per successful task which is the number that matters to the business.

![Price every model and tool call. Sum the cost per run. Group by feature and model and day. Compare with a daily budget. Alert on the first bad day](../images/aad-cost-monitoring/overview.png)

*Know the cost today and not at month end.*

This lesson covers how to work out the cost of a run and which views of cost help. It also covers budgets and the spend behind each success. A Python example then tracks a week of a fish market agent where a routing change sends every task to the large model.

---

## 1. Understanding Cost Monitoring

These words describe tracking what an agent costs.

- **Unit price:** What a provider charges per million tokens or per tool call. Input and output tokens have separate prices.
- **Cost per run:** Model and tool and other charges for one run.
- **Cost per good task:** Total cost divided by runs that succeeded.
- **Budget:** The planned spend for a day or month.
- **Cost attribution:** Tying spend to a feature or team or customer.
- **Model routing:** Choosing which model handles each kind of task.

> 💡 **Think of It Like This**
> 
> Think of a fish trader in Sonamura who hires boats to bring catch from the river. Small boats are cheap and big boats cost five times more. One day a new helper books big boats for every trip.
> 
> A trader who checks the boat bill each evening notices the jump that same night. One who waits for the monthly account finds out weeks later.
> 
> **Boats are models. The evening check is daily cost monitoring. Booking big boats for every trip is a routing change gone wrong.**

---

## 2. A Real Story: The Large Model for Everything

Sonamura is a subdivision town in Sepahijala district of Tripura on the Gumti river near the border with Bangladesh. Fishing and fish trade are a large part of local work.

### 2.1 The Setup

A fishers cooperative in Sonamura ran an agent that gave fish prices and weather tips and fish disease advice. Prices and weather used a small cheap model. Disease advice used a large model because mistakes there were costly. Cooperative head Bipul Sarkar set a monthly budget for the agent. Developer Tanushree Das tracked tokens but not money.

### 2.2 What Went Wrong

While fixing a bug in disease advice Tanushree changed the default model to the large one. She meant to change it back. Every price and weather question now went to the large model. Answers looked the same so nobody noticed.

The invoice at month end was almost double the budget. All that extra spend bought nothing that users could see.

![The default model was switched to large. Every question cost more. Nobody checked daily spend. The bill doubled by month end](../images/aad-cost-monitoring/bill.png)

*The first sign was the invoice.*

### 2.3 Pricing Every Call

Tanushree added cost monitoring.

> 💡 **Step by Step**
> 
> - Each model call was priced from its tokens and the model price list.
> - Each paid tool call added its own price.
> - Runs were summed by feature and model and day.
> - A daily budget was set from the monthly one.
> - An alert fired on any day over budget.
> - A cost by feature and model view showed price questions on the large model.

---

## 3. Working Out the Cost of a Run

The cost of a run adds up from a few parts.

![The cost of one run adds input tokens times price and output tokens times price and paid tool calls and a share of hosting and storage](../images/aad-cost-monitoring/parts.png)

*Add every part and not just the model.*

| Part | Example in Rs |
|---|---|
| Input 2500 tokens on small model | 0.05 |
| Output 400 tokens on small model | 0.03 |
| Market price tool call | 0.40 |
| Same input on large model | 0.63 |
| Same output on large model | 0.40 |

Real price lists need a few more lines than this table. Providers quote prices per million tokens so divide carefully. Input tokens read from a prompt cache are billed at a lower rate than fresh input. Some providers also charge extra to write to the cache. Reasoning models bill their hidden reasoning tokens as output tokens even though the user never sees them. Batch APIs run jobs later at a large discount which suits nightly evaluation runs. Read these numbers from the usage object of each response as covered in the previous lesson and price each one with its own rate. Using one blended rate for all input tokens can make your cost figures wrong by a wide margin once caching is on.

> **Golden Rule**
> 
> Keep price lists in one place with a date. Providers change prices and a stale list makes every cost number wrong.

---

## 4. Views of Cost

Different groupings answer different questions.

- **By day:** Catches sudden jumps.
- **By feature and model:** Shows which work runs on which model.
- **By customer:** Shows who is costly to serve.
- **Per good task:** Shows value for money including failed runs.
- **By prompt version:** Shows the cost of a change.

---

## 5. Budgets and Limits

Budgets turn cost data into action.

| Control | What It Does |
|---|---|
| Daily budget alert | Warns a person on the first day over |
| Per user cap | Stops one user from using too much |
| Per run cap | Stops a looping run |
| Model routing rules | Keeps cheap tasks on cheap models |
| Review of top features | Finds where savings matter most |

---

## 6. Monitor Cost in Python

This example runs nine hundred questions a day for a week across three features. Prices and weather should use the small model and disease advice the large one. Some features also call a paid tool. In the first week a routing change on day four sends every task to the large model. The report prints daily spend and spend per success and flags days over budget. It also shows cost by feature and model on the last day.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Prices are made up rupee figures per thousand tokens so the numbers stay readable and the seed is fixed.

```python
import random
from collections import defaultdict

PRICES = {
    "small": {"input": 0.02, "output": 0.08},
    "large": {"input": 0.25, "output": 1.00},
}
TOOL_PRICE = {"weather": 0.10, "market": 0.40}
DAILY_BUDGET = 900
CHANGE_DAY = 4


def model_for(feature, day, routing_bug):
    if routing_bug and day >= CHANGE_DAY:
        return "large"
    return "large" if feature == "disease advice" else "small"


def one_run(rng, feature, day, routing_bug):
    model = model_for(feature, day, routing_bug)
    tin = rng.randint(1500, 3500)
    tout = rng.randint(200, 600)
    cost = tin / 1000 * PRICES[model]["input"] + tout / 1000 * PRICES[model]["output"]
    tools = ["weather"] if feature == "weather tips" else ["market"] if feature == "fish prices" else []
    cost += sum(TOOL_PRICE[t] for t in tools)
    ok = rng.random() < 0.92
    return {"feature": feature, "model": model, "cost": cost, "ok": ok}


def run_week(routing_bug):
    rng = random.Random(13)
    features = ["fish prices"] * 5 + ["weather tips"] * 3 + ["disease advice"] * 2
    week = []
    for day in range(1, 8):
        runs = [one_run(rng, rng.choice(features), day, routing_bug) for _ in range(900)]
        week.append(runs)
    return week


def report(week, title):
    print(title)
    print("  day   runs  cost Rs  per good task  status")
    for day, runs in enumerate(week, 1):
        cost = sum(r["cost"] for r in runs)
        good = sum(r["ok"] for r in runs)
        flag = "OVER BUDGET" if cost > DAILY_BUDGET else "ok"
        print(f"  {day:>3}  {len(runs):>5}  {cost:>7.0f}  {cost / good:>13.2f}  {flag}")
    last = week[-1]
    by = defaultdict(float)
    for r in last:
        by[(r["feature"], r["model"])] += r["cost"]
    print("  day 7 cost by feature and model")
    for (feature, model), c in sorted(by.items(), key=lambda kv: -kv[1]):
        print(f"    {feature:<15} {model:<6} Rs {c:>6.0f}")
    print(f"  week total Rs {sum(r['cost'] for d in week for r in d):,.0f}")


def main():
    report(run_week(routing_bug=True), "Routing change on day 4 sends every task to the large model")
    print()
    report(run_week(routing_bug=False), "Routing as planned")


main()
```

### 6.2 What You Will See

Save the file as cost_monitoring.py and run `python cost_monitoring.py`.

```text
Routing change on day 4 sends every task to the large model
  day   runs  cost Rs  per good task  status
    1    900      446           0.54  ok
    2    900      452           0.54  ok
    3    900      444           0.54  ok
    4    900     1139           1.38  OVER BUDGET
    5    900     1136           1.38  OVER BUDGET
    6    900     1132           1.37  OVER BUDGET
    7    900     1141           1.39  OVER BUDGET
  day 7 cost by feature and model
    fish prices     large  Rs    661
    weather tips    large  Rs    297
    disease advice  large  Rs    183
  week total Rs 5,889

Routing as planned
  day   runs  cost Rs  per good task  status
    1    900      446           0.54  ok
    2    900      452           0.54  ok
    3    900      444           0.54  ok
    4    900      456           0.55  ok
    5    900      438           0.53  ok
    6    900      463           0.56  ok
    7    900      453           0.55  ok
  day 7 cost by feature and model
    fish prices     small  Rs    222
    disease advice  large  Rs    183
    weather tips    small  Rs     48
  week total Rs 3,152
```

### 6.3 How the Code Works

1. **PRICES and TOOL_PRICE.** Price lists per thousand tokens and per tool call.
2. **model_for.** Picks the model for a feature with an optional routing bug.
3. **one_run.** Works out the cost of one run and whether it succeeded.
4. **report.** Prints spend per day and per success and flags days over budget.
5. **by feature and model.** Shows where the money went on the last day.

Look at day four of the first week. Daily cost jumped from about Rs 450 to Rs 1,139 and the budget alert fired. Spend per success rose from Rs 0.54 to Rs 1.38. The last day view shows fish prices and weather tips on the large model. With routing as planned the week cost Rs 3,152 instead of Rs 5,889.

### 6.4 Try These Changes Yourself

1. Make failed runs retry once and see the spend per success.
2. Add a per run cap that stops runs over Rs 2.
3. Print the share of cost that comes from tools.

---

## 7. Common Mistakes

These mistakes make cost a surprise.

### 7.1 Mistakes Teams Make

- Waiting for the monthly invoice.
- Counting model cost but not paid tools.
- One total with no split by feature or model.
- Old price lists.
- Cost per run without counting failed runs.
- No budget so no alert.

> **Golden Rule**
> 
> Report cost per successful task and not only cost per run. Failed runs still cost money and a cheaper model that fails often can cost more in the end.

---

## 8. Interview Questions

These questions check whether you understand cost monitoring.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What goes into the cost of a run? | Model tokens and paid tools and a share of hosting. |
| Why monitor cost daily? | To catch a jump on the first day. |
| How is spend per success worked out? | Total cost divided by successful runs. |
| Why split cost by model? | To catch tasks on the wrong model. |
| What is cost attribution? | Tying spend to features or teams or customers. |
| Why date price lists? | Prices change and old lists give wrong costs. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Put a price on each model call and tool call.
- Sum by feature and model and day.
- Set a daily budget with an alert.
- Watch spend per successful task.
- Keep price lists current.

### 9.2 What Comes Next

Cost and speed matter only if runs work. The next lesson **Agent Failure Monitoring** covers spotting runs that fail.

