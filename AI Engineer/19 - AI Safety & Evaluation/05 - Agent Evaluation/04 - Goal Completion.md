# Goal Completion

*AI Engineer › AI Safety & Evaluation › Agent Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/goal-completion

Planning Accuracy covered in the previous lesson gave a graded comparison against an ideal plan. This lesson covers Goal Completion measuring how much real progress toward a complex goal actually happened even within a task that did not fully succeed.

![An agent task that did not fully succeed but made real progress goal completion measuring how much of that real progress actually happened anyway a fairer picture beyond a simple pass or fail verdict on the whole task](../images/goal-completion/1785965073350-349993162.png)

*This is exactly what goal completion measures: real partial progress toward a goal even within a task that did not fully succeed.*

---

## 1. Introduction

### 1.1 What is it?

Goal Completion measures how much of a complex multi-part goal an agent actually achieved. The goal is broken into sub-goals that can each be checked. The score is the share of sub-goals reached (often weighted by importance) instead of one pass or fail verdict for the whole task.

Example: a travel agent bot is asked to book a Delhi to Mumbai flight. It searches flights. It selects the right flight. It authorises payment. It never gets a booking reference (PNR). Task Success Rate scores this run as 0. Goal Completion shows that three of the four sub-goals were reached and names exactly which one failed.

### 1.2 Why does it exist?

Task Success Rate covered earlier gives a strict all-or-nothing pass or fail per task. Goal Completion exists to recognize real partial progress that a strict binary check would otherwise completely miss.

### 1.3 Why should you learn it?

Real agent tasks such as filing a claim or resolving a support ticket have many steps. When such tasks fail you need to know where they fail. Goal Completion gives you that breakdown. Many public agent benchmarks report a partial progress score of this kind next to full success so you will meet the idea often.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A project that completed nine out of ten required steps before running into a final blocker made genuinely substantial progress even though it did not technically finish. Goal completion measures an agent's task for that same fair proportional progress.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An insurance claims agent at a mid-size insurer showed a task success rate of only 40 percent. The team was ready to replace the model. A goal completion breakdown showed the agent reached the first four sub-goals in almost every run and failed mainly at one step: uploading the final document to the claims system. The fix was a better tool description for that one upload tool and not a new model.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Task Success Rate covered earlier treats a complex multi-part task as one binary outcome. Goal Completion is needed to recognize the real meaningful partial progress a strict pass-fail check would otherwise hide.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Sub-goal | One distinct checkable piece of a larger complex goal |
| Completion ratio | The proportion of sub-goals genuinely reached out of the total |
| Partial success | A task that made real progress without fully completing every sub-goal |

### 3.2 Fundamental principles

Task Success Rate gives a strict all-or-nothing verdict per task. Goal Completion measures how much progress toward the goal actually happened even when the task is incomplete. Three principles keep the score honest.

- Check outcomes and not claims. A sub-goal counts only when the final state proves it (a row exists in the database or a file was written). The agent saying it finished is not proof.
- Respect dependencies. If "confirm booking" depends on "enter payment" then a booking without payment should not earn credit.
- Report both numbers. Partial credit is useful for diagnosis but users experience the full outcome. Always show full success next to the completion score.

![Task Success Rate covered earlier giving a strict all-or-nothing pass or fail per task compared with Goal Completion measuring how much real progress toward the goal actually happened even if incomplete](../images/goal-completion/1785965075371-706058316.png)

*This comparison shows exactly why goal completion gives a fairer more nuanced picture than a strict pass-fail task check.*

### 3.3 Important components

- Sub-goals: the distinct checkable pieces that make up the larger goal.
- Checkers: a small function or an LLM judge prompt that decides if one sub-goal was reached.
- Weights: how much each sub-goal counts. A booking confirmation matters more than a search.
- The completion score: the weighted share of sub-goals reached.
- The missed list: the names of the sub-goals that were not reached. This is the part you debug with.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A complex goal made of several distinct sub-goals is defined.
> - An agent attempts the task reaching some but not necessarily all of those sub-goals.
> - Each sub-goal is checked individually for whether it was actually reached.
> - A goal completion score reflects the real proportion of progress actually made.

### 4.2 Internal processing

