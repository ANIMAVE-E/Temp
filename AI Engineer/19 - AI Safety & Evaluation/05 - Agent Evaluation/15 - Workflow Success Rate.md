# Workflow Success Rate

*AI Engineer › AI Safety & Evaluation › Agent Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/workflow-success-rate

End-to-End Evaluation covered in the previous lesson showed how to run a whole agent and grade the final outcome. This lesson covers Workflow Success Rate. It turns many such runs of a multi-step workflow into one strict reliability number and shows why long workflows fail more often than their individual steps suggest.

![Many complete multi-step workflows run by an agent over time workflow success rate measuring what fraction fully complete start to finish a trackable number for whether a whole real process genuinely works end to end](../images/workflow-success-rate/1785966074442-513836804.png)

*This is exactly what workflow success rate measures: the fraction of real complete multi-step workflows that genuinely finish start to end.*

---

## 1. Introduction

### 1.1 What is it?

Workflow Success Rate is the share of workflow attempts in which every required step succeeded and the final outcome was correct. If an agent attempts 200 order fulfilment workflows and 172 finish completely and correctly the workflow success rate is 172 divided by 200 which is 86 percent. A workflow that completes four of five steps counts as a failure.

### 1.2 Why does it exist?

Task Success Rate covered earlier asks whether one task got done. Real business processes chain many dependent steps where each step needs the output of the one before. Workflow Success Rate exists because success compounds. If each of ten steps succeeds 95 percent of the time on its own the whole chain succeeds only about 60 percent of the time.

### 1.3 Why should you learn it?

Managers and customers think in finished workflows. A refund that was approved but never paid out is a failed refund. This metric gives the honest headline number for an automated process. It also tells you where to invest because a long workflow needs very reliable steps to be reliable overall.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Getting a passport involves an online form then a payment then an appointment then document checks then police verification and finally printing. Each office may do its own part well. If police verification stalls the passport never arrives and the applicant counts the whole process as failed. Workflow success rate measures an agent the way that applicant does.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An e-commerce team in Jaipur automated order fulfilment with an agent. Each of its five steps scored above 95 percent in testing. Yet about one order in seven needed a human to finish it. Tracking full workflow success showed 86 percent and a count of the first failed step showed most breaks happened at courier booking. One fix there raised the whole workflow above 94 percent.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Step level and task level numbers look reassuring because each one is high. The user only experiences the product of all of them. Workflow success rate is needed to see that product directly and to find which step pulls it down.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Workflow | A fixed multi-step process where later steps depend on earlier ones such as read order then check stock then charge then ship |
| Full completion | Every required step succeeded and the final outcome matches the goal |
| Workflow success rate | Fully completed attempts divided by all attempts |
| First failed step | The earliest step that broke in a failed attempt and the usual place to start debugging |
| Compounding | Overall success is roughly the product of step success rates when steps fail independently |
| pass^k | The chance that a workflow succeeds in all k repeated tries. It measures consistency and was popularised by tau-bench |

### 3.2 Fundamental principles

Two principles drive this metric. First it is strict. Partial progress earns nothing here and Goal Completion covered earlier is the metric for partial credit. Second it compounds. Long workflows need near perfect steps. A ten step workflow needs every step at about 99 percent to reach roughly 90 percent overall.

![Task Success Rate covered earlier measuring a single independent task completed successfully or not compared with Workflow Success Rate measuring an entire chain of dependent steps completing fully start to finish](../images/workflow-success-rate/1785966076434-270544770.png)

*This comparison shows exactly why workflow success rate matters beyond checking individual independent tasks.*

### 3.3 Important components

- A clear workflow definition that lists every required step and the final success condition.
- Per step logging so each attempt records which steps ran and which one failed first.
- The aggregate rate of fully completed attempts over all attempts.
- A breakdown of failures by first failed step to show where to fix.
- Repeated trials of the same workflow to measure consistency with pass^k.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A complete workflow made of several dependent sequential steps is defined.
> - An agent attempts the full workflow step by dependent step.
> - Workflows that genuinely completed every required step are counted directly.
> - Workflow success rate divides that count by the total number of workflows attempted.

### 4.2 Internal processing

Every workflow attempt writes one record per step with the step name and whether it passed. A workflow counts as complete only if all required steps passed and the final check passed. The rate is complete attempts over all attempts. The same records also give per step success rates and the first failed step for every broken attempt.

