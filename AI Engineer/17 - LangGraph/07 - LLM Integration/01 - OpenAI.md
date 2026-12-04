# OpenAI

*AI Engineer › LangGraph › LLM Integration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/openai

Every LLM node so far in this course used ChatOpenAI without looking at it closely. This module looks at model providers properly. It starts with OpenAI because it is the provider most LangChain and LangGraph tutorials and examples use.

ChatOpenAI is a wrapper around OpenAI's API. It gives OpenAI models the same invoke and ainvoke and bind_tools methods that every LangChain chat model has. That shared interface is why switching to Anthropic or Gemini in the next two topics changes only the line that creates the model.

![ChatOpenAI wrapping the OpenAI API dropping into any LangGraph node](../images/openai/1786084078705-549616059.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building their first LangGraph agent needed a reliable well-documented model provider to start with. ChatOpenAI being the most widely used and well-supported option let them get a working prototype running within an hour with clear documentation for every configuration option they needed.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Building an agent needs a genuinely capable reliable language model behind it and integrating directly with a raw API would mean writing and maintaining custom request and response handling code.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> ChatOpenAI provides a clean consistent interface to OpenAI's models handling the API details so a node can focus purely on using the model not managing raw requests.

---

## 2. Core Concepts

### 2.1 Installing and authenticating

ChatOpenAI comes from the langchain-openai package (pip install langchain-openai and import from langchain_openai). It reads the API key from the OPENAI_API_KEY environment variable by default. You can also pass api_key directly but an environment variable is safer.

### 2.2 Choosing a model

The model parameter picks the OpenAI model. gpt-4o-mini is a cheap fast general model used in this course. Larger models cost more and handle harder tasks. OpenAI's reasoning models such as the gpt-5 family and the o-series think before answering and take a reasoning_effort setting instead of a custom temperature. Model names change often so always check OpenAI's current models page before choosing one.

### 2.3 Key configuration options

temperature controls randomness. max_tokens caps the reply length and is an alias for OpenAI's max_completion_tokens. timeout and max_retries control how long to wait and how often to retry on network errors and rate limits. All of these are passed when you create ChatOpenAI.

### 2.4 The same interface as every other provider

Once constructed ChatOpenAI supports invoke ainvoke and bind_tools exactly like every other chat model covered later in this module keeping node code portable across providers.

| Parameter | Purpose |
|---|---|
| model | Which OpenAI model to use |
| temperature | Randomness. Lower is more focused. Not used by reasoning models |
| max_tokens | Caps reply length (alias of max_completion_tokens) |
| reasoning_effort | How much a reasoning model thinks: for example low or medium or high |
| timeout and max_retries | How long to wait and how many times to retry |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using ChatOpenAI**
> 
> - Install langchain_openai and set the OPENAI_API_KEY environment variable.
> - Import ChatOpenAI and construct it once with the desired model and settings.
> - Use this instance inside any node calling invoke or ainvoke.
> - Bind tools with bind_tools when the node needs tool-calling support.

![ChatOpenAI settings model choosing which one temperature controlling creativity](../images/openai/1786084080654-652203291.png)

---

## 4. Architecture & System Design

### 4.1 Creating the model once centrally

Constructing the model instance once in a central shared location means every node using it stays unaffected if that configuration needs to change or the model gets swapped later.

![A model created in one central place every node using it staying unaffected by a later swap](../images/openai/1786084082351-547757465.png)

---

## 5. Examples

### 5.1 A simple example

First check the setup outside any graph. One invoke call returns an AIMessage. Its usage_metadata shows how many input and output tokens the call used which is what you pay for.

```python
from langchain_openai import ChatOpenAI

model = ChatOpenAI(model="gpt-4o-mini")
response = model.invoke("Explain an API in one sentence for a first year student.")

print(response.content)
print(response.usage_metadata)
```

If this prints a reply and a dict with input_tokens and output_tokens and total_tokens your key and package are working. An AuthenticationError means OPENAI_API_KEY is missing or wrong.

### 5.2 A slightly bigger example

init_chat_model from LangChain 1.x creates a chat model from a provider:model string. It returns the same ChatOpenAI object so you can keep one helper for all providers. Here two models are set up for two jobs: a low temperature one for facts and a high temperature one for creative text.

```python
from langchain.chat_models import init_chat_model

factual = init_chat_model("openai:gpt-4o-mini", temperature=0.2, max_tokens=150, timeout=30, max_retries=2)
creative = init_chat_model("openai:gpt-4o-mini", temperature=0.9, max_tokens=150)

print(type(factual).__name__, factual.model_name, factual.temperature, factual.max_tokens)
print(factual.invoke("Give the boiling point of water at sea level in Celsius.").content)
print(creative.invoke("Suggest a fun name for a chai stall.").content)
```

The first line prints ChatOpenAI gpt-4o-mini 0.2 150 which confirms init_chat_model built a normal ChatOpenAI. Change the string to anthropic:... or google_genai:... later and the rest of the code stays the same. For reasoning models create the model with reasoning_effort instead of temperature:

```python
from langchain_openai import ChatOpenAI

reasoning_model = ChatOpenAI(model="gpt-5-mini", reasoning_effort="low")
print(reasoning_model.invoke("Is 221 a prime number? Answer yes or no with the reason.").content)
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer support agent used ChatOpenAI with a low temperature setting for factual consistent replies while a separate creative writing assistant in the same company used a higher temperature ChatOpenAI instance for more varied exploratory suggestions.

---

## 6. Code Implementation

A ChatOpenAI instance configured with a specific model and temperature used inside a LangGraph node.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini", temperature=0.3, max_tokens=200)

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
result = graph.invoke({"question": "What is LangGraph in one sentence?", "answer": ""})
print(result["answer"])
```

---

## 7. Libraries & Ecosystem

- langchain-openai the package providing ChatOpenAI.
- langchain.chat_models.init_chat_model for creating any provider's model from a provider:model string.
- The OPENAI_API_KEY environment variable or an explicit api_key argument.
- python-dotenv commonly used to load the key from a local .env file during development.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- The most common provider in LangChain examples and documentation so help is easy to find.
- Same invoke and ainvoke and bind_tools interface as every other provider in this module.
- Reliable tool calling and structured output support for the agent patterns in this course.
- ChatOpenAI can also use OpenAI's newer Responses API by setting use_responses_api=True without changing node code.

### 8.2 Limitations

- Usage costs money per token requiring real cost monitoring in production.
- Requires network access and depends on OpenAI's service availability.

### 8.3 Alternatives to consider

Anthropic the next topic offers Claude models through ChatAnthropic with the same interface. Many teams test the same graph on two or three providers before choosing one.

---

## 9. Best Practices

- Store the API key in an environment variable never hardcoded directly in source code.
- Choose temperature deliberately lower for factual tasks higher for creative ones.
- Construct the model instance once centrally rather than recreating it inside every node.

---

## 10. Real Company Usage

OpenAI's own usage dashboard shows spend per API key and per project. Teams usually create separate keys or projects per environment such as development and production so costs and leaks are easy to track.

Teams set temperature and max_tokens per node. A classifier node may use a low temperature and a tiny max_tokens while a writing node gets more room.

usage_metadata on every AIMessage makes it simple to log tokens per request. LangSmith covered in Module 21 Observability records these numbers automatically for each run.

---

## 11. Hands-on Project

Here is a working graph that binds a tool to ChatOpenAI. It uses add_messages from the Messages module so tuple input like ("human", "...") is turned into a HumanMessage and every message gets an id.

```python
from typing import TypedDict, Annotated
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, START, END
from langgraph.graph.message import add_messages

@tool
def convert_to_celsius(fahrenheit: float) -> str:
    """Convert a Fahrenheit temperature to Celsius."""
    celsius = (fahrenheit - 32) * 5 / 9
    return f"{fahrenheit}F is {round(celsius, 1)}C"

tools = [convert_to_celsius]
model = ChatOpenAI(model="gpt-4o-mini", temperature=0).bind_tools(tools)
tool_node = ToolNode(tools)

class State(TypedDict):
    messages: Annotated[list, add_messages]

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
result = graph.invoke({"messages": [("human", "What is 98.6 fahrenheit in celsius?")]})
for message in result["messages"]:
    print(message.type, "|", message.content or message.tool_calls)
```

Run this script. You should see four messages: your question then an AIMessage with a tool call for convert_to_celsius then a ToolMessage with 98.6F is 37.0C and finally the model's answer. temperature=0 makes the tool choice and answer much more consistent but OpenAI does not guarantee identical output on every run.

---

## 12. Production Tips & Debugging

- Watch OpenAI usage dashboards or set programmatic budget alerts since costs scale directly with token usage.
- Set max_tokens deliberately avoiding unexpectedly long expensive replies for tasks that need short answers.
- Wrap model calls in the error handling and retry patterns from Module 3 since network issues or rate limits are a normal expected occurrence.

> **Common mistake**
> 
> Hardcoding an OpenAI API key directly in source code instead of loading it from an environment variable risking accidental exposure if that code is ever shared or committed to a public repository.

---

## 13. Summary

ChatOpenAI provides a clean consistent interface to OpenAI's models sharing the same invoke ainvoke and bind_tools pattern as every other LangChain provider.

- Configure model temperature and max_tokens deliberately for each use case.
- Store API keys securely in environment variables never hardcoded.
- The next topic Anthropic covers another major model provider using this exact same consistent interface.

