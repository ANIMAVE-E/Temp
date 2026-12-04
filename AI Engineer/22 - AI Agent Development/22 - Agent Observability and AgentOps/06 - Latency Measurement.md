# Latency Measurement

*AI Engineer › AI Agent Development › Agent Observability and AgentOps* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-latency-measurement

Users judge an agent by how long it makes them wait. Latency is the time from a request to its reply. Agents are slower and less steady than most services because each run can make several model and tool calls. Most teams first look at the average. The average hides the runs that hurt most. If one run in twenty takes twenty seconds the average may still look fine. **Latency measurement** times every run and every stage within it. It reports percentiles such as p50 and p95 and p99. It then breaks slow runs into stages so the team knows which part to fix.

![Time every run and every stage. Sort the times and read p50 and p95 and p99. Split slow runs by stage. Fix the stage behind the tail. Track the p95 every day](../images/aad-latency-measurement/overview.png)

*Measure the slow runs and not only the typical ones.*

This lesson covers percentiles and why averages mislead. It also covers which stages of an agent run to time. A Python example then times a thousand appointment runs and finds the stage behind the slow ones.

---

## 1. Understanding Latency

These words describe how speed is measured.

- **Latency:** The time between a request and its reply.
- **Percentile:** The value under which a given share of runs fall such as p95.
- **p50:** The median where half the runs are faster.
- **Tail latency:** The time taken by the slowest runs such as p99.
- **Time to first token:** How soon the user sees the first word of a streamed reply.
- **Latency budget:** The most time a stage is allowed to take.

> 💡 **Think of It Like This**
> 
> Think of the token counter at a hospital in Kamalpur. Most patients get their slip in two minutes. A few wait half an hour because their record has to come from the old file room.
> 
> The average wait sounds short. Yet the patients who waited half an hour are the ones who complain to the doctor.
> 
> **The two minute wait is the p50. Those half hour waits are the tail. And the file room is the stage behind the tail.**

---

## 2. A Real Story: The Average Looked Fine

Kamalpur is a subdivision town in Dhalai district of Tripura on the Dhalai river. It serves villages along the border with Bangladesh.

### 2.1 The Setup

A hospital in Kamalpur used a voice agent to book outpatient appointments over the phone. Medical superintendent Dr Sanjib Debnath wanted fewer people standing in line at dawn. Developer Mitali Sarkar checked the dashboard daily and saw an average reply time under four seconds.

### 2.2 What Went Wrong

Some callers waited twenty seconds in silence after asking for a slot. Many hung up and called again. Repeat calls jammed the lines by noon. The average stayed under four seconds because most calls were quick.

Nobody looked at the slowest calls until the hospital board asked why the phones were always busy.

![The average reply was under four seconds. One in twenty callers waited twenty seconds. Patients hung up and called again. Phone lines were jammed by noon](../images/aad-latency-measurement/average.png)

*The average hid the callers who suffered.*

### 2.3 Measuring the Tail

Mitali changed what the dashboard showed.

> 💡 **Step by Step**
> 
> - Each call saved its total time and the time of each stage.
> - The dashboard showed p50 and p95 and p99 instead of the average.
> - Slow calls were split by stage.
> - The slot lookup tool took fifteen seconds on some calls.
> - So the lookup got a two second timeout with a cached fallback.
> - The p95 fell from sixteen seconds to under four.

---

## 3. Percentiles Not Averages

Percentiles describe what users actually feel.

| Measure | Value in the Example | What It Tells You |
|---|---|---|
| Mean | 3.7 s | Hides the slow runs |
| p50 | 2.7 s | A typical run |
| p90 | 3.3 s | Most users are fine |
| p95 | 15.7 s | One in twenty waits a long time |
| p99 | 23.1 s | The worst common case |

> **Golden Rule**
> 
> Report p95 or p99 for every agent. The slow runs are where users give up and where most complaints come from.

---

## 4. Stages to Time

An agent run has several stages and each can be slow.

![A question arrives. The model gives a first token. A tool call fetches slots. The full reply is written. The reply is done](../images/aad-latency-measurement/stages.png)

*Time each stage on its own.*

- **Queue wait:** Time before work starts.
- **Time to first token:** What the user feels first in a streamed reply.
- **Tool calls:** Often the slowest and least steady part.
- **Model generation:** Grows with the length of the reply.
- **Total time:** The full wait from the user side.

Be careful with time to first token in an agent that calls a tool before it answers. The model's first token in that case is often a tool call that the user never sees. The first word the user hears or reads comes only after the tool returns. So measure two things. One is model time to first token for each model call. The other is user time to first token from the moment the question arrives to the first word sent back. A slow tool hurts the second number even when the model itself is fast.

---

## 5. Good Measurement Habits

A few habits make latency numbers trustworthy.

- **Measure at the user edge:** Include network and queue time.
- **Use enough runs:** A p99 from fifty runs means little.
- **Split by type:** Short questions and long tasks need separate numbers.
- **Set budgets:** Give each stage a limit and alert when it is broken.
- **Watch trends:** Compare this week with last week.
- **Keep raw data or histograms:** You cannot average the p95 of two servers or two hours to get the p95 of both. Keep the raw times or histogram buckets and work out the percentile from the combined data.

