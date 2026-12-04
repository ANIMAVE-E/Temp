# Mock LLMs

*AI Engineer › LangGraph › Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/mock-llms

Integration Testing in the previous topic tested a graph's routing without touching an LLM. Most real graphs have at least one node that calls a model. Module 7's LLM Integration built exactly such nodes. Mock LLMs covers replacing that real call with a fixed and predictable response during tests. That removes API cost and network latency and the randomness a real model brings.

A test that checks a real model's exact wording is fragile anyway. The model can phrase the same correct answer differently on each run. A mock returns exactly the same response every time. Your test then checks your graph's logic and not the model's mood.

![Mock LLM returns a fixed response instantly no real API call no real cost](../images/mock-llms/1786094718491-911093469.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's integration tests made real calls to OpenAI on every run. Every CI run cost money. Tests sometimes failed only because the model worded a correct answer differently. The team swapped the real ChatOpenAI instance for a fake model that returned fixed responses. The same tests now ran in a fraction of a second with no API key and gave the same result every time.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A test suite that calls a real LLM on every run is slow and costs money. It also fails at random because of normal model variation and not because of real bugs. Developers soon stop trusting it.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Mock LLMs replace real model calls with scripted responses during tests. The graph's nodes and edges stay real. You can also force rare cases such as a specific tool call that a real model would choose only sometimes.

---

## 2. Core Concepts

### 2.1 Swapping the model not the node

The node that calls the model (Module 7's pattern) stays unchanged. Only the model object is swapped during tests. This works when the model is passed in through a factory function or through a build_graph(model) function. It is much harder when a node creates ChatOpenAI inside itself.

### 2.2 FakeListChatModel and similar tools

langchain_core ships several fake chat models for tests. FakeListChatModel returns a list of string responses in order and starts again from the first one after the last. GenericFakeChatModel takes an iterator of full AIMessage objects. That means it can return tool calls. ParrotFakeChatModel simply echoes the last input message. None of them needs an API key or the network.

### 2.3 Testing specific scenarios deterministically

Scripting an AIMessage with a tool_calls list lets a test take the tool path of Module 9 every single time. One detail matters here. The fake models do not implement bind_tools. A node that calls model.bind_tools then fails with NotImplementedError. A two-line subclass whose bind_tools returns self fixes it. The hands-on project shows how.

### 2.4 What mocking does not verify

A mocked test proves the graph behaves correctly given that response. It says nothing about whether the real model would produce it. Prompt changes and model upgrades still need a smaller set of tests against the real model or an evaluation suite.

### 2.5 Checking what was sent to the model

Sometimes the important thing is the prompt and not the reply. Did the node include the system prompt? Did it pass the retrieved context? A unittest.mock.MagicMock standing in for the model records every call. The test can then assert on the exact messages the node sent.

### 2.6 Record and replay

A middle path between mocks and real calls is record and replay. Tools such as vcrpy or pytest-recording record the real HTTP response once into a cassette file. Later runs replay it with no network. This keeps the real response shape. Cassettes must be re-recorded when prompts change and must never contain API keys.

| Test Style | Model Behaviour | When To Use |
|---|---|---|
| Fake chat model (this topic) | Fixed scripted output and free and instant | Most unit and integration tests |
| MagicMock spy | Fixed output plus a record of every call | Checking the prompt a node sends |
| Record and replay | Real response captured once then replayed | Checking response parsing against real shapes |
| Real model | Variable output with real cost | Small nightly or pre-release checks |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow testing a graph with a mocked LLM**
> 
> - Write the graph so the model is passed in through build_graph(model) or a node factory.
> - In the test create a fake model with the exact responses or tool calls the scenario needs.
> - Build the graph with the fake model and invoke it.
> - Assert on the final messages and on the path or on what was sent to the model.
> - Keep a separate small suite that runs against the real model less often.

![Real ChatOpenAI producing genuine variable output in production versus FakeListChatModel producing fixed output in tests](../images/mock-llms/1786094720394-948393393.png)

---

## 4. Architecture & System Design

### 4.1 The model as a swappable dependency

Treat the model as a dependency. Pass it into nodes or into a build_graph function instead of hardcoding a provider inside the node. Production passes ChatOpenAI or ChatAnthropic. Tests pass a fake. The graph code is the same in both cases.

If code you cannot change creates the model internally then pytest's monkeypatch fixture or unittest.mock.patch can replace the class during a test. That works but is more fragile because it depends on the exact import path. Dependency injection is the cleaner long-term design.

---

## 5. Examples

### 5.1 A simple example

FakeListChatModel returns AIMessage objects from a list in order. After the last response it starts again from the first. A test that calls the model more times than expected may then pass by accident.

```python
from langchain_core.language_models import FakeListChatModel

fake = FakeListChatModel(responses=["First answer", "Second answer"])

for question in ["q1", "q2", "q3"]:
    reply = fake.invoke(question)
    print(type(reply).__name__, "->", reply.content)
```

```text
AIMessage -> First answer
AIMessage -> Second answer
AIMessage -> First answer
```

### 5.2 A slightly bigger example

A MagicMock acts as the model and records how it was called. The test checks that the node put the system prompt first and the user's message last.

```python
from unittest.mock import MagicMock
from langchain_core.messages import AIMessage, HumanMessage, SystemMessage

SYSTEM = "You are a polite support agent for an Indian e-commerce store."

def build_respond_node(model):
    def respond(state: dict) -> dict:
        reply = model.invoke([SystemMessage(SYSTEM)] + state["messages"])
        return {"messages": [reply]}
    return respond

def test_node_sends_system_prompt_first():
    model = MagicMock()
    model.invoke.return_value = AIMessage("Namaste! How can I help?")
    respond = build_respond_node(model)

    result = respond({"messages": [HumanMessage("hi")]})

    sent = model.invoke.call_args.args[0]
    assert isinstance(sent[0], SystemMessage) and sent[0].content == SYSTEM
    assert sent[-1].content == "hi"
    assert result["messages"][0].content == "Namaste! How can I help?"
    model.invoke.assert_called_once()
```

```text
.                                                                        [100%]
1 passed in 0.02s
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team's CI ran the whole graph test suite with fake models on every pull request. Structural regressions were caught in seconds at no cost. A separate nightly job ran about twenty real-model checks and an evaluation dataset. That job caught prompt drift after a model upgrade that the mocked suite could never have seen.

---

## 6. Code Implementation

Testing a respond node with LangChain's FakeListChatModel instead of a real provider. The fake lives in langchain_core so no extra package is needed.

```python
from langchain_core.language_models import FakeListChatModel
from langchain_core.messages import HumanMessage

def build_respond_node(model):
    def respond(state: dict) -> dict:
        response = model.invoke(state["messages"])
        return {"messages": [response]}
    return respond

def test_respond_node_with_mocked_model():
    fake_model = FakeListChatModel(responses=["This is a fixed test response"])
    respond = build_respond_node(fake_model)

    result = respond({"messages": [HumanMessage("hello")]})

    assert result["messages"][0].content == "This is a fixed test response"
```

```text
.                                                                        [100%]
1 passed in 0.10s
```

---

## 7. Libraries & Ecosystem

- FakeListChatModel and GenericFakeChatModel and ParrotFakeChatModel from langchain_core.language_models.
- unittest.mock (MagicMock and patch) for spies and for replacing a hardcoded model class.
- vcrpy and pytest-recording for recording real HTTP responses once and replaying them.
- The LangSmith pytest plugin for tracking real-model test runs as experiments.
- Mock Tools in the next topic for the same technique applied to Module 9's tools.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Tests run instantly and for free with no API key.
- Results are the same on every run so failures point to real bugs.
- Rare scenarios such as a specific tool call can be forced every time.

### 8.2 Limitations

- Says nothing about whether the real model would produce the mocked response.
- A badly scripted mock can make tests pass that would fail with the real model. Use realistic message shapes.
- Fake models lack some features such as bind_tools so small subclasses are sometimes needed.

### 8.3 Alternatives to consider

To check real model behaviour keep a small suite of tests against the real provider. Run it nightly or before a release. Record and replay with vcrpy sits in between when you need real response shapes without real calls on every run.

---

## 9. Best Practices

- Pass the model into nodes or build_graph so it can be swapped.
- Use GenericFakeChatModel with real AIMessage objects when the scenario needs tool calls.
- Create a fresh fake model in each test because GenericFakeChatModel consumes its iterator.
- Use the mocked suite for most tests and keep a smaller real-model suite for drift.

---

## 10. Real Company Usage

The fake chat models in langchain_core are the ones the LangChain project itself uses in its unit tests. They are a maintained part of the core package and not an add-on.

vcrpy started as a Python port of Ruby's VCR library and is widely used with pytest through pytest-recording. Recording HTTP responses into cassettes is a common way to test API clients and LLM clients without calling the network on each run.

LangSmith offers a pytest plugin. Tests marked with @pytest.mark.langsmith log their inputs and outputs and results to LangSmith as an experiment. Teams use it for the smaller real-model suite while fake models cover the rest.

---

## 11. Hands-on Project

Here is a working test suite for an agent graph that uses ToolNode. It tests both a plain answer and a tool-call scenario. Save the first block as agent.py. Notice that build_graph takes the model as an argument.

```python
from typing import Annotated, TypedDict
from langchain_core.tools import tool
from langgraph.graph import StateGraph, START
from langgraph.graph.message import add_messages
from langgraph.prebuilt import ToolNode, tools_condition

@tool
def get_weather(city: str) -> str:
    """Return the current weather for a city."""
    return f"It is 31 degrees and sunny in {city}"

TOOLS = [get_weather]

class State(TypedDict):
    messages: Annotated[list, add_messages]

def build_graph(model):
    model_with_tools = model.bind_tools(TOOLS)

    def agent(state: State) -> dict:
        return {"messages": [model_with_tools.invoke(state["messages"])]}

    builder = StateGraph(State)
    builder.add_node("agent", agent)
    builder.add_node("tools", ToolNode(TOOLS))
    builder.add_edge(START, "agent")
    builder.add_conditional_edges("agent", tools_condition)
    builder.add_edge("tools", "agent")
    return builder.compile()
```

Save the second block as test_agent.py and run pytest -v test_agent.py. FakeToolModel adds the missing bind_tools so the fake can be used wherever the real code binds tools.

```python
from langchain_core.language_models import GenericFakeChatModel
from langchain_core.messages import AIMessage, HumanMessage, ToolMessage
from agent import build_graph

class FakeToolModel(GenericFakeChatModel):
    def bind_tools(self, tools, **kwargs):
        return self

def fake_model(*replies: AIMessage) -> FakeToolModel:
    return FakeToolModel(messages=iter(replies))

def test_plain_answer_needs_no_tool():
    graph = build_graph(fake_model(AIMessage("Hello! Ask me about the weather.")))
    result = graph.invoke({"messages": [HumanMessage("hi")]})
    assert [m.type for m in result["messages"]] == ["human", "ai"]

def test_weather_question_calls_tool_then_answers():
    tool_call = {"name": "get_weather", "args": {"city": "Pune"}, "id": "call_1"}
    graph = build_graph(fake_model(
        AIMessage("", tool_calls=[tool_call]),
        AIMessage("Pune is sunny at 31 degrees today."),
    ))
    result = graph.invoke({"messages": [HumanMessage("Weather in Pune?")]})
    types = [m.type for m in result["messages"]]
    tool_msg = next(m for m in result["messages"] if isinstance(m, ToolMessage))
    assert types == ["human", "ai", "tool", "ai"]
    assert tool_msg.content == "It is 31 degrees and sunny in Pune"
    assert result["messages"][-1].content == "Pune is sunny at 31 degrees today."
```

Both tests pass with no API key and no network. The second test scripts two model turns. The first turn asks for get_weather and the real ToolNode runs the real tool. The second turn is the final answer. The message types prove the graph went agent then tools then agent. Your timing will differ slightly.

```text
test_agent.py::test_plain_answer_needs_no_tool PASSED                    [ 50%]
test_agent.py::test_weather_question_calls_tool_then_answers PASSED      [100%]

============================== 2 passed in 0.20s ===============================
```

---

## 12. Production Tips & Debugging

- Pass models into nodes explicitly and never hardcode a provider inside a node.
- Script tool calls with real AIMessage objects including an id for each tool call.
- Keep a small real-model suite for prompt and model drift.
- Combine with Mock Tools in the next topic when a tool itself calls an external API.

> **Common mistake**
> 
> Mocking every test and never running anything against the real model. A prompt regression or a provider behaviour change then goes unnoticed until a user reports it.

---

## 13. Summary

Mock LLMs replace real model calls with scripted responses during tests. They remove cost and latency and randomness while the graph's real nodes and edges still run.

- Passing the model in as a dependency is what makes the swap easy.
- FakeListChatModel suits plain replies and GenericFakeChatModel suits tool calls. MagicMock checks what was sent.
- The next topic Mock Tools applies the same technique to Module 9's tools instead of the model.

