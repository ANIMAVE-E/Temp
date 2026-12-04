# Cost per Successful Task

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-cost-per-successful-task

Teams often track the cost of a model call or the cost per thousand tokens. Those numbers are easy to see on a bill but they can mislead. A cheaper model may need more steps and more retries. It may fail more often so that a person must fix the work by hand. The bill for model calls falls while the real cost of getting work done rises. **Cost per successful task** measures what it truly costs to finish one piece of work. You add every model call and every tool fee for all attempts including failed ones. You add the cost of the people who fix failures. Then you divide by the tasks that were truly finished. Setups are compared on this number and not on price per call.

![Add every model and tool cost. Include retries and failed runs. Add the cost of human fixes. Divide by tasks truly finished. Compare setups on this number](../images/aad-cost-per-successful-task/overview.png)

*Measure the cost of results and not of calls.*

This lesson covers what goes into the cost of a task and how to count success. It also covers how to use the number to compare setups. A Python example then compares three model setups for mango export documents.

---

## 1. Understanding Cost per Success

These words describe the true cost of agent work.

- **Cost per call:** What one model request costs.
- **Cost per task:** All costs for one task across every call and retry.
- **Success:** A task that met its goal as checked by a test or a person.
- **Cost per successful task:** Total spend divided by successful tasks.
- **Human fix cost:** Staff time spent repairing failed work.
- **Unit economics:** Whether each task earns more than it costs.

> 💡 **Think of It Like This**
> 
> Think of a mango packing house in Dapoli hiring workers to pack boxes. One worker is paid less per hour but packs boxes that often fail inspection. Those boxes must be repacked by a supervisor.
> 
> Another worker costs more per hour but almost every box passes. The owner compares the cost of each box that passes and not the hourly wage.
> 
> **The hourly wage is the cost per call. A box that passes is a successful task. Repacking is the human fix cost.**

---

## 2. A Real Story: The Cheaper Model

Dapoli is a town in Ratnagiri district in the Konkan. It is known for its agricultural university and the Alphonso mangoes grown in the area.

### 2.1 The Setup

A mango exporters group in Dapoli used an agent to prepare export documents such as invoices and packing lists and phytosanitary forms. Group secretary Sachin Bhave asked to cut the model bill. Developer Ketaki Joshi moved the agent from a large model to a small one and the cost per call fell by more than eighty percent.

### 2.2 What Went Wrong

The monthly model bill fell and the team celebrated. Then the operations staff complained. More documents had errors and the agent needed more steps for each one. Staff spent evenings fixing failed documents before shipments left.

When the staff hours were added the savings were much smaller than they looked.

![The agent switched to a cheaper model. Cost per call fell sharply. More tasks failed and retried. Staff fixed documents by hand at night](../images/aad-cost-per-successful-task/cheap.png)

*A cheaper call made work slower to finish.*

### 2.3 Counting the Right Number

Ketaki measured what each finished document really cost.

> 💡 **Step by Step**
> 
> - Every call and tool fee was tagged with a task id.
> - Retries and failed attempts stayed in the total.
> - A document counted as successful only after it passed checks.
> - Staff time on failed documents was priced at sixty rupees each.
> - Three setups were compared on the total cost of each task.
> - A small model with a large model as backup won.

---

## 3. What Goes Into the Cost

The full cost has several parts.

![The full cost of a task includes model tokens and tool and API fees and retries and failed runs and human fixes](../images/aad-cost-per-successful-task/parts.png)

*Leave nothing out.*

| Part | Often Forgotten Because |
|---|---|
| Model tokens | Rarely forgotten |
| Tool and API fees | Billed by another vendor |
| Retries | Hidden inside one task |
| Failed runs | No result so nobody looks |
| Human fixes | Paid as salary and not on a bill |
| Servers and storage | Shared with other work |

Getting these numbers is easier than it sounds. Every model reply from the OpenAI and Anthropic APIs carries a `usage` field with input and output tokens. Cached input tokens are reported too and are billed at a lower rate. Log these with a task id on every call and multiply by the price list for that model. Tracing tools such as LangSmith and Langfuse group all calls of one run into a trace and show its cost. That gives you cost per task almost for free.

> **Golden Rule**
> 
> Count failed and retried runs in the total. Leaving them out makes a weak setup look cheaper than it really is.

---

## 4. Defining Success

The number is only as good as the success check.

- **Clear goal:** A document that passes all checks and needs no edit.
- **Checked:** By a test or a reviewer and not by the agent itself.
- **Same rule for all setups:** Otherwise the comparison is unfair.
- **Partial credit:** Decide whether half done work counts.
- **Sample review:** Check a sample by hand to keep the rule honest.

---

## 5. Using the Number

This number guides many choices.

- **Model choice:** Compare full cost and not price per call.
- **Routing:** Check whether a cascade beats a single model.
- **Pricing:** Make sure each task earns more than it costs.
- **Budgets:** Plan spend from expected tasks and their cost.
- **Trends:** A rising number is an early warning of quality loss.

---

## 6. Cost per Success in Python

