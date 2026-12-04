# Tool Selection Routing

*AI Engineer › LangGraph › Conditional Routing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/tool-selection-routing

Module 3 introduced the tool node running whatever tool a model requested. That raises a routing question this topic answers directly: how does the graph know whether the model actually wants to call a tool versus just answering directly with plain text?

This is one of the most common routing patterns in any tool-calling agent. The graph checks the model's response for a tool request. If one exists it routes to the tool node. If the model just answered normally it routes straight to the end.

![A model response checking whether it requested a tool routing to tools or straight to END](../images/tool-selection-routing/1786065161804-846833078.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building their first tool-calling agent initially always routed every model response through the tool node whether or not the model actually requested a tool. This caused errors on plain text answers. Adding a router checking for an actual tool request fixed it routing straight to the end when no tool was needed.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A model does not always need a tool. Forcing every response through tool execution logic even when the model just wants to answer directly causes errors or wasted work.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Tool selection routing checks whether a model genuinely requested a tool before routing to tool execution letting a plain text answer skip that step entirely.

---

## 2. Core Concepts

### 2.1 Checking the tool_calls attribute

A model's response message carries a tool_calls attribute a list that is empty when no tool was requested and populated when the model wants to call one or more tools.

### 2.2 Routing based on that check

A router function checking whether tool_calls is empty returns one label for the tool node path another for going straight to the end exactly an if-else routing pattern applied to this specific case.

### 2.3 LangGraph's prebuilt tools_condition

Since this pattern is so common LangGraph provides a ready-made router function called tools_condition in langgraph.prebuilt. It looks at the last message in state["messages"] and returns the string "tools" when that message has tool calls and "__end__" (the value of END) when it does not. Because it returns the literal name "tools" your tool node must be registered under that exact name unless you pass a mapping dict that translates it.

### 2.4 Looping back after a tool runs

After a tool node runs the flow typically routes back to the model node letting it use the tool's result to either answer directly or request another tool forming a loop edge exactly like the earlier Loop Edge topic.

| Model Response | Routing Decision |
|---|---|
| tool_calls is empty | Route straight to END or the next step |
| tool_calls has entries | Route to the tool node |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow tool selection routing**
> 
> - After the model node runs check its response's tool_calls attribute.
> - If empty route to END or the next step the model answered directly.
> - If populated route to the tool node to actually run the requested tool.
> - After the tool node runs route back to the model node to continue.

![A message object's tool_calls attribute empty meaning no tool was requested](../images/tool-selection-routing/1786065163817-120196727.png)

---

## 4. Architecture & System Design

### 4.1 Using the prebuilt tools_condition

LangGraph's prebuilt tools_condition function handles this exact tool-or-not check saving the need to write this specific router by hand.

![tools_condition LangGraph's prebuilt router for the tool-or-not decision](../images/tool-selection-routing/1786065165429-415087661.png)

---

## 5. Examples

### 5.1 A simple example

A hand-written router checking tool_calls directly. You can test it with AIMessage objects built by hand so no API key is needed.

```python
from langchain_core.messages import AIMessage

def should_use_tool(state: dict) -> str:
    last_message = state["messages"][-1]
    if last_message.tool_calls:
        return "use_tool"
    return "done"

wants_tool = AIMessage(
    content="",
    tool_calls=[{"name": "get_order_status", "args": {"order_id": "ORD-4471"}, "id": "call_1"}],
)
plain_answer = AIMessage(content="Orders usually arrive in 3 to 5 days.")

print(should_use_tool({"messages": [wants_tool]}))
print(should_use_tool({"messages": [plain_answer]}))
print(plain_answer.tool_calls)

# use_tool
# done
# []
```

The last line shows that an AIMessage without tool calls still has a tool_calls attribute. It is simply an empty list so the if check is safe.

### 5.2 A slightly bigger example

The same routing logic using LangGraph's prebuilt tools_condition. Calling it directly on a state dict shows exactly which strings it returns.

```python
from langchain_core.messages import AIMessage, HumanMessage
from langgraph.prebuilt import tools_condition

with_tool = {
    "messages": [
        HumanMessage("Weather in Pune?"),
        AIMessage(content="", tool_calls=[{"name": "get_weather", "args": {"city": "Pune"}, "id": "call_1"}]),
    ]
}
without_tool = {"messages": [HumanMessage("Hi"), AIMessage(content="Hello! How can I help?")]}

print(tools_condition(with_tool))
print(tools_condition(without_tool))

# tools
# __end__
```

So builder.add_conditional_edges("call_model", tools_condition) needs a node called "tools". If your tool node has another name pass a mapping such as {"tools": "run_tools", END: END}.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer service agent used tool selection routing to decide between calling an order-lookup tool when the model needed real order data and answering directly from general knowledge when the customer's question needed no lookup at all.

---

## 6. Code Implementation

A hand-written tool selection router checking for a tool request before deciding the next step.

```python
from typing import TypedDict, Annotated
import operator
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langgraph.prebuilt import ToolNode
from langgraph.graph import StateGraph, START, END

@tool
def get_order_status(order_id: str) -> str:
    """Look up the status of an order by its ID."""
    return f"Order {order_id} is out for delivery"

tools = [get_order_status]
model = ChatOpenAI(model="gpt-4o-mini").bind_tools(tools)
tool_node = ToolNode(tools)

class State(TypedDict):
    messages: Annotated[list, operator.add]

def call_model(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

def should_use_tool(state: State) -> str:
    last_message = state["messages"][-1]
    if last_message.tool_calls:
        return "use_tool"
    return "done"

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_node("tools", tool_node)
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", should_use_tool, {
    "use_tool": "tools",
    "done": END,
})
builder.add_edge("tools", "call_model")

graph = builder.compile()
result = graph.invoke({"messages": [("human", "Where is my order ORD-4471?")]})
print(result["messages"][-1].content)
```

This script needs the langchain-openai package and an OPENAI_API_KEY environment variable. The model first returns an AIMessage asking for get_order_status. The router sends it to the tool node. The tool result goes back to call_model and the model then writes a plain answer such as Your order ORD-4471 is out for delivery. The exact wording varies between runs. The messages field uses operator.add here to keep things simple. The Messages module that comes next introduces add_messages which is the reducer most LangGraph agents use.

---

## 7. Libraries & Ecosystem

- langgraph.prebuilt.tools_condition the ready-made router handling this exact check.
- langgraph.prebuilt.ToolNode running whatever tool the model requested.
- A chat model's bind_tools method populating the response's tool_calls attribute when relevant.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets a model answer directly without unnecessary tool execution overhead when no tool is needed.
- The loop-back pattern lets a model use a tool's result before deciding whether it needs another tool.
- LangGraph's prebuilt tools_condition saves writing this common check by hand.

### 8.2 Limitations

- Without a maximum iteration limit a model repeatedly requesting tools could loop for a long time.
- A poorly bound tool list can lead a model to request an unavailable or irrelevant tool.

### 8.3 Alternatives to consider

For a routing decision made by the model reasoning about which specific path to take beyond just tool-or-not the LLM-Based Routing topic later in this module covers that broader pattern.

---

## 9. Best Practices

- Use LangGraph's prebuilt tools_condition unless a custom variation is genuinely needed.
- Always add a loop edge back from the tool node to the model node letting the model use tool results properly.
- Cap the number of tool-calling loop iterations. Pass a recursion limit when you invoke the graph such as graph.invoke(inputs, config={"recursion_limit": 10}). Recent LangGraph versions use a very high default so do not rely on it. When the limit is hit LangGraph raises GraphRecursionError which you can catch and turn into a polite fallback answer.

---

## 10. Real Company Usage

This tool-or-not loop is the core of LangChain's own create_agent function in LangChain 1.x and of the older create_react_agent helper in langgraph.prebuilt. Both build a model node and a tools node joined by exactly this conditional edge so any agent built with them uses this pattern.

Module 9 Tool Calling later in this course builds substantially further on this exact foundation covering more advanced tool-calling patterns.

Teams commonly add iteration limits to this loop specifically since an agent stuck repeatedly calling tools without resolving is a real observed failure mode in production.

---

## 11. Hands-on Project

Here is a working tool-calling agent using LangGraph's prebuilt tools_condition for routing.

```python
from typing import TypedDict, Annotated
import operator
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, START, END

@tool
def get_weather(city: str) -> str:
    """Get the current weather for a city."""
    return f"It is sunny and 24 degrees in {city}"

tools = [get_weather]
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
result = graph.invoke({"messages": [("human", "What is the weather like in Mumbai?")]})
print(result["messages"][-1].content)
```

Run this script with OPENAI_API_KEY set and it prints the model's final reply which mentions sunny weather and 24 degrees in Mumbai. tools_condition saw the tool request and routed to the tools node. The loop edge then sent the result back to call_model which used it to produce the final answer and tools_condition routed to END.

---

## 12. Production Tips & Debugging

- Prefer LangGraph's prebuilt tools_condition over hand-written equivalents reducing the chance of a subtle bug in the check itself.
- Add a maximum iteration count to the tool-calling loop guarding against a model that keeps requesting tools without resolving.
- Log every tool request and result during development making it easy to see exactly what the model decided to call and why.

> **Common mistake**
> 
> Forgetting the loop-back edge from the tool node to the model node. Without it the model never sees the tool's result and cannot produce a final answer based on it.

---

## 13. Summary

Tool selection routing checks whether a model's response includes a tool request routing to the tool node only when one exists.

- LangGraph's prebuilt tools_condition handles this exact common check.
- A loop edge from the tool node back to the model node lets the model use tool results properly.
- The next topic LLM-Based Routing covers letting a model make a broader routing decision itself beyond just tool-or-not.

