# AIMessage

*AI Engineer › LangGraph › Messages* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/aimessage

HumanMessage represents what a person said. AIMessage is its counterpart representing what the model said back. Every time a chat model's invoke method is called whatever it returns is an AIMessage object not a plain string.

Earlier modules used it implicitly whenever response.content pulled text out of a model's reply. This topic looks directly at the AIMessage object itself and its fields. It also explains why keeping it as a proper object and not just its text matters for anything beyond the simplest single-turn use.

![A model generating a reply wrapped as AIMessage added to the shared history](../images/aimessage/1786065409472-598307040.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a tool-calling agent initially only stored response.content the plain text discarding the rest of the AIMessage object. This broke tool calling entirely since the tool_calls field needed to know what the model wanted to call lived on the AIMessage object itself not the plain text.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A model's reply carries more information than just its visible text including whether it requested a tool. Discarding the full AIMessage object and keeping only the text loses that information.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Keeping the full AIMessage object not just its text preserves everything the model's reply actually carries including tool requests.

---

## 2. Core Concepts

### 2.1 Every model reply is an AIMessage

Calling invoke on a LangChain chat model always returns an AIMessage object regardless of whether the reply is plain text or a tool request.

### 2.2 The content field for plain text

An AIMessage's content field holds the model's visible reply. For most OpenAI replies it is a plain string. Some providers return a list of content blocks instead (for example Anthropic models that also return reasoning blocks). The .text property always gives you just the joined text so it is the safer choice when you only want the words.

### 2.3 The tool_calls field for tool requests

An AIMessage carries a tool_calls field empty for a plain text reply populated when the model wants to call one or more tools exactly the field checked in the earlier Tool Selection Routing topic.

### 2.4 Keeping the whole object in message history

Adding the full AIMessage object to a messages list not just its content string preserves tool call information the next step in the graph might need.

### 2.5 Metadata that comes with every reply

An AIMessage also carries information about the call itself. usage_metadata holds input_tokens and output_tokens and total_tokens which is what you use to track cost per request. response_metadata holds provider details such as model_name and finish_reason. id is a unique message id and invalid_tool_calls collects tool requests whose arguments could not be parsed. None of this survives if you keep only the text.

| Field | Holds |
|---|---|
| content | The visible reply as a string or a list of content blocks |
| tool_calls | Any tool requests the model made |
| usage_metadata | Input output and total token counts |
| response_metadata | Provider details such as model_name and finish_reason |
| id | A unique id for the message |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow working with AIMessage**
> 
> - Call a chat model's invoke method with the conversation history.
> - The return value is always an AIMessage object.
> - Add this whole object not just its content to the messages list.
> - Downstream logic can check both content and tool_calls as needed.

![model.invoke always returning an AIMessage whether plain text or a tool request](../images/aimessage/1786065413139-623978155.png)

---

## 4. Architecture & System Design

### 4.1 Two key fields on an AIMessage

An AIMessage carries both a content field with the reply text and a tool_calls field that is populated only if the model requested a tool. Each entry in tool_calls is a dict with name and args and id. That id matters in the next topic because the ToolMessage carrying the tool's result must quote it back as tool_call_id so the model can match each result to its request.

![AIMessage's content field holding reply text tool_calls field holding any tool request](../images/aimessage/1786065411542-135744453.png)

---

## 5. Examples

### 5.1 A simple example

Building an AIMessage by hand shows every field without needing an API key. This is exactly the shape a model returns when it asks for a tool with no accompanying text.

```python
from langchain_core.messages import AIMessage

reply = AIMessage(
    content="",
    tool_calls=[{"name": "get_time", "args": {"city": "Delhi"}, "id": "call_abc123"}],
    usage_metadata={"input_tokens": 52, "output_tokens": 18, "total_tokens": 70},
    response_metadata={"model_name": "gpt-4o-mini", "finish_reason": "tool_calls"},
)

print(reply.type)
print(repr(reply.text))
print(reply.tool_calls[0]["name"], reply.tool_calls[0]["args"])
print(reply.usage_metadata["total_tokens"])
print(reply.response_metadata["finish_reason"])

# ai
# ''
# get_time {'city': 'Delhi'}
# 70
# tool_calls
```

The empty string on the second line is normal. A pure tool request often has no visible text at all so code that only reads content sees nothing.

### 5.2 A slightly bigger example

Two nodes calling the same model. One keeps only response.content and the other keeps the full AIMessage. GenericFakeChatModel from langchain_core returns scripted replies so this runs without an API key.

```python
import operator
from typing import TypedDict, Annotated
from langchain_core.language_models.fake_chat_models import GenericFakeChatModel
from langchain_core.messages import AIMessage, HumanMessage
from langgraph.graph import StateGraph, START, END

scripted_reply = AIMessage(
    content="",
    tool_calls=[{"name": "get_time", "args": {"city": "Delhi"}, "id": "call_1"}],
)
model = GenericFakeChatModel(messages=iter([scripted_reply, scripted_reply]))

class State(TypedDict):
    messages: Annotated[list, operator.add]

def keep_only_text(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response.content]}

def keep_full_message(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

def build(node):
    builder = StateGraph(State)
    builder.add_node("call_model", node)
    builder.add_edge(START, "call_model")
    builder.add_edge("call_model", END)
    return builder.compile()

question = {"messages": [HumanMessage(content="What time is it in Delhi?")]}
text_only = build(keep_only_text).invoke(question)["messages"][-1]
full = build(keep_full_message).invoke(question)["messages"][-1]

print(repr(text_only))
print(type(full).__name__, full.tool_calls[0]["name"], full.tool_calls[0]["args"])


# ''
# AIMessage get_time {'city': 'Delhi'}
```

The text-only node stored an empty string and the tool request is gone for good. A router like tools_condition would have nothing to check. The full-message node kept the request so the graph can still run the tool.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A research assistant agent kept every AIMessage not just its text in the shared conversation history letting the graph correctly track and replay exactly which tools the model had already called across a multi-step research session.

---

## 6. Code Implementation

A node calling a model and storing the full AIMessage preserving any tool call information.

```python
from typing import TypedDict, Annotated
import operator
from langchain_core.messages import HumanMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    messages: Annotated[list, operator.add]

def call_model(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", END)

graph = builder.compile()
result = graph.invoke({"messages": [HumanMessage(content="Explain AIMessage in one sentence")]})
last = result["messages"][-1]
print("Content:", last.content)
print("Tool calls:", last.tool_calls)
```

This needs langchain-openai and an OPENAI_API_KEY. The first line prints the model's one-sentence answer which varies between runs. The second prints Tool calls: [] because no tools were bound to this model so it can only reply with text.

---

## 7. Libraries & Ecosystem

- langchain_core.messages.AIMessage the class every chat model reply is returned as.
- A chat model's bind_tools method populating the tool_calls field when relevant from the earlier Tool Node topic.
- operator.add accumulating a growing list of AIMessage and HumanMessage objects together.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Preserves everything a model's reply carries not just its visible text.
- Enables tool selection routing and other patterns needing tool_calls information.
- Consistent structure across every chat model provider LangChain supports.

### 8.2 Limitations

- Storing the full object uses slightly more memory than storing just the text string.
- Beginners commonly reach only for content missing the tool_calls field entirely until they need it.

### 8.3 Alternatives to consider

For the message representing a tool's actual result rather than the model's request to call it ToolMessage the next topic in this module is the matching class.

---

## 9. Best Practices

- Always store the full AIMessage object in message history never just its content string.
- Check tool_calls explicitly whenever a graph might involve tool-calling exactly like the tools_condition pattern from Module 5.
- Treat content and tool_calls as two related but distinct pieces of information an AIMessage carries.

---

## 10. Real Company Usage

Every production tool-calling LangGraph agent depends on preserving the full AIMessage object since tool_calls is what actually drives the tool selection routing pattern from Module 5.

Teams debugging an agent's tool-calling behavior commonly inspect the raw AIMessage object directly since content alone hides the tool request details entirely.

Cost dashboards in tools such as LangSmith read token counts from the usage_metadata on each AIMessage. Teams that convert replies to plain strings early lose that data and cannot see which step of a graph is expensive.

---

## 11. Hands-on Project

Here is a working graph showing both a plain text AIMessage and one with a tool request printed side by side.

```python
from typing import TypedDict, Annotated
import operator
from langchain_core.tools import tool
from langchain_core.messages import HumanMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

@tool
def get_time(city: str) -> str:
    """Get the current time in a city."""
    return f"It is 3 PM in {city}"

model = ChatOpenAI(model="gpt-4o-mini").bind_tools([get_time])

class State(TypedDict):
    messages: Annotated[list, operator.add]

def call_model(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", END)

graph = builder.compile()

plain_result = graph.invoke({"messages": [HumanMessage(content="Say hello in one word")]})
tool_result = graph.invoke({"messages": [HumanMessage(content="What time is it in Delhi?")]})

print("Plain reply tool_calls:", plain_result["messages"][-1].tool_calls)
print("Tool-requesting reply tool_calls:", tool_result["messages"][-1].tool_calls)
```

Run this script with OPENAI_API_KEY set and compare both printed lines. The plain greeting gives Plain reply tool_calls: []. The time question gives a list with one entry similar to [{'name': 'get_time', 'args': {'city': 'Delhi'}, 'id': 'call_...', 'type': 'tool_call'}] with a different id each run. Both were captured because the full AIMessage object was kept and not just its content. The graph stops there because it has no tool node so the tool never actually runs.

---

## 12. Production Tips & Debugging

- When debugging unexpected tool-calling behavior print the full AIMessage object not just its content to see tool_calls directly.
- Never discard the AIMessage object early in a graph since a later node might need tool_calls even if an earlier one only needed content.
- Remember an AIMessage can have empty content and only tool_calls populated a common shape when a model purely requests a tool with no accompanying text.
- Every AIMessage with tool_calls must be followed by one ToolMessage per call before the next model call. Providers such as OpenAI reject the request otherwise so never drop or reorder those messages when trimming history.
- Read usage_metadata from each reply and log token counts per node to find which step in a graph costs the most.

> **Common mistake**
> 
> Extracting only response.content from a model's reply early in a graph and discarding the rest of the AIMessage object then being unable to check tool_calls in a later step that actually needs it.

---

## 13. Summary

AIMessage represents the model's reply carrying both its visible content and any tool_calls it requested.

- Every chat model invoke call returns an AIMessage never a plain string.
- Always preserve the full object in message history not just its text.
- The next topic ToolMessage covers representing a tool's actual result once it has run.

