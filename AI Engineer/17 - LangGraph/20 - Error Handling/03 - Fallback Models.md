# Fallback Models

*AI Engineer › LangGraph › Error Handling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/fallback-models

Retry Policies covered retrying the same call in the hope that a short glitch clears. Fallback models cover a different situation. The primary provider is having a real outage or is rate limiting you hard and retrying the same provider will not help. The answer is to send the request to a different model instead.

This reuses Module 7's multi provider knowledge. Every LangChain chat model shares the same Runnable interface (invoke ainvoke stream batch) so swapping providers at runtime is a practical and well supported pattern.

![A primary model failing repeatedly switching to a backup provider the graph continuing to work](../images/fallback-models/1786090759066-467172250.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A customer facing agent went down for hours during an outage at its only model provider. Retrying the same provider never helped. After the incident the team added a fallback to a second provider with with_fallbacks and a short timeout on the primary. During the next outage the agent kept answering customers through the backup.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A real provider-wide outage makes retrying the exact same provider pointless and without a fallback the entire application goes down for as long as that outage lasts.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A fallback model lets a graph automatically switch to a different provider during a real outage something retrying the same failing provider can never solve.

---

## 2. Core Concepts

### 2.1 with_fallbacks chains providers together

Every Runnable in LangChain has a with_fallbacks method. primary.with_fallbacks([backup]) returns a new Runnable that calls primary first. If primary raises one of the exceptions in exceptions_to_handle (default: any Exception) it calls backup with the same input. You can list several backups and they are tried in order.

### 2.2 Reusing Module 7's provider interface consistency

Because every provider from Module 7 accepts the same messages and returns an AIMessage a fallback can be a completely different provider. OpenAI falling back to Anthropic needs no change elsewhere in the graph. Two things do differ. The two models need their own setup (API keys and model names) and features such as tools must be set up on each one. Call bind_tools or with_structured_output on each model first and then chain the results with with_fallbacks.

### 2.3 Fallback versus retry a different failure mode

Retry Policies handle short transient failures. Fallback models handle sustained failures such as an outage or a quota that is used up. Also limit what triggers a fallback. A 400 bad request caused by your own prompt will fail on the backup too so pass exceptions_to_handle with only the outage style errors you expect.

### 2.4 Combining retry and fallback together

A resilient node uses both but keeps the retry budget small. Chat model clients already retry on their own (ChatOpenAI's max_retries default is 2) and the default request timeout is long. For fast failover set a short timeout and max_retries of 0 or 1 on the primary. Otherwise users wait through every primary retry before the backup is tried.

| Failure Type | Right Tool |
|---|---|
| Transient temporary | Retry Policies from the previous topic |
| Sustained provider outage | Fallback models this topic |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow configuring a fallback model**
> 
> - Construct your primary model as in Module 7's pattern.
> - Construct a backup model from a different provider sharing the same interface.
> - Chain them with primary_model.with_fallbacks([backup_model]).
> - Use the combined model exactly like any other automatic fallback happens transparently on failure.

![Retry policy trying the same provider again versus a fallback model switching to a genuinely different provider entirely](../images/fallback-models/1786090762995-102470515.png)

---

## 4. Architecture & System Design

### 4.1 Provider diversity as resilience

Pick a fallback from a different provider and not just a different model from the same provider. A provider wide outage would take both down together. Also check that the backup can handle your prompt size and features and log which model served each request. A sudden rise in fallback traffic is an early warning about your primary provider.

---

## 5. Examples

### 5.1 A simple example

A primary that always fails and a backup chained with with_fallbacks. The primary is a RunnableLambda that raises ConnectionError and the backup is a FakeListChatModel so this runs offline.

```python
from langchain_core.language_models.fake_chat_models import FakeListChatModel
from langchain_core.runnables import RunnableLambda

def primary_model(prompt):
    raise ConnectionError("Primary provider is down (simulated outage)")

primary = RunnableLambda(primary_model)
backup = FakeListChatModel(responses=["LangGraph builds stateful agent workflows as graphs."])

resilient_model = primary.with_fallbacks([backup])

response = resilient_model.invoke("What is LangGraph in one sentence?")
print(response.content)
```

Output:

```text
LangGraph builds stateful agent workflows as graphs.
```

### 5.2 A slightly bigger example

A LangGraph node that only falls back on outage style errors. exceptions_to_handle=(ProviderDown,) means a bad request error is not sent to the backup because it would fail there too. The node handles that case itself.

```python
from typing import TypedDict
from langchain_core.language_models.fake_chat_models import FakeListChatModel
from langchain_core.runnables import RunnableLambda
from langgraph.graph import StateGraph, START, END

class ProviderDown(Exception):
    pass

class BadRequest(Exception):
    pass

def primary_call(prompt):
    if len(prompt) > 40:
        raise BadRequest("400 context length exceeded")
    raise ProviderDown("503 service unavailable")

primary = RunnableLambda(primary_call)
backup = FakeListChatModel(responses=["Your order ships tomorrow."])

resilient_model = primary.with_fallbacks([backup], exceptions_to_handle=(ProviderDown,))

class State(TypedDict):
    question: str
    answer: str

def answer_node(state: State) -> dict:
    try:
        return {"answer": resilient_model.invoke(state["question"]).content}
    except BadRequest as e:
        return {"answer": f"Not sent to backup: {e}"}

builder = StateGraph(State)
builder.add_node("answer_node", answer_node)
builder.add_edge(START, "answer_node")
builder.add_edge("answer_node", END)
graph = builder.compile()

print(graph.invoke({"question": "When will my order ship?", "answer": ""})["answer"])
print(graph.invoke({"question": "Summarise this 900 page annual report for me", "answer": ""})["answer"])
```

Output:

```text
Your order ships tomorrow.
Not sent to backup: 400 context length exceeded
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer support platform can chain an OpenAI primary model with an Anthropic fallback. Even a long outage at one provider then does not take down the chat experience. The team should also log which provider served each reply so they notice when the fallback starts carrying real traffic.

---

## 6. Code Implementation

A primary and fallback model chained together. The primary has a short timeout and a single retry so a failing primary hands over quickly. This needs the langchain-anthropic package plus OPENAI_API_KEY and ANTHROPIC_API_KEY.

```python
from langchain_openai import ChatOpenAI
from langchain_anthropic import ChatAnthropic

primary_model = ChatOpenAI(model="gpt-4o-mini", timeout=20, max_retries=1)
fallback_model = ChatAnthropic(model="claude-opus-5-5", timeout=30, max_retries=1)

resilient_model = primary_model.with_fallbacks([fallback_model])

response = resilient_model.invoke("What is LangGraph in one sentence?")
print(response.content)
```

---

## 7. Libraries & Ecosystem

- Runnable.with_fallbacks(fallbacks exceptions_to_handle exception_key) from langchain_core: the mechanism covered in this topic.
- Module 7's provider integrations (langchain-openai langchain-anthropic langchain-google-genai and others) which share one chat model interface.
- ModelFallbackMiddleware in LangChain 1.x for agents built with create_agent. It applies the same idea inside the agent loop.
- Retry Policies from the previous topic for short transient failures before falling back.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Protects against a real sustained provider outage something retrying the same provider can never solve.
- Works transparently the calling code stays identical whether the primary or fallback model actually handled the request.
- Reuses Module 7's provider interface consistency directly no new integration code needed.

### 8.2 Limitations

- A fallback model may answer in a different style or quality and may have a smaller context window or different tool support.
- You must keep two provider integrations working (keys billing prompts and tests) which is real operational work.
- If the primary's own retries and timeout are not tuned users wait a long time before the fallback is even tried.

### 8.3 Alternatives to consider

For preventing a graph from repeatedly hammering an already-failing service even with retries and fallback in place Circuit Breaker later in this module covers that complementary protective pattern.

---

## 9. Best Practices

- Choose a different independent provider for your fallback not just a different model from the same provider.
- Combine Retry Policies for transient issues with fallback models for sustained outages covering both failure modes.
- Test fallback behavior explicitly simulating a primary provider failure and confirming the fallback engages correctly.

---

## 10. Real Company Usage

LangChain documents with_fallbacks specifically for handling LLM API errors such as rate limits and outages and LangChain 1.x adds ModelFallbackMiddleware for agents.

Gateways such as LiteLLM and OpenRouter offer the same idea as a service. They route a request to another provider when the first one fails.

Whichever tool you use test the fallback path on purpose. Point the primary at a wrong base URL in a test and confirm the backup answers.

---

## 11. Hands-on Project

Here is a LangGraph node using a fallback chained model. It also records which model served the request using the response metadata. You need langchain-anthropic and both API keys to run it.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langchain_anthropic import ChatAnthropic
from langgraph.graph import StateGraph, START, END

primary_model = ChatOpenAI(model="gpt-4o-mini", timeout=20, max_retries=1)
fallback_model = ChatAnthropic(model="claude-opus-5-5", timeout=30, max_retries=1)
resilient_model = primary_model.with_fallbacks([fallback_model])

class State(TypedDict):
    question: str
    answer: str
    served_by: str

def answer_node(state: State) -> dict:
    response = resilient_model.invoke(state["question"])
    served_by = response.response_metadata.get("model_name") or response.response_metadata.get("model", "unknown")
    return {"answer": response.text, "served_by": served_by}

builder = StateGraph(State)
builder.add_node("answer_node", answer_node)
builder.add_edge(START, "answer_node")
builder.add_edge("answer_node", END)

graph = builder.compile()
result = graph.invoke({"question": "Why is provider fallback important for production agents?", "answer": "", "served_by": ""})
print("Served by:", result["served_by"])
print(result["answer"])
```

Run this script and check the printed answer. Normally the primary model serves the request. To see the fallback in action set an invalid OPENAI_API_KEY and run again. The node code stays the same and only the served_by value changes.

---

## 12. Production Tips & Debugging

- Test fallback behavior explicitly with a simulated primary failure confirming the chain switches correctly.
- Monitor which provider handled each request in production treating frequent fallback triggering as a signal worth investigating.
- Combine RetryPolicy for transient issues with fallback for sustained outages covering both failure modes together.
- Set a short timeout and low max_retries on the primary so the fallback is tried quickly.

> **Common mistake**
> 
> Configuring a fallback model from the same underlying provider as the primary missing that a real provider-wide outage would take down both the primary and the fallback simultaneously since a true fallback needs independence from the primary provider.

---

## 13. Summary

Fallback models chained with with_fallbacks automatically switch to a independent provider during a sustained outage something retrying the same provider can never solve.

- It reuses Module 7's provider interface consistency directly working transparently at the node level.
- Combine it with Retry Policies for full coverage across both transient and sustained failure modes.
- The next topic Timeout Handling covers preventing a slow or hanging call from blocking a graph indefinitely.

