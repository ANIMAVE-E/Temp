# Reflection Prompts

*AI Engineer › Prompting & APIs › Agent Prompting* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/reflection-prompts

The previous lesson covered planning prompts written before execution begins. This lesson covers reflection prompts. They take reflection prompting from Module 3 and use it during agent execution. The agent pauses at key moments to review its progress and correct its course.

![An agent midway through a multi-step task given a reflection prompt reviewing progress so far resulting in the agent course-correcting before continuing](../images/reflection-prompts/1785884261350-478911828.png)

*This is exactly what reflection prompts do for an agent: pausing mid-task to review progress and course-correct before continuing rather than pushing forward blindly.*

---

## 1. Introduction

### 1.1 What is it?

A reflection prompt asks an agent to stop at a chosen point during execution and compare what has happened so far with the goal and the plan. The answer is a decision such as continue or retry or replan or stop that your code then acts on.

The input to a reflection prompt is the goal and the plan and the history of steps with their results. The output should be short and structured so code can read it.

### 1.2 Why does it exist?

An agent that executes many steps without checking can drift off course. It can also build on an early error without noticing. A tool might return an error message or an empty list or data for the wrong date. If the next step simply consumes that result the mistake spreads through every later step and is expensive to fix.

### 1.3 Why should you learn it?

Mid task reflection separates a reliable agent from one that blindly follows a plan after something has clearly gone wrong. Knowing where reflection helps and where it does not is equally important. You will see below that research shows it works best when it reacts to real signals from tools.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hiker checking their map periodically during a long trek catches a wrong turn early before it leads them miles off course. Reflection prompts have an agent check its own progress the same way during a long multi-step task.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A finance team's agent built a monthly report from three data exports. One export silently returned zero rows because a file had not landed yet. The agent kept going and produced a report showing a 30 percent revenue drop that sent managers into a panic. A reflection checkpoint after each fetch that looked for empty or suspicious results would have stopped the run and flagged the missing file.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Reflection prompting and self critique prompting in Module 3 reviewed a single finished answer. In an agent the review happens repeatedly during the run. Its output must also drive a control decision such as retry or replan and not only an improved draft.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Reflection checkpoint | A designated moment during execution where an agent reviews its progress |
| Drift | An agent gradually moving away from its original goal without noticing |
| Course correction | An agent adjusting its approach after identifying an issue during reflection |
| External feedback | A signal from outside the model such as a tool error or a failed test or an empty result |
| Intrinsic self correction | The model reviewing its own output with no new external information |
| Reflection decision | The structured outcome of a checkpoint such as continue or retry or replan or stop |

### 3.2 Fundamental principles

Blind execution keeps going without checking progress. Reflection prompts make the agent pause to review before continuing. The most important principle is to ground the review in evidence. Huang and others (2023) in "Large Language Models Cannot Self-Correct Reasoning Yet" found that asking a model to recheck its own reasoning with no new information often does not help and can even make answers worse. Reflection works well when it looks at concrete results such as an error message or a row count or a test result.

![Blind execution having the agent keep going without checking progress compared with reflection prompts having the agent pause to review before continuing](../images/reflection-prompts/1785884263343-914044217.png)

*This comparison shows exactly why mid-task reflection catches problems that blind uninterrupted execution would miss until much later.*

### 3.3 Important components

- Reflection checkpoints placed at specific moments during execution.
- The goal and plan and step history passed into the reflection prompt.
- Evidence from tools such as errors and counts and status codes so the review is grounded.
- A fixed set of decisions returned as structured output.
- Code that acts on the decision with limits such as a maximum number of retries.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The agent completes a meaningful chunk of work.
> - Prompt it to review progress against the goal.
> - The agent identifies any drift or errors so far.
> - The agent adjusts its approach before continuing.

### 4.2 Internal processing

A reflection checkpoint is just another model call inside the agent loop. Your code builds a prompt from the goal and the plan and the recent history and asks for a short JSON verdict. The model reads the latest result in the light of the goal. A row count of zero means nothing on its own but next to "build a Q1 sales report" it is clearly a problem.

Two published patterns use this idea. Reflexion by Shinn and others (2023) has the agent write a short verbal reflection after a failed attempt and keep it in memory for the next attempt. Self-Refine by Madaan and others (2023) loops generate then feedback then refine on one output. Agent checkpoints borrow the feedback step and turn it into a control decision.

