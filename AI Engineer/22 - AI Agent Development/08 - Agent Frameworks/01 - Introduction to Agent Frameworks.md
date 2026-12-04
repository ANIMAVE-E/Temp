# Introduction to Agent Frameworks

*AI Engineer › AI Agent Development › Agent Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-introduction-to-agent-frameworks

Every agent in this course so far was built by hand. You wrote the loop and the tool calls and the state and the step limits. You also saved state so a run could resume and added permission checks and traces. That was on purpose because it shows what an agent really is. In real projects most teams do not write all of that again for every agent. They use an agent framework. A framework is a library that already contains the common machinery of agents. You add the parts that are special to your business.

![Three layers. At the top is your part with prompts and tools and rules. In the middle is the agent framework with the loop and state and checkpoints and approval and tracing. At the bottom is the model API from any LLM provider](../images/aad-introduction-to-agent-frameworks/overview.png)

*You bring prompts and tools and rules. The framework brings the machinery. Any model sits underneath.*

This lesson explains what agent frameworks give you and what they do not. You will meet the main families of frameworks that the rest of **Agent Frameworks** covers one by one. You will also run a small agent in LangGraph and see the machinery it handles for you.

---

## 1. Understanding Agent Frameworks

These words come up in every framework.

- **Agent framework:** A library that provides the loop and state and tool handling and other machinery for agents.
- **Runner:** The part of a framework that runs the loop. It calls the model and the tools until the run ends.
- **Graph:** A way to describe an agent as steps called nodes joined by edges. LangGraph works this way.
- **Tool decorator:** A marker such as `@tool` that turns a normal function into a tool the model can call.
- **Checkpointer:** A built in store that saves the state after each step so a run can resume.
- **Tracing:** A built in record of every model call and tool call in a run.

> 💡 **Think of It Like This**
> 
> Think of a family in Kurnool starting a catering business. They could build their own kitchen from scratch. They would lay gas lines and fit chimneys and buy cold storage before cooking a single meal. Or they could rent a fitted commercial kitchen where all of that is ready.
> 
> In the fitted kitchen they bring their own recipes and spices. It also has limits. Stoves are where they are and the cold room has a fixed size.
> 
> **The fitted kitchen is the framework. Your recipes are the prompts and tools and rules. A fixed layout stands for the choices the framework makes for you.**

---

## 2. A Real Story: Eleven Weeks of Plumbing

Seed companies in Kurnool sell through thousands of small dealers across Andhra Pradesh and Telangana. Dealers place orders in short bursts before each sowing season.

### 2.1 The Setup

A seed company in Kurnool wanted an agent that dealers could ask about stock and order on WhatsApp. Tech lead Sravani Reddy and two engineers built it by hand as earlier modules of this course describe.

### 2.2 What Went Wrong

Nothing broke but the time went to the wrong place. The team spent eleven weeks on the loop and step limits and state saving and resume. Approval pauses for large orders and a trace log took more time. The rules that made the agent useful to dealers only started in week twelve. By then the sowing season had begun. Their resume code also had a bug that showed up only under load.

![Comparison of two builds. All plumbing by hand took eleven weeks of loop and state saving and approval and tracing work before dealer rules started in week twelve. With a framework the loop and checkpoints and approval and tracing came ready and dealer rules started in week two](../images/aad-introduction-to-agent-frameworks/plumbing-compare.png)

*The dealer rules were the same. The framework gave the team ten weeks back for them.*

### 2.3 Moving to a Framework

For the next season the team rebuilt the agent on LangGraph. They kept their tools and prompts and rules.

> 💡 **Step by Step**
> 
> - Each step of the agent became a node in a graph. One node for the model and one for the stock tool.
> - The loop between them became a conditional edge that the framework runs.
> - State became a typed dictionary that the framework merges after every node.
> - Checkpoints came from one setting when the graph was compiled.
> - The step limit came from the framework's recursion limit.
> - The team spent the saved weeks on dealer rules and on testing with real orders.

---

## 3. What Frameworks Give You

