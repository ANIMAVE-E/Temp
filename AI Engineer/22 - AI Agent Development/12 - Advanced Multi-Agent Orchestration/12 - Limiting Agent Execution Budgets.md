# Limiting Agent Execution Budgets

*AI Engineer › AI Agent Development › Advanced Multi-Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-limiting-agent-execution-budgets

An agent told to find the best answer will keep looking as long as it is allowed to. In a team of agents that cost multiplies. A supervisor calls workers and they call tools and some of them retry. Without limits one question can cost a hundred times more than planned and nobody notices until the monthly bill arrives. **Limiting agent execution budgets** means giving every task a fixed amount of money and calls and time. That budget is split across the agents. Code checks it before each call. A soft limit switches to cheaper work and a hard limit stops the task with an honest partial answer.

![A task budget of Rs 6 is split into Rs 1 for the planner and Rs 4 for research and Rs 1 kept for the writer to produce the reply](../images/aad-limiting-agent-execution-budgets/overview.png)

*Every agent gets a share. The reply always has money left.*

This lesson covers what to limit and how to split a budget across agents. It also covers what to do when the budget runs low. A Python example then plans a banana shipment with no budget and with a budget of Rs 6.

---

## 1. Understanding Budgets

These words describe limits on what a task may use.

- **Execution budget:** The money and calls and time one task may use.
- **Sub-budget:** The share of the task budget given to one agent.
- **Soft limit:** A level that triggers cheaper work such as a smaller model.
- **Hard limit:** A level that stops the agent at once.
- **Graceful degradation:** Doing less but still giving a useful answer as money runs low.
- **Quota:** A limit across many tasks such as per user per day.

> 💡 **Think of It Like This**
> 
> Think of a mother in Bhusawal sending her son to the market with Rs 500. She tells him to keep Rs 100 for the auto back. When he has spent most of the rest he buys only the things on the top of the list.
> 
> He never borrows from the shopkeeper. If something is left unbought he tells her what it was.
> 
> **The Rs 500 is the task budget and the auto fare is the share kept for the reply. Buying only the top items is the soft limit. Never borrowing is the hard limit and telling her what is missing is the partial answer.**

---

## 2. A Real Story: The Freight Search That Never Stopped

Bhusawal is a major railway junction in the banana belt of Jalgaon district. Traders there send bananas north by rail and road every day.

### 2.1 The Setup

A banana trading firm in Bhusawal used agents to plan each shipment. Owner Nilesh Chaudhari wanted the cheapest route by rail or road for every load. Developer Mayuri Wagh built a planner and a research agent and a writer. The research agent was told to find the cheapest option.

### 2.2 What Went Wrong

The research agent took the instruction literally. It checked every route and every transporter and every day of the week with a large model call each time. A normal query had been planned at about Rs 4. The average became Rs 26 and some queries ran into hundreds of checks.

The firm ran about 10,000 queries in the first month and the bill came to Rs 2.6 lakh. Most of the extra checks found nothing better than the first few.

![Find the cheapest route goes to a research agent that checks every option. A query costs Rs 26 against Rs 4 planned and the monthly bill is Rs 2.6 lakh](../images/aad-limiting-agent-execution-budgets/endless-search.png)

*Nothing told the agent when enough was enough.*

### 2.3 Putting Limits in Code

Mayuri gave each query a budget and split it.

> 💡 **Step by Step**
> 
> - Each query got Rs 6 split as Rs 1 for planning and Rs 4 for research and Rs 1 for the reply.
> - Code checked the research share before every model call and tool call.
> - At 80 percent of its share the research agent moved to a small model.
> - At 100 percent it stopped and passed the best route found so far.
> - The reply said the search was cut short and named the best option found.

---

## 3. What to Limit

Limit the things that grow with every step.

| Limit | Why | Example |
|---|---|---|
| Money | The real cost of the task | Rs 6 a query |
| Model calls | Each call adds cost and delay | 20 calls a query |
| Tokens | Long prompts cost more | 30,000 tokens a query |
| Tool calls | Some tools charge or rate limit | 15 price checks |
| Wall time | Users stop waiting | 40 seconds |
| Depth | Helpers that call helpers | Two levels of delegation |

---

## 4. Splitting a Budget Across Agents

A single total is not enough. One greedy agent can use all of it.