![Agent completing a meaningful chunk of work prompted to review progress against the goal identifying drift or errors adjusting its approach before continuing](../images/reflection-prompts/1785884264974-464925634.png)

*This flow is exactly the checkpoint-based process behind an agent that catches and corrects problems during execution not just at the very end.*

### 4.3 Data flow

Data flows from each tool result into the step history. At a checkpoint the history and goal go into the reflection prompt. The verdict comes back as JSON and your loop either moves on or retries the step or sends the history back to the planner or stops and reports.

Good moments to trigger reflection are after a major step or tool call and when an unexpected result appears. Another good moment is just before a high stakes action such as a payment or a delete.

![Good moments to trigger agent reflection including after a major step or tool call completes when an unexpected result appears and before a high-stakes action](../images/reflection-prompts/1785884267249-919327314.png)

*Recognizing these trigger points is exactly what makes reflection genuinely useful rather than an arbitrary unhelpful interruption.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A long-running agent task in progress has reflection checkpoints inserted at key moments. The agent reviews and adjusts course as needed resulting in fewer drifted or compounding errors by task completion.

![A long-running agent task in progress reflection checkpoints inserted at key moments agent reviewing and adjusting course as needed fewer drifted or compounding errors by task completion](../images/reflection-prompts/1785884268999-955708433.png)

*This end-to-end view is exactly how reflection checkpoints keep a long agent task on track catching problems before they compound.*

### 5.2 Component interaction

- The next lesson covers tool selection prompts which choose the right tool for a given step.
- This connects directly to planning prompts from the previous lesson. Reflection checks progress against that plan and can trigger replanning.
- It also connects to reflection prompting and self critique prompting in Module 3 which are the general techniques this lesson applies during execution.

### 5.3 Scalability considerations

Each reflection checkpoint adds a model call so the number and placement of checkpoints should balance thoroughness against added latency and cost. A common approach runs cheap code checks after every step and calls the model to reflect only when a check fails or before a risky step.

### 5.4 Where it fits in production

Production agent systems commonly insert reflection checkpoints at natural boundaries like after each major step or before high-stakes actions.

---

## 6. Examples

### 6.1 Beginner example

After a search step the agent checks the result against every part of the goal before moving on.

```python
goal = "Find a vegetarian restaurant in Pune open after 10 PM."
last_result = "Found: Green Leaf Cafe, Koregaon Park. Hours: 8 AM to 9 PM. Menu: veg and non-veg."

reflection_prompt = (
    f"Goal: {goal}\n"
    f"Latest result: {last_result}\n\n"
    "Before you continue, check the result against every part of the goal.\n"
    "Answer in two lines:\n"
    "Matches: which parts of the goal this result satisfies\n"
    "Missing: which parts it fails, or 'nothing'"
)
print(reflection_prompt)
```

```text
Goal: Find a vegetarian restaurant in Pune open after 10 PM.
Latest result: Found: Green Leaf Cafe, Koregaon Park. Hours: 8 AM to 9 PM. Menu: veg and non-veg.

Before you continue, check the result against every part of the goal.
Answer in two lines:
Matches: which parts of the goal this result satisfies
Missing: which parts it fails, or 'nothing'
```

A careful model would answer that Pune matches but the closing time and the menu do not. So the agent should search again instead of returning this cafe.

### 6.2 Intermediate example

Not every check needs a model. Simple rules can decide what to do after common tool errors and leave the model for unclear cases.

```python
def choose_next_action(error, attempts):
    if "timeout" in error.lower() and attempts < 2:
        return "retry"
    if "not found" in error.lower():
        return "replan"
    return "escalate"


for error, attempts in [
    ("Timeout after 30 seconds", 0),
    ("Timeout after 30 seconds", 2),
    ("Order 4521 not found", 0),
    ("Permission denied", 0),
]:
    print(f"{error!r} attempts={attempts} -> {choose_next_action(error, attempts)}")
```

```text
'Timeout after 30 seconds' attempts=0 -> retry
'Timeout after 30 seconds' attempts=2 -> escalate
'Order 4521 not found' attempts=0 -> replan
'Permission denied' attempts=0 -> escalate
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A data processing agent checks row counts and column names after each transformation step. When a step produces a column of empty values it reflects and finds that a date format changed upstream. It stops before writing bad data to the warehouse.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is an agent loop with a reflection checkpoint after every step. The reflection prompt asks for a JSON verdict that Pydantic validates. The loop then acts on that verdict with a retry limit. Model replies are simulated so the file runs without an API key.

```python
from typing import Literal
from pydantic import BaseModel


