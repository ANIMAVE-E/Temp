# Groq

*AI Engineer › LangGraph › LLM Integration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/groq

Groq is a different kind of provider from the previous three. OpenAI and Anthropic and Google train their own models. Groq does not. It runs well-known open-weight models such as Meta's Llama and OpenAI's gpt-oss on its own chip called the LPU (Language Processing Unit) which is designed only for fast inference. ChatGroq brings that speed into LangGraph.

The interface stays the same as everything covered so far: invoke and ainvoke and stream and bind_tools. What changes is the reason you pick it. Groq is worth reaching for when the time a user waits for a reply matters more than having the single most capable model.

One naming trap first. Groq with a q is the inference company covered here. Grok with a k is the chatbot and model family from Elon Musk's xAI. They are unrelated and the LangChain packages are different too.

![ChatGroq running open models on custom hardware delivering extremely fast inference](../images/groq/1786084240156-230688080.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Picture a team in Bengaluru building a Hindi and English voice assistant for a food delivery app. The caller speaks and the assistant must answer in well under a second or the pause feels like a dropped call. With their first provider the reply often took two to three seconds to start. They moved only the reply node to ChatGroq with a small Llama model and streamed the tokens into the speech engine. The first words now arrived fast enough for the conversation to feel natural.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some products are latency-sensitive: voice agents and live chat and autocomplete style tools. In these a correct reply that arrives late still feels broken. Two numbers matter here. Time to first token is how long before the first word appears. Tokens per second is how fast the rest of the reply streams after that.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> ChatGroq gives LangGraph access to very fast inference of open models through the same chat model interface. You can speed up one latency-critical node without rewriting the rest of the graph.

---

## 2. Core Concepts

### 2.1 Installing and authenticating

Install the package with pip install -U langchain-groq and create a key in the GroqCloud console. ChatGroq reads it from the GROQ_API_KEY environment variable. Useful constructor options are model and temperature and max_tokens and timeout and max_retries.

GroqCloud has a free tier with request and token rate limits. It is enough for learning and prototypes but plan for a paid tier and handle rate limit errors before real traffic arrives.

### 2.2 Groq hosts open-weight models

Unlike OpenAI or Anthropic that serve their own proprietary models Groq hosts open-weight models. You choose one through the model parameter. At the time of writing the list includes IDs such as llama-3.1-8b-instant and llama-3.3-70b-versatile and openai/gpt-oss-120b. Groq adds and retires models often so always copy current IDs from the models page in the Groq docs rather than from old blog posts.

Smaller models such as the 8B Llama are the fastest and cheapest. Larger ones such as the 70B Llama or gpt-oss-120b are slower but follow instructions and call tools more reliably.

### 2.3 The core value: extremely fast inference

Groq's LPU is built for token generation and commonly streams hundreds of tokens per second on smaller models. That makes it a strong choice when raw response speed is a product requirement. Groq's API is also OpenAI-compatible at https://api.groq.com/openai/v1 so existing OpenAI SDK code can be pointed at it by changing the base URL and key.

### 2.4 The same familiar interface

invoke and ainvoke and stream and bind_tools work the same way as with every other provider in this module. with_structured_output works too. Switching a node to ChatGroq usually means changing only the import and the constructor line.

| Provider | What it offers | Typical reason to pick it |
|---|---|---|
| OpenAI Anthropic Gemini | Their own proprietary frontier models | Best capability on hard tasks |
| Groq | Very fast inference of open-weight models | Low latency for voice and live chat |
| Ollama (next topic) | Open models on your own machine | Privacy and offline work |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using ChatGroq**
> 
> - Install langchain-groq and set the GROQ_API_KEY environment variable.
> - Pick a current model ID from the Groq models page.
> - Import ChatGroq and construct it with that model.
> - Use it inside any node exactly like any other provider.
> - Measure time to first token and total latency for your own prompts and compare with your current provider.

![Groq hosting open-weight models not a proprietary model of its own](../images/groq/1786084243654-830035676.png)

---

## 4. Architecture & System Design

### 4.1 When Groq's speed genuinely matters

For a latency-sensitive use case such as real-time voice the speed advantage becomes a measurable benefit. A common design keeps a fast Groq model on the node that talks to the user and sends slower background work such as detailed analysis or report writing to a more capable model in another node.

![A latency-sensitive use case where Groq's speed is a genuine real advantage](../images/groq/1786084242037-21062544.png)

---

## 5. Examples

### 5.1 A simple example

A minimal ChatGroq call that also times the request and prints token usage. This confirms that the key and the model ID work.

```python
import time
from langchain_groq import ChatGroq

model = ChatGroq(model="llama-3.1-8b-instant", temperature=0)

start = time.perf_counter()
reply = model.invoke("Name the capital of Karnataka in one word.")
elapsed = time.perf_counter() - start

print(reply.content)
print(f"Took {elapsed:.2f} seconds")
print(reply.usage_metadata)

```

### 5.2 A slightly bigger example

For voice and chat the number a user feels is time to first token. Streaming the reply lets you measure it and show words as soon as they arrive.

```python
import time
from langchain_groq import ChatGroq

model = ChatGroq(model="llama-3.1-8b-instant", temperature=0)

start = time.perf_counter()
first_token_at = None
for chunk in model.stream("Explain what an API is in two short sentences."):
    if first_token_at is None and chunk.content:
        first_token_at = time.perf_counter() - start
    print(chunk.content, end="", flush=True)

total = time.perf_counter() - start
print(f"\nFirst token after {first_token_at:.2f}s and full reply after {total:.2f}s")

```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A live customer chat widget can use ChatGroq for a quick acknowledgement node that replies at once to confirm the message was received. A slower and more capable model then writes the detailed follow-up in a separate node. The user sees an instant response while the careful answer is still being prepared.

---

## 6. Code Implementation

A LangGraph node using ChatGroq structurally identical to the earlier provider examples.

```python
from typing import TypedDict
from langchain_groq import ChatGroq
from langgraph.graph import StateGraph, START, END

model = ChatGroq(model="llama-3.1-8b-instant", temperature=0.3)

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

- langchain-groq: the package providing the ChatGroq class.
- The GROQ_API_KEY environment variable for authentication.
- The Groq models page: the source of truth for current model IDs and their rate limits.
- LangGraph StateGraph: treats ChatGroq like any other LangChain chat model.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Very fast inference which is a measurable advantage for latency-sensitive use cases.
- The same LangChain interface so it is easy to adopt alongside other providers.
- Usually low prices per token for the open-weight models it hosts and a free tier for learning.

### 8.2 Limitations

- Limited to the open-weight models Groq hosts. You cannot run proprietary models such as GPT or Claude on it.
- Model capability still needs testing for your task because speed does not guarantee a good answer.
- Model IDs get retired over time so hard-coded names need updating.

### 8.3 Alternatives to consider

To run an open model entirely on your own machine with no external API at all look at Ollama. It is the next topic in this module.

---

## 9. Best Practices

- Reach for Groq when response latency is a measured product requirement and not just a general wish for speed.
- Test answer quality on your own examples because the fastest small model may not be accurate enough.
- Use a mixed approach: Groq for latency-critical nodes and a more capable provider for nodes that need deeper reasoning.
- Keep the model ID in configuration so you can switch when Groq retires a model.

---

## 10. Real Company Usage

Groq's API is OpenAI-compatible so many teams trial it by pointing their existing OpenAI client code at Groq's base URL and comparing latency on their own prompts. Voice assistants and live chat tools are the typical candidates.

Production systems often mix providers on purpose: a fast Groq model for time-critical steps and a more capable model for steps where quality matters more than speed. LangGraph makes this easy because each node can hold its own model.

Teams benchmark end-to-end latency and not just tokens per second. Network distance and retries and your own application code all add to what the user actually feels.

---

## 11. Hands-on Project

Here is a working tool-calling agent using ChatGroq. It uses the add_messages reducer from Module 6 and the larger llama-3.3-70b-versatile model because bigger models choose and fill tool arguments more reliably than the smallest ones.

```python
from typing import TypedDict, Annotated
from langchain_core.tools import tool
from langchain_groq import ChatGroq
from langgraph.graph.message import add_messages
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, START

@tool
def convert_to_celsius(fahrenheit: float) -> str:
    """Convert a Fahrenheit temperature to Celsius."""
    celsius = (fahrenheit - 32) * 5 / 9
    return f"{fahrenheit}F is {round(celsius, 1)}C"

tools = [convert_to_celsius]
model = ChatGroq(model="llama-3.3-70b-versatile", temperature=0).bind_tools(tools)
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

Run this script and compare the response time against the earlier provider examples in this module. The model should call the tool once and then answer that 98.6F is 37.0C. The graph structure stayed identical and only the provider changed which shows LangChain's consistent interface in practice.

---

## 12. Production Tips & Debugging

- Measure real end-to-end latency for your own prompts and not just published benchmarks.
- Check whether the open-weight model meets your quality bar and not only your speed target.
- Handle rate limit errors (HTTP 429) with retries and backoff. The free tier hits them quickly under load.
- If a call fails with a model not found error check whether Groq has retired that model ID.

> **Common mistake**
> 
> Choosing Groq only for its speed reputation without checking that the open-weight model it hosts meets the task's quality bar. Speed is worth little if latency was never the bottleneck or if the answers are wrong.

---

## 13. Summary

ChatGroq brings very fast inference of open-weight models into LangGraph. It is most valuable for latency-sensitive use cases such as voice and live chat.

- It shares the same standard LangChain interface as every other provider covered in this module.
- Measure time to first token and total latency and check answer quality alongside speed.
- The next topic Ollama covers running open models entirely on your own machine with no external API at all.