This example runs 1000 export document tasks with three setups. A large model is costly per call but succeeds often. The small model is cheap per call but fails more and needs more steps. A third setup tries the small model first and uses the large model only when the small one fails. Each task gets up to two attempts and a failed task costs sixty rupees of staff time. The code prints cost per call and success and two cost numbers.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The prices and success rates are made up for teaching.

```python
import random

SETUPS = {
    "large model": {"per_call": 2.40, "p_success": 0.93, "calls": (3, 5)},
    "small model": {"per_call": 0.15, "p_success": 0.70, "calls": (4, 9)},
    "small then large": {"per_call": None, "p_success": None, "calls": None},
}
TOOL_COST = 0.30
HUMAN_COST = 60.0
MAX_ATTEMPTS = 2


def attempt(rng, name):
    s = SETUPS[name]
    calls = rng.randint(*s["calls"])
    ok = rng.random() < s["p_success"]
    return calls, calls * s["per_call"] + TOOL_COST * calls, ok


def run_task(rng, setup):
    calls = 0
    spend = 0.0
    if setup == "small then large":
        plan = ["small model", "large model"]
    else:
        plan = [setup] * MAX_ATTEMPTS
    for name in plan:
        c, cost, ok = attempt(rng, name)
        calls += c
        spend += cost
        if ok:
            return calls, spend, True
    return calls, spend, False


def main():
    tasks = 1000
    print(f"{tasks} export document tasks  human fix for a failed task Rs {HUMAN_COST:.0f}")
    print()
    print("setup              cost per call  success  agent spend  agent cost per success  full cost per task")
    for setup in SETUPS:
        rng = random.Random(21)
        calls = spend = 0.0
        wins = 0
        for _ in range(tasks):
            c, s, ok = run_task(rng, setup)
            calls += c
            spend += s
            wins += ok
        human = (tasks - wins) * HUMAN_COST
        per_call = spend / calls
        print(
            f"{setup:<18} {per_call:>13.2f}  {wins / tasks:>7.0%}  {spend:>11.0f}  {spend / wins:>22.2f}"
            f"  {(spend + human) / tasks:>18.2f}"
        )
    print()
    print("agent cost per success = agent spend / tasks the agent finished")
    print("full cost per task = (agent spend + human fixes) / all tasks")


main()
```

### 6.2 What You Will See

Save the file as cost_per_success.py and run `python cost_per_success.py`.

```text
1000 export document tasks  human fix for a failed task Rs 60

setup              cost per call  success  agent spend  agent cost per success  full cost per task
large model                 2.70     100%        11483                   11.53               11.72
small model                 0.45      90%         3843                    4.26                9.66
small then large            0.81      98%         6283                    6.43                7.66

agent cost per success = agent spend / tasks the agent finished
full cost per task = (agent spend + human fixes) / all tasks
```

### 6.3 How the Code Works

1. **SETUPS.** Price per call and chance of success and number of calls per attempt.
2. **attempt.** Runs one try and returns calls and spend and success.
3. **run_task.** Tries twice with one model or small then large.
4. **HUMAN_COST.** Staff cost for every task the agent could not finish.
5. **main.** Prints cost per call and agent cost per success and full cost per task.

Look at the table. The small model had the lowest cost per call at 45 paise against Rs 2.70 for the large one. That gap shrank once human fixes for the tenth of tasks it failed were added. The small then large setup cost 81 paise per call and finished 98 percent of tasks. Its full cost per task of Rs 7.66 was the lowest of the three. Notice the two cost columns divide by different counts. Agent cost per success divides agent spend by tasks the agent finished on its own. Full cost per task adds the human fixes. Once staff repair every failed task all 1000 tasks are finished so it divides by all of them.

### 6.4 Try These Changes Yourself

1. Raise the human fix cost to Rs 200 and compare again.
2. Lower the small model success to 50 percent.
3. Allow three attempts and compare the totals.

---

## 7. Common Mistakes

These mistakes hide the real cost of agent work.

### 7.1 Mistakes Teams Make

- Judging setups by price per call.
- Leaving failed runs out of the total.
- Ignoring the staff time spent on fixes.
- Letting the agent decide its own success.
- Comparing setups with different success rules.
- Never tracking the number over time.

> **Golden Rule**
> 
> Include the cost of human fixes in every comparison. A failure that a person repairs is still a cost even if it never shows on the model bill.

---

## 8. Interview Questions

These questions check whether you can price finished work correctly.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why is cost per call misleading? | It ignores retries and failures and human fixes. |
| What goes into full task cost? | Model and tool fees and retries and human fixes. |
| Who should judge success? | A test or a reviewer and not the agent. |
| Why include failed runs? | They were paid for even without a result. |
| How does this help model choice? | Setups are compared on results and not price. |
| What does a rising number warn of? | Falling quality or growing retries. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Count every call and tool fee.
- Keep failed attempts in the total.
- Add human fix cost.
- Divide by truly finished tasks.
- Compare setups on this number.

### 9.2 What Comes Next

Knowing cost per task helps plan for growth. The next lesson **Capacity Planning** covers how much of everything you will need.