class Reflection(BaseModel):
    on_track: bool
    problem: str
    decision: Literal["continue", "retry", "replan", "stop"]


def build_reflection_prompt(goal, plan, history):
    done = "\n".join(f"- {step}: {result}" for step, result in history)
    return (
        f"Goal: {goal}\n"
        f"Plan: {', '.join(plan)}\n"
        f"Steps done so far:\n{done}\n\n"
        "Review the latest result against the goal and the plan.\n"
        "Look for errors, empty or suspicious results, and drift away from the goal.\n"
        'Reply only with JSON: {"on_track": true or false, "problem": "...", '
        '"decision": "continue" | "retry" | "replan" | "stop"}'
    )


TOOL_RESULTS = {
    "fetch_sales_jan": ["rows=3100"],
    "fetch_sales_feb": ["ERROR timeout", "rows=2950"],
    "fetch_sales_mar": ["rows=0"],
}

SIMULATED_REFLECTIONS = iter([
    '{"on_track": true, "problem": "", "decision": "continue"}',
    '{"on_track": false, "problem": "February fetch timed out", "decision": "retry"}',
    '{"on_track": true, "problem": "", "decision": "continue"}',
    '{"on_track": false, "problem": "March returned 0 rows, the report would be wrong", "decision": "stop"}',
])


def call_model(prompt):
    return next(SIMULATED_REFLECTIONS)


def run_agent(goal, plan, max_retries=1):
    history, calls, retries = [], {}, 0
    i = 0
    while i < len(plan):
        step = plan[i]
        n = calls.get(step, 0)
        calls[step] = n + 1
        result = TOOL_RESULTS[step][min(n, len(TOOL_RESULTS[step]) - 1)]
        history.append((step, result))
        prompt = build_reflection_prompt(goal, plan, history)
        verdict = Reflection.model_validate_json(call_model(prompt))
        print(f"{step} -> {result} | reflection: {verdict.decision} {verdict.problem}".rstrip())
        if verdict.decision == "continue":
            i += 1
        elif verdict.decision == "retry" and retries < max_retries:
            retries += 1
        elif verdict.decision == "replan":
            return f"send back to planner after {step}: {verdict.problem}"
        else:
            return f"stopped at {step}: {verdict.problem}"
    return "all steps completed"


if __name__ == "__main__":
    goal = "Build a Q1 sales report from three monthly exports."
    plan = ["fetch_sales_jan", "fetch_sales_feb", "fetch_sales_mar"]
    print(run_agent(goal, plan))
