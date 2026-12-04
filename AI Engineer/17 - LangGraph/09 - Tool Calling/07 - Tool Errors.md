# Tool Errors

*AI Engineer › LangGraph › Tool Calling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/tool-errors

Module 3's Error Handling Node covered catching failures inside a plain node. Tool errors are a related but different case. A tool is called by the model so the most useful response is often to let the model see the error and decide what to do next. It can fix its arguments or ask the user a question.

In current LangGraph the ToolNode does not catch everything for you. By default it only turns invalid-argument errors into an error ToolMessage. Any other exception raised inside your tool stops the graph. Older LangGraph versions caught every exception by default so many blog posts still say that. This lesson shows the real default and how to choose what the model should see.

![A tool raising an exception caught and turned into a ToolMessage the model seeing the error and adjusting](../images/tool-errors/1786085369163-513104909.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's order lookup tool raised a KeyError for an unknown order ID. One typo from a user crashed the whole run and the user saw a generic failure page. The team changed the tool to raise a clear message and told ToolNode to pass that error type to the model. Now the model replies that the order was not found and asks the user to check the ID.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A crash over something recoverable such as a wrong ID or an invalid date gives a bad experience. It also wastes the work the agent already did in that run. The model could often fix the problem itself if it saw a clear error.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Choosing which errors go to the model and which errors stop the run gives you an agent that recovers from bad input while real bugs still show up loudly in your logs.

---

## 2. Core Concepts

### 2.1 ToolNode's default error handling

ToolNode's handle_tool_errors setting decides what happens when a tool fails. The default catches only invalid-argument errors. These happen when the model sends args that do not match the tool's schema such as text where a number is expected. Those come back as a ToolMessage with status error. Every other exception from inside the tool body is raised and the graph run stops.

### 2.2 The model sees and can respond to the error

When an error is caught it becomes a normal ToolMessage with status set to error and the same tool_call_id as the request. The model reads it on its next call like any other result. It can retry with new arguments or explain the failure or ask the user for missing details.

### 2.3 Customizing error handling behavior

handle_tool_errors accepts several values. True catches every exception and sends a default message. A string catches every exception and sends that fixed text. A tuple of exception types such as (ValueError,) catches only those types and raises the rest. A function receives the exception and returns the text to send. False catches nothing at all.

### 2.4 Errors worth raising versus errors worth catching

Not every error should reach the model. Bad input from the user or a record that does not exist is expected and the model can handle it. A bug in your code such as a TypeError or a broken database connection is not something the model can fix. Catch the first kind and let the second kind fail loudly.

### 2.5 Tool-level handling with ToolException

A tool can also handle its own errors. Raise ToolException from langchain_core.tools and set handle_tool_error = True on the tool. The tool then returns the exception text as an error result instead of raising. This keeps the decision next to the tool code and works even outside ToolNode.

| Error Type | Example | Best Handling |
|---|---|---|
| Invalid arguments from the model | Text sent where a number is expected | Caught by ToolNode by default so the model can retry |
| Expected bad input | Unknown order ID or invalid airport code | Raise a clear ValueError or ToolException and let the model see it |
| Temporary outside failure | API timeout | Retry inside the tool first then send a clear message if it still fails |
| A code bug | TypeError or KeyError from a typo in your code | Let it raise so it shows up in logs and alerts |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow how ToolNode handles a tool error**
> 
> - A tool raises an exception during execution.
> - ToolNode checks handle_tool_errors. Invalid-argument errors are always caught unless it is False. Other errors are caught only if the setting covers them.
> - A caught error becomes a ToolMessage with status error and the matching tool_call_id.
> - An uncaught error stops the graph run and reaches your calling code.
> - The model reads any error ToolMessage on its next call and decides how to respond.

![ToolNode's default behavior catching exceptions automatically wrapping them as an error ToolMessage](../images/tool-errors/1786085371275-364697683.png)

---

## 4. Architecture & System Design

### 4.1 The model deciding how to recover

Once the model reads an error message it can retry with different arguments or explain the failure to the user. The quality of that choice depends on the error text. A message that says what went wrong and what valid input looks like gives the model what it needs. Put a limit on retries so a model that keeps failing does not loop forever.

![The model reading the error message deciding to retry with different arguments or explain the failure](../images/tool-errors/1786085373042-908278610.png)

---

## 5. Examples

### 5.1 A simple example

One tool and three calls. The first sends a string where a number is expected so the default ToolNode catches it. The second divides by zero and the default ToolNode raises. The third uses handle_tool_errors=(ValueError,) so the same error becomes a ToolMessage.

```python
from langchain_core.tools import tool
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.prebuilt import ToolNode

@tool
def divide_numbers(a: float, b: float) -> float:
    """Divide the first number by the second."""
    if b == 0:
        raise ValueError("Cannot divide by zero")
    return a / b

def build(tool_node):
    builder = StateGraph(MessagesState)
    builder.add_node("tools", tool_node)
    builder.add_edge(START, "tools")
    builder.add_edge("tools", END)
    return builder.compile()

def ask(graph, args):
    request = AIMessage(content="", tool_calls=[{"name": "divide_numbers", "args": args, "id": "call-1"}])
    reply = graph.invoke({"messages": [request]})["messages"][-1]
    return f"[{reply.status}] {reply.content}"

default_graph = build(ToolNode([divide_numbers]))
print("Wrong type ->", ask(default_graph, {"a": 10, "b": "zero"}))
try:
    ask(default_graph, {"a": 10, "b": 0})
except ValueError as e:
    print("Divide by zero -> graph raised ValueError:", e)

safe_graph = build(ToolNode([divide_numbers], handle_tool_errors=(ValueError,)))
print("With handle_tool_errors ->", ask(safe_graph, {"a": 10, "b": 0}))

```

```text
Wrong type -> [error] Error invoking tool 'divide_numbers' with kwargs {'a': 10, 'b': 'zero'} with error:
 b: Input should be a valid number, unable to parse string as a number
 Please fix the error and try again.
Divide by zero -> graph raised ValueError: Cannot divide by zero
With handle_tool_errors -> [error] Error: ValueError('Cannot divide by zero')
 Please fix your mistakes.
```

### 5.2 A slightly bigger example

An order tool handles its own errors with ToolException. One call finds the order and the other uses an ID that does not exist. Both run in the same tool step and only the bad one comes back with status error.

```python
from langchain_core.tools import tool, ToolException
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.prebuilt import ToolNode

ORDERS = {"ORD-101": "shipped", "ORD-102": "out for delivery"}

@tool
def get_order_status(order_id: str) -> str:
    """Get the delivery status of an order by its ID such as ORD-101."""
    if order_id not in ORDERS:
        raise ToolException(f"No order found with ID {order_id}. Ask the user to check the ID.")
    return f"{order_id} is {ORDERS[order_id]}"

get_order_status.handle_tool_error = True

builder = StateGraph(MessagesState)
builder.add_node("tools", ToolNode([get_order_status]))
builder.add_edge(START, "tools")
builder.add_edge("tools", END)
graph = builder.compile()

request = AIMessage(content="", tool_calls=[
    {"name": "get_order_status", "args": {"order_id": "ORD-101"}, "id": "c1"},
    {"name": "get_order_status", "args": {"order_id": "ORD-999"}, "id": "c2"},
])
for msg in graph.invoke({"messages": [request]})["messages"][1:]:
    print(msg.tool_call_id, msg.status, "->", msg.content)

```

```text
c1 success -> ORD-101 is shipped
c2 error -> No order found with ID ORD-999. Ask the user to check the ID.
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A flight booking agent's search tool raised a ValueError with the list of supported airport codes when it got an unknown code. ToolNode was set to catch ValueError only. The model read the message and asked the user to confirm the airport before searching again. A database outage in the same tool still raised and paged the on-call engineer.

---

## 6. Code Implementation

A tool raising ValueError with a custom handler function. The function decides the exact text the model will read. ToolNode runs inside a one-node graph because in LangGraph 1.x it needs the graph runtime.

```python
from langchain_core.tools import tool
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.prebuilt import ToolNode

@tool
def divide_numbers(a: float, b: float) -> float:
    """Divide the first number by the second."""
    if b == 0:
        raise ValueError("Cannot divide by zero. Ask the user for a non-zero divisor.")
    return a / b

def friendly_error(error: Exception) -> str:
    return f"Tool error: {error}"

tool_node = ToolNode([divide_numbers], handle_tool_errors=friendly_error)

builder = StateGraph(MessagesState)
builder.add_node("tools", tool_node)
builder.add_edge(START, "tools")
builder.add_edge("tools", END)
graph = builder.compile()

fake_ai_message = AIMessage(
    content="",
    tool_calls=[{"name": "divide_numbers", "args": {"a": 10, "b": 0}, "id": "call-1"}],
)

result = graph.invoke({"messages": [fake_ai_message]})
reply = result["messages"][-1]
print(type(reply).__name__, reply.status, "->", reply.content)

```

```text
ToolMessage error -> Tool error: Cannot divide by zero. Ask the user for a non-zero divisor.
```

---

## 7. Libraries & Ecosystem

- ToolNode from langgraph.prebuilt with its handle_tool_errors setting.
- ToolException from langchain_core.tools together with handle_tool_error on the tool itself.
- The status field on ToolMessage which is error for caught failures and success otherwise.
- Standard Python exceptions such as ValueError for expected bad input.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Stops a recoverable tool failure from crashing the whole run.
- Lets the model fix its own arguments or ask the user a clear question.
- A tuple of exception types keeps real bugs visible while expected errors reach the model.

### 8.2 Limitations

- handle_tool_errors=True can hide real bugs by showing them to the model as if they were normal errors.
- The model does not always recover well and may retry the same bad call again.
- Error text is sent to the model so it must not contain secrets or stack traces with private data.

### 8.3 Alternatives to consider

For retries and fallbacks around a whole node rather than one tool see Module 20 Error Handling which covers retry policies and fallback models. For designing a new tool and deciding what errors it should raise see Custom Tools the next topic in this module.

---

## 9. Best Practices

- Raise specific exceptions with clear messages for expected failures and tell the model what valid input looks like.
- Prefer a tuple of exception types over True so unexpected bugs still raise.
- Log every caught tool error with the tool name and args even when the model recovers.
- Test how the model responds to each error case not only that the error is caught.

---

## 10. Real Company Usage

The LangGraph docs describe handle_tool_errors on ToolNode and the LangChain docs describe ToolException and handle_tool_error. Both exist so that expected tool failures can reach the model as messages.

Teams separate errors meant for the model such as bad user input from real bugs that should go to logging and monitoring tools.

Testing how a model reacts to different tool errors is a normal part of quality checks for tool-calling agents.

---

## 11. Hands-on Project

Here is a full graph where the model sees a tool error and responds to the user instead of the run crashing. ToolNode is told to catch ValueError. This code needs an OPENAI_API_KEY.

```python
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, MessagesState, START

VALID_CODES = {"DEL", "BOM", "BLR"}

@tool
def lookup_flights(code: str) -> str:
    """Look up flights from an Indian airport using its three-letter IATA code such as DEL."""
    if code.upper() not in VALID_CODES:
        raise ValueError(f"'{code}' is not a supported airport code. Supported codes are DEL, BOM and BLR.")
    return f"Flights available from {code.upper()}"

tools = [lookup_flights]
model = ChatOpenAI(model="gpt-4o-mini").bind_tools(tools)
tool_node = ToolNode(tools, handle_tool_errors=(ValueError,))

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

result = graph.invoke({"messages": [("human", "Find flights from airport code XYZ")]})
for msg in result["messages"]:
    if msg.type == "tool":
        print("ToolMessage", msg.status, "->", msg.content)
    elif msg.type == "ai" and msg.tool_calls:
        print("AIMessage asked for", msg.tool_calls[0]["name"], msg.tool_calls[0]["args"])
    else:
        print(type(msg).__name__, "->", msg.content)

```

```text
HumanMessage -> Find flights from airport code XYZ
AIMessage asked for lookup_flights {'code': 'XYZ'}
ToolMessage error -> Error: ValueError("'XYZ' is not a supported airport code. Supported codes are DEL, BOM and BLR.")
 Please fix your mistakes.
AIMessage -> XYZ is not a supported airport code. I can search from DEL, BOM or BLR. Which one do you want?
```

The output above is a typical run and the final wording comes from the model. Remove handle_tool_errors=(ValueError,) and run it again. This time the graph raises ValueError and nothing reaches the model. That is the default behaviour in current LangGraph.

---

## 12. Production Tips & Debugging

- Raise clear exception messages because that exact text is what the model reads.
- Send expected errors to the model and real bugs to logging and alerts.
- Test the graph with invalid and edge-case inputs and check what the model says.
- Cap the number of model and tool loops with recursion_limit so repeated failures end cleanly.

> **Common mistake**
> 
> Assuming ToolNode catches every tool exception. In LangGraph 1.x it only catches invalid-argument errors by default so a ValueError from your tool stops the run. Also avoid vague messages like error occurred because they give the model nothing to act on.

---

## 13. Summary

ToolNode catches invalid-argument errors by default and raises everything else. Use handle_tool_errors or ToolException to choose which failures the model should see.

- Raise clear specific exceptions for expected recoverable failures.
- Let real bugs raise so they reach logs and alerts.
- The next topic Custom Tools covers designing a new tool from scratch including its error handling.

