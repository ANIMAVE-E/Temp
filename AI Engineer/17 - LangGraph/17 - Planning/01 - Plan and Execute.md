# Plan and Execute

*AI Engineer › LangGraph › Planning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/plan-and-execute-2

Module 16 introduced the Planner Agent as one worker in a team. This module treats planning as a subject of its own. It starts with plan and execute which is the architecture behind that planner. A planner writes the whole plan first and an executor then carries it out step by step.

The idea is simple. Decide the full list of steps before acting instead of choosing the next action after every observation. This gives you a plan you can show to a user or check before anything runs. Most real versions also add a replanner that looks at each result and updates the remaining steps when something goes wrong. In this lesson you will build both the basic loop and the replanning version in LangGraph.

![Planning once upfront executing every step optionally replanning if something changes](../images/plan-and-execute-2/1786089202844-96495221.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A trip planning agent had to book flights and a hotel and an airport cab. When it decided each action on the fly it sometimes booked the cab before the flight dates were fixed and had to cancel. Writing the full ordered plan first put the dependency in view. Flight dates came first and every later booking used them.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Deciding every next step on the fly can break ordering and miss dependencies between steps. It also gives no overview a human can approve before money is spent or emails are sent.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Plan and execute writes an ordered plan before acting. The plan can be checked by a person or by code and each step can go to the right worker.

---

## 2. Core Concepts

### 2.1 A complete plan produced upfront

A planner node turns the task into an ordered list of steps before any action runs. Ask for the list with with_structured_output and a Pydantic Plan model so you get a real Python list. Asking for JSON in the prompt and calling json.loads often breaks because models wrap JSON in markdown fences.

### 2.2 Sequential execution of the plan

An executor works through the steps one at a time. In LangGraph this is a loop from Module 4. Each step's result is stored in state. Often a list called past_steps with an operator.add reducer so results are appended. Each step can be sent to a specialised worker as in Module 16's Supervisor Agent topic.

### 2.3 Optional replanning

A replanner runs after each step. It sees the original task and the results so far and the remaining steps. It returns an updated list of remaining steps or an empty list when the task is complete. This is what keeps plan and execute useful when a step fails or reveals new information. Without it the executor keeps following a plan that is already wrong.

### 2.4 Best fit for genuinely well-defined tasks

Plan and execute fits tasks whose overall shape is known in advance such as onboarding a new employee or processing an expense claim. It fits less well when each result decides what to try next such as debugging an unknown error. That kind of task suits ReAct which is the next topic.

| Characteristic | Plan and Execute |
|---|---|
| When the plan is made | Upfront before any action |
| How it adapts | A replanner updates the remaining steps after each result |
| Model calls | One planning call plus one call per step plus replans |
| Best fit | Tasks with a knowable overall shape |
| Main risk | A stale plan if there is no replanner |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow plan-and-execute**
> 
> - The planner produces an ordered list of steps.
> - The executor runs the next step and records the result in state.
> - The replanner checks the results and returns the steps still needed.
> - The loop ends when no steps remain or a replan limit is reached.

![Plan and execute producing a full plan first versus ReAct thinking and acting one step at a time](../images/plan-and-execute-2/1786089204825-223166416.png)

---

## 4. Architecture & System Design

### 4.1 Upfront planning versus step-by-step decisions

The key design choice is committing to a full plan before acting. This has two practical benefits beyond ordering. The plan can be shown to a human for approval using the interrupt tools from Module 12. The planner can also use a strong model while the executor uses a cheaper or faster one because each step is small and well defined. The next topic contrasts this with ReAct which decides one step at a time.

| Node | Input | Output |
|---|---|---|
| planner | The task | plan as a list of steps |
| executor | The next step | One entry appended to past_steps |
| replanner | Task plus past_steps plus remaining steps | Updated remaining steps |
| router | Remaining steps and replan count | continue or done |

---

## 5. Examples

### 5.1 A simple example

A planner that returns a fixed three step plan and an executor that works through it. past_steps uses an operator.add reducer so each result is appended.

```python
import operator
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    task: str
    plan: list
    past_steps: Annotated[list, operator.add]

def planner(state: State) -> dict:
    return {"plan": ["check flight dates", "book hotel for those dates", "book airport cab"]}

def executor(state: State) -> dict:
    step = state["plan"][len(state["past_steps"])]
    return {"past_steps": [f"done: {step}"]}

def route(state: State) -> str:
    return "execute" if len(state["past_steps"]) < len(state["plan"]) else "finish"

builder = StateGraph(State)
builder.add_node("planner", planner)
builder.add_node("executor", executor)
builder.add_edge(START, "planner")
builder.add_edge("planner", "executor")
builder.add_conditional_edges("executor", route, {"execute": "executor", "finish": END})
graph = builder.compile()

result = graph.invoke({"task": "Goa trip for the team", "plan": [], "past_steps": []})
print(result["past_steps"])
```

Output:

```text
['done: check flight dates', 'done: book hotel for those dates', 'done: book airport cab']
```

### 5.2 A slightly bigger example

The same pattern with a replanner. The first step fails because the cafe is closed. The replanner keeps the finished steps and swaps the rest of the plan for an office terrace and a caterer.

```python
import operator
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    plan: list
    past_steps: Annotated[list, operator.add]
    replans: int

def planner(state: State) -> dict:
    return {"plan": ["book cafe venue", "order food from cafe", "send invite"], "replans": 0}

def executor(state: State) -> dict:
    step = state["plan"][len(state["past_steps"])]
    if step == "book cafe venue":
        return {"past_steps": [(step, "FAILED: cafe closed on Friday")]}
    return {"past_steps": [(step, "ok")]}

def replanner(state: State) -> dict:
    done = [s for s, _ in state["past_steps"]]
    last_step, last_result = state["past_steps"][-1]
    if last_result.startswith("FAILED") and state["replans"] < 2:
        new_remaining = ["book office terrace", "order food from caterer", "send invite"]
        return {"plan": done + new_remaining, "replans": state["replans"] + 1}
    return {}

def route(state: State) -> str:
    return "execute" if len(state["past_steps"]) < len(state["plan"]) else "finish"

builder = StateGraph(State)
builder.add_node("planner", planner)
builder.add_node("executor", executor)
builder.add_node("replanner", replanner)
builder.add_edge(START, "planner")
builder.add_edge("planner", "executor")
builder.add_edge("executor", "replanner")
builder.add_conditional_edges("replanner", route, {"execute": "executor", "finish": END})
graph = builder.compile()

result = graph.invoke({"plan": [], "past_steps": [], "replans": 0})
for step, outcome in result["past_steps"]:
    print(f"{step}: {outcome}")
print("Replans:", result["replans"])
```

Output:

```text
book cafe venue: FAILED: cafe closed on Friday
book office terrace: ok
order food from caterer: ok
send invite: ok
Replans: 1
```

Without the replanner the executor would have tried to order food from a closed cafe. The replans counter also limits how many times the plan can change.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Expense claim processing is a good fit. The steps are almost always the same. Read the receipt then categorise the expense then check it against the policy then route it for approval. Writing these as a plan makes every claim follow the same order and makes the process easy to audit.

---

## 6. Code Implementation

A plan and execute graph with a structured Plan from the model. The executor here only records each step so you can focus on the loop. In a real system it would call a worker or a tool. You need an OpenAI API key to run it.

```python
from typing import TypedDict
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

class Plan(BaseModel):
    steps: list[str] = Field(description="Ordered steps. Each step is one concrete action")

planner = ChatOpenAI(model="gpt-4o-mini", temperature=0).with_structured_output(Plan)

class State(TypedDict):
    task: str
    plan: list
    step_index: int
    results: list

def create_plan(state: State) -> dict:
    plan = planner.invoke(f"Break this task into 3 to 5 ordered steps: {state['task']}")
    return {"plan": plan.steps, "step_index": 0, "results": []}

def execute_step(state: State) -> dict:
    step = state["plan"][state["step_index"]]
    return {"results": state["results"] + [f"Done: {step}"], "step_index": state["step_index"] + 1}

def check_progress(state: State) -> str:
    return "continue" if state["step_index"] < len(state["plan"]) else "done"

builder = StateGraph(State)
builder.add_node("create_plan", create_plan)
builder.add_node("execute_step", execute_step)
builder.add_edge(START, "create_plan")
builder.add_edge("create_plan", "execute_step")
builder.add_conditional_edges("execute_step", check_progress, {"continue": "execute_step", "done": END})

graph = builder.compile()
result = graph.invoke({"task": "Organise a small team lunch", "plan": [], "step_index": 0, "results": []})
for r in result["results"]:
    print(r)
```

---

## 7. Libraries & Ecosystem

- with_structured_output with a Pydantic Plan model for a reliable list of steps. Module 19 covers structured output in depth.
- Module 4's Loop Edge for the execute and replan cycle.
- Module 16's Supervisor Agent pattern for sending each step to the right specialist.
- Module 12's interrupt tools to pause after planning so a human can approve the plan.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps steps in a sensible order by planning before acting.
- Makes the plan visible and checkable before anything runs.
- Lets a strong model plan while cheaper models or plain code execute the steps.

### 8.2 Limitations

- Fits poorly when each result decides what to do next.
- The plan goes stale when reality changes unless a replanner updates it.
- A replanner adds one model call after every step which adds cost and latency.

### 8.3 Alternatives to consider

When the right next step depends on what you just observed the next topic ReAct is the natural alternative. It decides one step at a time using the latest observation.

---

## 9. Best Practices

- Use plan and execute when the overall shape of the task is known in advance.
- Get the plan with structured output and log it before execution starts.
- Add a replanner for any task where a step can fail or reveal new facts.
- Cap the number of replans and the number of steps.

---

## 10. Real Company Usage

Plan and execute became widely known through open source agent projects such as BabyAGI and research like Plan-and-Solve prompting (Wang et al. 2023). LangChain and LangGraph publish plan and execute examples with a separate planner and executor and replanner. Variants such as ReWOO (Xu et al. 2023) plan all tool calls upfront to save model calls.

Teams choose between plan and execute and ReAct based on how predictable the task is. Many production agents combine them by planning a few high level steps and letting each step run a small ReAct loop.

Plan and execute is the more structured and inspectable of the two main planning styles.

---

## 11. Hands-on Project

Here is a full plan and execute graph with a replanner. The plan field holds only the remaining steps. The executor runs plan[0] and the replanner returns the steps still needed after reading the results.

```python
import operator
from typing import Annotated, TypedDict
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

llm = ChatOpenAI(model="gpt-4o-mini", temperature=0)

class Plan(BaseModel):
    steps: list[str] = Field(description="Ordered concrete steps")

class Replan(BaseModel):
    remaining_steps: list[str] = Field(description="Steps still needed. Empty if the task is complete")

planner = llm.with_structured_output(Plan)
replanner = llm.with_structured_output(Replan)

class State(TypedDict):
    task: str
    plan: list
    past_steps: Annotated[list, operator.add]
    replans: int

def create_plan(state: State) -> dict:
    plan = planner.invoke(f"Break this task into 3 to 5 ordered steps: {state['task']}")
    return {"plan": plan.steps}

def execute_step(state: State) -> dict:
    step = state["plan"][0]
    result = llm.invoke(f"Task: {state['task']}\nDo this step and report the result in one line: {step}")
    return {"past_steps": [(step, result.content)]}

def replan(state: State) -> dict:
    done = "\n".join(f"- {s}: {r}" for s, r in state["past_steps"])
    remaining = "\n".join(state["plan"][1:])
    update = replanner.invoke(
        f"Task: {state['task']}\nCompleted steps:\n{done}\nPlanned remaining steps:\n{remaining}\n"
        "Return the steps still needed. Change them only if a result shows the plan is wrong."
    )
    return {"plan": update.remaining_steps, "replans": state["replans"] + 1}

def route(state: State) -> str:
    if not state["plan"] or state["replans"] >= 8:
        return "done"
    return "continue"

builder = StateGraph(State)
builder.add_node("create_plan", create_plan)
builder.add_node("execute_step", execute_step)
builder.add_node("replan", replan)
builder.add_edge(START, "create_plan")
builder.add_edge("create_plan", "execute_step")
builder.add_edge("execute_step", "replan")
builder.add_conditional_edges("replan", route, {"continue": "execute_step", "done": END})

graph = builder.compile()
result = graph.invoke({"task": "Launch a small internal product beta", "plan": [], "past_steps": [], "replans": 0})
for step, outcome in result["past_steps"]:
    print(f"{step} -> {outcome}")
print("Replan checks:", result["replans"])
```

Run this script with an OpenAI API key set. You will see each step with its one line result and the number of replan checks. The exact steps vary between runs. Because the replanner returns an empty list when the task is done the router ends the graph. The limit of 8 replans stops a planner that keeps adding steps.

---

## 12. Production Tips & Debugging

- Log the first plan and every replan so you can see how the plan changed.
- Store results in past_steps with a reducer so nothing is overwritten.
- Cap both the number of replans and the total steps.
- Pause for human approval of the plan before steps that spend money or contact customers.

> **Common mistake**
> 
> Using plan and execute with no replanner for a task where steps can fail. The executor keeps following the original plan after the facts have changed. A related bug is a needs_replan field in state that no node ever reads. The graph looks adaptive but never changes its plan.

---

## 13. Summary

Plan and execute writes an ordered plan before acting and then carries it out step by step. A replanner updates the remaining steps when results show the plan is wrong.

- It uses structured output for the plan and Module 4's Loop Edge for execution.
- Add a replanner and cap replans for tasks where steps can fail.
- The next topic ReAct decides one step at a time from the latest observation.