```

Running it prints:

```text
fetch_sales_jan -> rows=3100 | reflection: continue
fetch_sales_feb -> ERROR timeout | reflection: retry February fetch timed out
fetch_sales_feb -> rows=2950 | reflection: continue
fetch_sales_mar -> rows=0 | reflection: stop March returned 0 rows, the report would be wrong
stopped at fetch_sales_mar: March returned 0 rows, the report would be wrong
```

### 7.2 Code explanation

- Reflection is a Pydantic model so a reply with a decision outside continue or retry or replan or stop is rejected.
- build_reflection_prompt passes the goal and the plan and every step with its actual result. That is the evidence the model needs.
- call_model stands in for a real API call. Here it returns prepared replies in order.
- The February fetch times out. The verdict is retry and the second call succeeds.
- March returns zero rows. The tool did not raise an error but the reflection sees the report would be wrong and stops the run instead of producing a misleading report.
- max_retries stops endless retry loops even if the model keeps asking to retry.

### 7.3 Best coding practices

- Place reflection checkpoints at meaningful boundaries such as after major steps rather than after every trivial action.
- Give the reflection prompt real evidence such as results and errors and counts.
- Limit decisions to a small fixed set and validate them.
- Enforce retry and step limits in code and not only in the prompt.
- Log reflection outputs alongside execution results.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph has published tutorials for reflection and Reflexion style agents where a reflection node reviews output and routes back to the generator or forward to the end.
- Pydantic or the structured output features of model APIs keep reflection verdicts machine readable.

### 8.2 Frameworks

Most agent frameworks let you add a review step between tool calls. In LangGraph it is a node with a conditional edge. In other frameworks it can be a callback or a guardrail that runs after each tool result.

### 8.3 Tools

Tracing tools such as LangSmith or Langfuse record each step and each reflection so you can see when a checkpoint changed the agent's course.

### 8.4 When to use each

Insert reflection checkpoints for genuinely long or high-stakes agent tasks. Very short tasks may not need mid-execution reflection at all.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reflection catches drift or errors early before they compound into a much bigger problem.
- It gives an agent a genuine chance to course-correct rather than blindly following a flawed path.

### 9.2 Drawbacks

- Each reflection checkpoint adds latency and cost from an extra model call.
- Overly frequent reflection can slow down a task unnecessarily without adding proportional value.

### 9.3 Trade-offs

Reflection prompts trade some added latency for meaningfully more reliable self-correcting agent behavior on longer complex tasks.

### 9.4 Common mistakes

- Placing reflection checkpoints too frequently adding unnecessary latency without proportional benefit.
- Not actually acting on a reflection's findings defeating the purpose of checking in the first place.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice places reflection checkpoints at natural boundaries in an agent's execution especially before high-stakes or irreversible actions.

### 10.2 Optimization techniques

Balance the number of reflection checkpoints against task length and stakes avoiding both too little and too much interruption.

### 10.3 Performance recommendations

Measure whether reflection checkpoints actually improve task completion or accuracy for a given agent confirming the added cost is genuinely justified.

---

## 11. Real Company Usage

### 11.1 Microsoft

Microsoft Research's Magentic-One Orchestrator keeps a progress ledger. At each step it asks whether the task is complete and whether the team is looping and whether progress is being made. When progress stalls it revises the plan.

### 11.2 LangChain

LangChain publishes LangGraph tutorials for basic reflection and for Reflexion. In them a critique step decides whether to revise or finish.

### 11.3 Coding agents

Coding agents such as Claude Code and GitHub Copilot's agent mode commonly run tests or linters after an edit and use the failures to decide the next fix. That is reflection grounded in external feedback.

### 11.4 Research

Reflexion (Shinn and others 2023) and Self-Refine (Madaan and others 2023) introduced popular reflection loops. Huang and others (2023) showed the limits of reflection without external feedback.

### 11.5 Production architecture

A typical production agent architecture runs code checks after every step and model reflection at key boundaries. It enforces retry limits in code and logs every course correction for review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small agent loop that inserts a reflection checkpoint after each step deliberately including a simulated error to test course correction.

### 12.2 Step-by-step implementation

1. Define a multi-step plan for a task.
2. Implement execution logic for each step.
3. Add a reflection checkpoint after each step.
4. Introduce a simulated error and observe how reflection catches and responds to it.

### 12.3 Production-ready approach

A production-ready approach places reflection checkpoints at meaningful boundaries logs every course correction and measures whether reflection genuinely improves outcomes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a reflection checkpoint that identifies a problem while the agent keeps executing the original flawed plan anyway. Another is an endless retry loop when the model keeps answering retry and nothing in code caps it. A third is a reflection that always says on track because it was never shown the actual tool results.

### 13.2 Debugging techniques

When an agent seems to ignore its own reflection findings check whether the execution logic actually acts on reflection output or just logs it.

### 13.3 Monitoring

Monitor how often reflection actually triggers a course correction using this rate to gauge whether checkpoints are placed usefully.

### 13.4 Logging

Log every reflection output alongside the execution step it followed building a clear audit trail of the agent's self-correction behavior.

### 13.5 Security

Use reflection checkpoints before high-stakes actions as a real safety mechanism not just a quality improvement.

### 13.6 Cost optimization

Place reflection checkpoints selectively at meaningful boundaries avoiding the cost of reflecting after every trivial action.

---

## 14. Summary

### 14.1 Key takeaways

- Reflection prompts have an agent pause during execution to review progress against its goal.
- They catch drift or errors early before compounding into bigger problems.
- Checkpoints should be placed at meaningful boundaries balancing thoroughness against added cost.

### 14.2 Important points to remember

- Place reflection checkpoints at natural meaningful boundaries.
- Ensure the agent actually acts on reflection findings not just logs them.
- The next lesson covers tool selection prompts choosing the right tool for a given step.

### 14.3 Quick revision

Reflection prompts have an agent pause during execution to review progress against its goal catching drift or errors early before they compound. The next lesson covers tool selection prompts choosing the right tool for a given step.

