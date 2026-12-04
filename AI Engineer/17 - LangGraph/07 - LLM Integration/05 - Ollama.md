# Ollama

*AI Engineer › LangGraph › LLM Integration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/ollama-2

Every provider covered so far in this module is a hosted API that needs an internet connection and charges per use. Ollama is different. It is a free open-source tool that downloads an open-weight model and runs it on your own laptop or server. ChatOllama connects LangGraph to that local Ollama server so the model call never leaves your machine.

This matters for three reasons. Privacy-sensitive data can stay inside your own infrastructure. Development and testing cost nothing per call. And the graph keeps working offline once the model is downloaded.

![ChatOllama talking to a local Ollama server no external API call at all](../images/ollama-2/1786084297184-505122397.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Imagine a small hospital software team in Pune building an agent that summarises discharge notes. Their policy says patient data must not be sent to any outside company. They install Ollama on an office machine with a GPU and pull an 8B Llama model. Their LangGraph agent uses ChatOllama so every summary is produced on that machine and no patient text ever travels over the internet.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some data cannot be sent to a third-party API because of privacy law or contracts or internal policy. That rules out every hosted provider covered earlier in this module. Teams still want the same agent patterns and they need a model they can run themselves.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> ChatOllama lets a graph run entirely on local infrastructure. That is essential for private data and offline use and it removes per-call API costs while you are developing.

---

## 2. Core Concepts

### 2.1 Ollama runs a local model server

Ollama is a separate application that you install on your machine. It downloads models with ollama pull and serves them over a local HTTP endpoint at http://localhost:11434 by default. ChatOllama sends its requests to that endpoint. On a desktop the Ollama app starts the server for you. On a Linux server you run ollama serve or install it as a system service.

Models are named with tags such as llama3.1 or llama3.1:8b or qwen3:8b. The part after the colon picks a size or variant. Most library models are stored in a quantized format which shrinks the weights to about 4 bits per value. That is why an 8B model is only about a 5 GB download and fits on an ordinary laptop.

### 2.2 No API key needed

Since everything runs locally there is no API key to manage and no per-request bill. If Ollama runs on another machine in your network you pass its address with the base_url parameter. The same Ollama server also exposes an OpenAI-compatible endpoint at /v1 which the Local Models topic uses later.

### 2.3 The same familiar interface once connected

Once ChatOllama points at a running server invoke and ainvoke and stream and bind_tools work through the same LangChain interface as any hosted provider. Install it with pip install -U langchain-ollama. Two Ollama-specific options are worth knowing: num_ctx sets the context window in tokens and keep_alive controls how long the model stays loaded in memory after a call.

### 2.4 Real hardware requirements

Running a model locally needs real memory and ideally a GPU. A rough guide for 4-bit quantized models: an 8B model wants about 8 GB of free RAM or VRAM and a 70B model needs more than 40 GB. Ollama falls back to the CPU when there is no supported GPU. It still works but replies become much slower. Apple Silicon Macs run models well because the GPU shares the main memory.

Not every model supports tool calling. The original llama3 model does not. Llama 3.1 and newer families such as Qwen 3 do. Check the model's page in the Ollama library before using bind_tools.

| Aspect | Hosted provider | Ollama |
|---|---|---|
| Cost model | Pay per token | No per-use cost but you buy and run the hardware |
| Privacy | Data sent to the provider | Data stays on your machine |
| Internet needed | Yes | No once the model is downloaded |
| Model quality | Largest frontier models | Open models that fit your hardware |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using ChatOllama**
> 
> - Install Ollama from ollama.com.
> - Download a model that supports tools with ollama pull llama3.1.
> - Check that the server is running with ollama list or by opening http://localhost:11434 in a browser.
> - Install langchain-ollama and construct ChatOllama with the same model name.
> - Use it inside any node exactly like a hosted provider.

![No API key needed running entirely on your own machine](../images/ollama-2/1786084299203-396295827.png)

---

## 4. Architecture & System Design

### 4.1 Local model tradeoffs

Running locally gives you no usage cost and full data privacy. In return you need hardware and the open models that fit on one machine usually trail the largest hosted models in raw capability. Many teams therefore use Ollama for development and for privacy-bound steps while keeping a hosted model for the hardest reasoning.

![A local model's tradeoff no usage cost and full privacy but needing real hardware and less capability than the largest hosted models](../images/ollama-2/1786084300806-356338709.png)

---

## 5. Examples

### 5.1 A simple example

A minimal ChatOllama call that confirms the local server and the model are working.

```python
from langchain_ollama import ChatOllama

model = ChatOllama(model="llama3.1", base_url="http://localhost:11434", temperature=0)
reply = model.invoke("Reply with the single word ready if you can read this.")
print(reply.content)

```

### 5.2 A slightly bigger example

An LLM node that summarises a confidential internal note entirely on your machine. num_ctx is raised so longer notes fit in the model's context window.

```python
from typing import TypedDict
from langchain_ollama import ChatOllama
from langgraph.graph import StateGraph, START, END

model = ChatOllama(model="llama3.1", temperature=0, num_ctx=8192)

class State(TypedDict):
    note: str
    summary: str

def summarise_note(state: State) -> dict:
    prompt = f"Summarise this internal note in two lines:\n\n{state['note']}"
    response = model.invoke(prompt)
    return {"summary": response.content}

builder = StateGraph(State)
builder.add_node("summarise_note", summarise_note)
builder.add_edge(START, "summarise_note")
builder.add_edge("summarise_note", END)

graph = builder.compile()
note = "Vendor contract with Acme renews on 1 March. Legal wants a 10 percent price cap and a 60 day exit clause."
result = graph.invoke({"note": note, "summary": ""})
print(result["summary"])

```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A law firm reviewing confidential client documents can run its document review agent on its own servers through ChatOllama. That satisfies a strict internal rule against sending client data to any external service while still using the same LangGraph patterns as a hosted setup.

---

## 6. Code Implementation

A LangGraph node using ChatOllama running entirely against a local Ollama server. Run ollama pull llama3.1 once before trying it.

```python
from typing import TypedDict
from langchain_ollama import ChatOllama
from langgraph.graph import StateGraph, START, END

model = ChatOllama(model="llama3.1", temperature=0.3)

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

- langchain-ollama: the package providing the ChatOllama class.
- The Ollama application: installed and run separately on the local machine or a server.
- The Ollama model library: lists each model's sizes and whether it supports tools.
- LangGraph StateGraph: treats ChatOllama like any hosted LangChain chat model.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- No per-use API cost since inference runs on your own hardware.
- Data privacy because nothing is sent to an outside service.
- Works offline once the model has been downloaded.
- Simple setup: one install and one pull command.

### 8.2 Limitations

- Needs real compute. A capable GPU or an Apple Silicon Mac makes a big difference to speed.
- Open models that fit on one machine usually trail the largest hosted models in quality.
- Ollama is built for convenience on one machine and is not tuned for serving many users at once. The Local Models topic covers vLLM for that.

### 8.3 Alternatives to consider

For enterprise infrastructure that combines OpenAI's models with cloud hosting and compliance features see Azure OpenAI. It is the next topic in this module and sits between a public hosted API and a fully local model.

---

## 9. Best Practices

- Reach for Ollama when data privacy or offline use or zero API cost matters for your use case.
- Benchmark the local model on your real task before committing to it in production.
- Pick the model size from your hardware: start with a 7B or 8B model and move up only if quality falls short.
- Pin the exact model tag (for example llama3.1:8b) so a future pull does not silently change behaviour.

---

## 10. Real Company Usage

Organisations in healthcare and legal and finance that handle sensitive data under strict compliance rules often turn to local models when no external API is acceptable. Ollama is one of the most common ways to start.

Individual developers use Ollama during development and testing to avoid API costs while they iterate on a graph's design. They switch to a hosted provider only for final quality checks.

Teams weigh local model quality carefully against hosted alternatives. The tradeoff between privacy and raw model quality is a task-by-task decision and not a single company-wide answer.

---

## 11. Hands-on Project

Here is a working tool-calling agent using ChatOllama on local infrastructure. It needs a model with tool support so it uses llama3.1 and the add_messages reducer from Module 6.

```python
from typing import TypedDict, Annotated
from langchain_core.tools import tool
from langchain_ollama import ChatOllama
from langgraph.graph.message import add_messages
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, START

@tool
def convert_to_celsius(fahrenheit: float) -> str:
    """Convert a Fahrenheit temperature to Celsius."""
    celsius = (fahrenheit - 32) * 5 / 9
    return f"{fahrenheit}F is {round(celsius, 1)}C"

tools = [convert_to_celsius]
model = ChatOllama(model="llama3.1", temperature=0).bind_tools(tools)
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

Run this script with the Ollama server running locally. The model should call the tool and answer that 98.6F is 37.0C. Tool binding and routing and message handling work exactly like the earlier hosted examples while the entire model call happens on your own machine. Small local models sometimes skip the tool or pass odd arguments so print the full message list when testing.

---

## 12. Production Tips & Debugging

- Confirm the Ollama server is running before invoking a graph. A connection refused error on port 11434 almost always means it is not.
- A model not found error means you have not pulled that exact tag yet. Run ollama pull with the same name you passed to ChatOllama.
- Benchmark speed on your real hardware. The first call after a pause is slower because the model has to load into memory.
- Check tool support for your model in the Ollama library. Older models such as the original llama3 reject bind_tools requests.
- Ollama also lists cloud models whose names end in -cloud. Those run on Ollama's servers so use local tags when data must stay on your machine.

> **Common mistake**
> 
> Assuming a local model through Ollama will match a large hosted model on every task. Benchmark it against the real quality bar of your use case first and pick a model size your hardware can run at a usable speed.

---

## 13. Summary

ChatOllama connects LangGraph to a locally running open-weight model and avoids external API calls entirely.

- It offers privacy and offline use and no per-call cost in exchange for needing local hardware.
- Pick a model that supports tools (such as llama3.1) when your graph uses bind_tools.
- The next topic Azure OpenAI covers a middle-ground option that combines OpenAI's models with enterprise cloud infrastructure.

