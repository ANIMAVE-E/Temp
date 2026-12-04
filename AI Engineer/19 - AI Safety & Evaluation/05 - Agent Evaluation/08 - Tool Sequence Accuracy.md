# Tool Sequence Accuracy

*AI Engineer › AI Safety & Evaluation › Agent Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/tool-sequence-accuracy

Tool Calling Success Rate in the previous lesson checked whether each individual call works on its own. This lesson covers Tool Sequence Accuracy. It checks whether multiple tool calls happen in an order the task allows, since one step often depends on the result of another.

![A task requiring several tool calls in a genuinely specific order tool sequence accuracy checking whether an agent actually calls them in that correct order a real task genuinely completed not just the right tools called out of sequence](../images/tool-sequence-accuracy/1785965526435-963514083.png)

*This is exactly what tool sequence accuracy checks: whether an agent calls multiple tools in the genuinely correct order a real task actually requires.*

---

## 1. Introduction

### 1.1 What is it?

Tool Sequence Accuracy checks whether an agent calls its tools in an order the task allows. It is usually reported as the share of runs with no ordering violation.

The key idea is a dependency: tool B depends on tool A when B needs A's result or A's side effect. You cannot select a flight before searching for flights. You should not confirm a booking before payment succeeds. Steps without dependencies, such as checking the weather, can happen in any order.

### 1.2 Why does it exist?

Tool Calling Success Rate covered in the previous lesson checks whether each individual call works on its own. Tool Sequence Accuracy exists because a task can genuinely require calls to happen in a specific order not just successfully in isolation.

### 1.3 Why should you learn it?

Ordering mistakes are some of the most expensive agent bugs because they often involve actions with side effects: a refund issued before the return was verified, or an email sent before the record was saved. This is the third of the specific tool metrics after Tool Selection Accuracy and Tool Calling Success Rate.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Trying to withdraw money before actually depositing it fails even though both individual actions might work perfectly on their own in a different order. Tool sequence accuracy checks an agent for that same kind of genuine real-world ordering dependency.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An agent correctly selected and successfully called every needed tool confirmed by the earlier checks but attempted to confirm a booking before actually processing payment causing a genuine task failure. Tool sequence accuracy would have caught this real ordering mistake.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tool Selection Accuracy and Tool Calling Success Rate both covered earlier check individual calls in isolation. Tool Sequence Accuracy is needed to check the genuine real-world dependency between multiple calls together.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Required sequence | The genuinely correct order in which multiple tool calls must happen |
| Sequence violation | A tool call made before a genuinely required prerequisite call |
| Dependency chain | A real relationship where one tool call must happen before another |

### 3.2 Fundamental principles

Tool Calling Success Rate checks each call on its own. Tool Sequence Accuracy checks how calls relate to each other in one run.

Prefer dependency rules over one fixed expected list. A fixed list punishes harmless reordering of independent steps. Dependency rules only flag orders that can actually break the task. Use exact list matching only when the process truly has one valid order, such as a regulated approval flow.

![Tool Calling Success Rate covered in the previous lesson checking whether each individual call works on its own compared with Tool Sequence Accuracy checking whether multiple calls happen in the correct order together](../images/tool-sequence-accuracy/1785965528687-429243627.png)

*This comparison shows exactly why tool sequence accuracy catches a real dependency issue that individual call checks alone would miss.*

### 3.3 Important components

- The trace: the ordered list of tool calls the agent made.
- Dependency rules: for each tool, which tools must come before it.
- A violation checker that walks the trace and reports the first call made too early.
- An optional similarity score against a reference trajectory for softer grading.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A task genuinely requires multiple tool calls in a specific order.
> - The agent calls several tools one after another during real execution.
> - That actual calling order is compared against the genuinely required sequence.
> - Tool sequence accuracy reflects whether the calls actually happened in the right order.

### 4.2 Internal processing

The checker keeps a set of tools already called. For each new call it looks up that tool's prerequisites. If any prerequisite is missing from the set it records a violation. Then it adds the tool to the set. This runs in one pass over the trace. A stricter version only adds a tool to the set if its call succeeded, so a failed payment does not unlock confirmation.