Internally the evaluator walks the sub-goals in order. For each one it first checks that its prerequisite sub-goals were reached. Then it runs that sub-goal's checker against the final state or the trajectory log. Reached weights are added up and divided by the total weight. The evaluator also keeps the list of missed sub-goals.

![A complex goal made of several distinct sub-goals an agent attempting the task reaching some but not necessarily all of those sub-goals each sub-goal checked individually for whether it was actually reached a goal completion score reflecting the real proportion of progress actually made](../images/goal-completion/1785965077096-308271127.png)

*This flow is exactly the practical process behind measuring real partial progress toward a complex multi-part goal.*

### 4.3 Data flow

The inputs are the task definition (its sub-goals with weights and checkers) and the run record (the final environment state plus the tool call log). The evaluator turns these into one record per run with the completion score, the full success flag and the missed list. Those records flow into a dashboard that groups them by sub-goal so the team can see which step fails most often.

![Why goal completion matters beyond a strict pass-fail verdict including recognizing real partial progress an all-or-nothing task success check would miss giving more useful diagnostic feedback for debugging a partially failed task and fitting complex multi-part goals better than a single binary success verdict](../images/goal-completion/1785965078841-680044929.png)

*Recognizing these benefits together is exactly why goal completion complements Task Success Rate for complex multi-part tasks.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A complex multi-part goal assigned to an AI agent has each distinct sub-goal within that larger goal checked individually for completion. A proportional completion score reflects exactly how much real progress actually happened letting the team use this detailed breakdown to understand precisely where an agent fell short.

![A complex multi-part goal assigned to an AI agent each distinct sub-goal within that larger goal checked individually for completion a proportional completion score reflecting exactly how much real progress actually happened the team using this detailed breakdown to understand precisely where an agent fell short](../images/goal-completion/1785965080475-369221061.png)

*This end-to-end view is exactly how goal completion gives a detailed fair breakdown of real progress on a complex multi-part task.*

### 5.2 Component interaction

- The next lesson covers Tool Usage Evaluation checking whether an agent uses its available tools well.
- This complements Task Success Rate covered earlier adding partial-progress nuance to a complex multi-part goal.
- It also connects to Completeness covered earlier in Response Quality Evaluation applying a similar concept to agent actions rather than text answers.

### 5.3 Scalability considerations

Programmatic checkers on the final state are cheap and can score thousands of runs in seconds. Use an LLM judge only for sub-goals that cannot be checked in code (for example "the reply explained the refund policy"). Judge calls cost money and add variance. Cache judge results per run so re-scoring the same run does not pay twice.

### 5.4 Where it fits in production

Goal completion matters most for long multi-step agent tasks where a strict all-or-nothing verdict hides where things went wrong. It runs in offline evaluation on a fixed task set before each release. It also runs on a sample of live runs when the final state can be inspected safely.

---

## 6. Examples

### 6.1 Beginner example

A task has three equally weighted sub-goals: find the order, check refund eligibility and issue the refund. The agent finds the order and checks eligibility but the refund API call fails. Completion is 2 of 3 or about 0.67. Full success is 0.

Now give "issue the refund" weight 2 and the other two weight 1 each. Completion becomes 2 of 4 or 0.5. The weighting makes the score reflect that the most important step failed.

### 6.2 Intermediate example

Across many runs the useful question is which sub-goal fails most often. This short script counts misses per sub-goal across five evaluation runs.

```python
from collections import Counter

runs = [
    {"task": "t1", "missed": ["confirm booking"]},
    {"task": "t2", "missed": []},
    {"task": "t3", "missed": ["confirm booking"]},
    {"task": "t4", "missed": ["enter payment", "confirm booking"]},
    {"task": "t5", "missed": []},
]

miss_counts = Counter(name for run in runs for name in run["missed"])
for name, count in miss_counts.most_common():
    print(f"{name}: missed in {count} of {len(runs)} runs")
# confirm booking: missed in 3 of 5 runs
# enter payment: missed in 1 of 5 runs
```

The output points straight at the confirmation step. That is where debugging time should go.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team running an expense report agent scores every nightly evaluation run on five sub-goals: read the receipt, extract the amount, pick the category, attach the receipt and submit for approval. Full success is 62 percent but average completion is 0.88. The missed list shows almost all failures are on "pick the category" for foreign currency receipts. The team adds currency examples to the prompt and full success rises without touching the other steps.

