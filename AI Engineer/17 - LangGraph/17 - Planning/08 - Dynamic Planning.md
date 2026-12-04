# Dynamic Planning

*AI Engineer › LangGraph › Planning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/dynamic-planning

The planning patterns so far in this module produced a plan up front and then mostly followed it. Dynamic planning closes the module. The plan is revised during execution whenever a result shows that the original plan was wrong or incomplete.

It combines Plan and Execute's upfront structure with ReAct's habit of reacting to each observation. The agent keeps a plan so it stays on track. It changes the plan only when the world disagrees with it.

![A plan executing a step new information changing things revising the plan and continuing](../images/dynamic-planning/1786089626195-209805419.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A trip planning agent's plan assumed the hotel booking step would succeed. When the agent actually tried the hotel was fully booked. A rigid plan would have failed at that point or restarted from scratch and booked the train again. With dynamic planning the agent kept the completed train booking. It replaced only the hotel step with another hotel and continued.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Real tasks meet surprises such as sold out items and failed API calls and budgets that run out. A fixed plan cannot adapt. It either fails hard or restarts and repeats work that was already done and sometimes already paid for.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Dynamic planning revises the remaining plan mid-execution when new information shows it no longer works. Completed progress is kept and the agent keeps the structure of a plan.

---

## 2. Core Concepts

### 2.1 Starting with an upfront plan

Dynamic planning still begins with an upfront plan as in Plan and Execute. The plan gives structure and lets you show the user what will happen. Nothing is decided purely step by step from scratch.

### 2.2 Checking for plan-invalidating information

After each step a check decides whether the result changes the remaining plan. A failed step clearly does. A step can also succeed but reveal something new. A search may show that the venue is closed on Mondays. The check should look for both cases.

### 2.3 Revising not restarting

When the plan needs to change only the remaining steps are revised. Completed steps stay as they are and are passed to the replanner as context so it does not repeat them. This is the same idea of iterative refinement from Module 12's User Feedback topic applied to a plan.

### 2.4 Bounded revision not unlimited replanning

Replanning must be bounded. Module 4's Loop Edge taught you to cap loops. Here the cap is a maximum number of revisions plus a give up route that ends the run with a clear status. Without it an agent can keep replanning forever when no plan can succeed. LangGraph also stops a run with a GraphRecursionError once it passes the recursion_limit in the config. Older releases used a default of 25 steps while recent 1.x releases use a much higher default. Set recursion_limit explicitly so a runaway loop stops early and a long plan is not cut off.

| Pattern | How It Adapts |
|---|---|
| Basic Plan and Execute | Plans once and then follows the plan |
| ReAct | No upfront plan. Decides each next action from the latest observation |
| Dynamic Planning | Upfront plan that is revised when a result invalidates it |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow dynamic planning**
> 
> - Create an initial plan as in Plan and Execute.
> - Execute the next step and record the result.
> - Check whether the result invalidates the remaining plan.
> - If it does and the revision cap is not reached revise only the remaining steps. Pass the completed steps and the error to the replanner.
> - If the cap is reached stop with a clear failed status. Otherwise continue until all steps are done.

![A static plan never revisited versus dynamic planning revised as new information arrives](../images/dynamic-planning/1786089628349-31941307.png)

---

## 4. Architecture & System Design

### 4.1 The best of both worlds

The graph has three nodes. create_plan runs once. execute_step runs one step at a time. revise_plan rewrites what is left. A single router after execute_step chooses between continue and revise and done and give up. Keeping all four outcomes in one router function makes the control flow easy to read and test.

The LangGraph documentation's plan-and-execute tutorial already includes a replan step after each task. So in practice the line between plan and execute and dynamic planning is about how and when you allow the plan to change.

---

## 5. Examples

### 5.1 A simple example

A trip plan where the hotel step fails twice. The planner and replanner are plain functions here so you can see the control flow without an API key. The cap is two revisions.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

FULLY_BOOKED = {"Hotel Sea View", "Hotel Palm Grove"}
ALTERNATIVES = ["Hotel Palm Grove", "Hotel Casa Goa"]


class State(TypedDict):
    plan: list
    step_index: int
    log: list
    revisions: int
    max_revisions: int
    last_error: str


def create_plan(state: State) -> dict:
    return {"plan": ["Book train to Goa", "Book Hotel Sea View", "Book dinner cruise"]}


def execute_step(state: State) -> dict:
    step = state["plan"][state["step_index"]]
    if any(hotel in step for hotel in FULLY_BOOKED):
        return {"log": state["log"] + [f"FAILED  {step} (fully booked)"], "last_error": f"{step} is fully booked"}
    return {"log": state["log"] + [f"DONE    {step}"], "step_index": state["step_index"] + 1, "last_error": ""}


def revise_plan(state: State) -> dict:
    index = state["step_index"]
    new_step = f"Book {ALTERNATIVES[state['revisions']]}"
    plan = state["plan"][:index] + [new_step] + state["plan"][index + 1:]
    return {"plan": plan, "revisions": state["revisions"] + 1, "log": state["log"] + [f"REVISE  step {index + 1} -> {new_step}"]}


def route(state: State) -> str:
    if state["last_error"]:
        return "revise" if state["revisions"] < state["max_revisions"] else "give_up"
    return "done" if state["step_index"] >= len(state["plan"]) else "continue"


builder = StateGraph(State)
builder.add_node("create_plan", create_plan)
builder.add_node("execute_step", execute_step)
builder.add_node("revise_plan", revise_plan)
builder.add_edge(START, "create_plan")
builder.add_edge("create_plan", "execute_step")
builder.add_conditional_edges("execute_step", route, {"continue": "execute_step", "revise": "revise_plan", "done": END, "give_up": END})
builder.add_edge("revise_plan", "execute_step")
graph = builder.compile()


def run(max_revisions: int) -> None:
    result = graph.invoke({"plan": [], "step_index": 0, "log": [], "revisions": 0, "max_revisions": max_revisions, "last_error": ""})
    print("\n".join(result["log"]))
    status = "stopped: " + result["last_error"] if result["last_error"] else "completed"
    print(f"Revisions: {result['revisions']}, status: {status}")


run(max_revisions=2)

```

Output:

```text
DONE    Book train to Goa
FAILED  Book Hotel Sea View (fully booked)
REVISE  step 2 -> Book Hotel Palm Grove
FAILED  Book Hotel Palm Grove (fully booked)
REVISE  step 2 -> Book Hotel Casa Goa
DONE    Book Hotel Casa Goa
DONE    Book dinner cruise
Revisions: 2, status: completed
```

### 5.2 A slightly bigger example

Change the last line of the previous script to run(max_revisions=1). Now the agent is allowed only one revision. When the replacement hotel is also full the router takes the give up route. The run ends with a clear status instead of looping.

```text
DONE    Book train to Goa
FAILED  Book Hotel Sea View (fully booked)
REVISE  step 2 -> Book Hotel Palm Grove
FAILED  Book Hotel Palm Grove (fully booked)
Revisions: 1, status: stopped: Book Hotel Palm Grove is fully booked
```

Notice the train booking was never repeated in either run. Revision touched only the failed step and the steps after it.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A procurement agent plans to source materials from a preferred supplier. Mid-execution the supplier reports insufficient stock. The agent keeps the purchase orders already placed and replans only the remaining quantity with an alternative supplier. After two failed revisions it stops and alerts a human buyer instead of trying suppliers forever.

---

## 6. Code Implementation

A dynamic planning graph that uses an LLM for the plan and for replacing a failed step. Structured output keeps the plan as a clean list of strings. The booking tool is simulated so the first hotel request is always fully booked and you can see the revision happen.

```python
from typing import TypedDict
from pydantic import BaseModel
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
MAX_REVISIONS = 2
booking_attempts = {"hotel": 0}


class Plan(BaseModel):
    steps: list[str]


class Replacement(BaseModel):
    step: str


class State(TypedDict):
    goal: str
    plan: list
    step_index: int
    results: list
    revisions: int
    last_error: str


def fake_booking_tool(step: str) -> str:
    if "hotel" in step.lower():
        booking_attempts["hotel"] += 1
        if booking_attempts["hotel"] == 1:
            raise RuntimeError("the chosen hotel is fully booked for those dates")
    return f"confirmed: {step}"


def create_plan(state: State) -> dict:
    plan = model.with_structured_output(Plan).invoke(
        f"Create a 3 step plan for: {state['goal']}. One step must be booking a hotel."
    )
    return {"plan": plan.steps}


def execute_step(state: State) -> dict:
    step = state["plan"][state["step_index"]]
    try:
        outcome = fake_booking_tool(step)
    except RuntimeError as error:
        return {"results": state["results"] + [f"FAILED: {step} ({error})"], "last_error": str(error)}
    return {"results": state["results"] + [outcome], "step_index": state["step_index"] + 1, "last_error": ""}


def route(state: State) -> str:
    if state["last_error"]:
        return "revise" if state["revisions"] < MAX_REVISIONS else "give_up"
    return "done" if state["step_index"] >= len(state["plan"]) else "continue"


def revise_plan(state: State) -> dict:
    index = state["step_index"]
    replacement = model.with_structured_output(Replacement).invoke(
        f"Goal: {state['goal']}\nThis step failed: {state['plan'][index]}\nReason: {state['last_error']}\n"
        "Suggest one replacement step that avoids this problem."
    )
    new_plan = state["plan"][:index] + [replacement.step] + state["plan"][index + 1:]
    return {"plan": new_plan, "revisions": state["revisions"] + 1}


builder = StateGraph(State)
builder.add_node("create_plan", create_plan)
builder.add_node("execute_step", execute_step)
builder.add_node("revise_plan", revise_plan)
builder.add_edge(START, "create_plan")
builder.add_edge("create_plan", "execute_step")
builder.add_conditional_edges("execute_step", route, {"continue": "execute_step", "revise": "revise_plan", "done": END, "give_up": END})
builder.add_edge("revise_plan", "execute_step")

graph = builder.compile()
result = graph.invoke({"goal": "Plan a weekend company retreat in Lonavala for 12 people", "plan": [], "step_index": 0, "results": [], "revisions": 0, "last_error": ""})
for line in result["results"]:
    print(line)
print("Revisions:", result["revisions"], "| Status:", "stopped" if result["last_error"] else "completed")

```

This needs an OPENAI_API_KEY. The planner prompt asks for a hotel step so the simulated failure is always triggered. The step wording comes from the model and varies. A typical run prints a FAILED line for the first hotel then a confirmed line for the replacement and ends with Revisions: 1 and Status: completed.

---

## 7. Libraries & Ecosystem

- Module 16's Planner Agent pattern for the initial plan.
- Module 4's Loop Edge and conditional edges for the execute and revise cycle with a cap.
- with_structured_output and Pydantic models so plans and revisions come back as lists you can index safely.
- LangGraph's recursion_limit config and GraphRecursionError as a last safety net for long runs.
- Module 12's User Feedback idea of iterative refinement applied to a plan instead of a piece of content.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Adapts to surprises without throwing away completed and possibly paid for progress.
- Keeps the structure and visibility of an upfront plan while gaining flexibility.
- Revising only the remaining steps costs less than a full replan from scratch.

### 8.2 Limitations

- More complex to build and test than pure Plan and Execute or pure ReAct.
- Each revision is another model call and can drift away from the original goal if the replanner is not given it.
- Needs a revision cap and a give up path or it can loop when no plan can work.

### 8.3 Alternatives to consider

For a task with a stable and predictable structure plain Plan and Execute from earlier in this module is simpler and enough. For a short task with no need for an upfront plan ReAct is lighter.

---

## 9. Best Practices

- After each step check whether the result invalidates the remaining plan and not just whether the step succeeded.
- Give the replanner the goal and the completed steps and the exact error.
- Revise only the remaining steps and never repeat completed side effects such as payments or bookings.
- Cap revisions and route to a clear give up state when the cap is hit.

---

## 10. Real Company Usage

Adapting a plan during execution is part of well known public agent designs. The LangGraph plan-and-execute tutorial replans after every step. Coding agents such as Claude Code keep a visible to-do list that they update as tests and files reveal new work.

Teams choose between static and dynamic planning based on how unpredictable execution is. Booking and procurement and logistics tasks change often and need revision. Report generation from fixed data usually does not.

Dynamic planning brings together ideas from across this course. These are planning from Module 16 and loops and caps from Module 4 and refinement from Module 12. Together they give a resilient but still controlled agent.

---

## 11. Hands-on Project

Here is a dynamic planning graph with a budget. The first plan includes a billboard that the simulated executor rejects as over budget. The replanner then rewrites all remaining steps to fit the money left. Every revision and its trigger are logged.

```python
from typing import TypedDict
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
MAX_REVISIONS = 2
BUDGET_RUPEES = 100_000


class Plan(BaseModel):
    steps: list[str] = Field(description="Remaining steps in order. Each step names one action and its cost in rupees.")


class State(TypedDict):
    goal: str
    plan: list
    step_index: int
    spent: int
    results: list
    revisions: int
    revision_log: list
    last_error: str


def fake_execute(step: str, spent: int) -> int:
    lowered = step.lower()
    cost = 150_000 if "billboard" in lowered else 20_000
    if spent + cost > BUDGET_RUPEES:
        raise RuntimeError(f"needs Rs {cost:,} but only Rs {BUDGET_RUPEES - spent:,} is left")
    return cost


def create_plan(state: State) -> dict:
    plan = model.with_structured_output(Plan).invoke(
        f"Create a 4 step plan for: {state['goal']}. Include one billboard advertising step."
    )
    return {"plan": plan.steps}


def execute_step(state: State) -> dict:
    step = state["plan"][state["step_index"]]
    try:
        cost = fake_execute(step, state["spent"])
    except RuntimeError as error:
        return {"results": state["results"] + [f"FAILED: {step} ({error})"], "last_error": str(error)}
    return {
        "results": state["results"] + [f"Done: {step} (Rs {cost:,})"],
        "spent": state["spent"] + cost,
        "step_index": state["step_index"] + 1,
        "last_error": "",
    }


def route(state: State) -> str:
    if state["last_error"]:
        return "revise" if state["revisions"] < MAX_REVISIONS else "give_up"
    return "done" if state["step_index"] >= len(state["plan"]) else "continue"


def revise_plan(state: State) -> dict:
    done = state["plan"][:state["step_index"]]
    remaining = state["plan"][state["step_index"]:]
    prompt = (
        f"Goal: {state['goal']}\nCompleted steps (keep them, do not repeat): {done}\n"
        f"Remaining steps: {remaining}\nThe next step failed because it {state['last_error']}.\n"
        f"Budget left: Rs {BUDGET_RUPEES - state['spent']:,}. Rewrite only the remaining steps so they fit."
    )
    new_remaining = model.with_structured_output(Plan).invoke(prompt).steps
    return {
        "plan": done + new_remaining,
        "revisions": state["revisions"] + 1,
        "revision_log": state["revision_log"] + [f"Revision {state['revisions'] + 1}: {state['last_error']}"],
    }


builder = StateGraph(State)
builder.add_node("create_plan", create_plan)
builder.add_node("execute_step", execute_step)
builder.add_node("revise_plan", revise_plan)
builder.add_edge(START, "create_plan")
builder.add_edge("create_plan", "execute_step")
builder.add_conditional_edges("execute_step", route, {"continue": "execute_step", "revise": "revise_plan", "done": END, "give_up": END})
builder.add_edge("revise_plan", "execute_step")

graph = builder.compile()
result = graph.invoke({
    "goal": "Run a launch campaign for a new UPI savings app in Indore",
    "plan": [], "step_index": 0, "spent": 0, "results": [], "revisions": 0, "revision_log": [], "last_error": "",
}, {"recursion_limit": 50})
print("Final plan:", result["plan"])
print("Revision log:", result["revision_log"])
for line in result["results"]:
    print(line)
print(f"Spent Rs {result['spent']:,} | Status: {'stopped' if result['last_error'] else 'completed'}")

```

Run this with an OPENAI_API_KEY set. The step wording varies but a typical run completes one cheap step and then fails on the billboard. One revision replaces the remaining steps with cheaper ones such as social media ads and the run ends with Status: completed. The revision log shows exactly why the plan changed. If the replanner keeps proposing steps that do not fit the run stops after two revisions with Status: stopped.

---

## 12. Production Tips & Debugging

- Treat a successful step that reveals new facts as a reason to check the plan too and not only failures.
- Cap the revision count and also set recursion_limit explicitly as a last safety net.
- Log every revision with its trigger so you can see how and why the plan changed in a real run.
- Make side effects idempotent or record them in state so a revised plan never books or pays twice.

> **Common mistake**
> 
> Treating every change as a reason for a full replan from scratch. That throws away completed progress and can repeat side effects like bookings. Revise only the remaining steps that the new information affects.

---

## 13. Summary

Dynamic planning revises the remaining steps of a plan mid-execution when new information invalidates it. It combines upfront structure with reactive adaptability and stays within a revision cap.

- It keeps completed steps and revises only what is left.
- Cap revisions and give the run a clear give up status.
- This completes the Planning module. The next module RAG Integration connects a graph to external knowledge sources for grounded answers.

