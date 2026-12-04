# Planner + Executor

*AI Engineer › LangGraph › Advanced Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/planner-executor

The previous three topics built resilience patterns: reflection and self-healing and retry. Planner + Executor moves to getting long tasks done. It combines Module 17's Plan and Execute pattern with Module 16's worker agent structure into one complete agent. A planner breaks a task into ordered steps and an executor carries them out one at a time and a replanner adjusts the remaining steps when results change the picture.

Many capable agents follow this shape. One model call decides what needs to happen. Cheaper calls or tools do each step. The plan lives in state so progress is visible and the agent can pick up where it left off. Splitting thinking from doing also lets you use a stronger model for planning and a cheaper one for execution.

![Planner + Executor one planner several executor steps a complete multi-step capstone agent](../images/planner-executor/1786095620366-324025947.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team asked a single LLM call to research this company and draft a summary report. The answers mixed up facts and often skipped the financials. They rebuilt it as a Planner + Executor. The planner produced steps such as fetch the last annual report and pull revenue and profit and search recent news and write the summary. The executor ran each step with the right tool and stored the result in state. The final report was built from those stored results so every number could be traced to a step. Reviewers rejected far fewer reports.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A long task done in one call has no checkpoints. If one part goes wrong the whole answer is wrong and you cannot tell which part failed. The model also has to hold every sub task in mind at once which is exactly where long prompts lose detail.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A Planner + Executor makes the steps explicit. Each step is small enough to do well. Each result is stored and visible in traces. When a step reveals something unexpected the replanner changes the rest of the plan instead of carrying on blindly.

---

## 2. Core Concepts

### 2.1 The planner exactly Module 17

A planning node asks a strong model to break the task into a short ordered list of concrete steps. Use Module 19 structured output so the plan is a validated list and not free text. Good steps are specific enough that someone could do each one without seeing the others such as fetch the FY26 annual report and not do research.

### 2.2 The executor exactly Module 16

The executor takes the next step and carries it out. It can be a single model call or a tool call from Module 9 or a full worker agent from Module 16 with its own tools. It receives the overall task and the results so far so it has context but it is only asked to do one step.

### 2.3 Tracking progress through state

Module 2's state holds the remaining plan and a list of completed steps with their results. Use a reducer such as operator.add for the completed list so each executor run appends one entry. With this state Module 21's traces show exactly which step a long task is on. With a Module 11 checkpointer a crashed run can resume from the last completed step.

### 2.4 Replanning when a step reveals new information

After each step a replanner looks at the results and the remaining plan. It can finish early with a final answer or keep the plan or change it. This is Module 17's Dynamic Planning. It costs one extra call per step so some teams replan only when a step fails or returns something unexpected.

### 2.5 Plan and execute versus ReAct

A ReAct agent from Module 17 decides one action at a time and calls the model before every step. A Planner + Executor decides most actions up front. That makes the plan visible and checkable before any tool runs and lets you approve it with a Module 12 interrupt. ReAct adapts more naturally to surprises. Plan and execute with a replanner sits between the two.

| Pattern | Model calls | Best for |
|---|---|---|
| ReAct | One per action with the full history | Short tasks where each result decides the next action |
| Plan then execute | One plan plus cheap executor calls | Tasks whose steps are known up front |
| Plan then execute with replanning | Plan plus one replan per step | Long tasks where some steps can fail or surprise |

| Role | Sourced from | Typical model |
|---|---|---|
| Breaking the task into ordered steps | Module 17 Plan and Execute | Strong model with structured output |
| Carrying out each step | Module 16 Worker Agents and Module 9 tools | Cheaper model or a tool |
| Adjusting the remaining steps | Module 17 Dynamic Planning | Strong model with structured output |
| Tracking progress | Module 2 state with a reducer | No model |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow a complete Planner + Executor**
> 
> - The planner turns the task into a validated list of concrete steps.
> - The executor takes the first remaining step and does it with the results so far as context.
> - The result is appended to past_steps and the step is removed from the plan.
> - The replanner checks the results and either finishes or keeps or changes the remaining steps.
> - The loop ends when the plan is empty or a final answer is set or a step limit is reached.

![A planner producing an ordered step list an executor running each step and collecting the results](../images/planner-executor/1786095622607-494163619.png)

---

## 4. Architecture & System Design

### 4.1 A planning phase then an execution loop

The graph separates a one time planning node from an execution loop. Module 4's edges connect plan to execute and execute to replan. A conditional edge after replan either loops back to execute or ends. A step cap in the replanner plus a recursion_limit in the invoke config stop a plan that keeps growing. The default recursion limit differs between LangGraph versions and recent versions set it very high so set your own.

---

## 5. Examples

### 5.1 A simple example

A three step plan run by a fake planner and executor so it works without an API key. The executor reads the next step from the plan and appends its result to past_steps.

```python
from operator import add
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END

def fake_planner(task: str) -> list[str]:
    return ["List three candidate dates", "Check the team calendar for each date", "Pick the date with most people free"]

def fake_executor(step: str, past: list[str]) -> str:
    results = {
        "List three candidate dates": "12 Dec, 19 Dec, 9 Jan",
        "Check the team calendar for each date": "12 Dec: 6 free, 19 Dec: 9 free, 9 Jan: 7 free",
        "Pick the date with most people free": "19 Dec",
    }
    return results[step]

class State(TypedDict, total=False):
    task: str
    plan: list[str]
    past_steps: Annotated[list[tuple[str, str]], add]

def plan_node(state: State) -> dict:
    return {"plan": fake_planner(state["task"])}

def execute_node(state: State) -> dict:
    step = state["plan"][len(state.get("past_steps", []))]
    return {"past_steps": [(step, fake_executor(step, state.get("past_steps", [])))]}

def route(state: State) -> str:
    return "execute" if len(state.get("past_steps", [])) < len(state["plan"]) else "done"

builder = StateGraph(State)
builder.add_node("plan", plan_node)
builder.add_node("execute", execute_node)
builder.add_edge(START, "plan")
builder.add_edge("plan", "execute")
builder.add_conditional_edges("execute", route, {"execute": "execute", "done": END})
graph = builder.compile()

result = graph.invoke({"task": "Choose a date for the team offsite"})
for number, (step, outcome) in enumerate(result["past_steps"], start=1):
    print(f"{number}. {step} -> {outcome}")
```

Output:

```text
1. List three candidate dates -> 12 Dec, 19 Dec, 9 Jan
2. Check the team calendar for each date -> 12 Dec: 6 free, 19 Dec: 9 free, 9 Jan: 7 free
3. Pick the date with most people free -> 19 Dec
```

### 5.2 A slightly bigger example

Plans are more reliable when each step names a tool and its input instead of being a free text sentence. Validating the plan with Pydantic catches a missing field before anything runs and checking the tool names catches a planner that invents a tool.

```python
from pydantic import BaseModel, ValidationError

class Step(BaseModel):
    tool: str
    input: str

class Plan(BaseModel):
    steps: list[Step]

TOOLS = {
    "search_news": lambda q: f"3 articles about {q}",
    "get_financials": lambda q: f"{q}: revenue up 12 percent",
    "write_summary": lambda q: f"summary of {q}",
}

raw_plan = {
    "steps": [
        {"tool": "get_financials", "input": "Acme Foods FY26"},
        {"tool": "search_news", "input": "Acme Foods new launches"},
        {"tool": "write_summary", "input": "financials and news"},
    ]
}
plan = Plan.model_validate(raw_plan)
unknown = [s.tool for s in plan.steps if s.tool not in TOOLS]
print("unknown tools:", unknown)
for step in plan.steps:
    print(f"{step.tool}({step.input!r}) -> {TOOLS[step.tool](step.input)}")

try:
    Plan.model_validate({"steps": [{"tool": "search_news"}]})
except ValidationError as e:
    print("rejected plan:", e.errors()[0]["loc"], e.errors()[0]["msg"])
```

Output:

```text
unknown tools: []
get_financials('Acme Foods FY26') -> Acme Foods FY26: revenue up 12 percent
search_news('Acme Foods new launches') -> 3 articles about Acme Foods new launches
write_summary('financials and news') -> summary of financials and news
rejected plan: ('steps', 0, 'input') Field required
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A due diligence product used a Planner + Executor for requests such as research this company's financials and competitors and recent news. The planner produced separate steps for filings and competitors and news. Executors ran each step with search and retrieval tools and a final step wrote the report from the stored results. Because each step's output was kept the analysts could check any claim against the step that produced it.

---

## 6. Code Implementation

A complete planner and executor and replanner graph with real models. The planner and replanner use a stronger model with structured output and the executor uses a cheaper model. It needs an OpenAI API key to run.

```python
from operator import add
from typing import Annotated, TypedDict
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

class Plan(BaseModel):
    steps: list[str] = Field(description="Concrete ordered steps. Each step must be doable on its own.")

class Replan(BaseModel):
    final_answer: str | None = Field(default=None, description="Set only when the task is complete")
    remaining_steps: list[str] = Field(default_factory=list, description="Updated steps still to do")

planner = ChatOpenAI(model="gpt-4o", temperature=0).with_structured_output(Plan)
replanner = ChatOpenAI(model="gpt-4o", temperature=0).with_structured_output(Replan)
executor = ChatOpenAI(model="gpt-4o-mini", temperature=0)

class State(TypedDict, total=False):
    task: str
    plan: list[str]
    past_steps: Annotated[list[tuple[str, str]], add]
    final_answer: str

def history(state: State) -> str:
    return "\n".join(f"- {step}: {result}" for step, result in state.get("past_steps", []))

def plan_node(state: State) -> dict:
    plan = planner.invoke(f"Break this task into at most 5 concrete ordered steps:\n{state['task']}")
    return {"plan": plan.steps}

def execute_node(state: State) -> dict:
    step = state["plan"][0]
    result = executor.invoke(
        f"Overall task: {state['task']}\nDone so far:\n{history(state)}\nDo only this step and report the result: {step}"
    ).content
    return {"past_steps": [(step, result)], "plan": state["plan"][1:]}

def replan_node(state: State) -> dict:
    decision = replanner.invoke(
        f"Task: {state['task']}\nCompleted steps:\n{history(state)}\nRemaining plan: {state['plan']}\n"
        "If the task is done give the final answer. Otherwise return the remaining steps and change them if the results require it."
    )
    if decision.final_answer:
        return {"final_answer": decision.final_answer}
    return {"plan": decision.remaining_steps}

def route(state: State) -> str:
    return "done" if state.get("final_answer") or not state.get("plan") else "execute"

builder = StateGraph(State)
builder.add_node("plan", plan_node)
builder.add_node("execute", execute_node)
builder.add_node("replan", replan_node)
builder.add_edge(START, "plan")
builder.add_edge("plan", "execute")
builder.add_edge("execute", "replan")
builder.add_conditional_edges("replan", route, {"execute": "execute", "done": END})
graph = builder.compile()
```

---

## 7. Libraries & Ecosystem

- with_structured_output from Module 19 for validated plans and replanning decisions.
- Annotated list fields with operator.add from Module 2 for appending step results.
- add_conditional_edges from Module 4 for the execution loop and recursion_limit in the invoke config as a hard stop.
- create_agent from LangChain 1.x or a Module 16 worker subgraph when a single step needs several tool calls.
- A Module 11 checkpointer so a long plan can resume after a crash.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Long tasks become a series of small steps that each get the model's full attention.
- Every intermediate result is stored so failures are easy to find in traces.
- Planning with a strong model and executing with a cheaper one can cut cost.
- Replanning lets the agent react to surprises such as a sold out venue or a missing document.

### 8.2 Limitations

- A poor plan propagates errors through every step that follows.
- Steps run one after another so a long plan is slow unless independent steps run in parallel.
- Replanning after every step adds one model call per step.
- A planner that keeps adding steps can loop for a long time without a step cap.

### 8.3 Alternatives to consider

For research tasks where several sources can be queried at the same time a fixed fan out is faster than a sequential plan. The next topic Research Pipeline builds that with Module 14's parallel execution and Module 18's citation generation.

---

## 9. Best Practices

- Ask for a short plan of concrete steps and validate it with structured output.
- Prefer steps that name a tool and its input and reject plans with unknown tools.
- Give the executor the overall task and the results so far but ask it to do only one step.
- Cap the number of steps and set recursion_limit explicitly.
- Replan when a step fails or returns something unexpected and not blindly after every step if cost matters.

---

## 10. Real Company Usage

The Plan-and-Solve prompting paper by Wang and others (2023) showed that asking a model to first devise a plan and then carry it out improved results on reasoning benchmarks over plain chain of thought.

ReWOO by Xu and others (2023) separated planning from tool execution so the large model is called only to plan and to write the final answer. It reported large token savings compared with ReAct. LangGraph's documentation includes plan and execute and ReWOO and LLMCompiler tutorials that build these designs as graphs.

Deep research features such as OpenAI's deep research and Google's Gemini Deep Research publicly describe a similar flow of planning followed by many search and reading steps and then a written report. Gemini Deep Research shows its research plan to the user to review before it starts.

---

## 11. Hands-on Project

Here is a runnable Planner + Executor with replanning. The task is to book an offsite venue. The first venue turns out to be fully booked so the replanner swaps in the next venue and drops the old booking step. Fake planner and executor and replanner functions stand in for models so the output is repeatable. A step cap and a recursion_limit protect the loop.

```python
from operator import add
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END

MAX_STEPS = 8
VENUES = ["Hilltop Resort", "Lake View Stay", "Green Valley Camp"]
BOOKED_OUT = {"Hilltop Resort"}

def fake_planner(task: str) -> list[str]:
    return [
        "search venues in Lonavala for 20 people",
        f"check availability: {VENUES[0]}",
        f"book: {VENUES[0]}",
        "send calendar invite to the team",
    ]

def fake_executor(step: str) -> str:
    action, _, target = step.partition(": ")
    if action == "check availability":
        return f"{target} fully booked" if target in BOOKED_OUT else f"{target} available"
    if action == "book":
        return f"{target} booked, confirmation LNV-{len(target) * 37}"
    if step.startswith("search venues"):
        return ", ".join(VENUES)
    return "invite sent to 20 people"

def fake_replanner(past_steps: list[tuple[str, str]], plan: list[str]) -> list[str]:
    step, result = past_steps[-1]
    if result.endswith("fully booked"):
        venue = step.partition(": ")[2]
        next_venue = VENUES[VENUES.index(venue) + 1]
        rest = [s for s in plan if not s.startswith("book:")]
        return [f"check availability: {next_venue}", f"book: {next_venue}"] + rest
    return plan

class State(TypedDict, total=False):
    task: str
    plan: list[str]
    past_steps: Annotated[list[tuple[str, str]], add]
    status: str

def plan_node(state: State) -> dict:
    plan = fake_planner(state["task"])
    print("PLAN:", plan)
    return {"plan": plan}

def execute_node(state: State) -> dict:
    step, rest = state["plan"][0], state["plan"][1:]
    result = fake_executor(step)
    print(f"  do  {step} -> {result}")
    return {"past_steps": [(step, result)], "plan": rest}

def replan_node(state: State) -> dict:
    new_plan = fake_replanner(state["past_steps"], state["plan"])
    if new_plan != state["plan"]:
        print("REPLAN:", new_plan)
    if not new_plan:
        return {"plan": [], "status": "done"}
    if len(state["past_steps"]) >= MAX_STEPS:
        return {"plan": new_plan, "status": "step limit reached"}
    return {"plan": new_plan}

def route(state: State) -> str:
    return "done" if state.get("status") else "execute"

builder = StateGraph(State)
builder.add_node("plan", plan_node)
builder.add_node("execute", execute_node)
builder.add_node("replan", replan_node)
builder.add_edge(START, "plan")
builder.add_edge("plan", "execute")
builder.add_edge("execute", "replan")
builder.add_conditional_edges("replan", route, {"execute": "execute", "done": END})
graph = builder.compile()

result = graph.invoke({"task": "Book a venue in Lonavala for a 20 person offsite on 19 Dec"}, {"recursion_limit": 50})
print(f"STATUS: {result['status']} after {len(result['past_steps'])} steps")
```

Output:

```text
PLAN: ['search venues in Lonavala for 20 people', 'check availability: Hilltop Resort', 'book: Hilltop Resort', 'send calendar invite to the team']
  do  search venues in Lonavala for 20 people -> Hilltop Resort, Lake View Stay, Green Valley Camp
  do  check availability: Hilltop Resort -> Hilltop Resort fully booked
REPLAN: ['check availability: Lake View Stay', 'book: Lake View Stay', 'send calendar invite to the team']
  do  check availability: Lake View Stay -> Lake View Stay available
  do  book: Lake View Stay -> Lake View Stay booked, confirmation LNV-518
  do  send calendar invite to the team -> invite sent to 20 people
STATUS: done after 5 steps
```

The executor runs each step in order. When the availability check fails the replanner rewrites the remaining plan to try the next venue and keeps the invite step. The booking then succeeds and the run ends after five steps. Replace the three fake functions with the model calls from section 6 to run it for real.

---

## 12. Production Tips & Debugging

- Log the plan and every replan so you can see why the agent did what it did.
- Show the current step in progress updates from Module 13 so users know long tasks are moving.
- Store results in state and not only in messages so the final step can cite them.
- Watch the average number of steps in Module 21's metrics. A rising number often means the planner prompt has drifted.
- Test the planner alone with a set of tasks and check that plans are short and concrete before testing the full loop.

> **Common mistake**
> 
> Letting the planner produce vague steps such as do research or analyse things. The executor then has too little direction and each step does a bit of everything. Ask for steps that name the action and the input and reject plans that do not.

---

## 13. Summary

A Planner + Executor breaks a complex task into a validated plan with Module 17's pattern. It carries out each step through an executor shaped like Module 16's workers and stores every result in state. A replanner adjusts the remaining steps when results require it.

- Module 2's state with a reducer tracks progress and Module 4's conditional edges drive the loop.
- Concrete validated steps and a step cap make the pattern reliable.
- Use a strong model to plan and a cheaper one to execute when cost matters.
- The next topic Research Pipeline specialises this idea for research with parallel sources and cited answers.