Most of the machinery you built in earlier modules has a ready made version in a framework.

| Part You Built by Hand | Where It Was Covered | What a Framework Gives |
|---|---|---|
| The agent loop | Building AI Agents from Scratch | A runner or a graph that loops for you |
| Tool schemas and calls | Tool Calling and Function Execution | A decorator that builds the schema from the function |
| Step and token limits | Building AI Agents from Scratch | A max turns or recursion limit setting |
| Persistent state and resume | Agent Memory and State Management | Checkpointers and sessions |
| Approval before risky actions | Tool Permissions and Access Control | Interrupts and approval hooks |
| Traces of every step | Common Reasoning Failures and Evaluating Reasoning Outcomes | Built in tracing and event streams |

Knowing how these parts work by hand still matters. When a framework does something strange you will know what it is trying to do underneath.

---

## 4. The Main Families

Frameworks fall into three broad families. Some frameworks span more than one.

![Agent frameworks split into three families. Graphs and workflows include LangGraph and Microsoft Agent Framework workflows. Agent loop SDKs include OpenAI Agents SDK and Google ADK and Microsoft Agent Framework agents. Role based teams include CrewAI](../images/aad-introduction-to-agent-frameworks/families.png)

*Three families. Graphs give control. Loop SDKs give speed. Role based teams give a quick way to split work.*

| Family | How You Describe the Agent | Good For |
|---|---|---|
| Graphs and workflows | Nodes and edges and a shared state | Exact control over every step and long running flows |
| Agent loop SDKs | An agent with instructions and tools | Getting a tool using agent running quickly |
| Role based teams | Agents with roles working on tasks | Splitting a job among a few specialist agents |

The next lessons cover LangGraph in depth first. Then come the OpenAI Agents SDK and Google ADK followed by Microsoft Agent Framework and CrewAI. The module ends with how to choose between them.

---

## 5. What Frameworks Do Not Give You

A framework removes plumbing work. It does not remove the work that makes an agent good.

- **Good prompts and tools:** The framework runs your tools. It cannot design them for you.
- **Business rules:** Credit limits and approval thresholds are still yours to write.
- **Evaluation:** You still need test sets and release gates.
- **Data safety:** Isolation between users is still your design.
- **Cost control:** Frameworks make it easy to call a model many times. Budgets are still your job.

> **Golden Rule**
> 
> Use a framework for the machinery and keep the business logic in your own functions. That way a framework can be replaced without rewriting what makes the agent valuable.

---

## 6. Run a Small Agent in LangGraph

This example builds the dealer stock agent as a LangGraph graph. The model is a small scripted function so the code runs without an API key. A real model call can replace it later without changing the graph.

### 6.1 The Full Code

Install LangGraph first with `pip install langgraph`. It needs Python 3.10 or newer.

```python
import operator
from typing import Annotated, TypedDict

from langgraph.checkpoint.memory import InMemorySaver
from langgraph.errors import GraphRecursionError
from langgraph.graph import END, START, StateGraph

STOCK = {"BG-II cotton seed": 1200, "groundnut K-6": 300}


class State(TypedDict):
    question: str
    steps: Annotated[list, operator.add]
    facts: Annotated[list, operator.add]
    answer: str


def model(state):
    if not state["facts"]:
        return {"steps": ["model: I need the stock of BG-II cotton seed"]}
    return {"steps": ["model: writing the answer"], "answer": f"Yes. {state['facts'][-1]} so 800 packets can ship today"}


def stock_tool(state):
    item = "BG-II cotton seed"
    return {"steps": ["tool: get_stock ran"], "facts": [f"{STOCK[item]} packets of {item} in the Kurnool depot"]}


def route(state):
    return "stock_tool" if not state["facts"] else END


def build(router):
    g = StateGraph(State)
    g.add_node("model", model)
    g.add_node("stock_tool", stock_tool)
    g.add_edge(START, "model")
    g.add_conditional_edges("model", router, ["stock_tool", END])
    g.add_edge("stock_tool", "model")
    return g.compile(checkpointer=InMemorySaver())


app = build(route)
config = {"configurable": {"thread_id": "dealer-417"}}
result = app.invoke({"question": "Can you ship 800 packets of BG-II cotton seed today?", "steps": [], "facts": [], "answer": ""}, config)
print("The loop the framework ran")
for step in result["steps"]:
    print(f"  {step}")
print(f"Answer: {result['answer']}")
print()
history = list(app.get_state_history(config))
print(f"Checkpoints saved for thread dealer-417: {len(history)}")
print(f"Next node after the last checkpoint: {app.get_state(config).next or 'none so the run is finished'}")
print()


def broken_route(state):
    return "stock_tool"


broken = build(broken_route)
try:
    broken.invoke({"question": "same", "steps": [], "facts": [], "answer": ""}, {"configurable": {"thread_id": "loop"}, "recursion_limit": 6})
except GraphRecursionError:
    print("A routing bug that never reaches END was stopped by the recursion limit of 6 steps")
```