![A complete workflow made of several dependent sequential steps an agent attempting the full workflow step by dependent step workflows that genuinely completed every required step counted directly workflow success rate dividing that count by the total number of workflows attempted](../images/workflow-success-rate/1785966078040-953920030.png)

*This flow is exactly the practical process behind measuring whether a complete dependent chain of steps genuinely finishes fully.*

### 4.3 Data flow

Step results flow from the agent's trace into a results table keyed by workflow attempt. A small job groups the rows by attempt and marks each attempt complete or failed. It then rolls those up into the daily workflow success rate and a count of failures per step. Both numbers go to the team's dashboard and alerts.

![Why workflow success rate matters for a genuinely multi-step process including a single broken step anywhere being able to derail an entire otherwise well-executed workflow reflecting real end-to-end business process reliability not just isolated task success and revealing whether a complete dependent chain of steps genuinely works in practice](../images/workflow-success-rate/1785966080127-199836553.png)

*Recognizing these benefits together is exactly why workflow success rate matters for judging a genuinely dependent multi-step business process.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An agent runs many workflow attempts in production or in a test harness. Each attempt emits step events to a log store. An aggregation job computes the full completion rate and the per step breakdown on a schedule. A falling rate triggers an alert and the per step table tells the on call engineer where to look first.

![An agent running many complete multi-step workflows continuously each workflow's real full completion status checked against every required step the fraction of genuinely fully completed workflows calculated directly workflow success rate tracked over time revealing whether the full process genuinely works end to end](../images/workflow-success-rate/1785966081790-915179870.png)

*This end-to-end view is exactly how workflow success rate tracks whether a real dependent business process genuinely finishes reliably.*

### 5.2 Component interaction

- The next lesson covers Cost Efficiency which asks what each successful workflow costs.
- This builds on Task Success Rate and End-to-End Evaluation covered earlier.
- Goal Completion covered earlier gives partial credit inside a workflow. Report both so you see strict reliability and partial progress together.

### 5.3 Scalability considerations

Computing the rate is cheap because it only counts log records. The hard part at scale is consistent step names across agent versions. Keep a fixed list of step ids in code so dashboards do not break when prompts change.

### 5.4 Where it fits in production

In production workflow success rate is the headline reliability metric for any automated multi-step process. It usually sits next to the human handoff rate because most failed workflows end with a person finishing the job.

---

## 6. Examples

### 6.1 Beginner example

Ten order workflows ran. Seven finished all five steps. Two stopped at courier booking and one stopped at payment. Workflow success rate is 7 out of 10 which is 70 percent. The first failed step count shows courier booking caused two of the three failures so that step gets fixed first.

### 6.2 Intermediate example

You run each of four workflows four times. Workflow T1 passes all four times and T2 passes three times and T3 passes three times and T4 passes once. The average single run success is 11 out of 16 which is about 69 percent. Only T1 passed every time so pass^4 is 1 out of 4 which is 25 percent. A user who runs the same workflow every day sees the second number.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team automating vendor invoice processing tracks full workflow success daily and reports pass^3 on a fixed weekly test set. When a new model version raised single run success but lowered pass^3 the team held the rollout. More consistent behaviour mattered more for a finance process than a slightly higher average.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code computes workflow success rate from logged attempts. It finds the first failed step and per step success rates. It then shows how success compounds over steps and computes pass^k from repeated trials.

```python
from collections import Counter
from math import comb

STEPS = ["read_order", "check_stock", "charge_payment", "book_courier", "send_invoice"]

attempts = [
    [True, True, True, True, True],
    [True, True, True, False],
    [True, True, True, True, True],
    [True, True, False],
    [True, True, True, True, True],
    [True, True, True, True, True],
    [True, True, True, False],
    [True, True, True, True, True],
    [True, True, True, True, True],
    [True, True, True, True, True],
]


def workflow_success_rate(attempts):
    done = sum(1 for a in attempts if len(a) == len(STEPS) and all(a))
    return done / len(attempts)


def first_failed_steps(attempts):
    return Counter(STEPS[len(a) - 1] for a in attempts if not all(a))


def step_success_rates(attempts):
    rates = {}
    for i, step in enumerate(STEPS):
        tried = [a[i] for a in attempts if len(a) > i]
        rates[step] = sum(tried) / len(tried)
    return rates


def pass_hat_k(trials, k):
    scores = [comb(sum(t), k) / comb(len(t), k) for t in trials.values()]
    return sum(scores) / len(scores)


if __name__ == "__main__":
    print("Workflow success rate:", workflow_success_rate(attempts))
    print("Where workflows broke:", dict(first_failed_steps(attempts)))
    for step, rate in step_success_rates(attempts).items():
        print(f"  {step:<15} {rate:.2f}")

    print("Compounding across steps:")
    for p in (0.99, 0.95, 0.90):
        print(f"  step success {p}: 5 steps -> {p ** 5:.3f}, 10 steps -> {p ** 10:.3f}")

    trials = {"T1": [1, 1, 1, 1], "T2": [1, 0, 1, 1], "T3": [1, 1, 1, 0], "T4": [0, 0, 1, 0]}
    for k in (1, 2, 4):
        print(f"pass^{k} = {pass_hat_k(trials, k):.3f}")

```

Running it prints:

```text
Workflow success rate: 0.7
Where workflows broke: {'book_courier': 2, 'charge_payment': 1}
  read_order      1.00
  check_stock     1.00
  charge_payment  0.90
  book_courier    0.78
  send_invoice    1.00
Compounding across steps:
  step success 0.99: 5 steps -> 0.951, 10 steps -> 0.904
  step success 0.95: 5 steps -> 0.774, 10 steps -> 0.599
  step success 0.9: 5 steps -> 0.590, 10 steps -> 0.349
pass^1 = 0.688
pass^2 = 0.500
pass^4 = 0.250
```

### 7.2 Code explanation

- Each attempt is a list of step results in order. An attempt stops at its first failure so a failed attempt is shorter than the step list.
- workflow_success_rate counts only attempts that ran every step and passed all of them. Seven of ten gives 0.7.
- first_failed_steps reads the last entry of each failed attempt and shows book_courier as the main problem.
- step_success_rates divides passes by the attempts that reached each step. Most steps sit at 0.90 or above and book_courier at 0.78 stands out as the weak link.
- pass_hat_k uses the tau-bench style estimate comb(c, k) divided by comb(n, k) per task where c is successes out of n trials. It falls from 0.688 at k equals 1 to 0.25 at k equals 4.

### 7.3 Best coding practices

- Define the step list and the final success condition in code so every agent version is measured the same way.
- Log step results even for successful attempts so per step rates are accurate.
- Report the number of attempts next to the rate. 9 out of 10 and 900 out of 1000 are very different evidence.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Workflow engines such as Temporal and Apache Airflow and Prefect record the status of every workflow run and every step. Their run history is a ready source for this metric.
- LangGraph covered earlier stores each graph run and its node results through checkpointers and LangSmith or Langfuse traces can be grouped by run to count full completions.

### 8.2 Frameworks

Orchestration Frameworks and LangGraph covered earlier give you named nodes and run ids. Use those names as your step ids so workflow success rate and per step rates come straight from traces.

### 8.3 Tools

Any dashboard tool such as Grafana or a notebook with pandas can chart the daily rate and a bar chart of first failed steps. That pair of charts answers most reliability questions.

### 8.4 When to use each

Use Task Success Rate for single independent tasks. Use Workflow Success Rate for dependent multi-step processes. Use Goal Completion when partial progress has real value. Use pass^k when users repeat the same workflow often and need it to work every time.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives one honest number that matches what the user or the business experiences.
- The first failed step breakdown points directly at the step to improve.
- pass^k exposes inconsistent agents that a single run average hides.

### 9.2 Drawbacks

- The headline number alone does not say which step broke. You need per step logs.
- Defining required steps and a clear final check for complex workflows takes real effort.
- It ignores partial value. A workflow that got 90 percent of the way still counts as zero.

### 9.3 Trade-offs

Workflow success rate trades detail for clarity. It is simple to explain to a business owner but you must pair it with per step rates and partial completion metrics to act on it.

### 9.4 Common mistakes

- Reporting only step level or task level success and never the full workflow rate.
- Multiplying step rates and calling the result the workflow rate. Real step failures are often correlated so measure the full workflow directly.
- Counting a workflow as complete because the agent said it was done without checking the final state.

---

## 10. Best Practices

### 10.1 Industry standards

Agent benchmarks for multi-step work such as tau-bench and AppWorld report strict full completion and also a consistency or scenario level score. Teams running agents in production report full workflow success next to the human handoff rate.

### 10.2 Optimization techniques

Fix the step that appears most often as the first failed step. Then add retries with checks for steps that call flaky external services and add a validation step before any irreversible action like payment.

### 10.3 Performance recommendations

Combine workflow success rate with Goal Completion covered earlier. A low strict rate with high goal completion means agents get close and fail late. That usually points to the last steps or the final check.

---

## 11. Real Company Usage

### 11.1 tau-bench pass^k

Sierra's tau-bench paper in 2024 introduced pass^k. It is the chance that an agent solves the same task in all k independent tries. The paper showed that strong models that looked good on a single try dropped sharply as k grew. This showed that consistency is a separate problem from average success.

### 11.2 AppWorld

AppWorld from Stony Brook University and the Allen Institute for AI tests agents on daily life tasks across simulated apps like email and payments and shopping. It reports task goal completion and a stricter scenario goal completion where a scenario counts only if all of its related tasks pass.

### 11.3 TheAgentCompany

TheAgentCompany benchmark from Carnegie Mellon University sets up a simulated software company with real tools like a code host and a chat server. Each long workflow has checkpoints. It reports full completion and a partial score separately and even the best agents in the 2024 paper fully finished only a minority of tasks.

### 11.4 WebArena

WebArena reports the share of multi-step web tasks that end in the correct final site state. Its large gap between agent and human success made it a standard reference for how hard full workflow completion is.

### 11.5 SWE-bench

SWE-bench reports percent resolved. That is the share of issues where the agent's patch makes the failing tests pass without breaking others. It is a strict full workflow metric for coding agents. Reading the code and editing and testing must all work.

### 11.6 Workflow engines

Temporal and Apache Airflow are widely used open source workflow engines. They record success and failure for every run and every step. Many teams compute workflow success rate for agent driven processes directly from this run history.

### 11.7 Production architecture

A typical setup logs a step event for every node of the agent workflow. A daily job computes full completion rate and first failed step counts and pass^k on a fixed test set. Alerts fire when the rate drops below an agreed floor.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Measure workflow success rate for a three step travel booking agent that searches flights then books a seat then emails the ticket.

### 12.2 Step-by-step implementation

1. Write the three required steps and the final check that the ticket email contains the booked seat.
2. Run 20 attempts and log each step result.
3. Compute the full completion rate and the first failed step counts.
4. Run five tasks four times each and compute pass^4. Compare it with the single run rate and explain the gap.

### 12.3 Production-ready approach

A production ready approach defines steps in code and logs every step event with the run id. It computes full completion and pass^k on a schedule and alerts on drops. It sends the first failed step breakdown to whoever owns that step.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a single flaky step such as a payment or courier API that times out under load. It drags down the whole workflow while its own average looks acceptable.

### 13.2 Debugging techniques

Sort failed attempts by first failed step. Open five traces from the largest group and look for a shared cause such as a bad tool argument or a timeout or a missing field from the previous step.

### 13.3 Monitoring

Track the rate daily and per workflow type as Continuous Evaluation covered earlier in Deployment and LLMOps describes. Watch both the level and the trend because a slow slide often comes from data drift in one input step.

### 13.4 Logging

Log the run id and step name and result and error message and duration for every step. Without the run id you cannot join steps back into workflows.

### 13.5 Security

For high stakes workflows such as payments treat a sudden drop as an incident. Check that failed workflows did not leave partial effects like a charge without an order and add compensating steps that undo them.

### 13.6 Cost optimization

Each failed workflow costs the model calls already spent plus the human time to finish it. Raising the rate is often the cheapest saving because it removes both costs at once.

---

## 14. Summary

### 14.1 Key takeaways

- Workflow Success Rate is fully completed attempts divided by all attempts.
- Success compounds over steps so long workflows need very reliable steps.
- pass^k measures whether the same workflow succeeds every time and not just on average.

### 14.2 Important points to remember

- Log every step and use the first failed step to choose what to fix.
- Pair the strict rate with Goal Completion for partial progress.
- The next lesson covers Cost Efficiency which measures what each successful task costs.

### 14.3 Quick revision

Workflow Success Rate is the share of multi-step workflow attempts where every step and the final outcome succeeded. It falls fast as workflows get longer. Measure it with per step logs and the first failed step and add pass^k for consistency. The next lesson covers Cost Efficiency which measures what each successful task costs.

