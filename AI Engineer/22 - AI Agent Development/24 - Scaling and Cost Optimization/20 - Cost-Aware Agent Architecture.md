# Cost-Aware Agent Architecture

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-cost-aware-agent-architecture

Each lesson in this module covered one way to control cost or handle load. Real agents need many of them at once and in the right order. **A cost aware agent architecture** puts these pieces into one design. A request first checks a response cache. If it misses a router picks the cheapest model that can handle the task. The prompt is trimmed to what the step needs and laid out so prompt caching works. Work that can wait goes to batch jobs. Quotas and a daily budget guard stop one tenant or one bad day from running up the bill. When the budget is nearly used the guard steps down to cheaper models instead of failing. The real cost of each finished task is measured all the time so the design can be tuned.

![Cache answers first. Route to the right model. Trim the context. Batch what can wait. Guard the budget and measure](../images/aad-cost-aware-agent-architecture/overview.png)

*Every layer cuts cost without hurting results.*

This lesson joins the ideas from this module into one design. It covers the layers and the order in which they run. It also covers how to know the design is working. A Python example then runs a busy season day for a spice farm agent through a naive design and a cost aware one.

---

## 1. Understanding Cost Aware Design

These words describe an agent built with cost in mind.

- **Cost aware architecture:** A design where every layer considers cost and load.
- **Request path:** The order of steps a request passes through.
- **Budget guard:** A check that changes behaviour as spend nears a limit.
- **Cost layer:** One part of the design that saves money such as caching.
- **Cost dashboard:** A view of spend and cost per success over time.
- **Tuning loop:** Measuring and adjusting the layers on a schedule.

> 💡 **Think of It Like This**
> 
> Think of a spice plantation near Ponda that runs tours in the season. Common questions are answered from a printed board. Simple jobs go to young guides and hard ones to the senior guide.
> 
> Accounts are done at night in one go. The manager watches the day's spending and uses fewer paid guides when the budget runs low.
> 
> **The board is the cache. Assigning guides is routing. Night accounts are batching. The manager watching spend is the budget guard.**

---

## 2. A Real Story: The Season Bill

Ponda is a town in central Goa. It is known for its temples and the spice plantations in the hills around it.

### 2.1 The Setup

A spice plantation in Ponda ran an agent for tour questions and export quotes for spice buyers. It also wrote daily summaries for the owners. Owner Sameer Naik set a model budget for the tourist season. Developer Pooja Kamat built the first version quickly with one large model and full context and no caching.

### 2.2 What Went Wrong

When the season began the agent handled thousands of requests a day. Most were the same tour questions. Every one went to the large model with the full context. Daily summaries ran at full price in the middle of the day. The season bill reached four times the plan within weeks.

The owners asked whether the agent was worth keeping.

![A large model answered every message. Full context was sent with no cache. Reports ran at full price. The season bill reached four times the plan](../images/aad-cost-aware-agent-architecture/season.png)

*No single fix was missing. Every layer was.*

### 2.3 One Cost Aware Design

Pooja rebuilt the agent around cost layers.

> 💡 **Step by Step**
> 
> - Common tour questions were cached with their data version.
> - A router sent easy messages to a small model and quotes to a large one.
> - Prompts were trimmed and laid out with stable parts first.
> - Daily summaries moved to a batch job at night.
> - A daily budget guard moved hard requests to the small model near the limit.
> - Spend per finished quote and answer was shown on a dashboard.

---

## 3. The Layers

Each layer saves money in its own way.

![The agent rests on caching and routing and fallbacks and lean prompts and context and quotas and a budget guard](../images/aad-cost-aware-agent-architecture/layers.png)

*Each layer saves money in a different place.*

| Layer | What It Saves |
|---|---|
| Response cache | Model calls for repeated questions |
| Model routing | Large model price on easy tasks |
| Lean prompts and prompt caching | Tokens on every call |
| Batch jobs | Price and live quota for work that can wait |
| Quotas and budget guard | Runaway spend from one tenant or one day |
| Measuring cost per success | Hidden costs of failures and fixes |

> **Golden Rule**
> 
> Design cost layers together and judge them by what each finished task costs. A layer that saves on calls but adds failures may cost more overall.

---

## 4. Order of the Request Path

The order of layers matters.

- **Check the cache first:** The cheapest call is one never made.
- **Check quotas next:** Refuse or queue before spending.
- **Split off work that can wait:** Reports and summaries go to the batch lane at a lower price.
- **Route the request:** Pick the model by difficulty and budget.
- **Build a lean prompt:** Stable parts first and only needed context.
- **Record cost and outcome:** Every request feeds the dashboard.

