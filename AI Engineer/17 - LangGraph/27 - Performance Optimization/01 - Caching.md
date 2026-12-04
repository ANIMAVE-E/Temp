# Caching

*AI Engineer › LangGraph › Performance Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/caching-2

Module 22's Redis topic covered caching as a general persistence technique for an application's own business data. Caching here revisits the same idea specifically for LLM responses skipping a real model call entirely when the exact same or a close enough question has already been answered recently.

An LLM call is the slowest and most expensive part of most graphs caching its result is often the single highest-leverage performance optimization available.

![Response Caching skips a repeated LLM call entirely faster and cheaper for the same question](../images/caching-2/1786094971134-467674909.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A support agent received the exact same handful of frequently asked questions "what are your business hours" "how do I reset my password" dozens of times a day each triggering a full identical LLM call. Adding a cache keyed by the question's text reusing Module 22's Redis infrastructure let the second and every subsequent identical question return instantly with zero LLM cost while new questions still reached the real model.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Repeatedly calling an LLM for the exact same or a equivalent question wastes real time and money on a response that was already computed recently.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Caching an LLM response skips a repeated model call entirely for the same or a equivalent question making the graph both faster and cheaper without changing its actual behavior.

---

## 2. Core Concepts

### 2.1 Exact-match caching

The simplest form keys the cache by the exact input. A hit only happens when the same question arrives again. LangGraph has this built in: pass cache_policy=CachePolicy(ttl=...) to add_node and a cache such as InMemoryCache to compile and the node is skipped whenever it sees the same input again. For a cache shared across servers the same idea works with Module 22's Redis using a hash of the question as the key.

### 2.2 Semantic caching for near-duplicate questions

A more advanced approach uses Module 18's embeddings to catch questions that are worded differently but mean the same thing widening the cache's hit rate beyond exact text matches.

### 2.3 Cache invalidation

A cached response needs a genuine expiration exactly Module 22's Redis expire pattern since a stale cached answer to a time-sensitive question can become wrong over time.

### 2.4 What should never be cached

A personalized or time-sensitive response one referencing Module 10's conversation memory or real-time data should not be cached at all caching fits only questions with a stable reusable answer.

| Caching Style | Catches | What Is Saved |
|---|---|---|
| Exact-match | The literal same question asked again | The whole model call |
| Semantic using Module 18's embeddings | A differently worded but equivalent question | The whole model call at the price of one embedding call |
| Provider prompt caching | The same long prompt prefix such as a big system prompt | Part of the input token cost and some latency but the model still generates a fresh answer |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow caching an LLM response**
> 
> - Before calling the model check the cache reusing Module 22's Redis infrastructure for this question.
> - On a cache hit return the cached response instantly no LLM call needed.
> - On a cache miss call the real model as normal.
> - Store the fresh response in the cache with a reasonable expiration before returning it.

![A question checked against the cache an instant hit or a real LLM call on a miss then cached](../images/caching-2/1786094973097-528557220.png)

---

## 4. Architecture & System Design

### 4.1 A cache sitting in front of the model call

The cache check happens before Module 7's LLM integration node calls the model so a hit skips the slowest part of the graph. You can place it at two levels: a cache_policy on the whole node which LangGraph checks before running it or a cache lookup inside the node around just the model call when the node also does work that must run every time.

---

## 5. Examples

### 5.1 A simple example

LangGraph's built-in node cache. The slow function stands in for an LLM call. The second call with the same input skips the node and the streamed update carries cached=True in its metadata.

```python
import time
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.cache.memory import InMemoryCache
from langgraph.types import CachePolicy

class State(TypedDict):
    question: str
    answer: str

def answer_faq(state: State) -> dict:
    time.sleep(2)
    return {"answer": f"Our support desk is open 9 AM to 6 PM IST. You asked: {state['question']}"}

builder = StateGraph(State)
builder.add_node("answer_faq", answer_faq, cache_policy=CachePolicy(ttl=3600))
builder.add_edge(START, "answer_faq")
builder.add_edge("answer_faq", END)
graph = builder.compile(cache=InMemoryCache())

for attempt in (1, 2):
    start = time.time()
    for update in graph.stream({"question": "What are your business hours?"}, stream_mode="updates"):
        cached = update.get("__metadata__", {}).get("cached", False)
    print(f"Call {attempt}: {time.time() - start:.1f}s cached={cached}")
```

Output:

```text
Call 1: 2.0s cached=False
Call 2: 0.0s cached=True
```

### 5.2 A slightly bigger example

A semantic cache using Module 18's embeddings. Each question is embedded once and compared with stored questions by cosine similarity. A score above the threshold returns the stored answer so the second question below reuses the first answer without a second model call. It needs an OpenAI API key and the threshold of 0.9 is only a starting point to tune on your own questions.

```python
import numpy as np
from langchain_openai import ChatOpenAI, OpenAIEmbeddings

embedder = OpenAIEmbeddings(model="text-embedding-3-small")
model = ChatOpenAI(model="gpt-4o-mini")

class SemanticCache:
    def __init__(self, threshold: float = 0.9):
        self.threshold = threshold
        self.vectors: list[np.ndarray] = []
        self.answers: list[str] = []

    def lookup(self, vector: np.ndarray) -> str | None:
        if not self.vectors:
            return None
        matrix = np.vstack(self.vectors)
        scores = matrix @ vector / (np.linalg.norm(matrix, axis=1) * np.linalg.norm(vector))
        best = int(scores.argmax())
        return self.answers[best] if scores[best] >= self.threshold else None

    def store(self, vector: np.ndarray, answer: str) -> None:
        self.vectors.append(vector)
        self.answers.append(answer)

cache = SemanticCache(threshold=0.9)

def answer(question: str) -> str:
    vector = np.array(embedder.embed_query(question))
    hit = cache.lookup(vector)
    if hit is not None:
        return hit
    reply = model.invoke(question).content
    cache.store(vector, reply)
    return reply

print(answer("How do I reset my password?"))
print(answer("I forgot my password, how can I reset it?"))
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A documentation assistant cached responses to its most common questions using Module 22's Redis infrastructure cutting their average response latency dramatically for the roughly forty percent of questions that were repeats while still calling the real model for anything new.

---

## 6. Code Implementation

An exact-match response cache using Module 22's Redis pattern wrapped around a model call. The key is a SHA-256 hash of the question and Redis drops the entry after ttl_seconds.

```python
import redis
import hashlib

r = redis.Redis(host="localhost", port=6379, decode_responses=True)

def cached_invoke(model, question: str, ttl_seconds: int = 3600) -> str:
    cache_key = f"llm_cache:{hashlib.sha256(question.encode()).hexdigest()}"

    cached = r.get(cache_key)
    if cached is not None:
        return cached

    response = model.invoke(question).content
    r.set(cache_key, response, ex=ttl_seconds)
    return response
```

---

## 7. Libraries & Ecosystem

- LangGraph's CachePolicy from langgraph.types and InMemoryCache from langgraph.cache.memory for caching a whole node's result by its input with a ttl.
- redis from Module 22 reused here for a cache shared by every server.
- set_llm_cache from langchain_core.globals with InMemoryCache from langchain_core.caches which caches every chat model call in the process. The older langchain.cache import path is gone in LangChain 1.x.
- The langchain-redis package whose RedisCache and RedisSemanticCache give exact and semantic model caches backed by Redis.
- Module 18's embedding models for building a semantic cache that catches near-duplicate questions.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Skips the slowest and costliest part of the graph entirely on a cache hit exactly this topic's real-life example.
- Reuses Module 22's already-proven Redis infrastructure no new system needed.
- Semantic caching using Module 18's embeddings widens the hit rate beyond exact text matches.

### 8.2 Limitations

- Unsuited to personalized or time-sensitive responses that must never be cached.
- A cache with too long an expiration risks returning a stale outdated answer to a question whose real answer has since changed.

### 8.3 Alternatives to consider

For reducing the cost of many similar requests processed together rather than caching repeated ones Batch Processing later in this module addresses a different optimization angle.

---

## 9. Best Practices

- Cache only stable reusable answers never a response depending on Module 10's per-user conversation memory.
- Set a reasonable expiration exactly Module 22's Redis expire pattern balancing freshness against cache hit rate.
- Consider semantic caching using Module 18's embeddings once exact-match caching's hit rate proves limited.

---

## 10. Real Company Usage

Support and documentation-focused LangGraph agents commonly cache responses to their most frequently repeated questions exactly this topic's real-life example cutting both latency and real LLM cost.

Teams reuse Module 22's existing Redis infrastructure directly for this purpose rather than standing up a separate caching system.

Restricting caching strictly to stable non-personalized answers is considered essential avoiding the genuine risk of serving a stale or wrongly reused response.

---

## 11. Hands-on Project

Here is a LangGraph node caching model responses with Module 22's Redis pattern. It needs a local Redis server and an OpenAI API key.

```python
import redis
import hashlib
import time
from typing import TypedDict, Annotated
from operator import add
from langgraph.graph import StateGraph, START, END
from langchain_openai import ChatOpenAI

r = redis.Redis(host="localhost", port=6379, decode_responses=True)
model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    messages: Annotated[list, add]

def cached_respond(state: State) -> dict:
    question = state["messages"][-1][1]
    cache_key = f"llm_cache:{hashlib.sha256(question.encode()).hexdigest()}"

    cached = r.get(cache_key)
    if cached is not None:
        return {"messages": [("assistant", f"[cached] {cached}")]}

    response = model.invoke(question).content
    r.set(cache_key, response, ex=3600)
    return {"messages": [("assistant", response)]}

builder = StateGraph(State)
builder.add_node("respond", cached_respond)
builder.add_edge(START, "respond")
builder.add_edge("respond", END)
graph = builder.compile()

start = time.time()
graph.invoke({"messages": [("user", "What are your business hours?")]})
print(f"First call: {time.time() - start:.2f}s")

start = time.time()
result = graph.invoke({"messages": [("user", "What are your business hours?")]})
print(f"Second call: {time.time() - start:.2f}s")
print(result["messages"][-1][1])
```

The script asks the same question twice. The first call reaches the model and stores the answer. The second call finds the key in Redis and returns in a few milliseconds with the [cached] prefix. That gap is the latency and cost saving this topic is about.

---

## 12. Production Tips & Debugging

- Set a reasonable question-appropriate expiration avoiding a stale cached answer to something that changes over time.
- Monitor cache hit rate directly using it to decide whether semantic caching is worth its added complexity.
- Never cache a response that depends on Module 10's per-user conversation memory or any personalized context.

> **Common mistake**
> 
> Caching a response that included Module 10's conversation-specific context then serving that same cached response to a completely different user or conversation where it made no sense at all.

---

## 13. Summary

Caching an LLM response skips a repeated model call entirely for the same or a equivalent question making the graph both faster and cheaper without changing its actual behavior.

- It reuses Module 22's Redis infrastructure directly needing no new caching system.
- It must be restricted to stable non-personalized answers never Module 10's per-user memory.
- The next topic Parallel Execution covers a different optimization running independent work concurrently rather than skipping repeated work entirely.

