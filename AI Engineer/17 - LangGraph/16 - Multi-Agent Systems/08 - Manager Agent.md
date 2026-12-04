# Manager Agent

*AI Engineer › LangGraph › Multi-Agent Systems* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/manager-agent

Critic Agent improved one piece of work. A manager agent works at a higher level. It owns a larger goal that needs many steps and many workers. It keeps track of what is done and what remains and decides when the whole goal is complete.

Compare it with the Supervisor Agent from the start of this module. A supervisor looks at one request and picks the right worker. A manager keeps coming back after every piece of work. It checks progress against the full goal and either delegates the next item or declares the job finished. In this lesson you will build that check in and delegate loop in LangGraph with progress stored in state and two safety limits.

![A manager agent tracking overall progress deciding when the whole task is genuinely done](../images/manager-agent/1786088977676-964079508.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A content team had a planner and several writer workers and a reviewer. Each article was handled well but nothing tracked the overall goal of producing the full month's content calendar. Runs ended after one article was finished and nobody noticed that nine were still missing. Adding a manager that compared finished work against the full list fixed this. The run now ended only when every article had passed review.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A long effort with several specialists needs someone who owns the whole goal. Without that each worker reports success on its own small task and the system has no idea whether the bigger job is finished or half done.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A manager agent keeps a progress record in state and checks it after each step. It knows what is done and what remains and it is the only node allowed to say the whole job is complete.

---

## 2. Core Concepts

### 2.1 Tracking progress against a larger goal

Progress lives in graph state. It can be a list of finished task names or a status dictionary with one entry per item such as not started or drafted or reviewed or finalized. Module 2's state design topics apply here. Choose fields that make the question "what is left?" easy to answer with a single line of code.

### 2.2 Deciding what still needs doing

At every check in the manager compares the goal with the progress record. It picks the next item and the right worker for it. The planner from Module 16's Planner Agent topic splits a goal once at the start. The manager repeats this judgement after every step so it can react when a worker fails or new work appears.

### 2.3 Recognizing genuine completion

Only the manager decides that the whole effort is done. In simple cases this is a rule such as every item is finalized. In open ended cases an LLM manager reads the goal and the progress and answers whether anything is still missing. Either way the decision is made in one place which makes it easy to test and log.

### 2.4 Manager versus supervisor

A supervisor makes one routing decision per request and the graph ends after the worker replies. A manager loops. Each worker returns control to the manager which checks progress and either delegates again or ends the run. Many real systems use both. The manager decides what to do next and a supervisor style router picks which worker does it.

| Role | Scope | Ends when |
|---|---|---|
| Supervisor agent | One routing decision per request | The chosen worker replies |
| Planner agent | Splits a goal into steps once | The plan is written |
| Manager agent | Ongoing oversight of a multi step effort | Every item in the goal is complete or a limit is hit |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a manager agent**
> 
> - Store the goal and a progress record in state.
> - At each check in the manager lists what remains.
> - It sends the next item to the right worker. Every worker edge leads back to the manager.
> - The loop ends when nothing remains or a check in limit is reached.

![A supervisor routing one request versus a manager overseeing a multi-step effort toward a bigger goal](../images/manager-agent/1786088986714-127669549.png)

---

## 4. Architecture & System Design

### 4.1 Persistent oversight not a single decision

The manager is the hub of a hub and spoke graph. Every worker edge returns to it. This makes long runs easy to follow because every decision happens in one node. It also means a long effort makes many graph steps. LangGraph stops any run that goes past its recursion_limit with a GraphRecursionError. The default limit differs between LangGraph versions so set recursion_limit in the invoke config to a value that fits your largest job. Also keep your own check in counter in state so the manager can stop cleanly and report what is still unfinished instead of crashing.

| Safety limit | Where it lives | What happens when hit |
|---|---|---|
| Check in counter in state | Your manager node and router | Clean stop with a partial result you can report |
| recursion_limit | The invoke config | GraphRecursionError is raised and the run fails |

---

## 5. Examples

### 5.1 A simple example

A manager that routes each task to a different worker by type. Every worker returns to the manager which prints its progress check.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

WORKERS = {"research": "research_worker", "write": "writing_worker"}

class State(TypedDict):
    tasks: list
    done: list
    next_task: dict

def manager(state: State) -> dict:
    remaining = [t for t in state["tasks"] if t["name"] not in state["done"]]
    print(f"Manager: {len(state['done'])} done, {len(remaining)} remaining")
    return {"next_task": remaining[0] if remaining else {}}

def route(state: State) -> str:
    if not state["next_task"]:
        return "finish"
    return WORKERS[state["next_task"]["kind"]]

def research_worker(state: State) -> dict:
    print("  research_worker ->", state["next_task"]["name"])
    return {"done": state["done"] + [state["next_task"]["name"]]}

def writing_worker(state: State) -> dict:
    print("  writing_worker ->", state["next_task"]["name"])
    return {"done": state["done"] + [state["next_task"]["name"]]}

builder = StateGraph(State)
builder.add_node("manager", manager)
builder.add_node("research_worker", research_worker)
builder.add_node("writing_worker", writing_worker)
builder.add_edge(START, "manager")
builder.add_conditional_edges("manager", route, {
    "research_worker": "research_worker",
    "writing_worker": "writing_worker",
    "finish": END,
})
builder.add_edge("research_worker", "manager")
builder.add_edge("writing_worker", "manager")
graph = builder.compile()

tasks = [
    {"name": "collect UPI market data", "kind": "research"},
    {"name": "draft the summary", "kind": "write"},
    {"name": "draft the FAQ", "kind": "write"},
]
result = graph.invoke({"tasks": tasks, "done": [], "next_task": {}})
print("Finished:", result["done"])
```

Output:

```text
Manager: 0 done, 3 remaining
  research_worker -> collect UPI market data
Manager: 1 done, 2 remaining
  writing_worker -> draft the summary
Manager: 2 done, 1 remaining
  writing_worker -> draft the FAQ
Manager: 3 done, 0 remaining
Finished: ['collect UPI market data', 'draft the summary', 'draft the FAQ']
```

### 5.2 A slightly bigger example

Ten articles each need three stages so the run needs 30 worker steps plus 31 manager check ins. This example shows both safety limits in action.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.errors import GraphRecursionError

class State(TypedDict):
    articles: list
    status: dict
    current: str
    checkins: int
    max_checkins: int

STAGES = {"not started": "drafted", "drafted": "reviewed", "reviewed": "finalized"}

def manager(state: State) -> dict:
    unfinished = [a for a in state["articles"] if state["status"].get(a) != "finalized"]
    return {"current": unfinished[0] if unfinished else "", "checkins": state["checkins"] + 1}

def route(state: State) -> str:
    if not state["current"]:
        return "complete"
    if state["checkins"] >= state["max_checkins"]:
        return "give_up"
    return "work"

def worker(state: State) -> dict:
    status = dict(state["status"])
    status[state["current"]] = STAGES[status.get(state["current"], "not started")]
    return {"status": status}

builder = StateGraph(State)
builder.add_node("manager", manager)
builder.add_node("worker", worker)
builder.add_edge(START, "manager")
builder.add_conditional_edges("manager", route, {"work": "worker", "complete": END, "give_up": END})
builder.add_edge("worker", "manager")
graph = builder.compile()

articles = [f"Article {i}" for i in range(1, 11)]

def run(max_checkins: int, recursion_limit: int) -> None:
    start = {"articles": articles, "status": {}, "current": "", "checkins": 0, "max_checkins": max_checkins}
    try:
        result = graph.invoke(start, {"recursion_limit": recursion_limit})
    except GraphRecursionError:
        print(f"recursion_limit={recursion_limit}: GraphRecursionError before the work finished")
        return
    finalized = sum(1 for s in result["status"].values() if s == "finalized")
    print(f"max_checkins={max_checkins}: finalized {finalized} of 10 after {result['checkins']} check-ins")

run(max_checkins=40, recursion_limit=20)
run(max_checkins=40, recursion_limit=100)
run(max_checkins=10, recursion_limit=100)
```

Output:

```text
recursion_limit=20: GraphRecursionError before the work finished
max_checkins=40: finalized 10 of 10 after 31 check-ins
max_checkins=10: finalized 3 of 10 after 10 check-ins
```

A recursion_limit of 20 is far too small for 61 steps so LangGraph raised an error. With room to finish the manager completed all ten articles after 31 check ins. With max_checkins set to 10 the manager stopped cleanly with 3 of 10 finished which is a result you can report or resume later.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A ten article content campaign is a good fit. The manager tracks each article through drafted and reviewed and finalized. It delegates the next stage to a writer or reviewer worker and only signals completion when every article has passed the full pipeline. If a review fails the article simply goes back to drafted and the manager picks it up again on a later check in.

---

## 6. Code Implementation

A manager agent with a task list. The manager node finds the first unfinished task and the worker marks it done. The workers here are plain functions so you can run it without an API key. In a real system each worker would call a model or a tool.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    tasks: list
    completed: list
    current_task: str

def manager_check(state: State) -> dict:
    remaining = [t for t in state["tasks"] if t not in state["completed"]]
    if remaining:
        return {"current_task": remaining[0]}
    return {"current_task": ""}

def route_manager(state: State) -> str:
    return "delegate" if state["current_task"] else "done"

def worker(state: State) -> dict:
    return {"completed": state["completed"] + [state["current_task"]]}

builder = StateGraph(State)
builder.add_node("manager_check", manager_check)
builder.add_node("worker", worker)
builder.add_edge(START, "manager_check")
builder.add_conditional_edges("manager_check", route_manager, {"delegate": "worker", "done": END})
builder.add_edge("worker", "manager_check")

graph = builder.compile()
result = graph.invoke({"tasks": ["draft intro", "draft body", "draft conclusion"], "completed": [], "current_task": ""})
print("All tasks completed:", result["completed"])
```

Output:

```text
All tasks completed: ['draft intro', 'draft body', 'draft conclusion']
```

---

## 7. Libraries & Ecosystem

- LangGraph state from Module 2 to hold the goal and progress record.
- Conditional edges and the Loop Edge pattern from Module 4 for the check in and delegate cycle.
- The Supervisor Agent pattern from earlier in this module for choosing which worker gets each item.
- The recursion_limit config key and GraphRecursionError from langgraph.errors as the framework level safety net.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Tracks progress on the whole goal and not just one task.
- Declares completion in one place which is easy to test and log.
- Handles a changing amount of work such as items that fail review and need another pass.

### 8.2 Limitations

- More state to design and more graph steps than a single supervisor call.
- Long runs need both a check in counter and a suitable recursion_limit.
- An LLM manager deciding what remains can be wrong so keep rule based checks where the goal is a clear list.

### 8.3 Alternatives to consider

For a single request that needs one routing decision the Supervisor Agent from earlier in this module is simpler. If the steps are known upfront and rarely change the Plan and Execute topic in the next module gives a lighter structure.

---

## 9. Best Practices

- Design the progress record first. It should make "what is left?" a one line check.
- Route every worker back to the manager so all decisions happen in one node.
- Keep a check in counter in state and set recursion_limit when you invoke the graph.
- Reuse a supervisor style router for picking the worker rather than writing new routing logic.

---

## 10. Real Company Usage

Long running agent systems such as multi article content pipelines and deep research tools use an orchestrator that tracks overall progress and hands work to sub agents. Anthropic has publicly described its multi agent Research feature as a lead agent that plans and spawns subagents and then decides whether more research is needed. That lead agent plays the manager role.

Teams spend real design effort on the progress state because it decides whether the manager can tell done from not done.

A manager is usually the next step once a single supervisor call is not enough for long multi round work.

---

## 11. Hands-on Project

Here is a manager that moves each article through not started and drafted and reviewed and finalized. It picks the first unfinished article on every check in.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    articles: list
    status: dict
    current_article: str

def manager_check(state: State) -> dict:
    unfinished = [a for a in state["articles"] if state["status"].get(a) != "finalized"]
    if unfinished:
        return {"current_article": unfinished[0]}
    return {"current_article": ""}

def route_manager(state: State) -> str:
    return "process" if state["current_article"] else "done"

def process_article(state: State) -> dict:
    current_status = state["status"].get(state["current_article"], "not started")
    next_status = {"not started": "drafted", "drafted": "reviewed", "reviewed": "finalized"}
    new_status = dict(state["status"])
    new_status[state["current_article"]] = next_status.get(current_status, "finalized")
    return {"status": new_status}

builder = StateGraph(State)
builder.add_node("manager_check", manager_check)
builder.add_node("process_article", process_article)
builder.add_edge(START, "manager_check")
builder.add_conditional_edges("manager_check", route_manager, {"process": "process_article", "done": END})
builder.add_edge("process_article", "manager_check")

graph = builder.compile()
result = graph.invoke({"articles": ["Article A", "Article B"], "status": {}, "current_article": ""})
print(result["status"])
```

Output:

```text
{'Article A': 'finalized', 'Article B': 'finalized'}
```

Article A went through all three stages before Article B started because the manager always picks the first unfinished article. That is 6 worker steps and 7 manager check ins. Try adding more articles and a check in counter as in example 5.2 and see how the step count grows.

---

## 12. Production Tips & Debugging

- Design the progress state upfront because completion checks depend on it.
- Log every manager decision with the item and the chosen worker so long runs are easy to trace.
- Set recursion_limit for your largest expected job and keep a check in counter for a clean stop.
- Add a checkpointer from Module 11 so a long managed run can resume after a crash.

> **Common mistake**
> 
> Using a single supervisor call for a long multi round effort. The run ends after the first worker replies and nobody checks whether the larger goal was met. The opposite mistake is a manager loop with no limit of its own which runs until it hits the recursion limit and fails with no clean partial result.

---

## 13. Summary

A manager agent owns a multi step goal. It tracks progress in state and delegates the next item after every step and decides when the whole effort is complete.

- It builds on Module 2 state design and Module 4's Loop Edge with every worker returning to the manager.
- Use a check in counter for a clean stop and set recursion_limit for long runs.
- The next topic Debate Pattern uses agents that argue opposite sides to reach a better tested answer.