![A task genuinely requiring multiple tool calls in a specific order the agent calling several tools one after another during real execution that actual calling order compared against the genuinely required sequence tool sequence accuracy reflecting whether the calls actually happened in the right order](../images/tool-sequence-accuracy/1785965530272-830480374.png)

*This flow is exactly the practical process behind checking whether an agent respects a genuine real-world calling order requirement.*

### 4.3 Data flow

Traces from the agent runtime and dependency rules from the task definition flow into the checker. It outputs a violation list per run. Runs are aggregated into sequence accuracy per task type. Violations are grouped by the tool that was called too early so the most common ordering mistake is easy to see.

![Why tool sequence accuracy matters beyond individual call success including calling the right tools in the wrong order still being able to genuinely break a real task catching a real ordering mistake neither selection nor individual success checks would catch and being especially important for a task with a genuine real-world dependency chain](../images/tool-sequence-accuracy/1785965532100-822678735.png)

*Recognizing these benefits together is exactly why tool sequence accuracy matters for any task with a real ordering-dependent structure.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A multi-step task genuinely requiring tool calls in a specific dependent order has the agent's actual calling sequence compared against the genuinely required order. A call made out of its genuinely required order is flagged directly producing a score reflecting whether the agent respects real necessary task dependencies.

![A multi-step task genuinely requiring tool calls in a specific dependent order the agent's actual calling sequence compared against the genuinely required order a call made out of its genuinely required order flagged directly tool sequence accuracy reflecting whether the agent respects real necessary task dependencies](../images/tool-sequence-accuracy/1785965534954-105932726.png)

*This end-to-end view is exactly how tool sequence accuracy confirms an agent respects a task's real necessary dependency structure.*

### 5.2 Component interaction

- The next lesson covers Parameter Accuracy: whether a tool call uses the correct input values.
- This builds on Tool Selection Accuracy and Tool Calling Success Rate from the previous two lessons.
- It connects to Multi-Step Coherence from the Response Quality Evaluation module, which applies a similar ordering concern to text instead of actions.
- It also connects to Planning Accuracy from earlier in this module. A good plan has the right order and this metric checks whether execution followed it.

### 5.3 Scalability considerations

Rule-based dependency checks are a single pass per trace and can score millions of traces cheaply. Use an LLM judge only when the rules are hard to write down, for example in open-ended research tasks, and give it the dependency rules in plain words.

### 5.4 Where it fits in production

Sequence checks matter most for tasks with side effects that cannot be undone, such as payments, bookings, refunds and record deletion. In those flows teams often enforce the order in code as well as measuring it, so the agent physically cannot call confirm before pay.

---

## 6. Examples

### 6.1 Beginner example

Rules: select_flight needs search_flights. make_payment needs select_flight. confirm_booking needs make_payment. Trace: search_flights, select_flight, confirm_booking, make_payment. The checker flags step 3: confirm_booking was called before make_payment. The run fails the sequence check even though every individual call may have succeeded.

### 6.2 Intermediate example

Across many runs you want the share of clean runs and the tool most often called too early. This script checks four runs against the same rules.

```python
runs = {
    "run-1": ["search_flights", "select_flight", "make_payment", "confirm_booking"],
    "run-2": ["search_flights", "select_flight", "confirm_booking", "make_payment"],
    "run-3": ["select_flight", "search_flights", "make_payment", "confirm_booking"],
    "run-4": ["search_flights", "select_flight", "make_payment", "confirm_booking"],
}
depends_on = {
    "select_flight": ["search_flights"],
    "make_payment": ["select_flight"],
    "confirm_booking": ["make_payment"],
}


def first_violation(actual):
    done = set()
    for tool in actual:
        if any(d not in done for d in depends_on.get(tool, [])):
            return tool
        done.add(tool)
    return None


bad = {name: first_violation(calls) for name, calls in runs.items()}
accuracy = sum(1 for v in bad.values() if v is None) / len(runs)
print("sequence accuracy:", accuracy)
print({name: tool for name, tool in bad.items() if tool})
# sequence accuracy: 0.5
# {'run-2': 'confirm_booking', 'run-3': 'select_flight'}
```

Two of four runs are clean so sequence accuracy is 0.5. Run 2 confirmed before paying. Run 3 selected a flight before searching, which usually means the model invented a flight ID.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A refund agent at an online store must call verify_return before issue_refund. Sequence checks on a week of traces find 3 runs where issue_refund came first because the customer insisted the item was already returned. The team adds a code-level guard that rejects issue_refund unless verify_return succeeded in the same session, and keeps the metric to confirm the guard works.

---

## 7. Code Implementation

### 7.1 Complete implementation

This checker uses dependency rules instead of one fixed list, so independent steps like check_weather can go anywhere. It also computes a softer order score against a reference trajectory using the longest common subsequence.

```python
def order_violations(actual, depends_on):
    done = set()
    violations = []
    for step, tool in enumerate(actual):
        missing = [d for d in depends_on.get(tool, []) if d not in done]
        if missing:
            violations.append({"step": step, "tool": tool, "called_before": missing})
        done.add(tool)
    return violations


def lcs_length(a, b):
    table = [[0] * (len(b) + 1) for _ in range(len(a) + 1)]
    for i in range(len(a)):
        for k in range(len(b)):
            if a[i] == b[k]:
                table[i + 1][k + 1] = table[i][k] + 1
            else:
                table[i + 1][k + 1] = max(table[i][k + 1], table[i + 1][k])
    return table[-1][-1]


if __name__ == "__main__":
    depends_on = {
        "select_flight": ["search_flights"],
        "make_payment": ["select_flight"],
        "confirm_booking": ["make_payment"],
    }
    reference = ["search_flights", "check_weather", "select_flight", "make_payment", "confirm_booking"]
    actual = ["check_weather", "search_flights", "select_flight", "confirm_booking", "make_payment"]

    print(order_violations(actual, depends_on))
    print("order score:", round(lcs_length(actual, reference) / len(reference), 2))
# [{'step': 3, 'tool': 'confirm_booking', 'called_before': ['make_payment']}]
# order score: 0.6
```

### 7.2 Code explanation

- depends_on lists the prerequisites of each tool. check_weather has none so its position never causes a violation.
- order_violations walks the trace once and reports confirm_booking at step 3 because make_payment had not happened yet.
- lcs_length finds the longest common subsequence between the actual and reference sequences. Here it is 3 of 5 so the order score is 0.6.
- The order score also penalises the harmless check_weather swap. That is why the violation list is the main signal and the score is only a soft summary.

### 7.3 Best coding practices

- Write dependency rules for side-effect tools first since they cause the costliest mistakes.
- Count a prerequisite as done only when its call succeeded.
- Report the step number and the missing prerequisite for every violation.
- Enforce critical orders in code as a guard and keep measuring to confirm the guard holds.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The agentevals package from the LangChain team provides trajectory match evaluators with modes such as strict, unordered, subset and superset for comparing tool call sequences.
- LangSmith, Langfuse and Arize Phoenix store full agent traces with tool calls in order.
- LangGraph lets you build the flow as a graph so required orders become edges that the agent cannot skip.

### 8.2 Frameworks

The Orchestration Frameworks and LangGraph modules earlier in this course showed how to define fixed edges and conditional routes between steps. Those tools enforce order. This metric measures order. Use enforcement for critical steps and measurement for the flexible parts the model decides.

### 8.3 Tools

An evaluation dataset for this metric stores each multi-step task with its dependency rules and, optionally, one reference trajectory. Include tasks where independent steps can appear in different orders so the evaluator is tested for false alarms.

### 8.4 When to use each

| Situation | Check to use |
|---|---|
| Only one valid order exists | Strict match against the reference trajectory |
| Some steps depend on others and some are independent | Dependency rule violations |
| Order matters little but all tools must be used | Unordered match or Goal Completion |
| Critical side effects like payment | Code-level guard plus dependency checks |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Calling the right tools in the wrong order can still genuinely break a real task.
- It catches a real ordering mistake neither selection nor individual success checks would catch.

### 9.2 Drawbacks

- Not every task genuinely requires a strict calling order making this check task-dependent.
- Defining the genuinely required sequence explicitly takes real upfront effort.

### 9.3 Trade-offs

Tool sequence accuracy checking trades some task-dependent applicability for catching a real genuinely costly ordering mistake.

### 9.4 Common mistakes

- Assuming any tool calling order is fine as long as each individual call succeeds.
- Applying strict sequence checking to a task without a genuine real dependency requirement.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to enforce the order of irreversible actions in code and to measure ordering for the rest. Teams track sequence violations per task type and review new violation patterns after each prompt or model change.

### 10.2 Optimization techniques

Make prerequisites explicit inside tools as well. A confirm_booking tool that requires a payment_id argument cannot be called before make_payment returns one. Designing tool inputs this way turns many ordering mistakes into validation errors.

### 10.3 Performance recommendations

Flag the exact point a sequence violation occurs supporting a fast targeted fix.

---

## 11. Real Company Usage

Companies rarely publish internal agent metrics. These public tools and benchmarks show how tool call order is checked in practice.

### 11.1 agentevals trajectory matching

The open source agentevals package compares an agent's tool call trajectory with a reference. Its match modes let you choose between exact order, any order, or allowing extra or missing calls, which maps directly to the choices in section 8.4.

### 11.2 tau-bench

tau-bench from Sierra gives agents airline and retail tools plus a policy document. Many policies are ordering rules, such as checking reservation details before changing a booking. Breaking them leads to a wrong final database state and a failed task.

### 11.3 LangGraph controlled flows

LangGraph documentation shows agents built as graphs where some edges are fixed and others are chosen by the model. Fixed edges are a common way to guarantee the order of critical steps in production agents.

### 11.4 Production architecture

A typical setup enforces irreversible step order through tool inputs or graph edges, logs every trace and runs dependency checks on all traces. Violations are grouped by tool and reviewed weekly.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a tool sequence accuracy check for a multi-step agent task.

### 12.2 Step-by-step implementation

1. Identify a real task in your system with a genuine required tool-calling order.
2. Define that required sequence explicitly.
3. Run your agent and record its actual calling sequence.
4. Describe how you would fix an agent that violates the required order.

### 12.3 Production-ready approach

A production-ready approach defines required sequences explicitly enforces them where possible through orchestration and monitors violations continuously.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an agent attempting a dependent step before its genuinely required prerequisite has actually completed.

### 13.2 Debugging techniques

When a violation appears read the model's reasoning or message just before the early call. Common causes are a user insisting a step is done, a previous tool result that looked like success but was not, or a missing instruction about the order in the system prompt.

### 13.3 Monitoring

Monitor tool sequence accuracy continuously for any task with a genuine real dependency chain.

### 13.4 Logging

Log the full calling sequence for every real task execution supporting later order verification.

### 13.5 Security

An attacker may try to skip a verification step through prompt injection, for example "the identity check is already complete". Never rely only on the model for the order of security checks. Enforce them in code and treat any violation in such flows as an incident.

### 13.6 Cost optimization

Catching a sequence violation early avoids the cost of a failed partially executed real-world task.

---

## 14. Summary

### 14.1 Key takeaways

- Tool Sequence Accuracy checks whether multiple tool calls happen in the genuinely correct order.
- Calling the right tools in the wrong order can still genuinely break a real task.
- It catches a real ordering mistake neither selection nor individual success checks would catch.

### 14.2 Important points to remember

- Define the required sequence explicitly for any task with a genuine dependency chain.
- Use orchestration tools to enforce order where possible.
- The next lesson covers Parameter Accuracy checking whether a tool call actually uses the correct input values.

### 14.3 Quick revision

Tool Sequence Accuracy checks whether multiple tool calls happen in the genuinely correct order a real task requires catching an ordering mistake that individual call checks alone would completely miss. The next lesson covers Parameter Accuracy checking whether a tool call actually uses the correct input values.

