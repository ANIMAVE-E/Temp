# Worker Agents

*AI Engineer › LangGraph › Multi-Agent Systems* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/worker-agents

Supervisor Agent covered the decision about who works next. Worker agents are the specialists that receive the work. The whole system can only be as good as its workers. So designing a worker well matters as much as designing the supervisor.

A worker agent is not a special LangGraph class. It is an ordinary agent built from what you already know. It has its own state and nodes and tools and prompt. What makes it a worker is how it is used. It takes one task from a supervisor and returns one clear result.

![A worker agent its own prompt tools and logic reporting a result back to the supervisor](../images/worker-agents/1786088557482-182179306.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's research worker also started answering light coding questions whenever they came up. Its prompt grew and its answers got worse for both research and code. They cut its prompt and tools back to research only. They also made it reply OUT_OF_SCOPE for anything else so the supervisor could send the task elsewhere. Research quality went back up.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A worker that takes on work outside its specialty dilutes its prompt and tool list. That removes the main reason for having specialists. A worker that returns long or messy output causes a second problem. The supervisor then has to read and interpret it and that costs tokens and causes wrong routing.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A good worker is narrow and returns a short clear result. It says plainly when a task is not for it. Then the supervisor can rely on it and route around it when needed.

---

## 2. Core Concepts

### 2.1 A worker is a complete agent in its own right

Every worker has its own state and its own system prompt as in Module 8. It has its own tools as in Module 9. All of them are focused on one specialty. Usually the worker is a small tool calling loop. The model calls tools until it has an answer.

### 2.2 Narrow scope deep competence

A good worker does not try to handle anything outside its specialty. Its prompt says what it does and also what it does not do. Give it only the tools its specialty needs. A smaller tool list makes tool choice more accurate.

### 2.3 Reporting a result back clearly

Return a short result that the supervisor can use directly. Do not return the worker's whole internal message history. A common shape is a status such as done or out_of_scope plus the answer. Structured output makes this reliable. Hiding the worker's internal steps from the supervisor also keeps the supervisor's context small.

### 2.4 Workers can themselves use subgraphs

A complex worker can itself be built from several subgraphs using Module 15's composition patterns. To the supervisor it is still one node that takes a task and returns a result.

| Worker Design Element | Where Covered Earlier |
|---|---|
| Focused system prompt | Module 8 Prompt Engineering |
| Only the tools it needs | Module 9 Tool Calling |
| Message history inside the worker | Module 6 Messages |
| Internal composition | Module 15 Subgraphs |
| A clear result shape | Structured output covered fully in Module 19 |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow designing a worker agent**
> 
> - Write down the worker's one specialty and what it must refuse.
> - Write a focused system prompt that says both.
> - Give it only the tools its specialty needs.
> - Define the result it returns such as status and answer.
> - Test it on its own with in-scope and out-of-scope tasks.
> - Wrap it in a node that reads the task from the supervisor's state and writes back only the result.

![Good worker design a narrow clear scope and its own focused system prompt](../images/worker-agents/1786088559503-664619670.png)

---

## 4. Architecture & System Design

### 4.1 Depth over breadth

A worker trades breadth for depth on purpose. It is narrow so it can be very good at one thing.

### 4.2 Context isolation

Each worker keeps its own message history while it works. That history can hold tool calls and tool results and retries. None of it needs to reach the supervisor. The worker's wrapper node returns only the final answer into shared state. This keeps the supervisor's prompt short and makes its decisions more reliable. It also lets two workers use different models. A cheap model can handle simple lookups and a stronger model can handle hard reasoning.

### 4.3 Declining is a feature

When a worker gets a task it cannot do well it should say so in a fixed way. A status of out_of_scope is easy for the supervisor to read. The supervisor can then try another worker or ask the user. A worker that guesses an answer outside its specialty is worse than one that declines because the mistake travels further before anyone notices.

---

## 5. Examples

### 5.1 A simple example

A maths worker with its own system prompt that returns a status and an answer. It is tested on its own before any supervisor uses it. Section 11 builds this.

### 5.2 A slightly bigger example

A writing worker that calls a tool inside its own loop. A helper function returns only its final answer. Section 6 shows the code.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A legal document assistant has a contract review worker. Its prompt covers only flagging certain clause types such as indemnity and termination. It has one tool that looks up a clause library. It does not give general legal advice and returns out_of_scope for such questions. The supervisor sends those to a human lawyer queue instead.

---

## 6. Code Implementation

A writing worker built as a small tool calling loop. It has its own system prompt and one tool. The run_writing_worker helper returns only the final answer and not the internal messages. You need an OPENAI_API_KEY to run it.

```python
from typing import Annotated, TypedDict
from langchain_core.messages import HumanMessage, SystemMessage
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START
from langgraph.graph.message import add_messages
from langgraph.prebuilt import ToolNode, tools_condition

@tool
def lookup_word_count_limit(document_type: str) -> str:
    """Look up the recommended word count range for a document type such as blog or email."""
    limits = {"blog": "800 to 1200 words", "email": "150 to 300 words"}
    return limits.get(document_type.lower(), "no specific limit")

tools = [lookup_word_count_limit]
model = ChatOpenAI(model="gpt-4o-mini", temperature=0).bind_tools(tools)

WRITING_SYSTEM_PROMPT = SystemMessage(content=(
    "You are a writing specialist. You help plan, draft and refine written content. "
    "Use the lookup_word_count_limit tool when length matters. "
    "If a request is about code or maths, reply only with: OUT_OF_SCOPE"
))

class WorkerState(TypedDict):
    messages: Annotated[list, add_messages]

def call_model(state: WorkerState) -> dict:
    response = model.invoke([WRITING_SYSTEM_PROMPT] + state["messages"])
    return {"messages": [response]}

builder = StateGraph(WorkerState)
builder.add_node("call_model", call_model)
builder.add_node("tools", ToolNode(tools))
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", tools_condition)
builder.add_edge("tools", "call_model")
writing_worker = builder.compile()

def run_writing_worker(task: str) -> str:
    result = writing_worker.invoke({"messages": [HumanMessage(content=task)]})
    return result["messages"][-1].content

print(run_writing_worker("How long should a blog post about Indian railways be?"))

```

A typical run prints a line like this. The exact wording will differ.

```python
Aim for 800 to 1200 words.
```

Inside the worker the model first called lookup_word_count_limit with document_type set to blog. The tool returned 800 to 1200 words. The model then wrote the final reply. The worker uses add_messages from Module 6 for its own history. Only the final text leaves the worker.

---

## 7. Libraries & Ecosystem

- Nodes and prompts and tools from Modules 3 and 8 and 9. These are the building blocks of every worker.
- ToolNode and tools_condition from langgraph.prebuilt for the worker's own tool loop.
- create_agent from LangChain 1.x which builds the same tool calling loop in one call if you do not need a custom graph.
- with_structured_output to give the worker a fixed result shape.
- Module 15's subgraph patterns for workers that need several internal stages.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A narrow worker does its specialty better than a broad generalist.
- Each worker can be built and tested and improved on its own.
- Workers can use different models so cost matches difficulty.
- No new LangGraph concepts are needed beyond what the course already covered.

### 8.2 Limitations

- A worker that drifts beyond its scope undermines the whole system.
- Keeping result formats consistent across many workers built by different people takes effort. A shared result model helps.
- Hiding a worker's internal steps from the supervisor means you need tracing to debug it. Module 21 covers observability.

### 8.3 Alternatives to consider

Some specialists do not execute tasks at all. Planner Agent the next topic covers a specialist whose job is to break a task into steps before any worker runs.

---

## 9. Best Practices

- Scope every worker's prompt narrowly and say what it should not handle as well as what it should.
- Give each worker only the tools it needs.
- Return a short result with a status. Do not return the whole internal message history.
- Test each worker on its own with in-scope and out-of-scope tasks before plugging it into a supervisor.

---

## 10. Real Company Usage

Anthropic's 2025 post on its multi-agent research system describes this design. Each subagent searches with its own context window and tools and returns condensed findings to the lead agent. The lead agent never sees all the raw search results.

LangChain's multi-agent documentation makes the same point. It recommends deciding what each agent passes back to the rest of the system and often returning only the final answer.

Teams that run many workers usually keep a shared result model for all of them. They also track each worker's quality on its own test set so a drop in one specialist is caught early.

---

## 11. Hands-on Project

Here is a maths worker that returns a status and an answer through structured output. It is tested on its own with one in-scope and one out-of-scope task. The math_worker_node function shows how the same worker plugs into the supervisor state from the previous lesson. You need an OPENAI_API_KEY to run it.

```python
from typing import Literal
from pydantic import BaseModel, Field
from langchain_core.messages import HumanMessage, SystemMessage
from langchain_openai import ChatOpenAI

class WorkerResult(BaseModel):
    status: Literal["done", "out_of_scope"]
    answer: str = Field(description="The final answer, or one line saying why the task is out of scope")

MATH_SYSTEM_PROMPT = SystemMessage(content=(
    "You are a maths specialist. You only solve calculations and maths word problems. "
    "Show the key step and the final number. "
    "For anything else set status to out_of_scope and say why in one line."
))

model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
math_model = model.with_structured_output(WorkerResult)

def math_worker(task: str) -> WorkerResult:
    return math_model.invoke([MATH_SYSTEM_PROMPT, HumanMessage(content=task)])

def math_worker_node(state: dict) -> dict:
    result = math_worker(state["request"])
    return {"outputs": [f"[math_specialist:{result.status}] {result.answer}"]}

for task in ["What is 18% GST on a bill of 2450 rupees?", "Write a short poem about the monsoon"]:
    result = math_worker(task)
    print(result.status, "|", result.answer)

print(math_worker_node({"request": "What is 18% GST on a bill of 2450 rupees?"}))

```

A typical run prints the following. The wording of each answer will differ.

```python
done | 18% of 2450 = 0.18 x 2450 = 441 rupees
out_of_scope | I only handle maths questions.
{'outputs': ['[math_specialist:done] 18% of 2450 = 0.18 x 2450 = 441 rupees']}
```

The worker answered the GST question and declined the poem with a clear status. The node wrapper wrote one short line into outputs which is all the supervisor needs. Try adding a check in the supervisor that sends any out_of_scope result to a different specialist.

---

## 12. Production Tips & Debugging

- Test every worker against out-of-scope requests and check that it declines with the agreed status.
- Review each worker's prompt as carefully as you would a standalone agent's prompt.
- Trace the worker's internal steps even though the supervisor never sees them. You will need them to debug wrong answers.
- Track quality per worker so you can see which specialist is getting worse.

> **Common mistake**
> 
> Letting a worker quietly attempt a task outside its specialty because it seems close enough. Or returning the worker's full message history to the supervisor. The first erodes the worker's focus. The second bloats the supervisor's context and makes routing worse.

---

## 13. Summary

A worker agent is a complete focused specialist built from what this course has already covered. It is narrow on purpose and returns one clear result.

- It declines out-of-scope tasks with a clear status so the supervisor can reroute.
- It keeps its internal steps to itself and returns only the final result.
- Test each worker on its own like any standalone agent.
- The next topic Planner Agent covers a specialist that breaks a task into a plan instead of doing it.