- **Give each agent a share:** The supervisor or code assigns sub-budgets when the task starts.
- **Keep a reserve for the reply:** The final answer must never be starved.
- **Check before every call:** Code compares the cost of the next call with what is left.
- **Return unused money:** A share not used can pass to the next agent.
- **Record spending:** Log each agent's spend so you can tune the split.

> **Golden Rule**
> 
> Check the budget in code before every call. A limit written only in the prompt is a wish.

---

## 5. When the Budget Runs Low

Running out should be planned like any other outcome.

![Normal work uses the big model. At 80 percent used a soft limit switches to a small model and skips extras. At 100 percent used a hard limit stops and replies with what is known](../images/aad-limiting-agent-execution-budgets/levels.png)

*Spend less before you must stop. Then stop cleanly.*

- **Degrade first:** Use a smaller model or skip optional checks at the soft limit.
- **Stop cleanly:** At the hard limit pass on the best result so far.
- **Be honest:** Tell the user the search was limited.
- **Watch the patterns:** Tasks that always hit the limit need a better plan or a bigger budget.
- **Add quotas:** Limit spend per user and per day as a second line of defence.

---

## 6. Knowing the Cost Before the Call

Checking the budget before a model call has a catch. You know the input tokens before the call but not how many output tokens the model will write. Production systems handle this in three steps.

1. **Cap the output:** Every model API lets you set the most output tokens a call may produce. It is called `max_tokens` or `max_output_tokens` depending on the API. This turns an unknown cost into a known worst case.
2. **Reserve the worst case:** Count the input tokens and reserve input cost plus the capped output cost. Refuse the call if that does not fit.
3. **Settle with real usage:** Every response reports the tokens it actually used. Charge that amount and give the rest of the reservation back.

Here is the idea with example prices in rupees per million tokens. Real prices change often so read them from config and never hard code them in the agent.

```python
PRICES = {"big": (200, 800), "small": (15, 60)}


def cost(model, input_tokens, output_tokens):
    in_price, out_price = PRICES[model]
    return (input_tokens * in_price + output_tokens * out_price) / 1_000_000


left = 4.00
prompt_tokens, max_output = 3000, 500
reserve = cost("big", prompt_tokens, max_output)
print(f"worst case for this call Rs {reserve:.3f} and Rs {left:.2f} left so the call is allowed")
left -= reserve

used_output = 180
actual = cost("big", prompt_tokens, used_output)
left += reserve - actual
print(f"the call really cost Rs {actual:.3f} so Rs {reserve - actual:.3f} goes back and Rs {left:.3f} is left")

```

Running it prints this.

```text
worst case for this call Rs 1.000 and Rs 4.00 left so the call is allowed
the call really cost Rs 0.744 so Rs 0.256 goes back and Rs 3.256 is left
```

When several workers run in parallel the reservation matters even more. Without it two workers can each see Rs 1 left and both spend it. Keep the shared budget in one place such as the supervisor or a Redis counter and reserve before each call.

---

## 7. Set a Budget in Python

This example plans one banana shipment with 40 possible routes. It runs once with no budget and once with Rs 6 split across a planner and a research agent and a writer. The research agent drops to a small model at 80 percent of its share. The costs are rough figures for the example.

### 7.1 The Full Code

The code needs only Python 3.9 or newer.

