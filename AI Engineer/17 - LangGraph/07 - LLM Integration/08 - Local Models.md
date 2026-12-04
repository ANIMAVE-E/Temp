# Local Models

*AI Engineer › LangGraph › LLM Integration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/local-models

Ollama covered earlier in this module is the simplest way to run a model locally. This final topic zooms out to local models more broadly. It covers two other serving engines called vLLM and llama.cpp and helps you decide when running a model yourself is the right call at all.

Most local serving tools expose an OpenAI-compatible HTTP API. That means you can connect them to LangGraph with the familiar ChatOpenAI class by changing only base_url and the model name. invoke and ainvoke and bind_tools then work exactly as they did for every hosted provider in this module.

![Local model options Ollama for simplest setup vLLM and llama.cpp for more control](../images/local-models/1786084465826-521645446.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Picture an IT services company in Hyderabad that started an internal HR helpdesk agent on Ollama running on one GPU server. When the whole company of 5000 people started using it at the start of each month replies slowed to a crawl because requests queued up one behind another. They moved the same model to vLLM on the same GPU. vLLM batches many requests together so the queue cleared. Their LangGraph node code did not change at all. Only the base_url changed.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Different local deployments have different needs. A developer laptop and a small team's shared server and a busy production cluster and a low-power edge device are each best served by a different tool. Picking the wrong one either wastes hardware or leaves users waiting.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Knowing the local model landscape beyond Ollama helps you pick the right engine for the real scale and hardware of a deployment while keeping the same LangGraph code.

---

## 2. Core Concepts

### 2.1 Ollama the simplest starting point

For individual development or a small simple deployment Ollama remains the easiest way to get a local model running. One install and one pull command and you have a server on port 11434. Ollama also serves an OpenAI-compatible API at http://localhost:11434/v1 so the ChatOpenAI pattern in this topic works with it too.

### 2.2 vLLM built for throughput

vLLM is an open-source serving engine built for high throughput on GPUs. Two ideas make it fast. PagedAttention stores the attention cache in small blocks so GPU memory is not wasted. Continuous batching adds new requests to the running batch as soon as there is room instead of waiting for the whole batch to finish. Together they let one GPU serve many users at once.

You start it with a Hugging Face model ID such as vllm serve Qwen/Qwen2.5-7B-Instruct and it listens on port 8000 by default. The model name you pass to ChatOpenAI must match the name the server was started with. For tool calling vLLM needs two extra flags: --enable-auto-tool-choice and a --tool-call-parser that matches the model family (hermes for Qwen 2.5).

### 2.3 llama.cpp for lightweight or constrained hardware

llama.cpp is a C and C++ inference engine built to run models efficiently on ordinary hardware including laptops without a GPU and Apple Silicon Macs. It uses the GGUF file format which stores quantized weights so a 7B or 8B model fits in a few gigabytes. Its llama-server program exposes an OpenAI-compatible API on port 8080 by default and supports tool calling when started with the --jinja flag. Ollama originally grew out of llama.cpp which is why both handle GGUF models well.

### 2.4 Deciding whether local is the right call at all

Before choosing a tool ask whether local hosting makes sense at all. A GPU server costs money every month whether it is busy or idle and someone has to patch it and monitor it and upgrade models. A hosted API costs nothing when idle. Local hosting usually wins only when data cannot leave your network or when traffic is high and steady enough that owning the hardware is cheaper than paying per token.

If you just want a desktop app to try models LM Studio is another option. It offers a model browser and a chat window and also runs an OpenAI-compatible server on port 1234.

| Local tool | Best fit | Default OpenAI-compatible URL |
|---|---|---|
| Ollama | Quick personal setup and simple deployments | http://localhost:11434/v1 |
| vLLM | High-throughput production serving on GPUs | http://localhost:8000/v1 |
| llama.cpp (llama-server) | Laptops and CPU-only or edge hardware | http://localhost:8080/v1 |
| LM Studio | Desktop app for trying models | http://localhost:1234/v1 |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow choosing a local model path**
> 
> - Decide whether local hosting is needed at all: privacy rules or steady high traffic or offline use.
> - Assess the scale: one developer or a small team or many concurrent users or an edge device.
> - Choose the matching tool: Ollama or vLLM or llama.cpp.
> - Start its OpenAI-compatible server with a model that supports tools if your graph needs them.
> - Connect it with ChatOpenAI using that server's base_url and model name.

![Choosing a provider path hosted API for easiest setup versus local model for full control](../images/local-models/1786084467771-264987974.png)

---

## 4. Architecture & System Design

### 4.1 The interface stays consistent regardless of local tool

Because every one of these tools speaks the same OpenAI-compatible API the node code stays portable. You can develop against Ollama on your laptop and deploy against vLLM in production by changing two configuration values.

One caution: ChatOpenAI is written for OpenAI's official API. Extra fields that some local servers add such as separate reasoning text may be dropped. If you need those fields use the provider's own LangChain integration such as ChatOllama where one exists.

![Any local server the standard LangChain interface still applying once connected](../images/local-models/1786084469412-235617635.png)

---

## 5. Examples

### 5.1 A simple example

Connecting to a vLLM server through its OpenAI-compatible endpoint with ChatOpenAI. Start the server first with vllm serve Qwen/Qwen2.5-7B-Instruct.

```python
from langchain_openai import ChatOpenAI

model = ChatOpenAI(
    model="Qwen/Qwen2.5-7B-Instruct",
    base_url="http://localhost:8000/v1",
    api_key="EMPTY",
    temperature=0,
)
reply = model.invoke("Say hello in Hindi and English.")
print(reply.content)

```

### 5.2 A slightly bigger example

A small factory function that records the choice between local engines in one place. Switching from Ollama on a laptop to vLLM in production becomes a one-word change.

```python
from langchain_openai import ChatOpenAI

LOCAL_SERVERS = {
    "ollama": ("http://localhost:11434/v1", "llama3.1"),
    "vllm": ("http://localhost:8000/v1", "Qwen/Qwen2.5-7B-Instruct"),
    "llamacpp": ("http://localhost:8080/v1", "local-gguf"),
}

def make_local_model(backend: str, temperature: float = 0.3) -> ChatOpenAI:
    base_url, model_name = LOCAL_SERVERS[backend]
    return ChatOpenAI(model=model_name, base_url=base_url, api_key="EMPTY", temperature=temperature)

model = make_local_model("vllm")
print(model.model_name, model.openai_api_base)

```

```text
Qwen/Qwen2.5-7B-Instruct http://localhost:8000/v1
```

llama-server serves whichever GGUF file it was started with so the model name sent to it is only a label. vLLM and Ollama do check the name.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A company running a high-volume internal tool can serve its model through vLLM on dedicated GPUs. It moves from Ollama once request volume grows beyond what one-request-at-a-time serving can handle while the LangGraph code stays the same.

---

## 6. Code Implementation

Connecting a LangGraph node to a local vLLM server through its OpenAI-compatible endpoint. vLLM does not check the API key unless you start it with --api-key but ChatOpenAI needs some value so any placeholder such as EMPTY works.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(
    model="Qwen/Qwen2.5-7B-Instruct",
    base_url="http://localhost:8000/v1",
    api_key="EMPTY",
    temperature=0.3,
)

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

- vLLM: a high-throughput GPU serving engine with an OpenAI-compatible API.
- llama.cpp: a lightweight engine for GGUF models on CPUs and laptops and edge devices.
- Ollama and LM Studio: easy local runners that also expose OpenAI-compatible endpoints.
- langchain-openai's ChatOpenAI: reusable against any OpenAI-compatible local endpoint through the base_url parameter.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A tool to match each scale from a single laptop to high-throughput production.
- Full data privacy and no per-token bill exactly like Ollama but with more control over serving performance.
- The OpenAI-compatible API keeps node code portable across engines.

### 8.2 Limitations

- More setup and operations work than a hosted API or Ollama: GPU drivers and monitoring and model upgrades.
- Hardware costs money even when idle.
- Tool calling depends on the right server flags and a model that supports it.

### 8.3 Alternatives to consider

For a straightforward local setup that does not need high-throughput serving Ollama from earlier in this module remains the simpler starting point. If nothing forces you to self-host a hosted provider is often cheaper overall.

---

## 9. Best Practices

- Match the serving tool to the real deployment scale instead of defaulting to the most complex option.
- Load-test with realistic concurrent requests before choosing between Ollama and vLLM.
- Keep base_url and model name in configuration so you can switch engines without code changes.
- Revisit the hosted versus local decision periodically since hardware costs and API prices and open model quality all keep changing.

---

## 10. Real Company Usage

Teams scaling beyond a prototype often move from Ollama to vLLM once request volume needs efficient batched serving. vLLM is widely used in production and many cloud platforms offer it as a managed option.

Edge and resource-constrained deployments such as on-device apps commonly rely on llama.cpp because it runs quantized GGUF models without a dedicated GPU.

The choice between hosted providers and local models is revisited regularly by many teams as hardware costs and hosted prices and open model quality keep shifting.

---

## 11. Hands-on Project

Here is a working tool-calling agent connected to a local vLLM server. Start the server with tool calling switched on: vllm serve Qwen/Qwen2.5-7B-Instruct --enable-auto-tool-choice --tool-call-parser hermes. The agent uses the add_messages reducer from Module 6.

```python
from typing import TypedDict, Annotated
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langgraph.graph.message import add_messages
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, START

@tool
def convert_to_celsius(fahrenheit: float) -> str:
    """Convert a Fahrenheit temperature to Celsius."""
    celsius = (fahrenheit - 32) * 5 / 9
    return f"{fahrenheit}F is {round(celsius, 1)}C"

tools = [convert_to_celsius]
model = ChatOpenAI(
    model="Qwen/Qwen2.5-7B-Instruct",
    base_url="http://localhost:8000/v1",
    api_key="EMPTY",
    temperature=0,
).bind_tools(tools)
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
print(result["messages"][-1].content)

```

Run this script against the running server. The model should call the tool and answer that 98.6F is 37.0C. The graph structure is identical to every provider example in this module which shows that LangChain's interface holds whether the model is hosted remotely or run on your own GPU. If the model replies in plain text without calling the tool check that the server was started with the two tool flags.

---

## 12. Production Tips & Debugging

- Choose vLLM once request volume needs batched production-grade serving instead of Ollama's simpler setup.
- Choose llama.cpp for CPU-only or edge hardware.
- A 404 model not found error from vLLM usually means the model name in ChatOpenAI does not match the served name.
- Watch GPU memory: vLLM reserves most of it up front by default so do not run two engines on the same GPU without limiting it.

> **Common mistake**
> 
> Setting up a complex high-throughput stack like vLLM for a use case that only needed Ollama. The extra operations work buys nothing if the deployment never reaches that scale.

---

## 13. Summary

Local models extend beyond Ollama to vLLM for high-throughput GPU serving and llama.cpp for modest hardware. Each connects to LangGraph through the same standard interface.

- Match the local tool to the real deployment scale and check first that self-hosting is worth it.
- The OpenAI-compatible API pattern lets ChatOpenAI work against Ollama and vLLM and llama.cpp and LM Studio.
- This completes the LLM Integration module. The next module Prompt Engineering covers writing effective prompts for whichever provider a graph uses.

