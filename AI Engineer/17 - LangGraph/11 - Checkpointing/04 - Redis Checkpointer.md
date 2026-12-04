# Redis Checkpointer

*AI Engineer › LangGraph › Checkpointing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/redis-checkpointer

PostgreSQL Checkpointer covered the standard reliable production choice. RedisSaver is a different kind of durable option backed by Redis an extremely fast separate in-memory data store server genuinely worth considering when checkpoint read and write speed matters more than anything else.

The name can be slightly confusing. Redis keeps data in RAM for speed but it runs as its own server process separate from your Python app. So your application can restart and the checkpoints are still there unlike InMemorySaver. Whether they survive a restart of the Redis server itself depends on Redis persistence settings which this lesson covers below. RedisSaver comes from the langgraph-checkpoint-redis package maintained by Redis. Install it with pip install langgraph-checkpoint-redis.

![RedisSaver an in-memory data store but a separate server extremely fast and shared across instances](../images/redis-checkpointer/1786086350569-886263381.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A high-traffic customer chat platform found checkpoint read and write latency using Postgres adding a noticeable delay to every single conversational turn under peak load. Switching to RedisSaver already used elsewhere in their infrastructure for caching cut that latency significantly since Redis is purpose-built for very fast reads and writes.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A genuinely high-traffic latency-sensitive deployment can find even Postgres's checkpoint read and write time adding meaningful delay to every conversational turn.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> RedisSaver provides extremely fast checkpoint reads and writes valuable specifically for latency-sensitive high-traffic deployments already using Redis infrastructure.

---

## 2. Core Concepts

### 2.1 Redis as a separate durable server

Redis runs as its own long-lived server process so checkpoints survive your application's restarts. Surviving a restart of Redis itself is a separate matter. Enable AOF or RDB persistence or use a managed Redis with persistence turned on. With persistence off a Redis restart wipes every checkpoint.

### 2.2 Extremely fast reads and writes

Redis is specifically optimized for very fast data access making RedisSaver a strong choice when checkpoint latency directly matters to overall conversation responsiveness.

### 2.3 Optional time-to-live for old checkpoints

RedisSaver accepts a ttl dictionary. default_ttl is given in minutes not seconds and refresh_on_read True resets the timer whenever a thread is read so active conversations do not expire. Expired checkpoints are removed by Redis itself. Postgres has no built-in expiry so the same cleanup there needs a scheduled delete job.

### 2.4 Constructing with a Redis connection

RedisSaver.from_conn_string takes a Redis URL such as redis://localhost:6379 and is used in a with block. Call checkpointer.setup once to create the search indexes it needs. The saver stores checkpoints as JSON and queries them with Redis search so it needs Redis 8 or newer where these features are built in or Redis Stack on older versions. A plain Redis without the JSON and search modules will fail at setup.

| Property | RedisSaver |
|---|---|
| Install | pip install langgraph-checkpoint-redis |
| Server needed | Redis 8 or newer or Redis Stack |
| Speed | Very fast reads and writes |
| Durability | Survives app restarts and survives Redis restarts only with persistence on |
| Automatic expiry | ttl with default_ttl in minutes |
| Async version | AsyncRedisSaver |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using RedisSaver**
> 
> - Install langgraph-checkpoint-redis and import RedisSaver from langgraph.checkpoint.redis.
> - Open it with RedisSaver.from_conn_string(REDIS_URL) in a with block.
> - Call checkpointer.setup to create the indexes then pass it to compile.
> - Optionally pass ttl with default_ttl in minutes for automatic cleanup of old checkpoints.

![Redis offering very fast reads and writes versus Postgres offering richer querying still fast enough for most needs](../images/redis-checkpointer/1786086352438-793450268.png)

---

## 4. Architecture & System Design

### 4.1 Automatic cleanup with TTL

An optional time-to-live setting lets old no-longer-needed checkpoints expire and get cleaned up automatically without any manual deletion logic.

![An optional TTL letting old checkpoints expire automatically](../images/redis-checkpointer/1786086354253-559139329.png)

---

## 5. Examples

### 5.1 A simple example

A chat graph using RedisSaver with setup before first use. Section 6 has the full code.

### 5.2 A slightly bigger example

The same graph with a 30 day TTL. Section 11 has the full code.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A live chat support widget used RedisSaver specifically for its speed since the team was already running Redis for session caching elsewhere and configured a 30-day TTL so abandoned conversation checkpoints cleaned themselves up automatically without any manual maintenance job.

---

## 6. Code Implementation

A graph using RedisSaver connecting to a running Redis server for fast checkpoint storage.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.redis import RedisSaver

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    messages: Annotated[list, add_messages]

def call_model(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", END)

REDIS_URL = "redis://localhost:6379"

with RedisSaver.from_conn_string(REDIS_URL) as checkpointer:
    checkpointer.setup()
    graph = builder.compile(checkpointer=checkpointer)
    config = {"configurable": {"thread_id": "live-chat-901"}}
    result = graph.invoke({"messages": [HumanMessage(content="I need help resetting my password")]}, config=config)
    print(result["messages"][-1].content)
```

To try it locally start Redis with docker run -p 6379:6379 redis:8 which already includes the JSON and search features the saver needs.

---

## 7. Libraries & Ecosystem

- langgraph.checkpoint.redis.RedisSaver from the langgraph-checkpoint-redis package the class covered in this topic.
- AsyncRedisSaver for async graphs and ShallowRedisSaver which keeps only the latest checkpoint per thread to save memory.
- A running Redis 8 server or Redis Stack self-hosted or managed.
- Redis key expiry used by the ttl option for automatic cleanup of old checkpoint data.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Extremely fast checkpoint reads and writes valuable for genuinely latency-sensitive deployments.
- Genuine durability across application restarts unlike MemorySaver.
- Optional TTL support automatically cleaning up old no-longer-needed checkpoints.

### 8.2 Limitations

- Requires running and maintaining a separate Redis server real infrastructure to manage.
- Less suited to complex relational querying compared to Postgres if that capability is genuinely needed.
- Needs Redis 8 or Redis Stack because the saver depends on JSON and search features.
- Everything lives in RAM so memory cost grows with history and data is lost on a Redis restart without persistence.

### 8.3 Alternatives to consider

For a deployment prioritizing relational querying capability and broad ecosystem familiarity over raw speed PostgreSQL Checkpointer from the previous topic remains the more common default choice.

---

## 9. Best Practices

- Choose RedisSaver specifically when checkpoint latency genuinely matters or when Redis infrastructure is already in place.
- Configure a sensible TTL for conversations that naturally have a limited useful lifetime reducing manual cleanup work.
- Monitor Redis memory usage and turn on AOF or RDB persistence since Redis keeps everything in memory.

---

## 10. Real Company Usage

High-traffic latency-sensitive conversational products live chat real-time support commonly evaluate RedisSaver specifically for its speed advantage.

Teams already running Redis for other purposes caching session storage frequently extend that same infrastructure to checkpointing rather than introducing a separate Postgres deployment.

TTL-based automatic cleanup is a commonly cited practical advantage for conversational products where old abandoned conversations naturally do not need indefinite retention.

---

## 11. Hands-on Project

Here is a working example configuring RedisSaver with a 30 day TTL so old checkpoint data expires automatically. Note the unit. default_ttl is in minutes so 30 days is 60 * 24 * 30.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.redis import RedisSaver

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    messages: Annotated[list, add_messages]

def call_model(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", END)

REDIS_URL = "redis://localhost:6379"

THIRTY_DAYS_IN_MINUTES = 60 * 24 * 30
ttl_config = {"default_ttl": THIRTY_DAYS_IN_MINUTES, "refresh_on_read": True}

with RedisSaver.from_conn_string(REDIS_URL, ttl=ttl_config) as checkpointer:
    checkpointer.setup()
    graph = builder.compile(checkpointer=checkpointer)
    config = {"configurable": {"thread_id": "chat-session-42"}}
    result = graph.invoke({"messages": [HumanMessage(content="I'm having trouble logging in")]}, config=config)
    print(result["messages"][-1].content)
    print("Checkpoints for this thread expire 30 days after they were last written or read")
```

Run this script against a Redis 8 server. Every checkpoint key for this thread gets a 30 day expiry and refresh_on_read restarts that timer whenever the conversation is loaded again. Abandoned conversations clean themselves up without any manual deletion job.

---

## 12. Production Tips & Debugging

- Monitor Redis memory usage closely since unbounded checkpoint growth without a TTL can consume significant memory over time.
- Set a TTL matching your product's genuine conversation retention needs balancing cleanup against how long users might reasonably return to a conversation.
- Benchmark actual latency improvement over Postgres for your specific traffic pattern before committing to the added Redis infrastructure.

> **Common mistake**
> 
> Running RedisSaver without any TTL configured for a genuinely high-volume conversational product letting checkpoint data grow indefinitely in memory without any automatic cleanup eventually straining Redis memory capacity.

> **Common mistake**
> 
> Passing default_ttl in seconds. RedisSaver multiplies default_ttl by 60 internally so a value meant as 30 days in seconds keeps data for almost five years.

---

## 13. Summary

RedisSaver provides extremely fast genuinely durable checkpoint storage backed by a separate Redis server with optional TTL-based automatic cleanup.

- It fits latency-sensitive high-traffic deployments particularly well especially where Redis infrastructure already exists.
- It trades some of Postgres's relational querying richness for raw speed.
- The next topic Resume Execution covers actually continuing a graph run from a saved checkpoint after an interruption.

