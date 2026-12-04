# Parent Graph

*AI Engineer › LangGraph › Subgraphs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/parent-graph

Graph Composition covered how subgraphs fit together as building blocks. Parent Graph looks at the outer graph's own job. The parent is the graph you compile and invoke. It holds the checkpointer and the thread_id and the config for the run. Every subgraph you add as a node runs inside that context without any setup of its own.

This matters most once you mix subgraphs with Module 11 checkpointing and Module 12 human in the loop. A nested run still has to save its progress and pause and resume correctly. Knowing what the parent owns tells you where each piece of setup belongs.

![A parent graph owning the checkpointer and config passing both down into every subgraph automatically](../images/parent-graph/1786088262621-36805895.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team compiled their outer graph with a Postgres checkpointer from Module 11. They worried they would also need to attach a checkpointer to each of their three nested subgraphs. They did not. The parent graph's single checkpointer already saves every step inside the subgraphs under the same thread. Adding extra checkpointers would only have created confusion about where state lived.

### 1.2 The business problem

> 💡 **The business problem**
> 
> If a team does not know what the parent graph controls they make two kinds of mistakes. They duplicate setup inside subgraphs that the parent already provides. Or they leave out something that only the parent can provide such as the checkpointer. The first adds noise. The second breaks pause and resume in production.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> The parent graph owns the run. It holds the checkpointer and the thread_id and the config and it passes all three down into every nested subgraph. This keeps setup in one place and keeps each subgraph small and focused.

---

## 2. Core Concepts

### 2.1 The checkpointer is set once at the parent

You compile the outer graph with a checkpointer exactly as in Module 11. LangGraph then saves checkpoints for the subgraph's steps too. It stores them under a checkpoint namespace named after the subgraph node such as review_stage. You do not pass a checkpointer when you compile the subgraph.

### 2.2 thread_id spans the whole nested execution

The same thread_id used to invoke the parent graph identifies the entire run including everything that happens inside any nested subgraph keeping the full execution traceable as one coherent conversation.

### 2.3 Config propagates automatically

Configuration passed to the parent graph's invoke call is visible inside subgraph nodes too. A node can declare a config parameter and read values such as a user_id for Module 10's Store. If the parent was compiled with a store then subgraph nodes can declare a store parameter and get the same store. In LangGraph 1.x you can also declare a context_schema and read run values from the Runtime object. That context also flows into subgraphs.

### 2.4 The parent graph orchestrates subgraphs execute

The parent graph decides when and in what order subgraphs run. It also decides what happens after they finish through its own edges and routing. Each subgraph does one focused job once it is invoked. This is a clean split between orchestration and work.

| Owned By Parent Graph | What Subgraphs Get Automatically |
|---|---|
| Checkpointer | Their steps are saved under their own checkpoint namespace in the same thread |
| thread_id | The whole nested run counts as one conversation |
| Config and context (like user_id) | Readable inside subgraph nodes |
| Store | The same store injected into subgraph nodes |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow understanding parent-child context flow**
> 
> - Compile the parent graph once with a checkpointer and a store if you need one.
> - Compile each subgraph with no checkpointer and add it to the parent as a node.
> - Invoke the parent with a thread_id and any config you need.
> - LangGraph runs each subgraph inside that same thread and saves its steps under the subgraph's namespace.
> - Inspect the run with get_state on the parent. Pass subgraphs=True to see inside a subgraph that is paused.

![One checkpointer set on the parent shared automatically by every nested subgraph](../images/parent-graph/1786088264600-751946755.png)

---

## 4. Architecture & System Design

### 4.1 A clean division of responsibility

The parent graph handles orchestration and shared context. Each subgraph handles its own focused work. Under the hood LangGraph keeps one thread for the whole run. Inside that thread every subgraph gets its own checkpoint namespace so its internal steps never collide with the parent's steps.

### 4.2 What happens when a subgraph pauses

If a node inside a subgraph calls interrupt from Module 12 the pause bubbles up to the parent. The parent's invoke call returns with an __interrupt__ entry. Its get_state shows the subgraph node as next. To resume you invoke the parent again with Command(resume=...) and the same thread_id. LangGraph restarts the paused subgraph node and continues the parent from there. You never call the subgraph directly.

### 4.3 When a subgraph needs its own memory

By default a subgraph starts fresh each time the parent calls it. That is what you want most of the time. If a subgraph must remember its own state across calls in the same thread then compile it with checkpointer=True. It still uses the parent's checkpointer but keeps its state between calls. Use this only when you have a clear reason because it makes the run harder to reason about.

---

## 5. Examples

### 5.1 A simple example

A parent graph compiled with a checkpointer runs a subgraph that counts steps. After the run get_state on the parent shows the subgraph's update saved in the thread. The code in section 6 does exactly this.

### 5.2 A slightly bigger example

A parent graph is invoked with a user_id in its config and compiled with a store. A node inside a subgraph reads the user_id and looks up that user's saved preference. The hands-on project in section 11 builds this.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A document review agent has three subgraphs for intake and checks and sign-off. The sign-off subgraph calls interrupt to wait for a human reviewer. The parent graph holds one Postgres checkpointer. The reviewer can approve two days later and the parent resumes from inside the sign-off subgraph. None of the subgraphs needed any persistence code.

---

## 6. Code Implementation

First a parent graph with a checkpointer. The subgraph shares the parent's state schema so its update to step_count lands straight in the parent's state.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver

class State(TypedDict):
    step_count: int
    status: str

def increment_step(state: State) -> dict:
    return {"step_count": state["step_count"] + 1}

sub_builder = StateGraph(State)
sub_builder.add_node("increment_step", increment_step)
sub_builder.add_edge(START, "increment_step")
sub_builder.add_edge("increment_step", END)
sub_graph = sub_builder.compile()

def finalize(state: State) -> dict:
    return {"status": f"Finalized at step {state['step_count']}"}

parent_builder = StateGraph(State)
parent_builder.add_node("nested_step", sub_graph)
parent_builder.add_node("finalize", finalize)
parent_builder.add_edge(START, "nested_step")
parent_builder.add_edge("nested_step", "finalize")
parent_builder.add_edge("finalize", END)

checkpointer = InMemorySaver()
parent_graph = parent_builder.compile(checkpointer=checkpointer)

config = {"configurable": {"thread_id": "nested-checkpoint-demo"}}
result = parent_graph.invoke({"step_count": 0, "status": ""}, config=config)
print(result)

snapshot = parent_graph.get_state(config)
print("Persisted state includes nested progress:", snapshot.values)
```

Output:

```python
{'step_count': 1, 'status': 'Finalized at step 1'}
Persisted state includes nested progress: {'step_count': 1, 'status': 'Finalized at step 1'}
```

Next a subgraph that pauses for approval. The parent owns the checkpointer. The pause and the resume both go through the parent graph.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver
from langgraph.types import interrupt, Command

class State(TypedDict):
    draft: str
    approved: bool

def review(state: State) -> dict:
    answer = interrupt({"question": f"Approve this draft? {state['draft']}"})
    return {"approved": answer == "yes"}

sub = StateGraph(State)
sub.add_node("review", review)
sub.add_edge(START, "review")
sub.add_edge("review", END)
review_subgraph = sub.compile()

def publish(state: State) -> dict:
    return {"draft": state["draft"] + (" [published]" if state["approved"] else " [held]")}

parent = StateGraph(State)
parent.add_node("review_stage", review_subgraph)
parent.add_node("publish", publish)
parent.add_edge(START, "review_stage")
parent.add_edge("review_stage", "publish")
parent.add_edge("publish", END)
graph = parent.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "review-1"}}
first = graph.invoke({"draft": "Q3 report", "approved": False}, config=config)
print("Paused:", first["__interrupt__"][0].value)

snapshot = graph.get_state(config, subgraphs=True)
print("Next parent node:", snapshot.next)
print("Subgraph namespace:", snapshot.tasks[0].state.config["configurable"]["checkpoint_ns"].split(":")[0])

final = graph.invoke(Command(resume="yes"), config=config)
print("Final:", final)

```

Output:

```python
Paused: {'question': 'Approve this draft? Q3 report'}
Next parent node: ('review_stage',)
Subgraph namespace: review_stage
Final: {'draft': 'Q3 report [published]', 'approved': True}
```

The first invoke stops inside the subgraph. get_state with subgraphs=True shows the paused subgraph under its own namespace. The second invoke resumes it with the answer and the parent finishes the run.

---

## 7. Libraries & Ecosystem

- InMemorySaver for local work and PostgresSaver or SqliteSaver from Module 11 in production. They all work the same whether or not the graph has subgraphs.
- thread_id from Module 11 and config values like user_id from Module 10 flowing into every nested subgraph.
- InMemoryStore and other BaseStore classes from Module 10 shared with subgraph nodes through the store parameter.
- graph.get_state(config) for the parent's state and graph.get_state(config, subgraphs=True) to look inside a paused subgraph.
- interrupt and Command(resume=...) from Module 12 working through the parent even when the pause is deep inside a subgraph.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- No redundant checkpointer or config setup needed inside individual subgraphs.
- The entire nested execution stays traceable as one coherent conversation under a single thread_id.
- Clean separation between orchestration the parent's job and focused work each subgraph's job.

### 8.2 Limitations

- A subgraph that must keep its own state across calls needs checkpointer=True when it is compiled. This is an explicit choice and easy to forget.
- Subgraph checkpoints live under their own namespaces. Plain get_state on the parent will not show a paused subgraph's internal state unless you pass subgraphs=True.
- A subgraph with a different state schema has to be wrapped in a node function that maps state in and out. Only keys the parent knows about end up in the parent's state.

### 8.3 Alternatives to consider

This lesson looked at the run from the parent's side. Child Graph the next topic in this module looks at the same run from the subgraph's side. It covers what a subgraph can assume about its context and what it has to declare itself.

---

## 9. Best Practices

- Attach the checkpointer and the store only to the parent graph. Compile subgraphs without them.
- Use get_state on the parent to inspect the run and add subgraphs=True when a subgraph is paused.
- Resume a paused subgraph through the parent with Command(resume=...) and the same thread_id.
- Use checkpointer=True on a subgraph only when it truly needs memory across calls and note why in the code.

---

## 10. Real Company Usage

The LangGraph documentation describes this exact model. You pass the checkpointer only to the parent and LangGraph propagates it to child subgraphs automatically. Teams that build nested agents on LangGraph follow it to avoid scattering setup across many files.

It matters most for apps that pause for people. Approval steps and review queues often sit inside a subgraph. The pause and the resume both happen at the parent so the API layer only ever talks to one graph and one thread_id.

When a nested run misbehaves the first tool to reach for is get_state on the parent with subgraphs=True. It shows the parent's next node and the paused subgraph's own state in one call.

---

## 11. Hands-on Project

Here is a working parent graph. The user_id passed in config at invoke time is read inside a subgraph node. That node also uses the store attached to the parent.

```python
from typing import TypedDict
from langchain_core.runnables import RunnableConfig
from langgraph.graph import StateGraph, START, END
from langgraph.store.base import BaseStore
from langgraph.store.memory import InMemoryStore

class State(TypedDict):
    query: str
    preference: str
    result: str

def read_preference(state: State, config: RunnableConfig, *, store: BaseStore) -> dict:
    user_id = config["configurable"]["user_id"]
    saved = store.get(("preferences", user_id), "style")
    return {"preference": saved.value["style"] if saved else "none set"}

sub_builder = StateGraph(State)
sub_builder.add_node("read_preference", read_preference)
sub_builder.add_edge(START, "read_preference")
sub_builder.add_edge("read_preference", END)
preference_subgraph = sub_builder.compile()

def build_result(state: State) -> dict:
    return {"result": f"Query: {state['query']}, using preference: {state['preference']}"}

parent_builder = StateGraph(State)
parent_builder.add_node("preference_check", preference_subgraph)
parent_builder.add_node("build_result", build_result)
parent_builder.add_edge(START, "preference_check")
parent_builder.add_edge("preference_check", "build_result")
parent_builder.add_edge("build_result", END)

store = InMemoryStore()
store.put(("preferences", "user-9"), "style", {"style": "concise"})

parent_graph = parent_builder.compile(store=store)
config = {"configurable": {"user_id": "user-9"}}
result = parent_graph.invoke({"query": "Explain caching", "preference": "", "result": ""}, config=config)
print(result["result"])

other = parent_graph.invoke({"query": "Explain caching", "preference": "", "result": ""}, config={"configurable": {"user_id": "user-42"}})
print(other["result"])

```

Output:

```python
Query: Explain caching, using preference: concise
Query: Explain caching, using preference: none set
```

The subgraph node got both the config and the store from the parent with no manual passing. Note that Store values must be dictionaries so the preference is saved as {"style": "concise"}. The second call uses a user with no saved preference and falls back cleanly. Try adding a second subgraph that writes a preference with store.put and read it back on the next run.

---

## 12. Production Tips & Debugging

- Rely on automatic propagation for the common case. Add subgraph specific settings only when you have a clear need.
- Make get_state on the parent with subgraphs=True your first debugging step for any nested run.
- Write a comment wherever a subgraph uses checkpointer=True so the next person knows why it keeps its own memory.

> **Common mistake**
> 
> Compiling a subgraph with its own separate checkpointer instance or passing user_id into the subgraph through extra state keys. Both repeat what the parent already provides and make it harder to tell where state really lives.

---

## 13. Summary

The parent graph owns the run. Its checkpointer and thread_id and config and store all extend into every nested subgraph without extra setup.

- The parent orchestrates and each subgraph does its own focused work.
- Subgraph steps are saved under their own namespace inside the parent's thread. Pauses inside a subgraph are resumed through the parent.
- Use checkpointer=True on a subgraph only when it truly needs memory across calls.
- The next topic Child Graph covers the same relationship from the subgraph's side.

