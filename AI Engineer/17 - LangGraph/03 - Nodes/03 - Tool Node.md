# Tool Node

*AI Engineer › LangGraph › Nodes* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/tool-node

The LLM node topic covered a model generating plain text. A tool node does something different. It runs an actual function such as a calculator a database lookup or an API call and feeds the result back into the graph.

This matters because an LLM alone cannot fetch live data or do exact arithmetic reliably. A tool node bridges that gap. The model decides what to call and with which arguments. A plain Python function then does the actual work.

![A model deciding to call a tool the tool node running the function result going back into state](../images/tool-node/1786064183160-491313054.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a weather assistant knew an LLM could not know today's temperature in Pune. They wrote a get_weather function as a tool. A tool node ran it whenever the model asked for current weather and returned a real reading instead of a guess.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A language model alone cannot read live data or guarantee exact calculations. Without a way to call real functions an agent is limited to what the model already knows or can estimate.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A tool node lets a graph run real functions. That gives an agent access to live data and exact operations that a language model cannot reliably produce on its own.

---

## 2. Core Concepts

### 2.1 A tool is a plain function with a description

The @tool decorator from langchain_core.tools turns a plain Python function into a tool. It uses the function name as the tool name and the docstring as the description. The type hints become the argument schema. The model reads the name and description to decide when to call the tool.

### 2.2 The model decides the tool node executes

A chat model with tools attached through bind_tools does not run anything itself. It returns an AIMessage whose tool_calls list names the tool and its arguments. A separate tool node reads that list and actually runs the function.

### 2.3 LangGraph provides a prebuilt ToolNode

LangGraph ships a ready made ToolNode class in langgraph.prebuilt. It reads the last AIMessage in the messages field and runs every tool call in it. For each call it returns a ToolMessage with the result and the matching tool_call_id so the model can tell which result belongs to which request.

### 2.4 A custom tool node for special handling

For custom logging or special result formatting a plain function node can run the tools by hand instead of using the prebuilt class. It loops over the tool calls and invokes each tool and builds the ToolMessages itself.

### 2.5 What happens when a tool fails

ToolNode treats two kinds of failure differently. If the model sends arguments that do not match the schema ToolNode returns a ToolMessage with status error and a short explanation. The model can read it and try again. If your function itself raises an exception such as ZeroDivisionError the exception stops the graph by default. Passing handle_tool_errors=True converts those exceptions into error messages too.

| Approach | Best Fit |
|---|---|
| Prebuilt ToolNode | Standard tool calling flow with little customisation |
| Custom tool node function | Special logging or formatting or error handling rules |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using a tool node**
> 
> - Define a plain Python function and wrap it with the @tool decorator.
> - Attach that tool to the chat model with bind_tools so the model knows it exists.
> - When the model's reply contains a tool call the tool node runs the actual function.
> - The tool node returns a ToolMessage with the result as a state update for the next node.

![A plain Python function wrapped as a tool callable by the model run by a tool node](../images/tool-node/1786064185099-895428498.png)

---

## 4. Architecture & System Design

### 4.1 Prebuilt versus custom tool node

LangGraph's prebuilt ToolNode covers most standard cases well. A custom function based tool node gives full manual control when special handling is needed.

![Choosing between the prebuilt ToolNode and a custom function for manual control](../images/tool-node/1786064186674-657578014.png)

---

## 5. Examples

### 5.1 A simple example

Before any model is involved test the tool on its own. The decorator gives you a name and a description and an argument schema. Calling invoke runs the function.

```python
from langchain_core.tools import tool

@tool
def add_numbers(a: int, b: int) -> int:
    """Add two whole numbers and return their exact sum."""
    return a + b

print(add_numbers.name)
print(add_numbers.description)
print(add_numbers.args)
print(add_numbers.invoke({"a": 47, "b": 89}))
```

```text
add_numbers
Add two whole numbers and return their exact sum.
{'a': {'title': 'A', 'type': 'integer'}, 'b': {'title': 'B', 'type': 'integer'}}
136
```

### 5.2 A slightly bigger example

ToolNode can be tested without an API key. Give it an AIMessage with a hand written tool call. This is exactly the message shape a model produces when it asks for a tool.

```python
from typing import TypedDict, Annotated
import operator
from langchain_core.tools import tool
from langchain_core.messages import AIMessage
from langgraph.prebuilt import ToolNode
from langgraph.graph import StateGraph, START, END

@tool
def add_numbers(a: int, b: int) -> int:
    """Add two whole numbers and return their exact sum."""
    return a + b

class State(TypedDict):
    messages: Annotated[list, operator.add]

builder = StateGraph(State)
builder.add_node("tools", ToolNode([add_numbers]))
builder.add_edge(START, "tools")
builder.add_edge("tools", END)
graph = builder.compile()

model_request = AIMessage(
    content="",
    tool_calls=[{"name": "add_numbers", "args": {"a": 47, "b": 89}, "id": "call_1"}],
)
result = graph.invoke({"messages": [model_request]})
print(repr(result["messages"][-1]))
```

```text
ToolMessage(content='136', name='add_numbers', tool_call_id='call_1')
```

The ToolMessage carries the result as a string and the same id as the request. When a real model is in the loop this id is how it matches each result to the call it made.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A travel assistant graph had tools for checking flight prices and hotel availability. The model picked the tool that matched the user's question and the tool node ran that function against a real booking API. The answer was based on live data instead of the model's memory.

---

## 6. Code Implementation

A model with a calculator tool attached and the prebuilt ToolNode running whatever tool the model asks for. Set OPENAI_API_KEY before running it. When the model calls the tool as expected the last message is the ToolMessage and the script prints 136.

```python
from typing import TypedDict, Annotated
import operator
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langgraph.prebuilt import ToolNode
from langgraph.graph import StateGraph, START, END

@tool
def add_numbers(a: int, b: int) -> int:
    """Add two whole numbers and return their exact sum."""
    return a + b

model = ChatOpenAI(model="gpt-5-mini").bind_tools([add_numbers])
tool_node = ToolNode([add_numbers])

class State(TypedDict):
    messages: Annotated[list, operator.add]

def call_model(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_node("tools", tool_node)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", "tools")
builder.add_edge("tools", END)

graph = builder.compile()
result = graph.invoke({"messages": [("human", "What is 47 plus 89?")]})
print(result["messages"][-1].content)
```

---

## 7. Libraries & Ecosystem

- langchain_core.tools providing the @tool decorator to turn a plain function into a callable tool.
- langgraph.prebuilt.ToolNode the ready made node class for running requested tools.
- A chat model's bind_tools method telling the model which tools it can request.
- langgraph.prebuilt.tools_condition a ready made routing function that sends the graph to the tools node only when the last message has tool calls. Conditional routing is covered in Module 5.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives an agent access to live data and exact calculations a model cannot produce reliably alone.
- The prebuilt ToolNode handles the standard case with very little setup code.
- Tools stay plain functions that are easy to test outside the graph.

### 8.2 Limitations

- A poorly described tool can lead the model to call it incorrectly or when it is not needed.
- With a fixed edge from the model node to the tool node the graph assumes the model always asks for a tool. If the model answers directly the tool node simply adds nothing. Module 5 shows how a conditional edge handles both cases.
- Exceptions raised inside a tool stop the graph unless you handle them. The Error Handling Node topic later in this module covers this.

### 8.3 Alternatives to consider

For a graph that must decide after each step whether to call another tool or finish the conditional routing patterns in Module 5 build directly on this tool node. Module 9 Tool Calling then covers tools in full depth.

---

## 9. Best Practices

- Write a clear specific docstring for every tool since the model relies on it to decide when to call that tool.
- Use precise type hints because they become the argument schema the model must follow.
- Test each tool function directly outside the graph before wiring it into a model driven flow.
- Use the prebuilt ToolNode unless there is a specific reason for custom handling.

---

## 10. Real Company Usage

LangChain's create_agent function in LangChain 1.x builds an agent graph with a model node and a tool node working in a loop. The older create_react_agent in langgraph.prebuilt did the same and also used ToolNode. So most LangGraph agents you meet in practice run their tools this way.

Teams often keep a shared library of tested tool functions and reuse it across several agent graphs.

Tool descriptions get the same care as prompts. A vague description directly causes the model to pick the wrong tool or skip a tool it needed.

---

## 11. Hands-on Project

Here is a working graph with two tools. The model picks one based on the question. A third node then lets the model turn the tool result into a final answer. Set OPENAI_API_KEY before running it.

```python
from typing import TypedDict, Annotated
import operator
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langgraph.prebuilt import ToolNode
from langgraph.graph import StateGraph, START, END

@tool
def add_numbers(a: int, b: int) -> int:
    """Add two whole numbers and return their exact sum."""
    return a + b

@tool
def multiply_numbers(a: int, b: int) -> int:
    """Multiply two whole numbers and return their exact product."""
    return a * b

tools = [add_numbers, multiply_numbers]
model = ChatOpenAI(model="gpt-5-mini").bind_tools(tools)
tool_node = ToolNode(tools)

class State(TypedDict):
    messages: Annotated[list, operator.add]

def call_model(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

def write_answer(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_node("tools", tool_node)
builder.add_node("write_answer", write_answer)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", "tools")
builder.add_edge("tools", "write_answer")
builder.add_edge("write_answer", END)

graph = builder.compile()
result = graph.invoke({"messages": [("human", "What is 12 multiplied by 8?")]})
for message in result["messages"][1:]:
    print(type(message).__name__, getattr(message, "tool_calls", None) or message.content)
```

Run this script and read the printed messages. You should see an AIMessage with a multiply_numbers tool call. Then a ToolMessage with 96 and finally an AIMessage with the answer in words. The model picked multiply_numbers based only on the docstrings and the question. Exact wording of the final answer changes from run to run.

---

## 12. Production Tips & Debugging

- If the model calls the wrong tool sharpen that tool's docstring first before blaming the model.
- Log every tool call and its result during development to catch wrong arguments early.
- By default ToolNode turns invalid arguments into an error ToolMessage so the model can try again. An exception raised inside your function still stops the graph. Pass handle_tool_errors=True to ToolNode to turn every tool exception into an error message instead.
- Keep each tool function narrowly scoped following the single responsibility idea from the Simple Node topic.

> **Common mistake**
> 
> Writing a vague or generic tool docstring like "does a calculation" instead of a specific one describing exactly what the tool does and when to use it. This directly causes unreliable tool selection by the model.

---

## 13. Summary

A tool node runs a real Python function that the model decided to call feeding an accurate live result back into the graph's state.

- The model decides which tool to call and the tool node actually runs it.
- LangGraph's prebuilt ToolNode covers the standard case well while a custom function offers full manual control.
- The next topic Python Function Node looks closer at plain computational nodes with no model or tool involved.

