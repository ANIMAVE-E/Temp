# FastAPI Integration

*AI Engineer › LangGraph › APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/fastapi-integration

Every graph in this course so far ran through direct Python calls such as graph.invoke() in a script. FastAPI Integration is the next step. You wrap the same compiled graph behind an HTTP endpoint so a web frontend or a mobile app or another service can call it.

The FastAPI course covers FastAPI itself in depth. This topic focuses on the integration point. That means where the graph is built and how a route calls it and how thread IDs and checkpointers fit into HTTP requests.

![FastAPI wraps a compiled LangGraph graph exposed as a real HTTP endpoint](../images/fastapi-integration/1786092143146-111072744.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Picture a support graph at a Hyderabad e-commerce startup. It was tested well from scripts but the React frontend had no way to call it. The team added one FastAPI POST endpoint. The frontend now sends a message and a thread ID and gets the agent's reply back as JSON. The graph code did not change at all.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A graph that only runs inside a Python script cannot be reached by a browser or an app. Something has to accept HTTP requests and validate them and call the graph and turn the result into JSON.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> FastAPI gives you request validation from Pydantic models and automatic API docs at /docs and native async support. Those match LangGraph well because LangGraph graphs have both invoke and ainvoke.

---

## 2. Core Concepts

### 2.1 The graph stays unchanged

The StateGraph you built in earlier modules needs no changes. Only the code around it changes. The route turns a JSON request into graph input and turns the final state into a JSON response.

### 2.2 A route calling invoke or ainvoke

In a normal def route FastAPI runs your function in a worker thread so calling graph.invoke is fine. In an async def route you must call await graph.ainvoke. Calling the blocking invoke inside an async route freezes the event loop and every other request waits.

### 2.3 Request and response models

Pydantic models describe the request and response bodies. This is the same Pydantic you used in Module 19 for structured output. FastAPI validates the incoming JSON against the model and returns a 422 error with details when a field is missing or wrong. The response_model also filters what you send back so internal state does not leak.

### 2.4 Thread IDs across HTTP requests

HTTP requests are independent. The only thing that links two requests to one conversation is the thread_id from Module 11. The client sends it with each message and the route puts it in config so the checkpointer loads the right conversation. If the client sends none the server creates a new one with uuid4 and returns it.

### 2.5 Build once at startup with lifespan

Build the graph once when the app starts and reuse it for every request. FastAPI's lifespan function is the right place. Production checkpointers such as AsyncPostgresSaver and AsyncSqliteSaver are async context managers that hold a connection. The lifespan opens them at startup and closes them at shutdown. Store the graph on app.state so routes can reach it.

| Layer | Responsibility |
|---|---|
| LangGraph graph | The agent logic from earlier modules unchanged |
| Checkpointer | Saves each thread's state between requests |
| Lifespan | Opens the checkpointer and builds the graph once |
| FastAPI route | Validates the request and calls the graph and shapes the response |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow exposing a graph over FastAPI**
> 
> - In the lifespan open the checkpointer and compile the graph once. Store it on app.state.
> - Define Pydantic request and response models with the message and an optional thread_id.
> - In the route use the given thread_id or create a new one with uuid4.
> - Call await graph.ainvoke with the message and the thread_id in config.
> - Return the last message and the thread_id as JSON so the client can continue the conversation.

![An HTTP request reaching a FastAPI endpoint calling graph.invoke and returning a JSON response](../images/fastapi-integration/1786092145385-671739577.png)

---

## 4. Architecture & System Design

### 4.1 One compiled graph many requests

A compiled graph is safe to share across concurrent requests because each call gets its own state through its own thread_id. Compiling it per request wastes time. Worse if the checkpointer is an InMemorySaver created per request every conversation forgets its history on the next call.

### 4.2 Several workers need a shared checkpointer

In production you run several uvicorn or gunicorn workers and often several servers. InMemorySaver lives inside one process so a second request landing on another worker would not find the conversation. Use PostgresSaver or RedisSaver from Module 11 and the Persistence module so every worker sees the same threads.

---

## 5. Examples

### 5.1 A simple example

A single POST endpoint for a stateless graph. The Field limits on the request model reject empty questions before the graph is called. FastAPI's TestClient sends requests in process so you can run this file directly without starting a server.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    question: str
    answer: str

def answer_node(state: State) -> dict:
    return {"answer": f"Our refund window is 7 days. You asked: {state['question']}"}

builder = StateGraph(State)
builder.add_node("answer_node", answer_node)
builder.add_edge(START, "answer_node")
builder.add_edge("answer_node", END)
graph = builder.compile()

app = FastAPI()

class AskRequest(BaseModel):
    question: str = Field(min_length=1, max_length=2000)

class AskResponse(BaseModel):
    answer: str

@app.post("/ask", response_model=AskResponse)
def ask(request: AskRequest) -> AskResponse:
    result = graph.invoke({"question": request.question})
    return AskResponse(answer=result["answer"])

client = TestClient(app)
ok = client.post("/ask", json={"question": "Can I return shoes?"})
bad = client.post("/ask", json={"question": ""})
print(ok.status_code, ok.json())
print(bad.status_code, bad.json()["detail"][0]["msg"])
```

Output:

```text
200 {'answer': 'Our refund window is 7 days. You asked: Can I return shoes?'}
422 String should have at least 1 character
```

### 5.2 A slightly bigger example

An async route with a lifespan that opens AsyncSqliteSaver once. The first request has no thread_id so the server issues one. The second request sends it back and the graph sees the earlier turn. It needs the langgraph-checkpoint-sqlite package.

```python
import uuid
from contextlib import asynccontextmanager
from fastapi import FastAPI, Request
from fastapi.testclient import TestClient
from pydantic import BaseModel
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.sqlite.aio import AsyncSqliteSaver

async def respond(state: MessagesState) -> dict:
    turns = sum(1 for m in state["messages"] if m.type == "human")
    return {"messages": [("ai", f"Turn {turns}: you said '{state['messages'][-1].content}'")]}

def build_graph(checkpointer):
    builder = StateGraph(MessagesState)
    builder.add_node("respond", respond)
    builder.add_edge(START, "respond")
    builder.add_edge("respond", END)
    return builder.compile(checkpointer=checkpointer)

@asynccontextmanager
async def lifespan(app: FastAPI):
    async with AsyncSqliteSaver.from_conn_string("chat_checkpoints.db") as checkpointer:
        app.state.graph = build_graph(checkpointer)
        yield

app = FastAPI(lifespan=lifespan)

class ChatRequest(BaseModel):
    message: str
    thread_id: str | None = None

class ChatResponse(BaseModel):
    thread_id: str
    reply: str

@app.post("/chat", response_model=ChatResponse)
async def chat(body: ChatRequest, request: Request) -> ChatResponse:
    thread_id = body.thread_id or str(uuid.uuid4())
    config = {"configurable": {"thread_id": thread_id}}
    result = await request.app.state.graph.ainvoke(
        {"messages": [("user", body.message)]}, config=config
    )
    return ChatResponse(thread_id=thread_id, reply=result["messages"][-1].content)

with TestClient(app) as client:
    first = client.post("/chat", json={"message": "Where is my order?"}).json()
    thread_id = first["thread_id"]
    second = client.post("/chat", json={"message": "Order 5531", "thread_id": thread_id}).json()
    print("New thread id issued:", len(thread_id) == 36)
    print(first["reply"])
    print(second["reply"])
```

Output:

```text
New thread id issued: True
Turn 1: you said 'Where is my order?'
Turn 2: you said 'Order 5531'
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A support chat product runs its graph in a FastAPI service with four uvicorn workers behind a load balancer. The lifespan opens an AsyncPostgresSaver pool. On first contact the server issues a thread_id that the browser keeps and sends with every message. Because checkpoints live in PostgreSQL any worker can continue any conversation even after a page reload.

---

## 6. Code Implementation

A minimal and complete FastAPI route around a checkpointed graph. Every name the route uses is defined in the file.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.memory import InMemorySaver

def respond(state: MessagesState) -> dict:
    return {"messages": [("ai", f"You said: {state['messages'][-1].content}")]}

builder = StateGraph(MessagesState)
builder.add_node("respond", respond)
builder.add_edge(START, "respond")
builder.add_edge("respond", END)
graph = builder.compile(checkpointer=InMemorySaver())

app = FastAPI()

class ChatRequest(BaseModel):
    message: str
    thread_id: str

class ChatResponse(BaseModel):
    reply: str

@app.post("/chat", response_model=ChatResponse)
def chat(request: ChatRequest) -> ChatResponse:
    config = {"configurable": {"thread_id": request.thread_id}}
    result = graph.invoke({"messages": [("user", request.message)]}, config=config)
    return ChatResponse(reply=result["messages"][-1].content)

client = TestClient(app)
print(client.post("/chat", json={"message": "hello", "thread_id": "t-1"}).json())
print(client.post("/chat", json={"message": "hello"}).status_code)
```

Output:

```text
{'reply': 'You said: hello'}
422
```

The second request leaves out thread_id so FastAPI rejects it with 422 before the graph runs.

---

## 7. Libraries & Ecosystem

- fastapi and uvicorn to define and serve the endpoints. The FastAPI course covers both in depth.
- pydantic for request and response models as in Module 19.
- httpx which FastAPI's TestClient uses for in-process tests.
- langgraph-checkpoint-postgres and langgraph-checkpoint-sqlite for async checkpointers opened in the lifespan.
- LangGraph Platform also known as LangSmith Deployment which serves graphs over a ready made HTTP API when you do not want to write the server yourself.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Exposes a tested graph to any HTTP client without changing the graph.
- Request validation and interactive docs at /docs come for free.
- Async routes with ainvoke let one worker handle many conversations while they wait on LLM calls.

### 8.2 Limitations

- A plain request waits until the whole graph finishes. Long graphs feel slow. Streaming APIs later in this module fix this.
- Thread IDs must be handled on purpose or requests will not share a conversation.
- Anyone who knows a thread_id can read that conversation until you add the Authentication topic later in this module.

### 8.3 Alternatives to consider

Teams already standardised on Flask can use the same pattern with Flask. That is the next topic Flask Integration.

---

## 9. Best Practices

- Build the graph and open the checkpointer once in the lifespan.
- Use async def routes with ainvoke or def routes with invoke. Never mix blocking invoke into an async route.
- Issue thread IDs on the server with uuid4 and return them in the response.
- Use a shared checkpointer such as PostgresSaver when you run more than one worker.
- Keep the response model small so internal state is not exposed.

---

## 10. Real Company Usage

FastAPI is one of the most popular Python web frameworks for AI services. The official LangGraph documentation shows how to add custom FastAPI routes to a LangGraph deployment.

LangChain's own LangServe project was built on FastAPI to expose chains as REST endpoints before LangGraph Platform replaced it as the recommended way to deploy agents.

Teams that host graphs themselves usually follow the pattern in this topic. They compile once and use a shared checkpointer and pass a thread_id with every request.

---

## 11. Hands-on Project

A small support API with two endpoints. POST /chat continues or starts a conversation. GET /threads/{thread_id}/history reads the saved state with aget_state and returns 404 for an unknown thread. The __main__ block exercises it with TestClient.

```python
import uuid
from contextlib import asynccontextmanager
from fastapi import FastAPI, HTTPException, Request
from pydantic import BaseModel, Field
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.memory import InMemorySaver

async def respond(state: MessagesState) -> dict:
    last = state["messages"][-1].content
    return {"messages": [("ai", f"You said: {last}")]}

@asynccontextmanager
async def lifespan(app: FastAPI):
    builder = StateGraph(MessagesState)
    builder.add_node("respond", respond)
    builder.add_edge(START, "respond")
    builder.add_edge("respond", END)
    app.state.graph = builder.compile(checkpointer=InMemorySaver())
    yield

app = FastAPI(title="Support Agent API", lifespan=lifespan)

class ChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=4000)
    thread_id: str | None = None

