# Measuring Cost and Latency

*AI Engineer › AI Agent Development › Agent Evaluation and Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-measuring-cost-and-latency

An agent that gives good answers can still fail as a product. It may cost too much to run or keep users waiting for ages. Both problems grow quietly. The history sent to the model gets longer with every turn. A slow tool can hold a task for twenty seconds. **Measuring cost and latency** means logging the tokens and time of every step and turning them into clear numbers. Cost is worked out per task and per successful task. Latency is shown as the typical time and the slow tail and not only the average. Time is split between the model and the tools so the biggest share can be fixed first.

![Log tokens and time per step. Work out cost per task and per success. Show time at p50 and p95. Split by model and tools. Fix the biggest share first](../images/aad-measuring-cost-and-latency/overview.png)

*Measure money and time like any other result.*

This lesson covers how to work out cost and why the slow tail matters more than the average. It also covers the common causes of high cost and long waits. A Python example then compares two versions of an agent over two hundred tasks.

---

## 1. Understanding Cost and Latency

These words describe the money and time an agent uses.

- **Cost per task:** The money spent on model calls and tools for one task.
- **Cost per success:** Total cost divided by the tasks that actually succeeded.
- **Latency:** The time from a user's request to the agent's reply.
- **p50:** The time within which half of all tasks finish.
- **p95:** The time within which 95 percent of tasks finish.
- **Token:** A small piece of text that model providers charge by.

> 💡 **Think of It Like This**
> 
> Think of a craft shop in Tuensang that delivers shawls to buyers by shared taxi. The owner once looked only at the average delivery time and it seemed fine.
> 
> Then she listed every delivery. Most took a day but a few took a week because one taxi stand was slow. She also found she paid for many trips that carried nothing useful.
> 
> **The usual one day is p50. The slow week is the tail at p95. Paying for empty trips is cost that does not lead to success.**

---

## 2. A Real Story: The Average Looked Fine

Tuensang is a district in eastern Nagaland near the Myanmar border. Its Chang and Sangtam weavers make bright shawls sold across the state.

### 2.1 The Setup

A weavers' shop in Tuensang used an agent to answer buyers and take orders on chat. Owner Lemba Chang wanted orders around the clock. Developer Akum Sangtam watched one number each week which was the average time per task.

### 2.2 What Went Wrong

The agent sent the whole conversation to the model on every turn so long chats grew more costly each turn. A stock tool sometimes waited twenty seconds before giving up. The average hid the slow tasks and buyers in those chats left before getting a reply.

The first monthly bill was far above the plan. About one in twenty buyers waited close to a minute.

![Only the average was watched. History grew every turn. A slow tool waited 20 seconds. The result was a big bill and buyers leaving](../images/aad-measuring-cost-and-latency/average.png)

*The average hid both problems.*

### 2.3 Measuring Money and Time

Akum logged every step and changed what he watched.

> 💡 **Step by Step**
> 
> - Every model call logged tokens in and out and time taken.
> - Every tool call logged its time.
> - Cost was divided by the number of tasks that succeeded.
> - Time was reported at p50 and p95 and the slowest task.
> - Model history was trimmed to the most recent part.
> - The stock tool got a 5 second timeout and one retry.

---

## 3. Working Out Cost

Cost comes from a few sources that add up per task. Do not guess token counts. Every major model API returns a usage record with the input and output token counts of each call. Log those numbers with the step name and the time taken.

| Source | How to Count |
|---|---|
| Input tokens | Tokens sent to the model times the input price |
| Output tokens | Tokens returned times the output price |
| Tool calls | Price per call for paid services |
| Retries | Every repeat call costs again |
| Failed tasks | Their cost is wasted so divide by successes |

> **Golden Rule**
> 
> Report cost per successful task and not only per task. Money spent on tasks that failed still has to be paid.

---

## 4. Why the Tail Matters

The average mixes fast and slow tasks into one misleading number.

![p50 shows the typical wait. p95 shows the slow tasks. The max shows the worst case](../images/aad-measuring-cost-and-latency/tail.png)

*Users remember the slow ones.*

- **p50:** What most users feel.
- **p95:** What one user in twenty suffers and where users leave.
- **Max:** Shows the worst case such as a timeout.
- **Split by step:** Shows whether the model or a tool causes the wait.
- **Time to first token:** With streaming the user starts reading early. Log the first token time separately from the full reply time.

---

## 5. Common Causes and Fixes

A few causes explain most high cost and long waits.

- **Growing history:** Trim or summarise old turns.
- **Long timeouts:** Use short timeouts with one retry.
- **Too many steps:** Combine calls where possible.
- **Big model for small jobs:** Use a smaller model for simple steps.
- **Repeat work:** Cache answers to common questions.
- **Same long prefix every call:** Keep the system prompt and tool list fixed at the start of the prompt. Most providers bill a repeated cached prefix at a lower input price and answer faster.

---

## 6. Measure Cost and Latency in Python

This example simulates two hundred chat tasks. Each task has several turns with a model call and a tool call. Version 1 sends the full history every time and waits twenty seconds when a tool is slow. Version 2 trims history and uses a five second timeout and one retry. The code works out both cost figures and a monthly projection. It also reports time at p50 and p95 and the share spent in the model and tools.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Prices are made up for the example and the seed is fixed.