### 6.2 What You Will See

Save the file as `first_framework_agent.py` and run `python first_framework_agent.py`.

```text
The loop the framework ran
  model: I need the stock of BG-II cotton seed
  tool: get_stock ran
  model: writing the answer
Answer: Yes. 1200 packets of BG-II cotton seed in the Kurnool depot so 800 packets can ship today

Checkpoints saved for thread dealer-417: 5
Next node after the last checkpoint: none so the run is finished

A routing bug that never reaches END was stopped by the recursion limit of 6 steps
```

### 6.3 How the Code Works

1. **State.** A typed dictionary. The `Annotated` lists tell LangGraph to add new items instead of replacing the list.
2. **model and stock_tool.** Plain functions that read the state and return only the fields they change.
3. **build.** Adds two nodes and wires the start and a conditional edge and a loop back edge. It compiles with a checkpointer.
4. **route.** Sends the run to the tool until a fact exists and then ends it.
5. **get_state_history.** Lists every checkpoint the framework saved for the thread.
6. **broken_route.** A bug that never ends. The recursion limit stops it after six steps.

### 6.4 Try These Changes Yourself

1. Change the question to groundnut K-6 and make the tool look up that item.
2. Raise the recursion limit to 20 for the broken graph and count how many steps run before it stops.
3. Run the good graph twice with the same thread ID and look at how the checkpoint count grows.

---

## 7. Common Mistakes

Frameworks save time but they come with their own traps.

### 7.1 Mistakes Teams Make

- Picking a framework before knowing what the agent must achieve.
- Mixing business rules into framework specific code so nothing can be moved.
- Trusting framework defaults for step limits and timeouts without checking them. For example LangGraph used a default recursion limit of 25 for a long time but recent versions set it to about 10,000. Always pass your own limit.
- Upgrading the framework without tests and finding the API changed.
- Using a multi agent framework for a job one agent could handle.
- Not reading the traces the framework already produces.

> **Golden Rule**
> 
> Pin the framework version and upgrade on purpose with tests. Agent frameworks change quickly.

---

## 8. Interview Questions

These questions check whether you understand the purpose of an agent framework.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an agent framework? | A library with the loop and state and tool handling and other agent machinery ready made. |
| What do frameworks not give you? | Good prompts and tools and business rules and evaluation and cost control. |
| What are the main families? | Graphs and workflows and agent loop SDKs and role based teams. |
| Why keep business logic outside framework code? | So the framework can be replaced without rewriting the valuable parts. |
| Why learn to build agents by hand first? | To understand and debug what the framework does underneath. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Frameworks provide the loop and state and checkpoints and approval and tracing.
- You still provide prompts and tools and rules and evaluation.
- Three families cover most frameworks. Graphs and loop SDKs and role based teams.
- Keep business logic in plain functions that any framework can call.
- Pin versions because frameworks change quickly.

### 9.2 What Comes Next

A framework is not always the right choice. The next lesson **Building Custom Agents vs Using Frameworks** shows how to decide.

