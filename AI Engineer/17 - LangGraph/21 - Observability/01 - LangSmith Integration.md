# LangSmith Integration

*AI Engineer › LangGraph › Observability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/langsmith-integration

Module 20 Error Handling covered making a graph resilient to failure. This module covers the complementary need: seeing what a graph is actually doing. It starts with LangSmith the observability platform built by the LangChain team for LangChain and LangGraph applications.

The useful thing about LangSmith is how little it asks of existing code. Setting a few environment variables turns on full tracing for an already built graph. No changes are needed in the nodes edges or state definitions you wrote earlier in this course.

![A LangGraph run traced automatically every node tool call and model call visible](../images/langsmith-integration/1786091139266-642182414.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team debugging an unexpected agent response had only print statements scattered through their nodes. They could not see the full picture of a multi-step tool-calling run: which tool was chosen with which arguments and what the model saw before answering. Enabling LangSmith tracing with environment variables gave them one trace per run with every node tool call and model response and their inputs outputs latency and token counts.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A multi-step graph produces a lot of internal activity. Rebuilding what happened in one specific run from scattered print statements is slow and often impossible once the run is over.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> LangSmith records every run automatically with almost no code changes. An opaque multi-step run becomes a record you can open search and share after the fact.

---

## 2. Core Concepts

### 2.1 Enabled through environment variables

Setting LANGSMITH_TRACING=true and LANGSMITH_API_KEY turns on tracing for the whole application. Older tutorials use LANGCHAIN_TRACING_V2 and LANGCHAIN_API_KEY. The SDK still reads those names as a fallback but the LANGSMITH_ names are the current ones. If your account is in the EU region also set LANGSMITH_ENDPOINT to the EU API address shown in your LangSmith settings.

### 2.2 Automatic comprehensive tracing

Once enabled every graph run node execution LangChain model call and tool call is captured with its inputs outputs timing and errors. Calls made through LangChain components are traced automatically. A raw SDK call such as openai.OpenAI().chat.completions.create inside a node only shows up as part of the node unless you wrap the client with langsmith.wrappers.wrap_openai or decorate your own function with @traceable.

### 2.3 Organizing traces by project

LANGSMITH_PROJECT sends traces to a named project. If it is not set traces go to a project called default. Teams usually keep one project per application and environment so development noise never mixes with production traffic.

### 2.4 Tags and metadata for finding runs later

The config you pass to invoke can carry run_name tags and metadata. LangSmith stores them on the trace so you can later filter for one customer_id or one release tag. This is how a support engineer finds the exact conversation a customer complained about.

### 2.5 Tracing runs in the background

Trace data is sent by a background thread in batches so your graph does not wait for LangSmith. In a long running server this is invisible. In a short script or a serverless function the process can exit before the batch is sent. Call wait_for_all_tracers() from langchain_core.tracers.langchain before exiting to flush it.

| Environment variable | Purpose |
|---|---|
| LANGSMITH_TRACING | Turns tracing on or off (older name LANGCHAIN_TRACING_V2) |
| LANGSMITH_API_KEY | Authenticates with LangSmith (older name LANGCHAIN_API_KEY) |
| LANGSMITH_PROJECT | Sends traces to a named project (older name LANGCHAIN_PROJECT) |
| LANGSMITH_ENDPOINT | Points to a different API address such as the EU region or a self-hosted install |
| LANGSMITH_HIDE_INPUTS and LANGSMITH_HIDE_OUTPUTS | Stops inputs or outputs from being sent when they hold sensitive data |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow enabling LangSmith tracing**
> 
> - Sign up for LangSmith and create an API key in its settings page.
> - Set LANGSMITH_TRACING LANGSMITH_API_KEY and LANGSMITH_PROJECT as environment variables.
> - Run your existing LangGraph application exactly as before with no code changes.
> - Open the project in the LangSmith web interface and click a run to see its tree of node model and tool steps.

![A few environment variables turning on tracing no code changes needed](../images/langsmith-integration/1786091141516-585707111.png)

---

## 4. Architecture & System Design

### 4.1 Tracing sits underneath not inside node logic

LangSmith's tracing works through LangChain's callback system. LangGraph passes a tracer down to every node and every LangChain component it calls. The nodes you built earlier in this course never need to know they are being observed.

The trace tree mirrors the graph. The top run is the graph invoke. Under it sits one run per node execution and under a node sit the model calls tool calls and @traceable functions it made. When a loop runs a node three times you see three separate child runs in order which is exactly what you need when an agent goes round its tool loop more often than expected.

---

## 5. Examples

### 5.1 A simple example

A minimal graph run with a run_name tags and metadata. With the environment variables unset it runs normally and prints Tracing enabled: False. With them set the same run appears in LangSmith under the name ticket-classifier and can be filtered by customer_id.

```python
from typing import TypedDict
from langsmith.utils import tracing_is_enabled
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    ticket: str
    priority: str

def classify(state: State) -> dict:
    urgent = "refund" in state["ticket"].lower()
    return {"priority": "high" if urgent else "normal"}

builder = StateGraph(State)
builder.add_node("classify", classify)
builder.add_edge(START, "classify")
builder.add_edge("classify", END)
graph = builder.compile()

print("Tracing enabled:", tracing_is_enabled())
result = graph.invoke(
    {"ticket": "Refund not received for order 881", "priority": ""},
    config={
        "run_name": "ticket-classifier",
        "tags": ["support", "v2"],
        "metadata": {"customer_id": "C-1042", "channel": "whatsapp"},
    },
)
print(result)
```

Run without LangSmith variables the output is Tracing enabled: False and then {'ticket': 'Refund not received for order 881', 'priority': 'high'}. Nothing in the graph changes when tracing is switched on. Only the config adds searchable labels.

### 5.2 A slightly bigger example

Plain Python helpers inside a node are not LangChain components so LangSmith cannot see them on their own. The @traceable decorator turns each helper into its own child run under the node. wait_for_all_tracers() flushes pending traces before a short script exits.

```python
from typing import TypedDict
from langsmith import traceable
from langchain_core.tracers.langchain import wait_for_all_tracers
from langgraph.graph import StateGraph, START, END

@traceable(run_type="retriever", name="fetch_order")
def fetch_order(order_id: str) -> dict:
    return {"order_id": order_id, "status": "out for delivery", "city": "Pune"}

@traceable(name="format_reply")
def format_reply(order: dict) -> str:
    return f"Order {order['order_id']} is {order['status']} in {order['city']}"

class State(TypedDict):
    order_id: str
    reply: str

def answer(state: State) -> dict:
    order = fetch_order(state["order_id"])
    return {"reply": format_reply(order)}

builder = StateGraph(State)
builder.add_node("answer", answer)
builder.add_edge(START, "answer")
builder.add_edge("answer", END)
graph = builder.compile()

print(graph.invoke({"order_id": "ORD-9021", "reply": ""})["reply"])
wait_for_all_tracers()
```

It prints Order ORD-9021 is out for delivery in Pune. With tracing on the answer node shows two children in LangSmith: fetch_order marked as a retriever and format_reply. With tracing off @traceable does nothing and the functions behave like normal Python.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer support platform can enable LangSmith tracing across its production deployment and attach customer_id and conversation_id as metadata on every run. When a customer reports a confusing reply the engineer filters by that id and sees exactly what the agent did at every step without building any custom logging infrastructure.

---

## 6. Code Implementation

A standard LangGraph application with LangSmith tracing enabled purely through environment variables. Set them in your shell or a .env file and never hard code a real key in source code.

```bash
export LANGSMITH_TRACING=true
export LANGSMITH_API_KEY="lsv2_your_key_here"
export LANGSMITH_PROJECT="my-support-agent"
export OPENAI_API_KEY="sk-your_key_here"
```

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    question: str
    answer: str

def answer_node(state: State) -> dict:
    response = model.invoke(state["question"])
    return {"answer": response.content}

builder = StateGraph(State)
builder.add_node("answer_node", answer_node)
builder.add_edge(START, "answer_node")
builder.add_edge("answer_node", END)

graph = builder.compile()
result = graph.invoke({"question": "What is LangSmith?", "answer": ""})
print(result["answer"])
```

The Python file contains no tracing code at all. Run it once with the variables exported and the run appears in the my-support-agent project at smith.langchain.com with the answer_node step and the ChatOpenAI call nested inside it including the prompt the response and the token usage.

---

## 7. Libraries & Ecosystem

- The langsmith Python package which LangChain already installs and which provides traceable tracing_context and the Client for reading runs.
- The LANGSMITH_TRACING LANGSMITH_API_KEY and LANGSMITH_PROJECT environment variables which are the whole setup for LangChain and LangGraph code.
- langsmith.wrappers.wrap_openai for tracing raw OpenAI SDK calls made outside LangChain.
- The LangSmith web interface at smith.langchain.com for viewing filtering and sharing traces.
- Open source alternatives such as Langfuse and Arize Phoenix which also accept LangChain callbacks or OpenTelemetry data.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Requires almost no code changes to an already built LangGraph application.
- Gives automatic visibility into every node LangChain model call and tool call with inputs outputs latency and tokens.
- Built by the LangChain team so it understands LangGraph's node and loop structure.

### 8.2 Limitations

- A hosted third-party service. Sensitive data needs the hide inputs and outputs settings or a self-hosted deployment and a check of its data handling policies.
- Sending trace data adds a small overhead and costs money at high volume. A sampling rate setting (LANGSMITH_TRACING_SAMPLING_RATE) can trace only a fraction of production runs.
- Calls outside LangChain need wrap_openai or @traceable to show up in detail.

### 8.3 Alternatives to consider

To see a graph's static structure instead of what happened in one run Graph Visualization the next topic in this module covers that complementary capability.

---

## 9. Best Practices

- Enable LangSmith tracing from the start of development and not as an afterthought once problems appear.
- Use separate projects for development staging and production.
- Attach ids such as customer_id thread_id and release version as metadata so runs can be found later.
- Check a LangSmith trace first when an agent behaves in a confusing way.

---

## 10. Real Company Usage

LangChain's own published case studies describe companies such as Klarna and Elastic using LangGraph and LangSmith in production for customer support and security assistants. Treat vendor case studies as marketing but they show the typical use: tracing and evaluating agents that serve real users.

Teams commonly organise LangSmith projects by application and environment so an issue can be found quickly.

Support and engineering teams use metadata filters to pull up the trace of one customer's conversation and replay exactly what the agent did.

---

## 11. Hands-on Project

Here is a working tool-calling graph with LangSmith tracing enabled through the same environment variables. Every step of the tool loop is recorded without any tracing code in the graph.

```python
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, MessagesState, START
from langgraph.prebuilt import ToolNode, tools_condition

@tool
def check_order_status(order_id: str) -> str:
    """Check the status of an order."""
    return f"Order {order_id} is out for delivery"

tools = [check_order_status]
model = ChatOpenAI(model="gpt-4o-mini").bind_tools(tools)

def call_model(state: MessagesState) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(MessagesState)
builder.add_node("call_model", call_model)
builder.add_node("tools", ToolNode(tools))
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", tools_condition)
builder.add_edge("tools", "call_model")

graph = builder.compile()
result = graph.invoke(
    {"messages": [("human", "Where is order ORD-9021?")]},
    config={"run_name": "order-status-agent", "metadata": {"customer_id": "C-77"}},
)
print(result["messages"][-1].content)
```

Run this script with LangSmith and OpenAI keys exported then open the run named order-status-agent. The trace shows the first call_model step where the model asks for check_order_status then the tools step with the tool input and output then the second call_model step with the final answer. All of it appears in one navigable tree with zero tracing code in the graph itself.

---

## 12. Production Tips & Debugging

- Enable tracing in every environment and not only for occasional manual debugging.
- Use a separate LANGSMITH_PROJECT per environment so traces stay easy to filter.
- Hide inputs and outputs or sample traces when the data is sensitive or the volume is high.
- Call wait_for_all_tracers() at the end of short scripts and serverless handlers so the last traces are not lost.

> **Common mistake**
> 
> Debugging a confusing multi-step agent with scattered print statements when a few environment variables would have recorded the whole run. A second common mistake is hard coding a real API key in os.environ lines inside the script where it ends up in Git.

---

## 13. Summary

LangSmith gives automatic tracing for a LangGraph application through environment variables alone with no changes to already built graphs.

- Every node LangChain model call and tool call in a run becomes visible in one place.
- Use LANGSMITH_ variable names and attach tags and metadata so runs can be found later.
- The next topic Graph Visualization covers seeing a graph's static structure which complements per-run tracing.

