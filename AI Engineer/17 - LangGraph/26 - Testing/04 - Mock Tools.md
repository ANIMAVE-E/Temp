# Mock Tools

*AI Engineer › LangGraph › Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/mock-tools

The previous topic Mock LLMs replaced a real model call with a fixed response. Mock Tools applies the same idea to the tools from Module 9. A real external call such as a weather service a database lookup or a payment charge is swapped for a fake that returns a fixed known result during tests.

A real tool call often reaches an external service outside the team's own control one that can be slow rate-limited costly or simply unavailable during a test run exactly the same reasons the previous topic mocked the model itself.

![Mock Tools returns a fixed result instantly no real external API called](../images/mock-tools/1786094791753-818044261.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's graph had a Module 9 tool that called a payment provider's sandbox API. Every CI run sent real network requests to that sandbox so the suite was slow and failed whenever the sandbox was down for maintenance. Replacing the tool with a mock that returned a fixed successful payment let the same tests check how the graph handled a successful payment in milliseconds without touching the provider at all.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A test suite calling a real external tool exactly Module 9's tool calling pattern on every run is slow potentially costly and depends on a service outside the team's own control.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Mock Tools replace a real external API call from Module 9's tool calling with a fixed known result during tests avoiding cost slowness and dependence on an external service's availability.

---

## 2. Core Concepts

### 2.1 A tool is just a decorated function

As Module 9 showed a tool is a Python function wrapped by the @tool decorator. It has a name a description and an argument schema. The model only refers to a tool by its name so a test can register a fake function under the same name with @tool("get_weather") and the rest of the graph never knows the difference.

### 2.2 Mocking both success and failure results

A mock tool can return a fixed success result or raise an exception on purpose. A raised exception lets Module 20's error handling paths be tested deterministically. LangGraph's ToolNode with handle_tool_errors=True turns that exception into a ToolMessage with status error so the model sees the failure instead of the whole graph crashing.

### 2.3 Verifying the tool was called correctly

A mock can also record how it was called. Python's unittest.mock gives every MagicMock a call history so a test can run assert_called_once_with("Jaipur") and prove the graph passed the right arguments to the tool. This catches bugs where the model's tool call is right but your own code mangles the arguments before the external call.

### 2.4 Combining with Mock LLMs

A graph that calls a model and then a tool needs both fakes together for a fully deterministic test. A fake chat model from the previous topic such as GenericFakeChatModel can return a scripted AIMessage that contains a tool call. The ToolNode then runs the mock tool and the fake model returns a scripted final answer.

| What to Mock | How | Covered By |
|---|---|---|
| The model itself | GenericFakeChatModel with scripted AIMessages | Mock LLMs the previous topic |
| A tool's return value | A fake @tool registered under the real tool's name | Mock Tools this topic |
| A tool failure | A fake tool that raises an exception | Mock Tools this topic |
| The arguments a tool received | MagicMock with assert_called_once_with | Mock Tools this topic |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow testing a graph with a mocked tool**
> 
> - Identify the tool function exactly Module 9's tool calling pattern that calls a real external service.
> - Write a mock version returning a fixed known result instead.
> - Substitute the mock tool in place of the real one for the test run.
> - Assert on the graph's final state and if needed on what arguments the mock was called with.

![A real weather tool calling a genuine external API in production versus a mock weather tool returning a fixed reading in tests](../images/mock-tools/1786094793700-861568266.png)

---

## 4. Architecture & System Design

### 4.1 Tools as a swappable dependency

Build the graph with a function such as build_graph(model, tools) instead of creating the model and tools inside the module. Production code passes the real model and real tools. Tests pass a fake model and mock tools. This is the same dependency injection the previous topic used for the model and it is what makes swapping a tool a one line change.

---

## 5. Examples

### 5.1 A simple example

Patching the database call behind an order lookup tool with unittest.mock so the tool returns a fixed result and the test can check the exact argument it received.

```python
from unittest.mock import patch
from langchain_core.tools import tool

class OrderDB:
    def find_order(self, order_id: str) -> dict:
        raise RuntimeError("real database is not reachable from tests")

db = OrderDB()

@tool
def get_order_status(order_id: str) -> str:
    """Look up the delivery status of an order."""
    order = db.find_order(order_id)
    return f"Order {order_id} is {order['status']}"

with patch.object(db, "find_order", return_value={"status": "shipped"}) as fake_find:
    print(get_order_status.invoke({"order_id": "A101"}))
    fake_find.assert_called_once_with("A101")
    print("find_order was called with:", fake_find.call_args.args)
```

Output:

```text
Order A101 is shipped
find_order was called with: ('A101',)
```

### 5.2 A slightly bigger example

A mock weather tool that always raises a TimeoutError. The ToolNode catches it and returns an error ToolMessage which is exactly what Module 20's retry and fallback logic needs to react to.

```python
from langchain_core.tools import tool
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.prebuilt import ToolNode

@tool("get_weather")
def failing_weather(city: str) -> str:
    """Fake weather tool that always times out."""
    raise TimeoutError("weather API did not respond in 5 seconds")

builder = StateGraph(MessagesState)
builder.add_node("tools", ToolNode([failing_weather], handle_tool_errors=True))
builder.add_edge(START, "tools")
builder.add_edge("tools", END)
graph = builder.compile()

call = AIMessage(
    content="",
    tool_calls=[{"name": "get_weather", "args": {"city": "Pune"}, "id": "call_1"}],
)
result = graph.invoke({"messages": [call]})
reply = result["messages"][-1]
print(reply.status)
print(reply.content)
```

Output:

```text
error
Error: TimeoutError('weather API did not respond in 5 seconds')
 Please fix your mistakes.
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team building an agent that called several external tools a weather API a search API and an internal database mocked every one of them in their main test suite keeping tests fast and free while a small separate suite of tests ran against real sandboxed versions of each external service on a nightly schedule.

---

## 6. Code Implementation

Testing a graph's tool node with a mock registered under the real tool's name. The AIMessage below plays the part of the model asking for the tool.

```python
from langchain_core.tools import tool
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.prebuilt import ToolNode

def build_tool_graph(tools):
    builder = StateGraph(MessagesState)
    builder.add_node("tools", ToolNode(tools))
    builder.add_edge(START, "tools")
    builder.add_edge("tools", END)
    return builder.compile()

@tool("get_weather")
def mock_get_weather(city: str) -> str:
    """Fake weather tool used only in tests."""
    return f"Sunny and 31C in {city}"

def test_tool_node_uses_mock_weather():
    graph = build_tool_graph([mock_get_weather])
    call = AIMessage(
        content="",
        tool_calls=[{"name": "get_weather", "args": {"city": "Jaipur"}, "id": "call_1"}],
    )

    result = graph.invoke({"messages": [call]})
    reply = result["messages"][-1]

    assert reply.content == "Sunny and 31C in Jaipur"
    assert reply.tool_call_id == "call_1"

test_tool_node_uses_mock_weather()
print("test passed")
```

---

## 7. Libraries & Ecosystem

- unittest.mock Python's built-in library. MagicMock and patch.object replace a function or method and record every call and its arguments.
- langchain_core.tools from Module 9 whose @tool decorator defines both real and mock tools. Pass a name like @tool("get_weather") to make a mock match the real tool.
- langgraph.prebuilt ToolNode and tools_condition which run whichever tools you hand them so real and mock tools plug in the same way.
- GenericFakeChatModel from langchain_core which returns scripted AIMessages including tool calls for a fully offline agent test.
- pytest fixtures for injecting a mock tool set into a test graph without repeating setup code.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Avoids real cost and slowness from calling genuine external services on every test run exactly this topic's real-life example.
- Lets a test deterministically simulate a tool failure exercising Module 20's error handling paths reliably.
- Removes dependence on an external service's uptime for the test suite to pass.

### 8.2 Limitations

- Says nothing about whether the real external service behaves as the mock assumes still needing occasional real integration verification.
- A mock that drifts out of sync with the real tool's actual response shape can mask a genuine production bug.

### 8.3 Alternatives to consider

For verifying a real external tool's current behavior a small separate suite of tests run against a real or sandboxed version of that service less frequently than the mocked suite remains worthwhile.

---

## 9. Best Practices

- Pass tools into the graph as explicit parameters exactly the previous topic's model-passing pattern making them trivially swappable for mocks.
- Mock both success and failure results deterministically exercising Module 20's error handling paths.
- Periodically verify a mock still matches the real tool's actual response shape avoiding drift that could mask a real bug.

---

## 10. Real Company Usage

Teams whose graphs call real external services usually mock those tools for most of their test suite and keep the real calls for a small separate suite.

Pairing mocked tools with a fake chat model is the common way to test an agent that both reasons and acts without any API key network access or cost.

Running a smaller periodic suite against real external services is considered standard practice to catch drift between a mock and genuine service behavior.

---

## 11. Hands-on Project

Here is a complete offline test of a tool calling agent. The fake model first asks for the get_weather tool then gives a final answer. The mock tool wraps a MagicMock so the test can check the city it received.

```python
from unittest.mock import MagicMock
from langchain_core.tools import tool
from langchain_core.messages import AIMessage, HumanMessage, ToolMessage
from langchain_core.language_models.fake_chat_models import GenericFakeChatModel
from langgraph.graph import StateGraph, MessagesState, START
from langgraph.prebuilt import ToolNode, tools_condition

def build_graph(model, tools):
    def call_model(state: MessagesState) -> dict:
        return {"messages": [model.invoke(state["messages"])]}

    builder = StateGraph(MessagesState)
    builder.add_node("agent", call_model)
    builder.add_node("tools", ToolNode(tools))
    builder.add_edge(START, "agent")
    builder.add_conditional_edges("agent", tools_condition)
    builder.add_edge("tools", "agent")
    return builder.compile()

def test_agent_answers_with_mocked_weather():
    weather_api = MagicMock(return_value="Sunny and 31C")

    @tool("get_weather")
    def mock_get_weather(city: str) -> str:
        """Fake weather tool used only in tests."""
        return weather_api(city)

    fake_model = GenericFakeChatModel(messages=iter([
        AIMessage(
            content="",
            tool_calls=[{"name": "get_weather", "args": {"city": "Jaipur"}, "id": "call_1"}],
        ),
        AIMessage(content="It is sunny and 31C in Jaipur right now."),
    ]))

    graph = build_graph(model=fake_model, tools=[mock_get_weather])
    result = graph.invoke({"messages": [HumanMessage("What is the weather in Jaipur?")]})

    weather_api.assert_called_once_with("Jaipur")
    tool_replies = [m for m in result["messages"] if isinstance(m, ToolMessage)]
    assert tool_replies[0].content == "Sunny and 31C"
    assert result["messages"][-1].content == "It is sunny and 31C in Jaipur right now."
    print(f"{len(result['messages'])} messages in final state")

test_agent_answers_with_mocked_weather()
print("test passed")
```

Output:

```text
4 messages in final state
test passed
```

The final state has four messages: the user question the model's tool call the mock tool's ToolMessage and the final answer. The test proves the graph routed to the tool node passed Jaipur as the argument and fed the tool result back to the model. No real weather API or LLM was called.

---

## 12. Production Tips & Debugging

- Pass tools into the graph as explicit parameters keeping every tool trivially swappable for a mock during tests.
- Mock realistic failure scenarios too not just success deterministically exercising Module 20's retry and fallback logic.
- Run a small separate suite against real external services periodically catching drift between a mock's assumed behavior and reality.

> **Common mistake**
> 
> Letting a mock tool's response shape drift out of sync with the real external service's actual current response format silently masking a genuine integration bug that only surfaces once the real tool is finally called in production.

---

## 13. Summary

Mock Tools replace a real external API call from Module 9's tool calling with a fixed known result during tests avoiding cost slowness and dependence on an external service's availability.

- Passing tools into the graph explicitly makes substituting a mock during tests straightforward.
- Combined with Mock LLMs the previous topic a graph that both reasons and acts can be tested fully deterministically.
- The next topic State Testing covers verifying Module 2's reducers and state merge logic directly complementing this topic's tool-focused testing.