---

## 7. Code Implementation

### 7.1 Complete implementation

This implementation checks each sub-goal against the final state instead of trusting the agent's own report. It supports weights and prerequisites and returns the completion score, the full success flag and the missed list.

```python
from dataclasses import dataclass
from typing import Callable


@dataclass
class SubGoal:
    name: str
    weight: float
    check: Callable[[dict], bool]
    requires: tuple = ()


def goal_completion(final_state, subgoals):
    reached = {}
    for sg in subgoals:
        prereqs_ok = all(reached.get(r, False) for r in sg.requires)
        reached[sg.name] = prereqs_ok and sg.check(final_state)
    total = sum(sg.weight for sg in subgoals)
    earned = sum(sg.weight for sg in subgoals if reached[sg.name])
    return {
        "completion": round(earned / total, 2),
        "full_success": all(reached.values()),
        "missed": [sg.name for sg in subgoals if not reached[sg.name]],
    }


if __name__ == "__main__":
    subgoals = [
        SubGoal("search flights", 1, lambda s: len(s["search_results"]) > 0),
        SubGoal("select flight", 1, lambda s: s["selected"] == "AI-863", ("search flights",)),
        SubGoal("enter payment", 2, lambda s: s["payment_status"] == "authorised", ("select flight",)),
        SubGoal("confirm booking", 3, lambda s: s["pnr"] is not None, ("enter payment",)),
    ]
    final_state = {
        "search_results": ["AI-863", "6E-2134"],
        "selected": "AI-863",
        "payment_status": "authorised",
        "pnr": None,
    }
    print(goal_completion(final_state, subgoals))
# {'completion': 0.57, 'full_success': False, 'missed': ['confirm booking']}
```

### 7.2 Code explanation

- Each SubGoal has a name, a weight, a check function that reads the final state and an optional tuple of prerequisites.
- A sub-goal counts only if its prerequisites were reached and its check passes. This stops credit for out of order or impossible results.
- completion is the earned weight divided by the total weight: (1 + 1 + 2) / 7 = 0.57 here because the heavy "confirm booking" step failed.
- full_success is reported next to completion so a partial score is never mistaken for a finished task.

### 7.3 Best coding practices

- Define sub-goals and weights in the task file before running the agent so that scoring cannot be tuned after seeing results.
- Write checkers against the final state (database rows or API responses) and not against the agent's final message.
- Always return the missed list and not only the aggregate score.
- Keep the checker functions small and unit test them on a known good and a known bad state.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- AgentBoard is an open benchmark for multi-turn LLM agents that reports a "progress rate" built from annotated sub-goals next to the usual success rate.
- TheAgentCompany benchmark scores each task with checkpoints and gives partial credit for the checkpoints reached.
- General evaluation tools such as DeepEval, Ragas, LangSmith and Arize Phoenix let you plug in custom metrics or LLM judges that can score sub-goals. Check each tool's current docs for its built-in agent metrics since these change often.

### 8.2 Frameworks

An evaluation framework from earlier in this course can be extended with a custom metric that returns the completion score and the missed list per test case. Most frameworks accept a plain Python function as a metric so the code in section 7 can be dropped in.

### 8.3 Tools

An evaluation dataset for this metric needs more than an input and an expected answer. Each task entry should store its sub-goals, their weights and how each one is checked. Storing this in the dataset file keeps scoring consistent across releases.

### 8.4 When to use each

| Situation | Metric to use |
|---|---|
| Short task with one clear outcome | Task Success Rate |
| Long task with several checkable steps | Goal Completion plus Task Success Rate |
| You need to know which step breaks | Goal Completion missed list |
| You need to compare plans against an ideal plan | Planning Accuracy |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Recognizes real partial progress an all-or-nothing task success check would miss.
- Gives more useful diagnostic feedback for debugging a partially failed task.

### 9.2 Drawbacks

- Defining sub-goals explicitly for every complex task takes real upfront effort.
- A high completion ratio does not always mean the missed sub-goal was unimportant since some sub-goals matter more than others.

### 9.3 Trade-offs

Goal completion trades some added definitional effort for a fairer more diagnostic picture of real progress on complex tasks.