```python
import random
from collections import defaultdict

PRICE_IN = 0.2
PRICE_OUT = 0.8
TASKS_PER_DAY = 3000


def run_task(rng, version):
    steps = []
    history = 600
    turns = rng.randint(3, 6)
    for t in range(turns):
        tokens_in = history if version == 1 else min(history, 1500)
        tokens_out = rng.randint(80, 200)
        steps.append(("model", tokens_in, tokens_out, 400 + tokens_in // 4 + tokens_out * 3))
        history += tokens_out + 350
        slow = rng.random() < 0.12
        tool_ms = rng.randint(200, 900)
        if slow:
            tool_ms = 20000 if version == 1 else 5000
        steps.append(("tool", 0, 0, tool_ms))
        if slow and version == 2:
            steps.append(("tool", 0, 0, rng.randint(200, 900)))
    ok = rng.random() < (0.78 if version == 1 else 0.86)
    return steps, ok


def pct(values, p):
    values = sorted(values)
    return values[min(len(values) - 1, int(p * len(values)))]


def evaluate(version, n=200):
    rng = random.Random(21)
    costs, times, wins = [], [], 0
    share = defaultdict(float)
    for _ in range(n):
        steps, ok = run_task(rng, version)
        cost = sum(i * PRICE_IN / 1000 + o * PRICE_OUT / 1000 for _, i, o, _ in steps)
        ms = sum(s[3] for s in steps)
        for kind, _, _, t in steps:
            share[kind] += t
        costs.append(cost)
        times.append(ms)
        wins += ok
    total_ms = sum(share.values())
    print(f"Version {version}  {n} tasks")
    print(f"  cost per task         Rs {sum(costs) / n:.2f}")
    print(f"  cost per success      Rs {sum(costs) / wins:.2f}  ({wins} succeeded)")
    print(f"  most costly task      Rs {max(costs):.2f}")
    print(f"  {'month at ' + str(TASKS_PER_DAY) + ' a day':<22}Rs {sum(costs) / n * TASKS_PER_DAY * 30:.0f}")
    print(f"  time average          {sum(times) / n / 1000:.1f} s")
    print(f"  time p50 p95 max      {pct(times, 0.5) / 1000:.1f} s  {pct(times, 0.95) / 1000:.1f} s  {max(times) / 1000:.1f} s")
    print(f"  time spent in model   {100 * share['model'] / total_ms:.0f} percent  in tools {100 * share['tool'] / total_ms:.0f} percent")
    print()


def main():
    print(f"Prices used  Rs {PRICE_IN} per 1000 input tokens  Rs {PRICE_OUT} per 1000 output tokens")
    print()
    evaluate(1)
    evaluate(2)


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as cost_latency.py and run `python cost_latency.py`.

```text
Prices used  Rs 0.2 per 1000 input tokens  Rs 0.8 per 1000 output tokens

Version 1  200 tasks
  cost per task         Rs 1.91
  cost per success      Rs 2.34  (163 succeeded)
  most costly task      Rs 3.12
  month at 3000 a day   Rs 171790
  time average          18.0 s
  time p50 p95 max      10.8 s  47.4 s  68.0 s
  time spent in model   30 percent  in tools 70 percent

Version 2  200 tasks
  cost per task         Rs 1.56
  cost per success      Rs 1.80  (174 succeeded)
  most costly task      Rs 2.32
  month at 3000 a day   Rs 140756
  time average          9.9 s
  time p50 p95 max      9.4 s  18.5 s  25.8 s
  time spent in model   50 percent  in tools 50 percent
```

### 6.3 How the Code Works

1. **PRICE_IN and PRICE_OUT.** Example prices per thousand tokens.
2. **run_task.** Builds the steps of one task with tokens and time.
3. **pct.** Finds the time below which a given share of tasks finished.
4. **evaluate.** Adds up cost and time and prints every number.
5. **TASKS_PER_DAY.** Used to project the monthly bill.

Look at version 1. The average time was 18 seconds but p95 was 47 seconds. Tools took 70 percent of all time because of the long timeout. Cost per success was Rs 2.34. Version 2 cut p95 to 18.5 seconds and cost per success to Rs 1.80. The monthly projection fell by about Rs 31,000.

### 6.4 Try These Changes Yourself

1. Trim history to 800 tokens in version 2 and see the cost.
2. Raise the slow tool chance to 0.3 and watch p95.
3. Double PRICE_OUT and see which version changes more.

---

## 7. Common Mistakes

These mistakes hide money and time problems.

### 7.1 Mistakes Teams Make

- Watching only the average time.
- Ignoring cost per success.
- Sending the full history on every turn.
- Long timeouts on slow tools.
- Not splitting time between model and tools.
- No monthly projection before launch.

> **Golden Rule**
> 
> Watch p95 and not only the average. The slow tasks are where users give up and where most complaints come from.

---

## 8. Interview Questions

These questions check whether you can measure cost and latency.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why report cost per success? | Failed tasks still cost money. |
| What is p95 latency? | Only 5 percent of tasks take longer than this. |
| Why is the average misleading? | A few very slow tasks hide inside it. |
| Why does cost grow in long chats? | The history sent each turn keeps growing. |
| How do you cut tool waits? | Short timeouts with one retry. |
| Why split time by step? | To see whether the model or a tool is slow. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Log tokens and time for every step.
- Report cost per success.
- Watch p95 as well as p50.
- Split time between model and tools.
- Trim history and shorten timeouts.

### 9.2 What Comes Next

All these checks work best when they run by themselves. The last lesson of this module **Building an Automated Evaluation Pipeline** joins them into one system.

