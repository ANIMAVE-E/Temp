# Live Responses

*AI Engineer › LangGraph › Streaming* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/live-responses

Every earlier topic in this module covered one piece. Tokens and state snapshots and node updates and combined modes and friendly labels each had a topic. Live responses is the capstone that pulls them together into the experience users know from modern AI chat products.

This closes out the Streaming module by combining live token text for the model's own reply with friendly progress messages for any tool calls or intermediate steps happening along the way exactly what a genuinely production-quality chat interface needs.

![Every streaming piece combined tokens progress and tool activity into one complete live chat experience](../images/live-responses/1786087508532-690804415.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's early chat interface streamed tokens nicely but went completely silent and unresponsive-feeling during a tool call since only the final model text was streamed not the tool activity in between. Combining token streaming with progress updates for tool calls fixed this showing "Looking that up..." during the gap keeping the interface feeling alive throughout.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A chat interface streaming only model tokens goes silent during any tool call or intermediate step breaking the live responsive feeling exactly during moments that might take longer than a plain text reply.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Live responses combine token streaming and progress updates into one seamless experience keeping an interface feeling alive and responsive through every part of a graph's execution not just the final text reply.

---

## 2. Core Concepts

### 2.1 Combining every streaming piece from this module

A complete live response interface passes stream_mode as a list. Token text comes through messages mode and step or tool progress comes through updates mode with friendly labels.

### 2.2 Showing tool activity not just model text

When a tool calling node from Module 9 runs a live response interface shows a friendly message for that activity such as Checking your order... so the experience stays continuous even when the model itself is not generating text.

### 2.3 Handling the full tool-calling loop smoothly

A tool calling graph loops between the model and the tool node until the model answers without calling a tool (the tool selection routing from Module 5 and the ToolNode loop from Module 9). A live response interface needs to handle every turn of that loop and not just the last one.

### 2.4 A genuinely complete production-ready pattern

This topic is deliberately the synthesis of everything in this module live text friendly progress tool activity combined into the exact experience a real polished production chat product needs.

| Streaming Piece | Role in a Live Response |
|---|---|
| Token streaming (messages) | Live text as the model writes its reply, filtered to the model node |
| Updates from the model node | Tool calls the model just decided on, turned into friendly labels before the tools run |
| Updates from the tools node | Tool results arrived, useful for logs but usually not shown as text |

### 2.5 The messages stream is not only model text

The messages mode also emits whole messages that other nodes add to state. In a tool loop that includes the ToolMessage from the tools node with the raw tool output. If you print everything the user sees Order ORD-4471 is out for delivery glued into the reply. Always check metadata["langgraph_node"] and print text only from the model node.

### 2.6 Show the label before the tool runs

The updates event from the tools node arrives after the tool has finished so a label shown then fills no gap at all. The right moment is the updates event from the model node. Its last message holds tool_calls which tells you which tools are about to run so you can show Checking your order... while they work.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a complete live response**
> 
> - Stream with stream_mode=["messages", "updates"] so one run feeds both.
> - For messages events forward the text only when metadata["langgraph_node"] is the model node and the text is not empty.
> - For updates events from the model node read the last message's tool_calls and show a friendly label for each one before the tools run.
> - Repeat for every turn of the model and tool loop until the model answers without a tool call.

![Token streaming progress updates and tool activity all combining into one live response](../images/live-responses/1786087510675-137060780.png)

---

## 4. Architecture & System Design

### 4.1 A truly seamless experience

The goal is a genuinely seamless experience where a user never sees a silent unexplained gap whether the model is generating text or a tool is actively running.

---

## 5. Examples

### 5.1 A simple example

A plain model node streamed with both modes and no tools yet. GenericFakeChatModel makes it runnable offline.

```python
from langchain_core.language_models.fake_chat_models import GenericFakeChatModel
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, START, END, MessagesState

model = GenericFakeChatModel(messages=iter([AIMessage(content="UPI payments settle in seconds")]))

def call_model(state: MessagesState) -> dict:
    return {"messages": [model.invoke(state["messages"])]}

builder = StateGraph(MessagesState)
builder.add_node("call_model", call_model)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", END)
graph = builder.compile()

print("Assistant: ", end="")
for mode, payload in graph.stream(
    {"messages": [("human", "How fast is UPI?")]},
    stream_mode=["messages", "updates"],
):
    if mode == "messages":
        chunk, metadata = payload
        if chunk.text:
            print(chunk.text, end="", flush=True)
    else:
        print(f"\n[done: {list(payload)}]")
```

Output: Assistant: UPI payments settle in seconds and then [done: ['call_model']] on the next line. The text arrives token by token from the messages stream and the done line comes from the updates stream once the node finishes.

### 5.2 A slightly bigger example

A small order tracking flow with a tool step. The label is shown when the tool call is decided and only the reply node's tokens are printed.

```python
from langchain_core.language_models.fake_chat_models import GenericFakeChatModel
from langchain_core.messages import AIMessage
from langchain_core.tools import tool
from langgraph.prebuilt import ToolNode
from langgraph.graph import StateGraph, START, END, MessagesState

@tool
def get_order_status(order_id: str) -> str:
    """Look up the current status of an order."""
    return f"Order {order_id} is out for delivery"

writer = GenericFakeChatModel(messages=iter([AIMessage(content="Good news, it arrives today")]))

def plan(state: MessagesState) -> dict:
    call = {"name": "get_order_status", "args": {"order_id": "ORD-4471"}, "id": "call_1"}
    return {"messages": [AIMessage(content="", tool_calls=[call])]}

def reply(state: MessagesState) -> dict:
    return {"messages": [writer.invoke(state["messages"])]}

builder = StateGraph(MessagesState)
builder.add_node("plan", plan)
builder.add_node("tools", ToolNode([get_order_status]))
builder.add_node("reply", reply)
builder.add_edge(START, "plan")
builder.add_edge("plan", "tools")
builder.add_edge("tools", "reply")
builder.add_edge("reply", END)
graph = builder.compile()

TOOL_LABELS = {"get_order_status": "Checking your order..."}

print("Assistant: ", end="")
for mode, payload in graph.stream(
    {"messages": [("human", "Where is my order ORD-4471?")]},
    stream_mode=["messages", "updates"],
):
    if mode == "messages":
        chunk, metadata = payload
        if metadata["langgraph_node"] == "reply" and chunk.text:
            print(chunk.text, end="", flush=True)
    else:
        for node_name, update in payload.items():
            last = update["messages"][-1]
            for call in getattr(last, "tool_calls", []):
                print(f"[{TOOL_LABELS.get(call['name'], 'Working on it...')}]", end=" ", flush=True)
print()
```

Output: Assistant: [Checking your order...] Good news, it arrives today. The plan node stands in for a model that decides to call a tool (fake chat models cannot stream tool calls) so this runs offline. If you printed every messages item without the node filter you would also see the raw tool result Order ORD-4471 is out for delivery inside the answer.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer support chat widget combined live token streaming for the assistant's replies with friendly progress messages "Checking your order..." "Looking up shipping details..." during any tool call giving customers a continuously engaging experience with zero unexplained silent pauses anywhere in the interaction.

---

## 6. Code Implementation

A complete live response for a model and tool loop. Text comes only from the call_model node and a label appears as soon as that node returns a tool call.

```python
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, START, MessagesState

@tool
def get_order_status(order_id: str) -> str:
    """Look up the current status of an order."""
    return f"Order {order_id} is out for delivery"

tools = [get_order_status]
model = ChatOpenAI(model="gpt-4o-mini").bind_tools(tools)

def call_model(state: MessagesState) -> dict:
    return {"messages": [model.invoke(state["messages"])]}

builder = StateGraph(MessagesState)
builder.add_node("call_model", call_model)
builder.add_node("tools", ToolNode(tools))
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", tools_condition)
builder.add_edge("tools", "call_model")
graph = builder.compile()

TOOL_LABELS = {"get_order_status": "Checking your order..."}

for stream_type, payload in graph.stream(
    {"messages": [("human", "Where is my order ORD-4471?")]},
    stream_mode=["messages", "updates"],
):
    if stream_type == "messages":
        chunk, metadata = payload
        if metadata["langgraph_node"] == "call_model" and chunk.text:
            print(chunk.text, end="", flush=True)
    elif stream_type == "updates":
        for node_name, update in payload.items():
            if node_name != "call_model":
                continue
            for call in update["messages"][-1].tool_calls:
                print(f"\n[{TOOL_LABELS.get(call['name'], 'Working on it...')}]")
print()
```

This block needs an OPENAI_API_KEY. A typical run prints [Checking your order...] on its own line and then streams a reply such as Your order ORD-4471 is out for delivery. The label appears as soon as the model finishes deciding on the tool call and before the tool runs.

---

## 7. Libraries & Ecosystem

- graph.stream and graph.astream with stream_mode=["messages", "updates"] are the core mechanism from Graph Streaming.
- MessagesState and ToolNode and tools_condition from Module 6 and Module 9 provide the tool calling loop a live response has to reflect.
- A tool name to label mapping in the style of Progress Updates turns tool calls into user facing text.
- LangChain's create_agent builds the same model and tool loop for you and can be streamed the same way.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Produces a genuinely seamless professional chat experience with no unexplained silent gaps.
- Combines every streaming concept from this module into one cohesive production-ready pattern.
- Handles the full tool-calling loop gracefully not just a simple single model reply.

### 8.2 Limitations

- Genuinely more implementation complexity than a simple invoke call justified by the meaningfully better user experience.
- Requires keeping the friendly-label mapping maintained as tools and nodes evolve exactly the ongoing maintenance noted in the previous topic.
- The messages stream mixes model tokens with whole messages from other nodes (like ToolMessages) so the consumer must filter carefully.

### 8.3 Alternatives to consider

For exposing this exact live response pattern over a real production web API rather than a local script Module 23 APIs later in this course covers building a proper streaming backend endpoint.

---

## 9. Best Practices

- Combine token and progress streaming for any production chat interface never leaving a silent gap during a tool call.
- Test the complete interface against a genuinely multi-step multi-tool-call conversation not just a simple single-reply case.
- Keep friendly labels updated as new tools or nodes are added to the underlying graph.

---

## 10. Real Company Usage

Products like ChatGPT and Perplexity set the expectation here. While a search or tool runs they show a short status such as Searching the web and then stream the answer as it is written.

LangChain's open source Agent Chat UI renders a LangGraph agent this way. It streams the reply token by token and shows each tool call as its own item in the chat as it happens.

Building the same feel yourself in LangGraph comes down to the filtering and timing rules in this lesson: text only from the model node and labels as soon as a tool call is decided.

---

## 11. Hands-on Project

Here is a working complete live response handling a multi-tool-call conversation with friendly progress throughout.

```python
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, START, MessagesState

@tool
def check_weather(city: str) -> str:
    """Check the current weather for a city."""
    return f"{city}: 26C, partly cloudy"

@tool
def check_flight_status(flight_number: str) -> str:
    """Check the status of a flight."""
    return f"Flight {flight_number} is on time"

tools = [check_weather, check_flight_status]
model = ChatOpenAI(model="gpt-4o-mini").bind_tools(tools)

def call_model(state: MessagesState) -> dict:
    return {"messages": [model.invoke(state["messages"])]}

builder = StateGraph(MessagesState)
builder.add_node("call_model", call_model)
builder.add_node("tools", ToolNode(tools))
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", tools_condition)
builder.add_edge("tools", "call_model")
graph = builder.compile()

TOOL_LABELS = {
    "check_weather": "Checking the weather...",
    "check_flight_status": "Checking your flight...",
}

started = False
for stream_type, payload in graph.stream(
    {"messages": [("human", "What's the weather in Chennai and is flight AI202 on time?")]},
    stream_mode=["messages", "updates"],
):
    if stream_type == "messages":
        chunk, metadata = payload
        if metadata["langgraph_node"] == "call_model" and chunk.text:
            if not started:
                print("Assistant: ", end="")
                started = True
            print(chunk.text, end="", flush=True)
    elif stream_type == "updates":
        for node_name, update in payload.items():
            if node_name == "call_model":
                for call in update["messages"][-1].tool_calls:
                    print(f"[{TOOL_LABELS.get(call['name'], 'Working on it...')}]")
print()
```

Run this script with an OPENAI_API_KEY set. Usually the model calls both tools in one turn so you see [Checking the weather...] and [Checking your flight...] first. Then the final answer streams after Assistant: as live tokens. The raw tool results never reach the screen because the loop prints text only from call_model. The exact wording of the answer changes from run to run.

---

## 12. Production Tips & Debugging

- Test against a conversation that triggers several tool calls (including parallel ones) and check that each label appears before its tool runs.
- Keep the friendly-label mapping synchronized with the graph's actual tool and node set as it evolves.
- Measure real user-perceived responsiveness not just raw total latency when evaluating whether this pattern is working well.
- Expect text before tool calls. Some models write a short sentence like Let me check before calling a tool so decide whether to show it or hide it.
- In a web server use graph.astream and forward events over server sent events or a WebSocket. Module 23 APIs covers this.

> **Common mistake**
> 
> Printing every item from the messages stream as the assistant's reply. The tools node also appears in that stream as a ToolMessage so raw tool output such as Order ORD-4471 is out for delivery gets glued into the answer. The other classic slip is showing Looking that up... on the tools update which arrives only after the tool has already finished.

---

## 13. Summary

Live responses combine token streaming and friendly progress updates into one seamless chat experience. They are the synthesis of everything covered in this module.

- Show live text only from the model node and show a friendly label as soon as the model decides to call a tool.
- Filter the messages stream by metadata["langgraph_node"] because it also carries ToolMessages with raw tool output.
- Handle the full tool-calling loop gracefully keeping the interface responsive throughout.
- This completes the Streaming module. The next module Parallel Execution covers running multiple parts of a graph simultaneously for genuine performance benefit.

