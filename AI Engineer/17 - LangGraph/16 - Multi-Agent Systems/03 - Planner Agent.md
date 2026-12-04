# Planner Agent

*AI Engineer › LangGraph › Multi-Agent Systems* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/planner-agent

Worker Agents covered specialists that do the work. A planner agent has a different specialty. Its whole job is to break a complex task into a clear ordered plan before any work starts.

This separates planning from doing. Supervisor Agent separated deciding from doing one step at a time. A planner decides the whole sequence up front. That helps with tasks that need several steps in a sensible order before delegation even makes sense.

![A complex task a planner agent a structured list of steps](../images/planner-agent/1786088613033-314212316.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A research assistant was asked to prepare a competitive analysis of three companies. That request is too vague for any single worker. A planner agent first turned it into concrete steps. Research each company. Compare them on chosen metrics. Write a summary. Each step named the worker that should do it. The graph then ran the steps in order.

### 1.2 The business problem

> 💡 **The business problem**
> 
> If a complex task goes straight to a worker the worker has to plan and execute at the same time. It often skips steps or does them in the wrong order or stops early. A supervisor that picks one step at a time can also wander because it never sees the whole job laid out.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A planner breaks a complex task into an ordered list of concrete steps before execution begins. The rest of the system then has a plan it can follow and log and check.

---

## 2. Core Concepts

### 2.1 Planning as its own distinct specialty

A planner agent only decomposes. It breaks a request into concrete ordered steps and does not execute any of them. This is the same scope discipline that Worker Agents set for staying in one specialty. Say it in the planner's prompt.

### 2.2 Producing a structured plan

A planner's output should be structured. Each step should be clear enough for one worker to finish. In a multi-agent system each step can also name the worker that should run it. Asking the model for a JSON array in plain text breaks easily because models often wrap it in code fences or add a sentence. Use with_structured_output with a Pydantic Plan model instead. Module 8's Structured Prompts topic covered the prompting side. Module 19 covers structured output fully.

### 2.3 Plan-then-execute as a pattern

The overall shape is plan then execute. A planner node produces the plan. Then a loop from Module 4's Loop Edge topic works through each step. A router reads the current step and sends it to the named worker. When no steps are left the router sends the run to END.

### 2.4 Plans can be revised

Real tasks change while they run. A step may show that the plan was wrong. A more advanced system adds a replan node that looks at the results so far and rewrites the remaining steps. A human can also review the plan before it runs using Module 12's interrupt. Module 17 covers Plan and Execute and Dynamic Planning in depth.

| Specialty | Focus |
|---|---|
| Worker agent | Executing one well defined task |
| Supervisor agent | Picking who acts next one step at a time |
| Planner agent | Breaking a complex task into ordered steps before execution |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using a planner agent**
> 
> - The planner receives a complex request.
> - It returns a structured plan where each step has a description and a worker.
> - A router sends the current step to the named worker.
> - The worker records its result and moves the step counter forward.
> - The router sends the next step out or ends the run when the plan is finished.

![Planning first then delegating each step to a worker](../images/planner-agent/1786088615073-151587680.png)

---

## 4. Architecture & System Design

### 4.1 Planning as a genuine upfront investment

A clear plan before execution pays off for complex tasks. It is like planning before coding a big feature. The plan also becomes a record you can log and review. If a run goes wrong you can tell whether the plan was bad or a worker failed a good step.

### 4.2 Planner plus supervisor or planner alone

There are two common ways to use a plan. In the first the plan fixes the route. Each step names a worker and a simple router follows it. This is cheap because there is no model call between steps. In the second a supervisor receives the plan as context and still decides each hop. This is more flexible when results may change what comes next but it costs one model call per step. Start with the fixed route and add a supervisor or a replan step when you see plans going stale.

### 4.3 Keep the plan in state

Store the plan as plain data in state. Store each step as a dict and not as a Pydantic object so the checkpointer can save it easily. Keep a current_step counter next to it. Then the run can pause and resume in the middle of a plan and get_state shows exactly which step is next.

---

## 5. Examples

### 5.1 A simple example

A planner that turns a vague request into three to five steps with a worker name on each. Section 6 shows the code.

### 5.2 A slightly bigger example

A full plan then execute graph. A planner node makes the plan and a router sends each step to its named worker until the plan is done. Section 11 builds this.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An event planning assistant gets the request organise a product launch. A planner turns it into venue research and catering and invitations and a budget check. Each step goes to a matching worker. A human reviews the plan before any worker runs because a wrong plan would waste time and money.

---

## 6. Code Implementation

A planner that returns a structured plan. Each step has a description and the worker that should do it. The Literal type limits the worker field to the three workers that exist. You need an OPENAI_API_KEY to run it.

```python
from typing import Literal
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI

class Step(BaseModel):
    description: str = Field(description="One concrete action a single worker can finish")
    worker: Literal["research_worker", "analysis_worker", "writing_worker"]

class Plan(BaseModel):
    steps: list[Step] = Field(description="3 to 5 steps in the order they must run")

model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
planner = model.with_structured_output(Plan)

PLANNER_PROMPT = """You are a planner. Do not do any of the work yourself.
Break the task into 3 to 5 ordered steps. Give each step to exactly one worker:
research_worker gathers facts, analysis_worker compares and calculates, writing_worker writes the final text.

Task: {task}"""

def plan_task(task: str) -> Plan:
    return planner.invoke(PLANNER_PROMPT.format(task=task))

plan = plan_task("Prepare a competitive analysis comparing three Indian coffee chains")
for i, step in enumerate(plan.steps, 1):
    print(f"{i}. [{step.worker}] {step.description}")

```

A typical run prints something like this. The steps will differ from run to run.

```python
1. [research_worker] Collect store count, price range and menu for each of the three chains
2. [analysis_worker] Compare the chains on price, reach and menu in one table
3. [writing_worker] Write a one page summary with a recommendation
```

Because the plan is a Pydantic object there is no JSON parsing and no fallback for broken output. A step can never name a worker that does not exist.

---

## 7. Libraries & Ecosystem

- with_structured_output with a Pydantic Plan model to get a reliable list of steps.
- Module 8's Structured Prompts topic for writing clear planning instructions.
- Module 4's Loop Edge and Module 5's routing to walk through the plan step by step.
- Module 12's interrupt to let a human approve or edit a plan before it runs.
- Module 17 Planning which covers Plan and Execute and Task Decomposition and Dynamic Planning in depth.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Turns a vague request into concrete steps before any work begins.
- Gives the system an ordered structure to follow so fewer steps are missed.
- The plan is easy to log and review and approve.
- Following a fixed plan needs no model call between steps.

### 8.2 Limitations

- A badly decomposed plan sends every later step in the wrong direction however well it is formatted.
- Planning adds one model call of latency and cost before anything useful happens.
- A fixed plan can go stale when an early step reveals something new. You then need a replan step.

### 8.3 Alternatives to consider

For a simple single step request planning is just overhead. Send it straight to a worker or let a supervisor route it. Module 17 Planning later in this course covers planning patterns in much more depth.

---

## 9. Best Practices

- Use a planner only for complex multi-step requests.
- Make each step concrete enough for one worker to finish and name that worker.
- Use structured output for the plan instead of parsing free text.
- Handle an empty plan so the graph ends cleanly instead of crashing.
- Add a replan step or human review when early results might change later steps.

---

## 10. Real Company Usage

LangChain's LangGraph tutorials include a plan and execute agent. A planner writes the steps and an executor runs them one by one and a replanner updates the plan after each step. It was inspired by the Plan-and-Solve paper and the BabyAGI project.

Coding agents use the same idea. Claude Code and other coding assistants often write a to do list first and then work through it item by item. The list keeps a long task on track and shows the user what is coming.

Teams that run planners in production log every plan. When a run fails they check the plan first. Most failures trace back to a step that was too vague or in the wrong order.

---

## 11. Hands-on Project

Here is a working plan then execute graph. The planner assigns each step to a worker. The next_step router reads the current step and sends it to that worker. Worker nodes are stubs so you can see the flow clearly. You need an OPENAI_API_KEY to run it.

```python
import operator
from typing import Annotated, Literal, TypedDict
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

WORKERS = ["research_worker", "analysis_worker", "writing_worker"]

class Step(BaseModel):
    description: str = Field(description="One concrete action a single worker can finish")
    worker: Literal["research_worker", "analysis_worker", "writing_worker"]

class Plan(BaseModel):
    steps: list[Step] = Field(description="2 to 5 steps in the order they must run")

model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
planner = model.with_structured_output(Plan)

class State(TypedDict):
    task: str
    plan: list[dict]
    current_step: int
    results: Annotated[list[str], operator.add]

def create_plan(state: State) -> dict:
    plan = planner.invoke(
        "You are a planner. Do not do the work yourself. Break the task into ordered steps and "
        "give each step to research_worker, analysis_worker or writing_worker.\n"
        f"Task: {state['task']}"
    )
    return {"plan": [step.model_dump() for step in plan.steps], "current_step": 0}

def make_worker(name: str):
    def worker(state: State) -> dict:
        step = state["plan"][state["current_step"]]
        return {
            "results": [f"{name} did: {step['description']}"],
            "current_step": state["current_step"] + 1,
        }
    return worker

def next_step(state: State) -> str:
    if state["current_step"] >= len(state["plan"]):
        return "done"
    return state["plan"][state["current_step"]]["worker"]

builder = StateGraph(State)
builder.add_node("create_plan", create_plan)
for name in WORKERS:
    builder.add_node(name, make_worker(name))
    builder.add_conditional_edges(name, next_step, {**{w: w for w in WORKERS}, "done": END})
builder.add_edge(START, "create_plan")
builder.add_conditional_edges("create_plan", next_step, {**{w: w for w in WORKERS}, "done": END})
graph = builder.compile()

result = graph.invoke({"task": "Plan a one day team offsite in Bengaluru for 12 people", "plan": [], "current_step": 0, "results": []})
for line in result["results"]:
    print(line)

```

A typical run prints something like this. The steps depend on the plan the model writes.

```python
research_worker did: Shortlist three venues near Bengaluru that fit 12 people
analysis_worker did: Compare the venues on cost per head and travel time
writing_worker did: Write the agenda and the invite email
```

Each step went to the worker named in the plan in order. After the last step next_step returned done and the run ended. If the planner returns an empty plan the router ends the run straight away instead of crashing on a missing index. Try replacing one stub with a real worker from the previous lesson.

---

## 12. Production Tips & Debugging

- Use a planner only for complex multi-step tasks.
- Log every plan so you can check whether the decomposition was sensible.
- Guard the step index so an empty or finished plan always ends the run.
- Add a replan node or an interrupt for review when early steps might change later ones.

> **Common mistake**
> 
> Running a planner on every request including simple ones. A one step question then pays for an extra model call and gets slower for no benefit.

---

## 13. Summary

A planner agent breaks a complex task into an ordered plan before any execution begins. That is a different specialty from a worker doing the steps.

- Return the plan as structured output with a worker named on each step.
- Walk the plan with a router and a step counter and end cleanly when it is done.
- Use a planner only for complex tasks and add replanning when results may change the plan.
- The next topic Research Agent covers a common worker specialty focused on gathering information.