class ChatResponse(BaseModel):
    thread_id: str
    reply: str

class HistoryItem(BaseModel):
    role: str
    content: str

@app.post("/chat", response_model=ChatResponse)
async def chat(body: ChatRequest, request: Request) -> ChatResponse:
    thread_id = body.thread_id or str(uuid.uuid4())
    config = {"configurable": {"thread_id": thread_id}}
    result = await request.app.state.graph.ainvoke(
        {"messages": [("user", body.message)]}, config=config
    )
    return ChatResponse(thread_id=thread_id, reply=result["messages"][-1].content)

@app.get("/threads/{thread_id}/history", response_model=list[HistoryItem])
async def history(thread_id: str, request: Request) -> list[HistoryItem]:
    config = {"configurable": {"thread_id": thread_id}}
    snapshot = await request.app.state.graph.aget_state(config)
    if not snapshot.values:
        raise HTTPException(status_code=404, detail="Thread not found")
    return [HistoryItem(role=m.type, content=m.content) for m in snapshot.values["messages"]]

if __name__ == "__main__":
    from fastapi.testclient import TestClient

    with TestClient(app) as client:
        first = client.post("/chat", json={"message": "hello"}).json()
        tid = first["thread_id"]
        client.post("/chat", json={"message": "my order is late", "thread_id": tid})
        for item in client.get(f"/threads/{tid}/history").json():
            print(item)
        print(client.get("/threads/unknown-thread/history").status_code)
