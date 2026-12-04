# ToolMessage

*AI Engineer › LangGraph › Messages* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/toolmessage

AIMessage covered the model requesting a tool through its tool_calls field. ToolMessage is the next piece. It represents what actually happened when that tool ran. Its real result is added back into the conversation so the model can read it.

This is how LangGraph's prebuilt ToolNode from the earlier Tool Node topic sends a tool's output back to the model. Understanding ToolMessage directly makes that whole tool-calling loop much clearer.

![A tool running its result wrapped as ToolMessage the model reading it on the next call](../images/toolmessage/1786065466459-692540107.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer ran a tool by hand and appended its plain result string to the messages list. LangChain turned that string into a HumanMessage so the API call failed with an error saying the assistant message with tool_calls must be followed by tool messages responding to each tool_call_id. Switching to a proper ToolMessage carrying the matching tool_call_id fixed it and also told the model which of its two requests each result answered.

### 1.2 The business problem

> 💡 **The business problem**
> 
> When a model requests more than one tool at once a plain unlabeled result string cannot tell the model which specific request it answers causing confusion about what happened.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> ToolMessage links a tool's result back to the exact request that triggered it keeping multi-tool conversations unambiguous.

---

## 2. Core Concepts

### 2.1 ToolMessage carries a tool's actual result

After a tool function runs its return value is wrapped in a ToolMessage added to the conversation exactly like a HumanMessage or AIMessage.

### 2.2 tool_call_id links back to the request

A ToolMessage's tool_call_id field must equal the id from the original AIMessage's tool_calls entry. This tells the model precisely which request this result answers. It is a required argument so ToolMessage(content="...") without it fails straight away. Every tool call needs exactly one ToolMessage before the next model call or the provider returns an error.

### 2.3 LangGraph's ToolNode builds these automatically

The prebuilt ToolNode from the earlier Tool Node topic handles constructing correctly linked ToolMessage objects automatically without needing to build them by hand.

### 2.4 The full tool-calling conversation shape

A complete tool-calling exchange typically looks like an AIMessage requesting a tool followed by a ToolMessage with its result followed by a second AIMessage using that result to answer.

| Field | Purpose |
|---|---|
| content | The tool's actual return value |
| tool_call_id | Links this result to its originating request |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow the ToolMessage flow**
> 
> - The model returns an AIMessage with a populated tool_calls field.
> - The tool node runs the requested function using its arguments.
> - The function's return value is wrapped as a ToolMessage tagged with the matching tool_call_id.
> - The model reads this ToolMessage on its next call using the result to respond.

![ToolMessage's content holding the tool's result tool_call_id linking back to the request](../images/toolmessage/1786065468572-953877859.png)

---

## 4. Architecture & System Design

### 4.1 Fields beyond content and what happens on errors

Besides content and tool_call_id a ToolMessage has name (the tool that ran) and status which is success or error. It can also carry an artifact field for data your code needs but the model should not see such as a full DataFrame behind a short text summary. By default ToolNode only turns bad tool arguments into an error message and lets other exceptions crash the graph. With handle_tool_errors=True it catches every exception and returns a ToolMessage with status error so the model can read what went wrong and try again.

```python
import operator
from typing import TypedDict, Annotated
from langchain_core.messages import AIMessage
from langchain_core.tools import tool
from langgraph.prebuilt import ToolNode
from langgraph.graph import StateGraph, START, END

@tool
def get_price(item: str) -> str:
    """Look up the price of an item."""
    prices = {"notebook": 499, "pen": 20}
    return f"{item} costs {prices[item]} rupees"

class State(TypedDict):
    messages: Annotated[list, operator.add]

builder = StateGraph(State)
builder.add_node("tools", ToolNode([get_price], handle_tool_errors=True))
builder.add_edge(START, "tools")
builder.add_edge("tools", END)
graph = builder.compile()

request = AIMessage(
    content="",
    tool_calls=[
        {"name": "get_price", "args": {"item": "notebook"}, "id": "call_1"},
        {"name": "get_price", "args": {"item": "laptop"}, "id": "call_2"},
    ],
)

result = graph.invoke({"messages": [request]})
for msg in result["messages"]:
    print(type(msg).__name__, getattr(msg, "tool_call_id", "-"), getattr(msg, "status", "-"), "->", repr(msg.content))

```

```text
AIMessage - - -> ''
ToolMessage call_1 success -> 'notebook costs 499 rupees'
ToolMessage call_2 error -> "Error: KeyError('laptop')\n Please fix your mistakes."
```

The second call asked for an item that does not exist. Instead of crashing the whole graph the error became a ToolMessage that the model can read on its next turn.

![AIMessage requesting a tool ToolMessage with the result AIMessage using the result to answer](../images/toolmessage/1786065470401-416845940.png)

---

## 5. Examples

### 5.1 A simple example

Manually constructing a ToolMessage and inspecting its fields. No API key is needed.

```python
from langchain_core.messages import ToolMessage

result = ToolMessage(
    content="Notebook costs 499 rupees",
    tool_call_id="call_abc123",
    name="get_price",
)

print(result.type)
print(result.content)
print(result.tool_call_id)
print(result.name)
print(result.status)

# tool
# Notebook costs 499 rupees
# call_abc123
# get_price
# success
```

### 5.2 A slightly bigger example

Feeding a hand-built AIMessage with two tool calls straight into a ToolNode inside a tiny graph. This shows the ToolMessage objects ToolNode builds without calling any model. ToolNode needs to run inside a graph in current LangGraph versions which is why it is wrapped in a StateGraph here.

```python
import operator
from typing import TypedDict, Annotated
from langchain_core.messages import AIMessage
from langchain_core.tools import tool
from langgraph.prebuilt import ToolNode
from langgraph.graph import StateGraph, START, END

@tool
def get_price(item: str) -> str:
    """Look up the price of an item."""
    prices = {"notebook": 499, "pen": 20}
    return f"{item} costs {prices[item]} rupees"

class State(TypedDict):
    messages: Annotated[list, operator.add]

builder = StateGraph(State)
builder.add_node("tools", ToolNode([get_price]))
builder.add_edge(START, "tools")
builder.add_edge("tools", END)
graph = builder.compile()

request = AIMessage(
    content="",
    tool_calls=[
        {"name": "get_price", "args": {"item": "notebook"}, "id": "call_1"},
        {"name": "get_price", "args": {"item": "pen"}, "id": "call_2"},
    ],
)

result = graph.invoke({"messages": [request]})
for msg in result["messages"]:
    print(type(msg).__name__, getattr(msg, "tool_call_id", "-"), "->", repr(msg.content))


# AIMessage - -> ''
# ToolMessage call_1 -> 'notebook costs 499 rupees'
# ToolMessage call_2 -> 'pen costs 20 rupees'
```

Two tool calls produced two ToolMessage objects and each one carries the id of the request it answers. This is exactly what lets the model match results correctly when it asks for several things in one turn.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A travel booking agent requesting both flight and hotel prices in one turn relied on ToolMessage's tool_call_id to correctly match each result back to its specific request letting the model combine both prices accurately in its final answer.

---

## 6. Code Implementation

A full tool-calling graph with a real model. After it finishes you print every message and see the ToolMessage that ToolNode built automatically.

```python
from typing import TypedDict, Annotated
import operator
from langchain_core.tools import tool
from langchain_core.messages import HumanMessage
from langchain_openai import ChatOpenAI
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, START, END

@tool
def get_price(item: str) -> str:
    """Look up the price of an item."""
    return f"{item} costs 499 rupees"

tools = [get_price]
model = ChatOpenAI(model="gpt-4o-mini").bind_tools(tools)
tool_node = ToolNode(tools)

class State(TypedDict):
    messages: Annotated[list, operator.add]

def call_model(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_node("tools", tool_node)
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", tools_condition)
builder.add_edge("tools", "call_model")

graph = builder.compile()
result = graph.invoke({"messages": [HumanMessage(content="What does a notebook cost?")]})

for msg in result["messages"]:
    print(type(msg).__name__, "->", msg.content)
```

This needs langchain-openai and an OPENAI_API_KEY. It prints four lines. HumanMessage with the question. AIMessage with empty content because that reply only held the tool request. ToolMessage -> notebook costs 499 rupees. Finally an AIMessage whose wording varies but says a notebook costs 499 rupees.

---

## 7. Libraries & Ecosystem

- langchain_core.messages.ToolMessage the class representing a tool's actual result.
- langgraph.prebuilt.ToolNode automatically building correctly linked ToolMessage objects.
- A chat model's tool_calls field on AIMessage the source of each tool_call_id being matched.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Unambiguously links a tool's result back to the exact request that triggered it.
- Handles multiple simultaneous tool requests correctly without confusion.
- Built automatically by LangGraph's prebuilt ToolNode no manual wiring needed for the standard case.

### 8.2 Limitations

- Manually constructing a ToolMessage requires getting the tool_call_id exactly right an easy detail to miss.
- Adds one more message type to track when debugging a conversation history.

### 8.3 Alternatives to consider

For a message setting overall behavior or instructions rather than carrying a tool's result SystemMessage the next topic in this module is the class for that different purpose.

---

## 9. Best Practices

- Rely on LangGraph's prebuilt ToolNode for constructing ToolMessage objects rather than building them by hand.
- When multiple tools are requested at once verify each ToolMessage's tool_call_id matches its correct originating request.
- Print message types and content together when debugging to trace a tool-calling exchange clearly.

---

## 10. Real Company Usage

Every production agent using LangGraph's tool-calling mechanism depends on ToolMessage correctly linking results back to requests especially once an agent calls more than one tool per turn.

Teams building multi-tool agents specifically test scenarios where several tools are requested simultaneously verifying ToolMessage handles the linking correctly.

Observability tooling covered later in Module 21 commonly traces the full AIMessage ToolMessage AIMessage chain to debug agent behavior in production.

---

## 11. Hands-on Project

Here is a working graph showing the complete message chain for a tool-calling exchange printed step by step.

```python
from typing import TypedDict, Annotated
import operator
from langchain_core.tools import tool
from langchain_core.messages import HumanMessage
from langchain_openai import ChatOpenAI
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, START, END

@tool
def convert_currency(amount: float, to_currency: str) -> str:
    """Convert an amount of rupees to another currency."""
    rate = 0.012 if to_currency.lower() == "usd" else 1.0
    return f"{amount} rupees is approximately {round(amount * rate, 2)} {to_currency.upper()}"

tools = [convert_currency]
model = ChatOpenAI(model="gpt-4o-mini").bind_tools(tools)
tool_node = ToolNode(tools)

class State(TypedDict):
    messages: Annotated[list, operator.add]

def call_model(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_node("tools", tool_node)
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", tools_condition)
builder.add_edge("tools", "call_model")

graph = builder.compile()
result = graph.invoke({"messages": [HumanMessage(content="Convert 5000 rupees to USD")]})

for msg in result["messages"]:
    label = type(msg).__name__
    tool_call_id = getattr(msg, "tool_call_id", None)
    print(f"{label}: {msg.content}" + (f" (tool_call_id: {tool_call_id})" if tool_call_id else ""))
```

Run this script with OPENAI_API_KEY set and check the printed chain. You should see the HumanMessage then an AIMessage with empty content then ToolMessage: 5000.0 rupees is approximately 60.0 USD (tool_call_id: call_...) and finally an AIMessage using that result. The tool_call_id changes on every run. The ToolMessage in the middle links back to the AIMessage that requested the conversion before the final AIMessage uses that result to answer. The 0.012 rate is a fixed demo value and not a live exchange rate.

---

## 12. Production Tips & Debugging

- If a model seems confused about a tool result in a multi-tool turn verify each ToolMessage's tool_call_id matches correctly.
- Rely on the prebuilt ToolNode for standard cases only building ToolMessage manually for genuinely custom tool execution logic.
- Trace the full message chain AIMessage to ToolMessage to AIMessage when debugging any unexpected tool-calling behavior.

> **Common mistake**
> 
> Manually constructing a ToolMessage with a wrong tool_call_id or skipping one for a tool call. The model cannot match the result to its request and providers such as OpenAI reject the next call outright. This is especially easy to get wrong when one AIMessage contains several tool calls.

---

## 13. Summary

ToolMessage carries a tool's actual result linked back to its originating request through tool_call_id.

- LangGraph's prebuilt ToolNode builds these automatically for the standard tool-calling case.
- It completes the request-result-response chain: AIMessage ToolMessage AIMessage.
- The next topic SystemMessage covers setting overall instructions and behavior for a model a different purpose entirely.