---

## 5. Checking the Design

A cost design is proven only by numbers.

- **Cost per finished task:** Must fall or stay flat as volume grows.
- **Success rate:** Must not drop because of cheaper choices.
- **Slow replies:** p95 wait must stay within budget.
- **Savings per layer:** Know which layers earn their keep.
- **Budget guard events:** Frequent triggers mean the budget or routing needs work.

---

## 6. Cost Layers in Python

This example runs one season day of 3000 requests. Over half are common tour questions and some are export quotes and the rest are daily summaries. The naive design sends everything to the large model with full context. The cost aware design caches tour answers and routes easy requests to the small model. It also trims context and runs summaries at batch price. A budget guard moves hard requests to the small model once spend passes ninety percent of the daily budget. Failed answers cost twenty rupees each in staff time.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Prices and skills are made up for teaching and the seed is fixed.

```python
import random

PRICE = {"small": 0.05, "large": 0.50}
SECONDS = {"small": 1.2, "large": 4.0}
SKILL = {"small": {"easy": 0.95, "hard": 0.60}, "large": {"easy": 0.97, "hard": 0.92}}
HUMAN_FIX = 20.0
DAILY_BUDGET = 1500.0

FAQ = ["tour timings", "entry fee", "how to reach", "spice shop hours", "lunch menu", "parking"]


def make_day(rng, n=3000):
    out = []
    for i in range(n):
        r = rng.random()
        if r < 0.55:
            out.append(("easy", "faq:" + rng.choice(FAQ), "live"))
        elif r < 0.85:
            out.append(("hard", f"export quote {i}", "live"))
        else:
            out.append(("easy", f"daily summary {i}", "report"))
    return out


class Agent:
    def __init__(self, aware, seed=5):
        self.aware = aware
        self.rng = random.Random(seed)
        self.cache = {}
        self.spend = 0.0
        self.human = 0.0
        self.ok = 0
        self.waits = []
        self.saved = {"cache": 0.0, "routing": 0.0, "trim": 0.0, "batch": 0.0}
        self.guard_hits = 0

    def tokens(self, level):
        base = 6000 if level == "hard" else 2500
        if self.aware:
            return int(base * 0.55)
        return base

    def pick(self, level):
        if not self.aware:
            return "large"
        model = "large" if level == "hard" else "small"
        if model == "large" and self.spend > DAILY_BUDGET * 0.9:
            self.guard_hits += 1
            return "small"
        return model

    def handle(self, level, text, lane):
        if self.aware and text.startswith("faq:") and text in self.cache:
            self.saved["cache"] += self.tokens(level) / 1000 * PRICE["small"]
            self.ok += 1
            self.waits.append(0.1)
            return
        model = self.pick(level)
        toks = self.tokens(level)
        cost = toks / 1000 * PRICE[model]
        if self.aware and lane == "report":
            self.saved["batch"] += cost * 0.5
            cost *= 0.5
        if self.aware:
            full = (6000 if level == "hard" else 2500) / 1000 * PRICE[model]
            self.saved["trim"] += full - toks / 1000 * PRICE[model]
            if model == "small":
                self.saved["routing"] += toks / 1000 * (PRICE["large"] - PRICE["small"])
        self.spend += cost
        if lane == "live":
            self.waits.append(SECONDS[model])
        if self.rng.random() < SKILL[model][level]:
            self.ok += 1
            if text.startswith("faq:"):
                self.cache[text] = "answer"
        else:
            self.human += HUMAN_FIX


def p95(xs):
    xs = sorted(xs)
    return xs[int(0.95 * (len(xs) - 1))]


def main():
    day = make_day(random.Random(3))
    print(f"One season day with {len(day)} requests  daily model budget Rs {DAILY_BUDGET:.0f}")
    print()
    print("design        model spend Rs  human fixes Rs  success  p95 wait s  cost per success Rs")
    for name, aware in (("naive", False), ("cost aware", True)):
        a = Agent(aware)
        for level, text, lane in day:
            a.handle(level, text, lane)
        total = a.spend + a.human
        print(
            f"{name:<13} {a.spend:>14.0f}  {a.human:>14.0f}  {a.ok / len(day):>7.0%}"
            f"  {p95(a.waits):>10.1f}  {total / a.ok:>19.2f}"
        )
        if aware:
            print()
            print("Savings by layer in Rs")
            for k, v in a.saved.items():
                print(f"  {k:<8} {v:>8.0f}")
            print(f"  budget guard switched {a.guard_hits} hard requests to the small model")


main()
```

