# Task Decomposition

*AI Engineer › LangGraph › Planning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/task-decomposition

Module 16's Planner Agent produced a plan. This topic looks at the skill behind that step. Decomposition means breaking a big task into smaller pieces that can each be solved on their own. It decides how much can run in parallel and what must wait. So it deserves its own focused lesson.

Good decomposition is not splitting a task into arbitrary chunks. You find the pieces that are truly independent and you order the pieces that depend on each other. The result is a dependency graph. Module 4's Normal Edge and Parallel Edge and Module 14's Fan-Out and Fan-In are exactly the tools that turn that graph into a LangGraph workflow.

![One large task broken into smaller pieces each independently solvable](../images/task-decomposition/1786089563235-999032156.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team asked an agent to write a technical blog post. Their first decomposition split it into chunks of 300 words each. Each worker wrote its chunk without knowing what the others said and the sections repeated and contradicted each other. They redid the split by logical structure. One worker wrote an outline first. Then separate workers wrote the concept section and the example section from that outline. A final step wrote the introduction and conclusion. The post became coherent.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A poor decomposition causes two kinds of failure. Arbitrary splits give disjointed results. Wrong dependency judgements give real errors. A step runs before the data it needs exists or two steps that should share context never see each other's output.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Good task decomposition identifies which pieces are independent and which depend on others. Every planning and multi-agent pattern in this course relies on that judgement being right.

---

## 2. Core Concepts

### 2.1 Splitting by genuine dependency

When one piece needs another's output the decomposition must keep that order. In LangGraph this becomes Module 4's Normal Edge from the earlier piece to the later one.

### 2.2 Splitting by genuine independence

When pieces do not depend on each other they can run at the same time. That is Module 14's Fan-Out. The waiting point where their results come together is Fan-In. Three independent research steps that each take 10 seconds finish in about 10 seconds in parallel instead of 30 in sequence.

### 2.3 Avoiding arbitrary splitting

A poor decomposition splits by surface features like word count or page count or line count. A good one splits by meaning. Each piece should be a unit a person would describe as one job such as "research competitor A" or "build the comparison table".

### 2.4 Right-sizing each piece

Each piece should be concrete enough for a worker to do directly. This follows Module 16's Planner Agent guidance. "Handle the data" is too vague. Ten pieces for a two minute job is too fragmented because every extra piece adds a model call and a hand-off.

### 2.5 Writing dependencies down

The most useful output of decomposition is a list of subtasks where each one names the subtasks it depends on. This is a directed acyclic graph or DAG. From a DAG you can compute waves. Every subtask in a wave has all its inputs ready so the whole wave can run in parallel. A cycle such as draft needs review and review needs draft means the decomposition is wrong and must be fixed before anything runs.

| Relationship Between Pieces | Correct Handling | LangGraph Tool |
|---|---|---|
| One piece needs another's output | Run in order | Module 4 Normal Edge |
| Pieces are independent | Run in parallel | Module 14 Fan-Out |
| One piece needs several earlier outputs | Wait for all of them | Module 14 Fan-In with a list in add_edge |
| Pieces depend on each other in a loop | Invalid. Redo the decomposition | Detect with a topological sort |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow decomposing a task well**
> 
> - List the logical units the task naturally breaks into.
> - For each unit write down which other units' output it really needs.
> - Check the result has no cycles and no unknown ids.
> - Group units into waves. Run each wave in parallel and the waves in order.
> - Make sure every unit is concrete enough to execute directly.

![Splitting by dependency for sequential pieces versus splitting by independence for parallel pieces](../images/task-decomposition/1786089565396-669410197.png)

---

## 4. Architecture & System Design

### 4.1 Decomposition as the foundation of planning

Every planning and multi-agent pattern in this course runs on top of a decomposition. The plan is a DAG. Waves of independent nodes map to Fan-Out. Nodes with several parents map to Fan-In. A mistake here is copied into every step that follows. That is why it pays to validate the DAG in code before any worker starts.

---

## 5. Examples

### 5.1 A simple example

Turning a decomposition into parallel waves with Python's built-in graphlib module. The same function also catches a cyclic decomposition. This runs offline.

```python
from graphlib import CycleError, TopologicalSorter

subtasks = {
    "research_competitor_a": [],
    "research_competitor_b": [],
    "research_competitor_c": [],
    "build_comparison_table": ["research_competitor_a", "research_competitor_b", "research_competitor_c"],
    "write_executive_summary": ["build_comparison_table"],
}


def parallel_waves(dependencies: dict) -> list:
    sorter = TopologicalSorter(dependencies)
    sorter.prepare()
    waves = []
    while sorter.is_active():
        ready = sorted(sorter.get_ready())
        waves.append(ready)
        sorter.done(*ready)
    return waves


for number, wave in enumerate(parallel_waves(subtasks), start=1):
    print(f"Wave {number}: {wave}")

try:
    parallel_waves({"draft": ["review"], "review": ["draft"]})
except CycleError as error:
    print("Bad decomposition:", error.args[0])

```

Output:

```text
Wave 1: ['research_competitor_a', 'research_competitor_b', 'research_competitor_c']
Wave 2: ['build_comparison_table']
Wave 3: ['write_executive_summary']
Bad decomposition: nodes are in a cycle
```

### 5.2 A slightly bigger example

Building a LangGraph graph straight from a decomposition. Each subtask becomes a node. Subtasks with no dependencies start from START. A subtask with several dependencies gets one edge from the list of its parents so it waits for all of them. The workers here are plain functions so it runs offline.

```python
import operator
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END


class State(TypedDict):
    log: Annotated[list, operator.add]


decomposition = {
    "summarize_dark_mode": [],
    "summarize_performance": [],
    "summarize_bug_fixes": [],
    "write_overall_summary": ["summarize_dark_mode", "summarize_performance", "summarize_bug_fixes"],
}


def make_worker(name: str):
    def worker(state: State) -> dict:
        return {"log": [f"{name} ran after {len(state['log'])} finished step(s)"]}
    return worker


builder = StateGraph(State)
for name, depends_on in decomposition.items():
    builder.add_node(name, make_worker(name))
    if depends_on:
        builder.add_edge(depends_on, name)
    else:
        builder.add_edge(START, name)

has_children = {parent for deps in decomposition.values() for parent in deps}
for name in decomposition:
    if name not in has_children:
        builder.add_edge(name, END)

graph = builder.compile()
for line in graph.invoke({"log": []})["log"]:
    print(line)

```

Output:

```text
summarize_bug_fixes ran after 0 finished step(s)
summarize_dark_mode ran after 0 finished step(s)
summarize_performance ran after 0 finished step(s)
write_overall_summary ran after 3 finished step(s)
```

The three summaries ran in the same step and each saw zero finished steps. The overall summary ran only after all three were done. The operator.add reducer from Module 2 lets parallel nodes append to the same list safely.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A release notes generator splits "summarize this release" into one summary per feature. These are independent so they run in parallel. One final step writes the overall summary and depends on every feature summary. Adding a feature adds one parallel node and does not slow the others.

---

## 6. Code Implementation

A fixed decomposition wired by hand. Two independent feature summaries run in parallel and the overall summary waits for both.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    release_notes: str
    feature_a_summary: str
    feature_b_summary: str
    overall_summary: str

def summarize_feature_a(state: State) -> dict:
    response = model.invoke(f"Summarize the dark mode feature from: {state['release_notes']}")
    return {"feature_a_summary": response.content}

def summarize_feature_b(state: State) -> dict:
    response = model.invoke(f"Summarize the performance improvements from: {state['release_notes']}")
    return {"feature_b_summary": response.content}

def write_overall_summary(state: State) -> dict:
    prompt = f"Combine into one overall summary: {state['feature_a_summary']} | {state['feature_b_summary']}"
    response = model.invoke(prompt)
    return {"overall_summary": response.content}

builder = StateGraph(State)
builder.add_node("summarize_feature_a", summarize_feature_a)
builder.add_node("summarize_feature_b", summarize_feature_b)
builder.add_node("write_overall_summary", write_overall_summary)
builder.add_edge(START, "summarize_feature_a")
builder.add_edge(START, "summarize_feature_b")
builder.add_edge("summarize_feature_a", "write_overall_summary")
builder.add_edge("summarize_feature_b", "write_overall_summary")
builder.add_edge("write_overall_summary", END)

graph = builder.compile()
result = graph.invoke({
    "release_notes": "This release adds dark mode support and improves page load speed by 40%",
    "feature_a_summary": "", "feature_b_summary": "", "overall_summary": "",
})
print(result["overall_summary"])
```

This needs an OPENAI_API_KEY. Both feature nodes start from START so they run in the same step. write_overall_summary has an edge from each of them and runs once after both have finished.

---

## 7. Libraries & Ecosystem

- Module 4's Normal Edge and Module 14's Fan-Out and Fan-In for wiring dependent and independent pieces.
- Module 16's Planner Agent which usually produces the decomposition.
- Pydantic models with with_structured_output so the model returns subtasks and their dependencies in a fixed shape.
- Python's graphlib.TopologicalSorter for checking the DAG and computing parallel waves.
- LangGraph's Send API from Module 14 when the number of parallel pieces is only known at run time.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Correctly marking independent pieces unlocks real speed from parallel execution.
- Splitting by logical structure gives coherent results instead of disjointed pieces.
- A written dependency list can be checked in code before any model call is spent on execution.

### 8.2 Limitations

- Marking dependent pieces as independent causes real correctness errors and not just quality issues.
- Deciding what counts as one logical unit needs judgement. An LLM planner can get it wrong so its output must be checked.
- Too many small pieces add model calls and hand-offs that cost more than they save.

### 8.3 Alternatives to consider

A decomposition made at the start may turn out wrong once work begins. Dynamic Planning is the final topic in this module. It revises the remaining plan during execution when earlier results reveal something new.

---

## 9. Best Practices

- Decompose by logical structure and real dependency. Never split by word count or line count.
- Write dependencies down explicitly as ids and validate them for unknown ids and cycles.
- Run independent pieces in parallel with Module 14's patterns.
- Keep each piece concrete enough for direct execution as in Module 16's Planner Agent guidance.

---

## 10. Real Company Usage

Decomposition is at the core of well known public agent designs. The LangGraph documentation's plan-and-execute tutorial has a planner that writes a list of steps for an executor. Its LLMCompiler tutorial goes further and has the planner output a DAG of tasks with dependencies so independent tool calls run in parallel.

Teams that build planning-heavy agents often log the decomposition for every run. They review how often pieces were missing or wrongly ordered because a poor split damages every step after it.

Finding parallel pieces is one of the cheapest speedups for an agent workflow. It changes total time from the sum of all steps to the length of the longest chain of dependent steps.

---

## 11. Hands-on Project

Here is a working graph where the model decomposes a task into subtasks with explicit dependencies using structured output. A second node validates the dependencies and computes which subtasks can run in parallel.

```python
from graphlib import CycleError, TopologicalSorter
from typing import TypedDict
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini", temperature=0)


class Subtask(BaseModel):
    id: str = Field(description="Short snake_case id")
    description: str = Field(description="One concrete action a worker can do directly")
    depends_on: list[str] = Field(default_factory=list, description="Ids of subtasks whose output this one needs")


class Decomposition(BaseModel):
    subtasks: list[Subtask]


planner = model.with_structured_output(Decomposition)


class State(TypedDict):
    task: str
    subtasks: list
    waves: list
    error: str


def decompose_task(state: State) -> dict:
    prompt = (
        "Break this task into 3 to 6 concrete subtasks. "
        "List a dependency only when a subtask truly needs another subtask's output. "
        f"Task: {state['task']}"
    )
    plan = planner.invoke(prompt)
    return {"subtasks": [s.model_dump() for s in plan.subtasks]}


def check_dependencies(state: State) -> dict:
    ids = {s["id"] for s in state["subtasks"]}
    unknown = [d for s in state["subtasks"] for d in s["depends_on"] if d not in ids]
    if unknown:
        return {"error": f"Unknown dependency ids: {unknown}", "waves": []}
    sorter = TopologicalSorter({s["id"]: s["depends_on"] for s in state["subtasks"]})
    try:
        sorter.prepare()
    except CycleError:
        return {"error": "The subtasks depend on each other in a cycle", "waves": []}
    waves = []
    while sorter.is_active():
        ready = sorted(sorter.get_ready())
        waves.append(ready)
        sorter.done(*ready)
    return {"waves": waves, "error": ""}


builder = StateGraph(State)
builder.add_node("decompose_task", decompose_task)
builder.add_node("check_dependencies", check_dependencies)
builder.add_edge(START, "decompose_task")
builder.add_edge("decompose_task", "check_dependencies")
builder.add_edge("check_dependencies", END)

graph = builder.compile()
result = graph.invoke({
    "task": "Prepare a competitive analysis comparing three rival food delivery apps, then write an executive summary",
    "subtasks": [], "waves": [], "error": "",
})
for subtask in result["subtasks"]:
    print(f"{subtask['id']}: {subtask['description']} (needs {subtask['depends_on'] or 'nothing'})")
print("Error:", result["error"] or "none")
for number, wave in enumerate(result["waves"], start=1):
    print(f"Wave {number} can run in parallel: {wave}")

```

Run this with an OPENAI_API_KEY set. The exact ids and wording come from the model and vary between runs. A typical result has the three app research subtasks with no dependencies in wave 1 then a comparison subtask in wave 2 and the executive summary last. If the model invents a dependency id or creates a cycle the error field says so instead of the graph running a broken plan. Each wave could then be executed with Module 14's Send API.

---

## 12. Production Tips & Debugging

- Validate every produced decomposition for unknown ids and cycles before it drives execution.
- Watch for splits by surface features such as word count. They are a sign the decomposition needs rethinking.
- Test that pieces marked independent really share no hidden data. Module 4's Parallel Edge topic covers what goes wrong when they do.
- Log the decomposition with each run so bad splits can be found and the planner prompt improved.

> **Common mistake**
> 
> Treating two dependent pieces of work as independent and running them in parallel. Module 4's Parallel Edge topic warned about this. One piece then runs with missing or stale data that it needed from the other.

---

## 13. Summary

Task decomposition splits a task into pieces and records which pieces depend on which. That dependency graph decides what runs in order and what runs in parallel in every planning and multi-agent pattern in this course.

- Decompose by logical structure and never by surface features.
- Write dependencies as a DAG and validate it in code.
- Independent pieces in the same wave can run in parallel for a real speedup.
- The final topic in this module Dynamic Planning adjusts a decomposition mid-execution as new information arrives.

