# ToolNode

*AI Engineer › LangGraph › Tool Calling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/toolnode

Register Tools covered making a function discoverable to a model. ToolNode is the piece that actually runs the function once the model asks for it. You have used it earlier in this course without much explanation. This topic looks at what it does inside.

ToolNode is a prebuilt LangGraph node from langgraph.prebuilt. It saves you from writing code that matches each of the model's tool_calls to the right function and calls it with the right arguments. It also wraps each result as a ToolMessage from Module 6 tagged with the correct tool_call_id.

![An AIMessage with tool_calls ToolNode running each requested tool returning ToolMessages](../images/toolnode/1786085074140-372526389.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer initially wrote custom code to manually parse tool_calls look up the matching function by name call it and wrap the result. Switching to LangGraph's prebuilt ToolNode replaced dozens of lines of repetitive error-prone matching logic with a single well-tested class handling the exact same job.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Hand-written tool execution code must match names and validate arguments and run several calls and build a ToolMessage with the right tool_call_id for each one. It is repetitive and easy to get subtly wrong. A missing tool_call_id alone makes the next model call fail.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> ToolNode does the whole job in a consistent and tested way. It also turns common failures such as an unknown tool name or bad arguments into error ToolMessages so the model can see what went wrong and try again.

---

## 2. Core Concepts

### 2.1 Constructed with a list of tools

ToolNode is constructed once with the full list of tools it should be able to run exactly the same list passed to bind_tools on the model.

### 2.2 Reading tool_calls from the last message

When it runs ToolNode reads the messages field of state by default and looks at the last AIMessage. Its tool_calls list says what to execute. If your state uses a different key you can pass messages_key to ToolNode.

### 2.3 Matching and calling the right function

For each requested call ToolNode finds the registered tool with the same name. It validates the arguments against the tool's schema and calls the tool. When the model asks for several tools in one message ToolNode runs them concurrently and returns the results in the same order.

### 2.4 Returning correctly linked ToolMessages

Every result is wrapped as a ToolMessage from Module 6 tagged with the matching tool_call_id then returned as a state update ready for the model to read on its next call.

### 2.5 What happens when a call goes wrong

ToolNode returns an error ToolMessage with status error when the model names a tool that does not exist or sends arguments that fail the schema. The message tells the model what to fix so it can try again on its next turn. An exception raised inside your own tool code is different. By default it is raised and stops the run. You will control that with handle_tool_errors in the Tool Errors topic.

| Step | What ToolNode Does |
|---|---|
| Input | The last AIMessage's tool_calls |
| Processing | Matches calls and captures each tool's result |
| Output | A list of correctly linked ToolMessages |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow how ToolNode processes a request**
> 
> - Read the last message in state checking its tool_calls field.
> - For each tool call find the matching registered tool by name.
> - Call that tool with the arguments the model provided.
> - Return a ToolMessage per result each tagged with its originating tool_call_id.

![ToolNode internally reading tool_calls matching each to its registered function](../images/toolnode/1786085076037-717118736.png)

---

## 4. Architecture & System Design

### 4.1 Constructing ToolNode with the tool list

ToolNode is built once with the list of registered tools it may run. That list should match the tools bound to the model. In a graph it is usually added as a node named tools with tools_condition deciding when to route to it.

![A list of registered tools passed into ToolNode at construction](../images/toolnode/1786085077791-726916113.png)

---

## 5. Examples

### 5.1 A simple example

The code below sends ToolNode one AIMessage with three requests. The first is valid. The second names a tool that was never registered. The third passes text where an integer is expected. A final call divides by zero. ToolNode needs the LangGraph runtime so it is placed inside a one-node graph.

```python
from langchain_core.tools import tool
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.prebuilt import ToolNode

@tool
def add_numbers(a: int, b: int) -> int:
    """Add two numbers together."""
    return a + b

@tool
def divide(a: int, b: int) -> float:
    """Divide a by b."""
    return a / b

builder = StateGraph(MessagesState)
builder.add_node("tools", ToolNode([add_numbers, divide]))
builder.add_edge(START, "tools")
builder.add_edge("tools", END)
graph = builder.compile()
msg = AIMessage(content="", tool_calls=[
    {"name": "add_numbers", "args": {"a": 5, "b": 7}, "id": "call-1"},
    {"name": "multiply", "args": {"a": 2, "b": 3}, "id": "call-2"},
    {"name": "add_numbers", "args": {"a": "five", "b": 7}, "id": "call-3"},
])
for m in graph.invoke({"messages": [msg]})["messages"][1:]:
    print(m.tool_call_id, m.status, "->", m.content[:200])
try:
    graph.invoke({"messages": [AIMessage(content="", tool_calls=[{"name": "divide", "args": {"a": 1, "b": 0}, "id": "c4"}])]})
except Exception as e:
    print("raised", type(e).__name__, e)

```

```text
call-1 success -> 12
call-2 error -> Error: multiply is not a valid tool, try one of [add_numbers, divide].
call-3 error -> Error invoking tool 'add_numbers' with kwargs {'a': 'five', 'b': 7} with error:
 a: Input should be a valid integer, unable to parse string as an integer
 Please fix the error and try again.
raised ZeroDivisionError division by zero
```

The unknown tool and the bad argument came back as error messages that the model can read. The division by zero was raised as a normal Python exception.

### 5.2 A slightly bigger example

Section 11 shows the full model-then-tools loop. The model node calls the model and tools_condition routes to ToolNode when the reply has tool_calls. ToolNode then sends its ToolMessages back to the model node.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer service agent can use one ToolNode with tools for order lookup, refund status, FAQ search, address change and ticket creation. The model chooses which ones to request and ToolNode runs them the same way every time. Adding a sixth tool only means adding it to the shared tools list.

---

## 6. Code Implementation

Running ToolNode with a hand-built AIMessage to see exactly what it returns. In current LangGraph versions ToolNode reads runtime information from the graph so calling tool_node.invoke on its own raises a missing config error. A one-node graph is the simplest way to test it.

```python
from langchain_core.tools import tool
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.prebuilt import ToolNode

@tool
def add_numbers(a: int, b: int) -> int:
    """Add two numbers together."""
    return a + b

tool_node = ToolNode([add_numbers])

builder = StateGraph(MessagesState)
builder.add_node("tools", tool_node)
builder.add_edge(START, "tools")
builder.add_edge("tools", END)
graph = builder.compile()

fake_ai_message = AIMessage(
    content="",
    tool_calls=[{"name": "add_numbers", "args": {"a": 5, "b": 7}, "id": "call-1"}],
)

result = graph.invoke({"messages": [fake_ai_message]})
for msg in result["messages"][1:]:
    print(type(msg).__name__, "->", msg.content, "| tool_call_id:", msg.tool_call_id)

```

```text
ToolMessage -> 12 | tool_call_id: call-1
```

---

## 7. Libraries & Ecosystem

- ToolNode from langgraph.prebuilt the class covered in this topic.
- ToolMessage from langchain_core.messages the class ToolNode uses to wrap each result.
- tools_condition from langgraph.prebuilt the standard router from Module 5 that sends the graph to ToolNode when the last AIMessage has tool_calls.
- MessagesState from langgraph.graph a ready state with a messages field and the add_messages reducer from Module 6.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Removes the need to hand-write repetitive error-prone tool matching and execution logic.
- Correctly handles multiple simultaneous tool calls linking each result to its exact request.
- Well-tested and consistent across every LangGraph tool-calling graph using it.

### 8.2 Limitations

- For custom execution behaviour like approval before each call a hand-written node may be needed. Many smaller needs such as logging or retries can also be handled with ToolNode's wrap_tool_call hook.
- By default only bad arguments and unknown tool names become error messages. An exception raised inside your tool function stops the graph. The Tool Errors topic later in this module covers handle_tool_errors.

### 8.3 Alternatives to consider

For fully custom tool execution a hand-written node following the pattern from Module 3's Tool Node topic gives complete control. You loop over tool_calls yourself and return one ToolMessage per call.

---

## 9. Best Practices

- Use ToolNode for the standard case reserving custom execution logic only for genuinely special requirements.
- Keep the tool list passed to ToolNode in sync with the tools bound to the model avoiding a mismatch.
- Test ToolNode directly with a manually constructed AIMessage during development exactly like the example in this topic.

---

## 10. Real Company Usage

ToolNode and tools_condition are the pattern shown in the official LangGraph tool calling guides and are used inside LangChain's create_agent. Most LangGraph tool calling agents you will read on GitHub use them.

Teams with many tools rely on ToolNode so that argument validation and error messages and tool_call_id linking behave the same in every graph.

Custom execution nodes are kept for special needs such as asking a human to approve a payment tool before it runs.

---

## 11. Hands-on Project

Here is a working graph using ToolNode with two different tools letting the model choose which to call.

```python
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, MessagesState, START

@tool
def get_weather(city: str) -> str:
    """Get the current weather for a city."""
    return f"It is 28 degrees and sunny in {city}"

@tool
def get_population(city: str) -> str:
    """Get the population of an Indian city from the 2011 census."""
    census_2011 = {"Mumbai": "12.4 million", "Bengaluru": "8.4 million"}
    return f"{city} population (2011 census): {census_2011.get(city, 'not in this sample data')}"

tools = [get_weather, get_population]
model = ChatOpenAI(model="gpt-4o-mini").bind_tools(tools)
tool_node = ToolNode(tools)

def call_model(state: MessagesState) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(MessagesState)
builder.add_node("call_model", call_model)
builder.add_node("tools", tool_node)
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", tools_condition)
builder.add_edge("tools", "call_model")

graph = builder.compile()
result = graph.invoke({"messages": [("human", "What is the population of Mumbai?")]})
for msg in result["messages"]:
    print(type(msg).__name__, "->", msg.content or msg.tool_calls)
```

Run this script and look at the printed messages. The model asked for get_population and not get_weather. ToolNode ran that tool and added a ToolMessage. The model then read the ToolMessage and wrote the final answer. The graph uses MessagesState so the human tuple is turned into a proper HumanMessage by the add_messages reducer.

---

## 12. Production Tips & Debugging

- Test ToolNode directly with a manually constructed AIMessage during development isolating tool execution from model behavior.
- Confirm the tool list passed to ToolNode exactly matches the tools bound to the model avoiding a silent mismatch.
- Print the full messages list after ToolNode runs confirming every ToolMessage links correctly to its originating request.

> **Common mistake**
> 
> Binding one set of tools to the model and building ToolNode with a different set. ToolNode does not crash in this case. It returns an error ToolMessage saying the tool is not valid. The model then keeps retrying or gives up so the bug shows up as strange answers and not as an exception. Build both from one shared tools list.

---

## 13. Summary

ToolNode is LangGraph's prebuilt mechanism for actually executing a model's requested tool calls correctly matching calling and linking results back through ToolMessage.

- It is constructed with the same tool list bound to the model via bind_tools.
- It handles multiple simultaneous tool calls correctly avoiding hand-written matching logic.
- The next topic Tool Execution looks even more closely at the actual execution mechanics and timing involved.