```python
BIG, SMALL, TOOL = 0.50, 0.05, 0.10
ROUTES = [("rail to Delhi", 1.92), ("road to Delhi", 2.30), ("rail to Lucknow", 2.05), ("road to Indore", 1.40)] * 10
ROUTES = [(f"{name} option {i + 1}", cost + (i % 7) * 0.03) for i, (name, cost) in enumerate(ROUTES)]
ALLOCATION = {"planner": 1.00, "research": 4.00, "writer": 1.00}
SOFT = 0.8


class Budget:
    def __init__(self, limit):
        self.limit, self.spent = limit, 0.0

    def can(self, cost):
        return self.spent + cost <= self.limit + 1e-9

    def spend(self, cost):
        self.spent += cost


def unlimited():
    spent = 2 * BIG
    best = None
    for name, rate in ROUTES:
        spent += BIG + TOOL
        best = min(best or (name, rate), (name, rate), key=lambda r: r[1])
    spent += 2 * BIG
    return spent, len(ROUTES), best


def budgeted():
    log = []
    plan = Budget(ALLOCATION["planner"])
    plan.spend(2 * BIG)
    research = Budget(ALLOCATION["research"])
    checked, best, model = 0, None, "big"
    for name, rate in ROUTES:
        if model == "big" and research.spent + BIG + TOOL > SOFT * research.limit:
            model = "small"
            log.append(f"research at Rs {research.spent:.2f} of Rs {research.limit:.2f} so it switches to the small model")
        cost = (BIG if model == "big" else SMALL) + TOOL
        if not research.can(cost):
            log.append(f"research stops at Rs {research.spent:.2f} after {checked} of {len(ROUTES)} routes")
            break
        research.spend(cost)
        checked += 1
        best = min(best or (name, rate), (name, rate), key=lambda r: r[1])
    writer = Budget(ALLOCATION["writer"])
    writer.spend(2 * BIG)
    total = plan.spent + research.spent + writer.spent
    return total, checked, best, log


spent, checked, best = unlimited()
print("== no budget")
print(f"  checked {checked} routes  spent Rs {spent:.2f}  best {best[0]} at Rs {best[1]:.2f} a kg")
print()
spent, checked, best, log = budgeted()
print("== budget of Rs 6 split across three agents")
for line in log:
    print(f"  {line}")
print(f"  checked {checked} routes  spent Rs {spent:.2f}  best {best[0]} at Rs {best[1]:.2f} a kg")
print("  reply says the search was cut short and names the best route found so far")
```

### 7.2 What You Will See

Save the file as freight_budget.py and run `python freight_budget.py`.

```text
== no budget
  checked 40 routes  spent Rs 26.00  best road to Indore option 8 at Rs 1.40 a kg

== budget of Rs 6 split across three agents
  research at Rs 3.00 of Rs 4.00 so it switches to the small model
  research stops at Rs 3.90 after 11 of 40 routes
  checked 11 routes  spent Rs 5.90  best road to Indore option 8 at Rs 1.40 a kg
  reply says the search was cut short and names the best route found so far
```

### 7.3 How the Code Works

1. **ROUTES.** Forty route options with a cost per kg.
2. **Budget.** Tracks spending and says whether the next call fits.
3. **unlimited.** Checks every route with a big model call and a tool call.
4. **budgeted.** Gives each agent its share. The research agent switches to the small model when the next big call would take it past 80 percent of its share. That is why the switch happens at Rs 3.00 and not Rs 3.20. It stops when the next call would not fit.
5. **The report.** Compares routes checked and money spent and the best route found.

Look at the best route in both runs. The search with no budget spent Rs 26 and found road to Indore option 8. The budgeted run spent Rs 5.90 and found the same route after checking 11 options. Most of the value came from the first few checks.

### 7.4 Try These Changes Yourself

1. Move the cheapest route to the end of ROUTES and see what the budgeted run misses.
2. Change SOFT to 0.5 and count the routes checked.
3. Give the unused writer money back to research and see how far it gets.

---

## 8. Common Mistakes

Budget mistakes show up on the bill long after the cause.

### 8.1 Mistakes Teams Make

- Telling an agent to find the best answer with no limit.
- Putting limits only in the prompt.
- Calling a model with no output token cap so the cost of one call has no upper bound.
- Setting one total budget that a single agent can use up.
- Leaving nothing for the final reply.
- Stopping abruptly with no answer at all.
- Never looking at which tasks hit their limits.

> **Golden Rule**
> 
> Keep part of every budget for the final reply. A task that spends everything on research has nothing left to answer with.

---

## 9. Interview Questions

These questions check whether you can control cost in a team of agents.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an execution budget? | The money and calls and time one task may use. |
| Why give each agent its own share? | So one agent cannot use all of it. |
| What happens at a soft limit? | The agent switches to cheaper work such as a smaller model. |
| What happens at a hard limit? | The agent stops and passes on the best result so far. |
| Where should budgets be checked? | In code before every call. |
| How do you check a budget before a call when output length is unknown? | Cap the output tokens and reserve the worst case. Then settle with the real usage the response reports. |
| What is a quota? | A limit across many tasks such as per user per day. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Give every task a budget for money and calls and time.
- Split it across agents and keep a reserve for the reply.
- Check the budget in code before each call.
- Degrade at a soft limit and stop at a hard limit.
- Tell users when a search was cut short.

### 10.2 What Comes Next

To set good budgets you must see where time and money go. The next lesson **Multi-Agent Observability** shows how to watch a team of agents at work.

