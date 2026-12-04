# Task Success Rate

*AI Engineer › AI Safety & Evaluation › Agent Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/task-success-rate

Planning Evaluation covered in the previous lesson checked whether a proposed approach looked sound before execution. This lesson covers Task Success Rate which measures whether tasks actually got completed when the agent ran. It is the headline number for an agent's effectiveness.

![Many real tasks assigned to an AI agent over time task success rate measuring what fraction it actually completes successfully a single trackable number summarizing an agent's overall effectiveness](../images/task-success-rate/1785964851537-740182773.png)

*This is exactly what task success rate measures: the fraction of real assigned tasks an agent actually completes successfully.*

---

## 1. Introduction

### 1.1 What is it?

Task Success Rate measures the fraction of tasks an AI agent actually completes successfully out of all the tasks it was assigned over time.

The formula is simple: successful tasks divided by attempted tasks. The hard parts are deciding what counts as success and running enough tasks for the number to mean something. Success should be checked against the end state of the world where possible. For a refund agent that means the refund record exists in the database and not that the agent said "done".

### 1.2 Why does it exist?

Planning Evaluation covered in the previous lesson checks whether an approach looks sound beforehand. Task Success Rate exists to check the real ultimate outcome: whether the task actually got completed in reality.

### 1.3 Why should you learn it?

This gives the headline number for agent effectiveness directly informing whether an agent is genuinely ready for real deployment.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A well-reviewed construction blueprint means nothing if the actual building never gets completed due to unforeseen problems during construction. Task success rate checks an agent for that same real final outcome not just a sound-looking plan.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI agent's plans consistently passed Planning Evaluation covered in the previous lesson but the agent still failed to actually complete a meaningful fraction of its real assigned tasks due to unexpected real-world obstacles. Measuring task success rate revealed this real ultimate effectiveness gap.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Planning Evaluation covered in the previous lesson only checks the approach beforehand. Task Success Rate is needed to check the real ultimate result: did the task actually get done in reality.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Successful completion | A task that genuinely reached its intended real-world outcome |
| Failed task | A task that did not reach its intended outcome for any reason |
| Success rate | The fraction of assigned tasks completed successfully over time |

### 3.2 Fundamental principles

Planning Evaluation covered in the previous lesson checks whether the approach looks sound beforehand. Task Success Rate checks whether the task actually got completed in real executed reality.

![Planning Evaluation covered in the previous lesson checking whether the approach looks sound beforehand compared with Task Success Rate checking whether the task actually got completed in real executed reality](../images/task-success-rate/1785964853525-465620910.png)

*This comparison shows exactly why task success rate matters as the ultimate real-world verdict beyond a sound-looking plan.*

### 3.3 Important components

- Successful completion a task that genuinely reached its intended outcome.
- A failed task one that did not reach that outcome regardless of cause.
- The success rate itself the fraction of tasks completed successfully over time.

Two extra ideas make the number trustworthy. First a small sample gives a wide range of plausible true rates. Three successes out of five gives 0.6 but the 95 percent Wilson interval runs from about 0.23 to 0.88. With 60 out of 100 it narrows to about 0.50 to 0.69. Second agents are not deterministic so the same task can pass once and fail the next time. The tau-bench paper introduced pass^k which is the chance that an agent succeeds on all k separate tries of the same task. It drops quickly for agents that are only sometimes right.

| Measure | Question it answers |
|---|---|
| Success rate | What share of attempted tasks ended in the correct final state |
| Confidence interval | How far the true rate could be from the measured one given the sample size |
| pass^k | How often the agent succeeds on every one of k repeated tries of the same task |

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - An agent is assigned many real tasks over time.
> - Each task is run to completion whatever the real outcome turns out to be.
> - Tasks that genuinely reached their intended outcome are counted directly.
> - Task success rate divides that count by the total number of tasks attempted.

### 4.2 Internal processing

An agent gets many real tasks each runs to completion genuinely successful ones get counted and dividing by total attempts gives the success rate.

![An agent assigned many real tasks over time each task run to completion whatever the real outcome turns out to be tasks that genuinely reached their intended outcome counted directly task success rate dividing that count by the total number of tasks attempted](../images/task-success-rate/1785964855118-690124807.png)

*This flow is exactly the practical process behind measuring an agent's real ultimate effectiveness across many attempted tasks.*

### 4.3 Data flow

Task Success Rate matters as the ultimate agent metric because a sound-looking plan does not guarantee the task actually gets completed in reality it gives a simple communicable number reflecting real overall agent effectiveness and it directly informs whether an agent is genuinely ready for a real deployment.

![Why task success rate matters as the ultimate agent metric including a sound-looking plan not guaranteeing the task actually gets completed in reality giving a simple communicable number reflecting real overall agent effectiveness and directly informing whether an agent is genuinely ready for a real deployment](../images/task-success-rate/1785964856926-214803927.png)

*Recognizing these benefits together is exactly why task success rate is the headline metric for judging a real agent's effectiveness.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An AI agent handling a large volume of real tasks continuously has each task's real actual outcome checked against its intended goal. The fraction of genuinely successful task completions is calculated directly and tracking task success rate over time reveals whether the agent is truly getting things done.

![An AI agent handling a large volume of real tasks continuously each task's real actual outcome checked against its intended goal the fraction of genuinely successful task completions calculated directly task success rate tracked over time revealing whether the agent is truly getting things done](../images/task-success-rate/1785964858508-346679672.png)

*This end-to-end view is exactly how task success rate tracks an agent's real ultimate effectiveness across many real attempts.*

### 5.2 Component interaction

- The next lesson covers Planning Accuracy measuring how often a proposed plan actually matches an ideal approach.
- This is the headline outcome metric complementing Planning Evaluation covered in the previous lesson.
- It also connects to Goal Completion covered later that checks partial progress even within a failed task.

### 5.3 Scalability considerations

Task success rate can be tracked automatically across a large volume of real production tasks similar to Continuous Evaluation covered earlier.

### 5.4 Where it fits in production

Task success rate runs continuously in production as the headline reliability metric for any deployed AI agent.

---

## 6. Examples

### 6.1 Beginner example

Ten refund requests are run. Eight end with a correct refund record so the success rate is 8 / 10 = 0.8. With only ten tasks the true rate could still be anywhere from roughly 0.49 to 0.94 so do not announce 80 percent as a firm result.

### 6.2 Intermediate example

Run each of three tasks four times. The first task passes all four runs. The second passes three. The third passes one. The average success per run is 0.667 but pass^4 is only 0.333 because just one task succeeded every time. If users repeat the same request daily pass^k is the number they feel.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team sets a release rule for a support agent: success rate of at least 85 percent on a 300 task test set covering every request type with the lower end of the 95 percent interval above 80 percent. Each failed task is labelled with a reason such as wrong tool wrong parameter or gave up so the next fix targets the biggest group.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a success rate with a Wilson confidence interval and a pass^k calculation over repeated runs.

```python
import math


def success_rate(outcomes):
    return sum(outcomes) / len(outcomes)


def wilson_interval(successes, total, z=1.96):
    p = successes / total
    denom = 1 + z * z / total
    centre = (p + z * z / (2 * total)) / denom
    margin = z * math.sqrt(p * (1 - p) / total + z * z / (4 * total * total)) / denom
    return round(centre - margin, 3), round(centre + margin, 3)


def pass_hat_k(trials_per_task, k):
    scores = []
    for trials in trials_per_task:
        n, c = len(trials), sum(trials)
        scores.append(math.comb(c, k) / math.comb(n, k))
    return sum(scores) / len(scores)


if __name__ == "__main__":
    outcomes = [True, True, False, True, False]
    print("Success rate:", success_rate(outcomes))
    print("95% interval for 3/5:", wilson_interval(3, 5))
    print("95% interval for 60/100:", wilson_interval(60, 100))

    trials_per_task = [
        [True, True, True, True],
        [True, False, True, True],
        [False, False, True, False],
    ]
    print("pass^1:", round(pass_hat_k(trials_per_task, 1), 3))
    print("pass^4:", round(pass_hat_k(trials_per_task, 4), 3))

```

Output:

```text
Success rate: 0.6
95% interval for 3/5: (0.231, 0.882)
95% interval for 60/100: (0.502, 0.691)
pass^1: 0.667
pass^4: 0.333
```

### 7.2 Code explanation

- success_rate counts True outcomes and divides by the number of attempts.
- wilson_interval gives the 95 percent range for the true rate and shows how much a small sample can mislead.
- pass_hat_k uses the tau-bench formula C(c, k) / C(n, k) per task where c of n runs succeeded and averages over tasks.
- A real system would set each outcome by checking the final state after the agent ran not by a hand written label.

### 7.3 Best coding practices

- Compute task success rate across a genuinely representative sample of real attempted tasks.
- Define success clearly and objectively avoiding ambiguity about what genuinely counts as completion.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Agent benchmarks such as SWE-bench WebArena tau-bench and GAIA all report a task success rate as their main score.
- Tracing and evaluation tools such as LangSmith and Langfuse let you attach a pass or fail score to each agent run and chart the rate over time.

### 8.2 Frameworks

Evaluation Frameworks covered earlier commonly bundle task success rate alongside more detailed agent diagnostics.

### 8.3 Tools

Monitoring dashboards built from those run scores commonly display task success rate as a key agent health indicator next to cost and latency.

### 8.4 When to use each

Use Task Success Rate for a headline communicable summary and Planning Evaluation covered in the previous lesson for detailed pre-execution diagnosis.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- It measures the real outcome so it catches failures a sound-looking plan would hide.
- It gives one simple number that directly informs whether an agent is ready for deployment.

### 9.2 Drawbacks

- A single overall number does not diagnose exactly why a specific task failed.
- A representative sample must genuinely reflect real expected task types for the rate to be meaningful.

### 9.3 Trade-offs

Task success rate trades detailed per-task diagnosis for a simple communicable trackable summary metric.

### 9.4 Common mistakes

- Computing task success rate on an unrepresentative convenient sample rather than genuinely realistic tasks.
- Relying on task success rate alone without ever investigating the specific underlying failure patterns.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice sets a strict task success rate threshold before allowing an agent to handle a genuinely high-stakes task category autonomously.

### 10.2 Optimization techniques

Track task success rate continuously similar to Continuous Evaluation covered earlier catching a regression quickly.

### 10.3 Performance recommendations

Combine task success rate as a headline metric with Planning Evaluation covered in the previous lesson for detailed debugging when the rate drops.

---

## 11. Real Company Usage

### 11.1 SWE-bench

SWE-bench from Princeton gives coding agents real GitHub issues and counts a task as resolved only when the project's tests pass after the agent's change. The percent resolved is a task success rate.

### 11.2 WebArena

WebArena from Carnegie Mellon University tests web agents on realistic sites such as shopping and forums. In the original paper the best GPT-4 agent succeeded on about 14 percent of tasks against about 78 percent for humans.

### 11.3 tau-bench

tau-bench from Sierra tests customer service agents in retail and airline domains and checks the final database state. It introduced pass^k to measure consistency across repeated runs.

### 11.4 GAIA

GAIA from Meta and Hugging Face asks general assistant questions with one verifiable final answer so success is an exact check of that answer.

### 11.5 Production architecture

A typical production setup verifies each task's final state automatically records success with the task type and failure reason and requires the rate and its confidence interval to stay above a threshold before an agent gets more autonomy.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a task success rate tracking process for an AI agent.

### 12.2 Step-by-step implementation

1. Gather a representative sample of real tasks for your agent to attempt.
2. Run each task to completion and record its actual real outcome.
3. Calculate an overall task success rate across the sample.
4. Describe a threshold you would require this rate to stay above before autonomous deployment.

### 12.3 Production-ready approach

A production-ready approach tracks task success rate continuously against a defined threshold escalating to Planning Evaluation debugging when it drops.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is counting the agent's own completion message as success. Agents often say a task is done when a tool call failed silently so always verify the final state.

### 13.2 Debugging techniques

When task success rate drops drill down into Planning Evaluation covered in the previous lesson to identify the specific pattern of failure.

### 13.3 Monitoring

Monitor task success rate continuously in production treating a declining trend with the same seriousness as any critical metric.

### 13.4 Logging

Log every task's real outcome alongside its original plan supporting later trend analysis and root-cause investigation.

### 13.5 Security

Treat a declining task success rate in a high-stakes domain as a serious incident requiring immediate investigation.

### 13.6 Cost optimization

Catching a declining task success rate early prevents the far greater cost of an agent repeatedly failing at real live tasks.

---

## 14. Summary

### 14.1 Key takeaways

- Task Success Rate measures the fraction of real assigned tasks an agent actually completes.
- A sound-looking plan does not guarantee genuine real-world completion.
- It gives the headline number directly informing whether an agent is ready for real deployment.

### 14.2 Important points to remember

- Compute task success rate on a genuinely representative sample of real tasks.
- Track it continuously escalating to detailed planning debugging when it drops.
- The next lesson covers Planning Accuracy measuring how often a proposed plan actually matches an ideal approach.

### 14.3 Quick revision

Task Success Rate measures the fraction of real assigned tasks an agent actually completes successfully the ultimate real-world proof of genuine agent effectiveness. The next lesson covers Planning Accuracy measuring how often a proposed plan actually matches an ideal approach.