```

Output:

```text
{'role': 'human', 'content': 'hello'}
{'role': 'ai', 'content': 'You said: hello'}
{'role': 'human', 'content': 'my order is late'}
{'role': 'ai', 'content': 'You said: my order is late'}
404
```

To serve it for real save the file as main.py and run uvicorn main:app --reload. Open http://127.0.0.1:8000/docs to try the endpoints in the browser. Swap InMemorySaver for AsyncPostgresSaver inside the lifespan before you run more than one worker.

---

## 12. Production Tips & Debugging

- If conversations forget earlier turns check that the same thread_id is sent and that the checkpointer is not created per request.
- If the whole API freezes during one slow request look for a blocking graph.invoke inside an async def route.
- A 422 response means the request body did not match the model. The detail field says which field failed.
- Log the thread_id on every request so you can trace one conversation across logs and LangSmith traces.
- Move to the Streaming APIs topic later in this module once full responses take too long.

> **Common mistake**
> 
> Building the graph inside the route handler with a fresh InMemorySaver. Each request then gets an empty checkpointer so the agent forgets the conversation on every message and every call pays the compile cost again.

---

## 13. Summary

FastAPI Integration exposes a compiled LangGraph graph as an HTTP endpoint that any frontend or service can call with JSON.

- The graph stays unchanged. Build it once in the lifespan.
- Use ainvoke in async routes and invoke in plain def routes.
- The thread_id ties separate HTTP requests to one conversation through the checkpointer.
- The next topic Flask Integration covers the same pattern with Flask.