### 9.4 Common mistakes

- Treating every sub-goal as equally important when one specific sub-goal might actually be far more critical.
- Failing to define sub-goals clearly making completion judgment inconsistent.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice defines sub-goals explicitly for complex multi-part agent tasks weighting critical sub-goals more heavily where appropriate.

### 10.2 Optimization techniques

Prefer code checks on the final state. Use an LLM judge only for sub-goals that need semantic judgement and give the judge a narrow yes or no question for one sub-goal at a time. A narrow question is more reliable than asking the judge to score the whole run.

### 10.3 Performance recommendations

Report specifically which sub-goal was missed not just an aggregate score supporting a targeted fix.

---

## 11. Real Company Usage

Large companies rarely publish their internal agent metrics. The public examples below are open benchmarks and papers that use goal completion style scoring and that you can read yourself.

### 11.1 AgentBoard progress rate

AgentBoard (an open benchmark published in 2024) annotates sub-goals for each task and reports a progress rate that shows how far a multi-turn agent got. Its authors argue that success rate alone hides differences between agents that fail late and agents that fail early.

### 11.2 TheAgentCompany checkpoints

TheAgentCompany benchmark (2024) simulates a small software company. Each task has checkpoints. Its partial completion score gives half the credit for the share of checkpoints reached and the other half only when the whole task is completed. This rewards progress but keeps full completion clearly more valuable.

### 11.3 Final state checks in tau-bench

tau-bench from Sierra evaluates customer service agents by comparing the final database state with the expected goal state. It is a strict success metric but it shows the key idea used for sub-goals too: check what actually changed and not what the agent said.

### 11.4 Production architecture

A typical production setup stores sub-goals and weights with each evaluation task. The agent runs in a sandbox. Checkers read the final sandbox state and the tool call log. Scores and missed lists go to a dashboard grouped by sub-goal and by model version so regressions on one step are visible after every release.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a goal completion evaluation for a complex multi-part agent task.

### 12.2 Step-by-step implementation

1. Identify a complex real task your agent handles requiring multiple sub-goals.
2. Define those sub-goals explicitly for consistent measurement.
3. Check your agent's real attempts for coverage of each sub-goal.
4. Describe how you would fix a model that consistently misses a specific type of sub-goal.

### 12.3 Production-ready approach

A production-ready approach defines sub-goals explicitly tracks goal completion continuously and reports specifically which sub-goals get missed.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an agent completing most of a complex task but consistently failing at one specific final sub-goal like confirmation or payment.

### 13.2 Debugging techniques

When goal completion is low sort the missed list by frequency. Then open three or four failed runs for the top missed sub-goal and read the tool calls just before it. The cause is usually a missing tool, an unclear tool description or a prerequisite step that silently returned bad data.

### 13.3 Monitoring

Monitor goal completion continuously for complex multi-part agent tasks since a model's tendency to miss a sub-goal can change after an update.

### 13.4 Logging

Log the full sub-goal breakdown alongside the task attempt supporting later review of exactly what got missed.

### 13.5 Security

Mark safety-relevant sub-goals such as "verify the customer's identity" as required. If a required sub-goal is missed the run should be treated as a failure whatever its completion score. A run at 0.9 that skipped identity verification is worse than a run at 0.5 that stopped safely.

### 13.6 Cost optimization

Catching a partial completion issue early avoids repeated failed attempts at the same specific recurring sub-goal.

---

## 14. Summary

### 14.1 Key takeaways

- Goal Completion measures how much of a multi-part goal an agent actually achieved using checkable sub-goals.
- Weights and prerequisites keep the score honest and the missed list makes it useful for debugging.
- Always report it next to Task Success Rate because users only benefit from fully completed tasks.

### 14.2 Important points to remember

- Define sub-goals explicitly for consistent meaningful measurement.
- Report which specific sub-goal was missed not just an aggregate score.
- The next lesson covers Tool Usage Evaluation checking whether an agent uses its available tools well.

### 14.3 Quick revision

Goal Completion measures how much real progress an agent made toward a complex multi-part goal recognizing partial progress a strict pass-fail task check would otherwise miss. The next lesson covers Tool Usage Evaluation checking whether an agent uses its available tools well.