### 6.2 What You Will See

Save the file as cost_aware_agent.py and run `python cost_aware_agent.py`.

```text
One season day with 3000 requests  daily model budget Rs 1500

design        model spend Rs  human fixes Rs  success  p95 wait s  cost per success Rs
naive                   5215            2540      96%         4.0                 2.70
cost aware              1355            2080      97%         4.0                 1.19

Savings by layer in Rs
  cache         118
  routing       321
  trim         1121
  batch          15
  budget guard switched 28 hard requests to the small model
```

### 6.3 How the Code Works

1. **make_day.** Creates tour questions and export quotes and summaries.
2. **Agent.pick.** Routes by difficulty and applies the budget guard.
3. **Agent.handle.** Checks the cache and prices the call and records success.
4. **saved.** Tracks money saved by each layer.
5. **main.** Prints spend and success and waits and cost per success for both designs.

Look at the two designs. The naive one spent about Rs 5215 on the model. The cost aware one spent about Rs 1355 and its success rate was slightly higher. Cost per success fell from Rs 2.70 to Rs 1.19. Trimming context saved the most and routing came next. The budget guard stepped in for 28 hard requests late in the day so spend stayed near the budget.

The savings by layer do not add up to the full drop of about Rs 3860. Each layer is counted after the others are already in place. A cached tour answer is priced against a trimmed call on the small model so the cache shows only Rs 118. Against the naive design the same cache hits would have cost about Rs 2000. Layers overlap like this in every real system. To learn what one layer is really worth turn it off and run the same day again.

### 6.4 Try These Changes Yourself

1. Lower the daily budget to Rs 800 and watch the guard and success rate.
2. Turn off the cache and see the spend.
3. Send every request to the small model and compare cost per success.

---

## 7. Common Mistakes

These mistakes undermine cost aware designs.

### 7.1 Mistakes Teams Make

- Adding cost fixes one at a time with no overall design.
- Judging savings by the model bill alone.
- A budget limit that fails requests instead of stepping down.
- Caching or routing without measuring success.
- Batch work left on the live path.
- No per tenant quotas in shared systems.

> **Golden Rule**
> 
> Let the budget guard step down to cheaper options and not switch the agent off. Users should get a simpler answer rather than an error.

---

## 8. Interview Questions

These questions check whether you can design cost aware agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What comes first on the request path? | The response cache. |
| What does a budget guard do? | Steps down to cheaper options as spend nears a limit. |
| Which number judges the design? | Cost per successful task. |
| Where does work that can wait go? | Batch jobs. |
| Why measure savings per layer? | To know which layers are worth keeping. |
| What must not fall as costs fall? | Success rate. |

---

## 9. Quick Revision

Here is the lesson and the module in brief.

### 9.1 Points to Remember From This Lesson

- Cache then check quotas then route.
- Trim prompts and lay them out for caching.
- Batch what can wait.
- Guard the budget by stepping down.
- Judge every change by the cost of finished work.

### 9.2 Scaling and Cost Optimization on One Page

| Lesson | Key Idea |
|---|---|
| Model Selection for Agents | Cheapest model that passes tests on your own tasks |
| Small vs Large Models | Measure the accuracy gap at each difficulty level |
| Model Routing | Pick the model per message and default to the stronger one when unsure |
| Fallback Models | A chain across providers for errors another model can fix |
| Prompt and Context Optimization | Send only what the current step needs |
| Token Usage Reduction | Trim tool results and cap output and steps |
| Response Caching | Reuse answers tied to the data version |
| Prompt Caching | Stable parts first so the provider reuses them |
| Embedding Caching | Key vectors by model name and text hash |
| Batch Processing | Lower price for work nobody is waiting on |
| Parallel Tool Execution | Fan out within a limit for each tool |
| Rate-Limit Management | Queue on your side with live work first |
| Worker Pools | A fixed pool sized from load and limits |
| Horizontal Scaling | Stateless machines around a shared store |
| Backpressure | Bounded queues and busy replies with retry times |
| Tenant-Level Usage Quotas | Fair shares and budgets for each customer |
| Cost per Successful Task | Include retries and failures and human fixes |
| Capacity Planning | Plan for the busiest minute with headroom |
| Latency vs Accuracy Trade-Offs | Choose speed or care for each task type |
| Cost-Aware Agent Architecture | All the layers joined in one request path |

### 9.3 What Comes Next

Next comes **Deploying AI Agents to Production**. It starts with **Development vs Production Agent Environments** where teams learn how an agent moves safely from a laptop to real users.

