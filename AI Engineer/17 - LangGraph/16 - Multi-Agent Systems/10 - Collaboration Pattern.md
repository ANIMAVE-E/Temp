# Collaboration Pattern

*AI Engineer › LangGraph › Multi-Agent Systems* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/collaboration-pattern

Debate Pattern used deliberate opposition. The collaboration pattern closes this module with the opposite idea. Several agents work toward one shared goal and each adds its own piece to a single combined result. Nobody argues and nobody only delegates.

Collaboration brings together much of this module. Workers stay specialised. A reviewer can check the final result. The difference is the organising idea. The agents build on a shared workspace in graph state and each one reads what the others have already added. In this lesson you will build sequential and parallel collaboration in LangGraph and see why reducers matter when agents write to the same field.

![Several agents sharing a common goal each contributing its own piece to one shared result](../images/collaboration-pattern/1786089102418-713257116.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a report generator had a research agent and a writing agent and a formatting agent. Each one read the shared document in state and added its own part. The research agent wrote notes. The writer turned the notes into prose. The formatter added headings and a summary table. No single agent had to do everything and no supervisor had to micromanage each step.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some tasks need several kinds of skill applied to one evolving result. A strict hierarchy adds a supervisor call between every step. A debate makes agents compete. Neither fits a job where the pieces simply need to be built and combined.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> The collaboration pattern lets specialists build one result together through shared state. Each agent owns a clear part and later agents use what earlier agents produced.

---

## 2. Core Concepts

### 2.1 A shared evolving state as the workspace

The shared workspace is the graph state. Module 2's Shared State topic showed that every node reads the full state and returns only the fields it changes. In a collaboration each agent should own its own fields such as research_notes or draft or final_report. That way contributions never clash and you can see who wrote what.

### 2.2 Each agent contributes its own specialty

Each agent has one job and one prompt as in the Worker Agents topic. A research agent gathers facts. A writing agent writes. A formatting agent formats. Small focused prompts are easier to test and improve than one giant prompt doing all three.

### 2.3 Sequencing versus genuine parallelism

Use sequential edges when an agent needs another agent's output. The writer needs the research first so research and writing are joined by a normal edge from Module 4. Use parallel edges when contributions are independent. A market researcher and a technical researcher can run at the same time with the Fan-Out and Fan-In topics from Module 14 and a synthesizer waits for both.

### 2.4 This module's full toolkit applied together

Parallel agents need care when they write to the same field. If two nodes in the same step update one plain field LangGraph raises InvalidUpdateError because it cannot pick a winner. If the field has a reducer such as operator.add both updates are combined. With sequential agents there is no error but a later agent that writes the same plain field silently replaces the earlier value. Module 2's Reducers topic covers this in detail.

| Structure | When to use | From earlier in this course |
|---|---|---|
| Shared workspace | Always. It is where contributions live | Module 2 Shared State |
| Sequential contribution | An agent needs another agent's output | Module 4 Normal Edge |
| Parallel contribution | Contributions are independent | Module 14 Fan-Out and Fan-In |
| Reducer on a shared field | Several agents append to one list | Module 2 Reducers |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a collaborative multi-agent system**
> 
> - Define a state with one field per contribution or a list field with a reducer.
> - Give each agent one focused job and let it read the fields it needs.
> - Connect agents sequentially when one depends on another and in parallel when they do not.
> - Optionally add a reviewer or synthesizer at the end to check or merge the combined result.

![Shared state as the common workspace every agent reading and building on it](../images/collaboration-pattern/1786089105151-607046934.png)

---

## 4. Architecture & System Design

### 4.1 The synthesis of this entire module

Collaboration is the capstone of this module because it combines the earlier ideas. Workers provide specialisation. Fan out provides speed. A reviewer at the end provides quality control. The shared state schema is the most important design decision. A clear schema with owned fields keeps a growing team of agents easy to reason about.

| Pattern in this module | Organising idea |
|---|---|
| Supervisor and Manager | One agent decides who works next |
| Reviewer and Critic | One agent checks another's work |
| Debate | Agents argue opposite sides |
| Collaboration | Agents build one shared result together |

---

## 5. Examples

### 5.1 A simple example

Two agents collaborate sequentially on one shared list of sections. The sections field has an operator.add reducer so each agent appends instead of replacing.

```python
import operator
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    topic: str
    sections: Annotated[list, operator.add]

def outline_agent(state: State) -> dict:
    return {"sections": [f"Outline: why {state['topic']} matters | key numbers | risks"]}

def writer_agent(state: State) -> dict:
    outline = state["sections"][-1]
    return {"sections": [f"Draft written from -> {outline.split(': ')[1]}"]}

builder = StateGraph(State)
builder.add_node("outline_agent", outline_agent)
builder.add_node("writer_agent", writer_agent)
builder.add_edge(START, "outline_agent")
builder.add_edge("outline_agent", "writer_agent")
builder.add_edge("writer_agent", END)
graph = builder.compile()

result = graph.invoke({"topic": "UPI growth in tier 2 cities", "sections": []})
for s in result["sections"]:
    print(s)
```

Output:

```text
Outline: why UPI growth in tier 2 cities matters | key numbers | risks
Draft written from -> why UPI growth in tier 2 cities matters | key numbers | risks
```

The writer read the outline that the first agent added and built on it. Neither agent needed to know how the other worked.

### 5.2 A slightly bigger example

Two research agents run in parallel and both write to a field called notes. The same graph is built twice. Once without a reducer and once with one.

```python
import operator
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.errors import InvalidUpdateError

def build(state_cls):
    def market(state):
        return {"notes": ["market: 2 wheeler EV sales are rising"]}
    def tech(state):
        return {"notes": ["tech: LFP batteries are cheaper and safer"]}
    builder = StateGraph(state_cls)
    builder.add_node("market", market)
    builder.add_node("tech", tech)
    builder.add_edge(START, "market")
    builder.add_edge(START, "tech")
    builder.add_edge("market", END)
    builder.add_edge("tech", END)
    return builder.compile()

class NoReducer(TypedDict):
    notes: list

class WithReducer(TypedDict):
    notes: Annotated[list, operator.add]

try:
    build(NoReducer).invoke({"notes": []})
except InvalidUpdateError as e:
    print("Without a reducer:", type(e).__name__)

print("With a reducer:", build(WithReducer).invoke({"notes": []})["notes"])
```

Output:

```text
Without a reducer: InvalidUpdateError
With a reducer: ['market: 2 wheeler EV sales are rising', 'tech: LFP batteries are cheaper and safer']
```

Without a reducer LangGraph refused the two updates in the same step. With operator.add both notes were kept. This is the most common bug when moving collaborating agents from sequential to parallel.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A market entry report generator for a new city can combine a research agent that gathers market data with a writing agent that drafts the analysis and a review agent that checks the draft against the original brief. All three work on one shared report in state. Each agent owns its own section so the final report shows clearly where every part came from.

---

## 6. Code Implementation

Three agents collaborating sequentially on one report. Each agent owns its own state field and reads the field written before it. You need an OpenAI API key to run it.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    topic: str
    research_notes: str
    draft: str
    final_report: str

def research_agent(state: State) -> dict:
    response = model.invoke(f"Give two key facts about: {state['topic']}")
    return {"research_notes": response.content}

def writing_agent(state: State) -> dict:
    response = model.invoke(f"Write a short paragraph using these facts: {state['research_notes']}")
    return {"draft": response.content}

def review_agent(state: State) -> dict:
    response = model.invoke(f"Polish this paragraph for clarity: {state['draft']}")
    return {"final_report": response.content}

builder = StateGraph(State)
builder.add_node("research_agent", research_agent)
builder.add_node("writing_agent", writing_agent)
builder.add_node("review_agent", review_agent)
builder.add_edge(START, "research_agent")
builder.add_edge("research_agent", "writing_agent")
builder.add_edge("writing_agent", "review_agent")
builder.add_edge("review_agent", END)

graph = builder.compile()
result = graph.invoke({"topic": "renewable energy adoption trends", "research_notes": "", "draft": "", "final_report": ""})
print(result["final_report"])
```

---

## 7. Libraries & Ecosystem

- LangGraph StateGraph with one field per contribution following Module 2's Shared State topic.
- Normal edges from Module 4 for sequential collaboration and Fan-Out and Fan-In from Module 14 for parallel work.
- Reducers such as operator.add or add_messages from Module 2 when several agents write to one field.
- The Worker Agents and Reviewer Agent topics from this module for focused roles and a final quality check.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Mirrors how a real team works with several specialists building one result.
- Combines naturally with supervision and review and debate from this module.
- Parallel branches cut total time when contributions are independent.

### 8.2 Limitations

- More agents means more model calls and more state to design.
- A poor state schema causes parallel write errors or silent overwrites.
- Errors in an early agent flow into every later contribution so a final review step is often needed.

### 8.3 Alternatives to consider

For a simple task that one model call can handle well a single agent is cheaper and easier to debug. Add collaborating agents only when the task clearly splits into parts that need different prompts or tools.

---

## 9. Best Practices

- Give each agent its own state field so ownership is clear.
- Add a reducer to any field that several agents append to.
- Run agents in parallel only when they do not need each other's output.
- Finish with a reviewer or synthesizer that checks the combined result against the original goal.

---

## 10. Real Company Usage

Report generation and research pipelines commonly split work across specialised agents that write into one shared document. Open source frameworks such as CrewAI and Microsoft's AutoGen are built around teams of role based agents working on a shared task. LangGraph gives you the same structure with explicit state and edges.

Real systems usually mix patterns from this whole module. A supervisor or manager coordinates. Collaborators build. A reviewer checks quality.

Collaboration is often where multi agent designs end up once a task is too broad for one prompt but does not need a strict hierarchy.

---

## 11. Hands-on Project

Here is a collaboration that combines parallel and sequential work. Two research agents run at the same time and write to separate fields. A synthesizer waits for both and combines their notes.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    topic: str
    market_notes: str
    technical_notes: str
    final_summary: str

def market_researcher(state: State) -> dict:
    response = model.invoke(f"Give one market-related fact about: {state['topic']}")
    return {"market_notes": response.content}

def technical_researcher(state: State) -> dict:
    response = model.invoke(f"Give one technical fact about: {state['topic']}")
    return {"technical_notes": response.content}

def synthesizer(state: State) -> dict:
    response = model.invoke(
        f"Combine these into one coherent paragraph:\nMarket: {state['market_notes']}\nTechnical: {state['technical_notes']}"
    )
    return {"final_summary": response.content}

builder = StateGraph(State)
builder.add_node("market_researcher", market_researcher)
builder.add_node("technical_researcher", technical_researcher)
builder.add_node("synthesizer", synthesizer)
builder.add_edge(START, "market_researcher")
builder.add_edge(START, "technical_researcher")
builder.add_edge("market_researcher", "synthesizer")
builder.add_edge("technical_researcher", "synthesizer")
builder.add_edge("synthesizer", END)

graph = builder.compile()
result = graph.invoke({"topic": "electric vehicle battery technology", "market_notes": "", "technical_notes": "", "final_summary": ""})
print(result["final_summary"])
```

Run this script with an OpenAI API key set and read the summary. The text varies between runs. Both researchers ran in the same step because both have an edge from START. LangGraph waited for both before running the synthesizer because it has incoming edges from both. They write to separate fields so no reducer is needed here.

---

## 12. Production Tips & Debugging

- Name state fields after the agent that owns them so the final state shows who contributed what.
- Choose sequential or parallel edges based on real dependencies between contributions.
- Add a reducer before making two agents write to the same field in parallel.
- Add a final review or synthesis step whenever several contributions must read as one coherent result.

> **Common mistake**
> 
> Letting several agents write to the same plain state field. If they run in parallel LangGraph raises InvalidUpdateError. If they run one after another the later write silently replaces the earlier contribution and the lost work is hard to notice. Give each agent its own field or add a reducer as Module 2's Reducers topic explains.

---

## 13. Summary

The collaboration pattern has several specialised agents build one shared result together through graph state with sequential or parallel edges chosen by real dependencies.

- It brings together supervision specialisation and review from across this module.
- Give each agent its own field or use reducers to avoid write conflicts.
- This completes the Multi-Agent Systems module. The next module Planning starts with Plan and Execute and studies the planning idea from the Planner Agent topic in depth.