---

## 6. Measure Latency in Python

This example times a thousand appointment runs with three stages. These are the wait for the model's first token while it decides to call the slot tool and the slot lookup itself and writing the reply. About six percent of lookups hit the old records server and take over twelve seconds. The script prints the mean and percentiles and a spread of total times. It then shows p95 for each stage.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Times are simulated with a fixed seed.

```python
import random
import statistics

RNG = random.Random(21)
RUNS = 1000


def one_run():
    first_token = RNG.uniform(0.4, 0.9)
    tool = RNG.uniform(0.3, 0.8)
    if RNG.random() < 0.06:
        tool += RNG.uniform(12, 22)
    write = RNG.uniform(1.0, 2.0)
    return {"first_token": first_token, "tool": tool, "write": write,
            "total": first_token + tool + write}


def pct(values, p):
    values = sorted(values)
    k = (len(values) - 1) * p / 100
    lo = int(k)
    hi = min(lo + 1, len(values) - 1)
    return values[lo] + (values[hi] - values[lo]) * (k - lo)


def histogram(values, edges):
    counts = [0] * (len(edges) - 1)
    for v in values:
        for i in range(len(edges) - 1):
            if edges[i] <= v < edges[i + 1]:
                counts[i] += 1
                break
    return counts


def main():
    runs = [one_run() for _ in range(RUNS)]
    totals = [r["total"] for r in runs]
    print(f"{RUNS} appointment runs")
    print(f"  {'mean':<5} {statistics.mean(totals):5.1f} s")
    for p in (50, 90, 95, 99):
        print(f"  {'p' + str(p):<5} {pct(totals, p):5.1f} s")
    print(f"  {'max':<5} {max(totals):5.1f} s")
    print()
    print("Spread of total time")
    edges = [0, 2, 3, 4, 6, 10, 15, 30]
    for (a, b), c in zip(zip(edges, edges[1:]), histogram(totals, edges)):
        bar = "#" * max(1 if c else 0, round(c / 20))
        print(f"  {a:>2} to {b:<2} s  {c:>4}  {bar}")
    print()
    print("p95 per stage")
    for stage in ("first_token", "tool", "write"):
        print(f"  {stage:<12} {pct([r[stage] for r in runs], 95):5.1f} s")
    slow = sum(t > 10 for t in totals)
    print()
    print(f"Runs over 10 s: {slow} of {RUNS} ({slow / RUNS:.0%})")


main()
```

### 6.2 What You Will See

Save the file as latency.py and run `python latency.py`.

```text
1000 appointment runs
  mean    3.7 s
  p50     2.7 s
  p90     3.3 s
  p95    15.7 s
  p99    23.1 s
  max    24.5 s

Spread of total time
   0 to 2  s    12  #
   2 to 3  s   721  ####################################
   3 to 4  s   212  ###########
   4 to 6  s     0  
   6 to 10 s     0  
  10 to 15 s     1  #
  15 to 30 s    54  ###

p95 per stage
  first_token    0.9 s
  tool          13.9 s
  write          1.9 s

Runs over 10 s: 55 of 1000 (6%)
```

### 6.3 How the Code Works

1. **one_run.** Makes stage times for one run with a rare slow lookup.
2. **pct.** Works out a percentile from sorted values. It uses linear interpolation between neighbours which is also what numpy.percentile does by default.
3. **histogram.** Counts runs in time ranges.
4. **main.** Prints the summary and the spread and p95 per stage.
5. **slow.** Counts runs over ten seconds.

Look at the summary. The mean is 3.7 seconds and p90 is 3.3 seconds. Yet p95 is 15.7 seconds. The spread shows two groups with almost nothing between four and ten seconds. The stage view points straight at the tool with a p95 of 13.9 seconds. Fifty five runs out of a thousand took over ten seconds.

### 6.4 Try These Changes Yourself

1. Cap the tool at two seconds and print the new p95.
2. Make the slow lookups two percent and see which percentile moves.
3. Print p95 for runs with and without a slow lookup.

---

## 7. Common Mistakes

These mistakes give a false sense of speed.

### 7.1 Mistakes Teams Make

- Reporting only the average.
- Timing inside the server and missing queue time.
- No stage timings so the slow part stays hidden.
- Mixing short and long tasks in one number.
- Percentiles from too few runs.
- No budget per stage.
- Averaging p95 values from different servers or hours.

> **Golden Rule**
> 
> Time each stage of a run on its own. A total time tells you that a run was slow but only stage times tell you why.

---

## 8. Interview Questions

These questions check whether you understand latency measurement.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why not use the average? | It hides the slow runs users feel most. |
| What does p95 mean? | 95 out of 100 runs are faster than this value. |
| What is tail latency? | The time taken by the slowest runs. |
| What does first token time measure? | How soon the first word of a reply appears. |
| Why time each stage? | To find which part causes slow runs. |
| What is a latency budget? | The most time a stage may take. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Use percentiles and not averages.
- Watch p95 and p99.
- Time every stage.
- Measure from the user side.
- Set budgets and track trends.

### 9.2 What Comes Next

Speed is one cost of a run. The next lesson **Token Usage Tracking** covers counting the tokens each run uses.

