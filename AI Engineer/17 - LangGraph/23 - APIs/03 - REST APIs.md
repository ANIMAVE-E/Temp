# REST APIs

*AI Engineer › LangGraph › APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/rest-apis-2

The previous two topics wrapped a graph behind a single chat endpoint in FastAPI and in Flask. This topic steps back and designs the broader API properly. A conversation becomes a real resource with its own URL instead of everything flowing through one generic chat route.

This matters the moment a product needs to list a user's past conversations or delete one or fetch its full history. A single chat endpoint cannot serve those needs cleanly. A resource based design can and it maps neatly onto the thread IDs you met in Module 11.

![REST APIs a clean resource shape around a graph not just one chat endpoint](../images/rest-apis-2/1786092268124-614917296.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Imagine a small team in Pune building a study helper for engineering students. Version one had a single POST /chat endpoint. Within a month students asked for a sidebar of old chats and a way to reopen yesterday's revision session. The team redesigned the API around a conversations resource. Creating a chat and continuing a chat and listing chats each got its own endpoint. The sidebar and the reopen button became simple frontend work instead of hacks on top of /chat.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A single generic chat endpoint hides the conversation inside the request. The frontend has no clean way to list conversations or resume one or delete one. Every new feature becomes a special case flag on the same route.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Treating a conversation as its own resource tied to a thread ID gives every product feature a natural home. Create and list and read and continue and delete each become one predictable endpoint that any frontend developer already understands.

---

## 2. Core Concepts

### 2.1 Resources and HTTP methods

REST stands for Representational State Transfer. In a REST API every important thing is a resource with a URL such as /conversations or /conversations/abc123. HTTP methods say what you want to do with it. GET reads. POST creates something new or triggers an action. DELETE removes. PUT and PATCH replace or update. Clients can rely on GET being safe and on DELETE being repeatable without extra damage.

### 2.2 Conversations as a resource

A conversation is identified by the thread_id from Module 11. That ID becomes part of the URL. The checkpointer already stores everything about the thread so the API only has to expose it in a clean shape.

### 2.3 Creating and continuing a conversation

POST /conversations starts a new conversation and returns its ID with status 201 Created. POST /conversations/{id}/messages adds a user message and runs the graph on that thread. Messages are modelled as a sub resource of a conversation. The single endpoint design from the previous two topics mixed both jobs together.

### 2.4 Listing and retrieving history

GET /conversations lists conversations and GET /conversations/{id} returns one conversation's messages. The latest checkpoint read with graph.get_state already holds the full message list. graph.get_state_history is different. It walks back through every saved checkpoint and is meant for debugging and time travel rather than for showing chat history.

A checkpointer is not a conversation index. It cannot answer which conversations belong to user 42 or when each was created. Real apps keep a small conversations table in their own database with the thread ID and owner and title and timestamps. The checkpointer keeps the graph state.

### 2.5 Proper status codes and errors

A good REST API tells the client what happened through the status code instead of always returning 200. FastAPI already does part of this for you. If the JSON body fails Pydantic validation it returns 422 Unprocessable Content automatically. Your own code should raise 404 for an unknown conversation.

| Endpoint | Purpose | Success status |
|---|---|---|
| POST /conversations | Start a new conversation and return its thread ID | 201 Created |
| GET /conversations | List conversations with simple pagination | 200 OK |
| POST /conversations/{id}/messages | Send a message within an existing conversation | 200 OK |
| GET /conversations/{id} | Retrieve the conversation's messages | 200 OK |
| DELETE /conversations/{id} | Delete the conversation and its checkpoints | 204 No Content |

| Status code | When to return it |
|---|---|
| 400 Bad Request | The request is understood but not allowed such as an empty message |
| 401 Unauthorized | The caller is not logged in (covered in the Authentication topic) |
| 404 Not Found | The conversation ID does not exist or does not belong to this user |
| 422 Unprocessable Content | The body does not match the Pydantic model (FastAPI does this for you) |
| 500 Internal Server Error | The graph or the model call failed unexpectedly |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow designing a REST API around a graph**
> 
> - Identify the conversation as the core resource and use the Module 11 thread ID as its ID.
> - Add a create endpoint that registers a new thread and returns 201.
> - Add a message endpoint that runs the graph on an existing thread.
> - Add list and read endpoints backed by your conversation records and graph.get_state.
> - Add a delete endpoint that removes the record and the thread's checkpoints.
> - Return 404 for unknown IDs and let FastAPI return 422 for bad bodies.

![POST /conversations starting a new thread POST /conversations/id/messages continuing it](../images/rest-apis-2/1786092273466-581867884.png)

---

## 4. Architecture & System Design

### 4.1 Resources mapped onto the graph and checkpointer

Each endpoint maps onto either a graph call or a storage call. POST on messages becomes graph.invoke with the thread ID in config. GET on a conversation becomes graph.get_state. DELETE becomes checkpointer.delete_thread plus removing your own record. The graph itself does not change at all. It never knows it is behind an API.

| HTTP call | What runs underneath |
|---|---|
| POST /conversations | Insert a conversation record with a new UUID |
| GET /conversations | Query conversation records for this user |
| POST /conversations/{id}/messages | graph.invoke with configurable thread_id |
| GET /conversations/{id} | graph.get_state with configurable thread_id |
| DELETE /conversations/{id} | checkpointer.delete_thread and delete the record |

---

## 5. Examples

### 5.1 A simple example

A create endpoint only needs to generate an ID and remember it. Nothing runs in the graph yet.

```python
import uuid
from fastapi import FastAPI

app = FastAPI()
conversations: set[str] = set()

@app.post("/conversations", status_code=201)
def create_conversation():
    thread_id = str(uuid.uuid4())
    conversations.add(thread_id)
    return {"thread_id": thread_id}
```

### 5.2 A slightly bigger example

A read endpoint checks that the conversation exists and then reads the latest checkpoint for that thread. A new conversation with no messages yet returns an empty list with 200 and an unknown ID returns 404. That is how the client tells the two cases apart. The full runnable version is in section 6.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> LangGraph's own deployment server (the Agent Server behind LangSmith Deployment) follows the same idea. Its HTTP API exposes threads as a resource with endpoints such as POST /threads and GET /threads/{thread_id}/state and GET /threads/{thread_id}/history. Runs are a sub resource created with POST /threads/{thread_id}/runs. Designing your own API this way keeps it familiar to anyone who has used that server.

---

## 6. Code Implementation

Here is a small set of REST endpoints treating conversations as a proper resource. It builds on FastAPI from two topics ago and uses a tiny echo graph so it runs without an API key. Swap the respond node for your real LLM node and nothing else changes.

```python
import uuid
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.memory import InMemorySaver

def respond(state: MessagesState) -> dict:
    return {"messages": [AIMessage(content=f"You said: {state['messages'][-1].content}")]}

builder = StateGraph(MessagesState)
builder.add_node("respond", respond)
builder.add_edge(START, "respond")
builder.add_edge("respond", END)
graph = builder.compile(checkpointer=InMemorySaver())

app = FastAPI()
conversations: set[str] = set()

class MessageRequest(BaseModel):
    message: str

def config_for(thread_id: str) -> dict:
    if thread_id not in conversations:
        raise HTTPException(status_code=404, detail="Conversation not found")
    return {"configurable": {"thread_id": thread_id}}

@app.post("/conversations", status_code=201)
def create_conversation():
    thread_id = str(uuid.uuid4())
    conversations.add(thread_id)
    return {"thread_id": thread_id}

@app.post("/conversations/{thread_id}/messages")
def send_message(thread_id: str, request: MessageRequest):
    result = graph.invoke({"messages": [("user", request.message)]}, config=config_for(thread_id))
    return {"reply": result["messages"][-1].content}

@app.get("/conversations/{thread_id}")
def get_conversation(thread_id: str):
    state = graph.get_state(config_for(thread_id))
    messages = state.values.get("messages", [])
    return {"thread_id": thread_id, "messages": [{"role": m.type, "content": m.content} for m in messages]}
```

Note that the messages come back as LangChain message objects because the state uses MessagesState. Their type field is human or ai and you can map these to user and assistant if your frontend expects those names.

---

## 7. Libraries & Ecosystem

- fastapi from two topics ago for defining the endpoints and status codes.
- pydantic for request bodies so bad input is rejected with 422 before your code runs.
- uuid from the Python standard library for generating new thread IDs.
- langgraph.checkpoint from Module 11 for storing each thread's state. Use the SQLite or Postgres savers in production instead of InMemorySaver.
- fastapi.testclient for calling the API in tests without starting a server.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Supports listing and resuming and deleting conversations which a single chat endpoint cannot serve well.
- Follows REST conventions that any frontend or mobile team already knows.
- Separates conversation creation from message sending just like a real chat product behaves.

### 8.2 Limitations

- More endpoints to design and secure and maintain than the single endpoint approach.
- You need your own conversation records because the checkpointer does not track owners or titles.
- Each message still returns only after the graph finishes. WebSockets and Streaming APIs later in this module fix that.

### 8.3 Alternatives to consider

For a simple single purpose integration the one chat endpoint from FastAPI Integration or Flask Integration is still enough. If you deploy on LangGraph's own Agent Server you get a ready made threads and runs API and may not need to write these endpoints yourself.

---

## 9. Best Practices

- Treat the conversation as the core resource and use the thread ID as its public ID.
- Return 201 on create and 204 on delete and 404 for unknown conversations.
- Check that the conversation belongs to the current user before reading or writing it. Return 404 rather than 403 so you do not reveal that the ID exists.
- Paginate list endpoints with limit and offset or a cursor so a heavy user does not get thousands of rows in one response.
- Version the API with a prefix such as /v1 so you can change response shapes later without breaking existing clients.

---

## 10. Real Company Usage

LangGraph's Agent Server exposes assistants and threads and runs as REST resources. This is the same conversation as resource idea in this lesson.

OpenAI's API has a Conversations resource that stores conversation state separately from individual model responses so an app can create a conversation once and add turns to it later.

Most chat products with a history sidebar follow this shape. One list endpoint fills the sidebar and one read endpoint opens a chat and one message endpoint continues it.

---

## 11. Hands-on Project

Here is the complete API with all five endpoints. It stores a small record for each conversation and uses FastAPI's TestClient at the bottom to exercise every endpoint without starting a server.

```python
import uuid
from datetime import datetime, timezone
from fastapi import FastAPI, HTTPException, Response
from fastapi.testclient import TestClient
from pydantic import BaseModel
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.memory import InMemorySaver

def respond(state: MessagesState) -> dict:
    last_message = state["messages"][-1].content
    return {"messages": [AIMessage(content=f"You said: {last_message}")]}

builder = StateGraph(MessagesState)
builder.add_node("respond", respond)
builder.add_edge(START, "respond")
builder.add_edge("respond", END)

checkpointer = InMemorySaver()
graph = builder.compile(checkpointer=checkpointer)

app = FastAPI()
conversations: dict[str, dict] = {}

class MessageRequest(BaseModel):
    message: str

def config_for(thread_id: str) -> dict:
    if thread_id not in conversations:
        raise HTTPException(status_code=404, detail="Conversation not found")
    return {"configurable": {"thread_id": thread_id}}

@app.post("/conversations", status_code=201)
def create_conversation():
    thread_id = str(uuid.uuid4())
    conversations[thread_id] = {"thread_id": thread_id, "created_at": datetime.now(timezone.utc).isoformat()}
    return conversations[thread_id]

@app.get("/conversations")
def list_conversations(limit: int = 20, offset: int = 0):
    items = list(conversations.values())
    return {"items": items[offset:offset + limit], "total": len(items)}

@app.post("/conversations/{thread_id}/messages")
def send_message(thread_id: str, request: MessageRequest):
    result = graph.invoke({"messages": [("user", request.message)]}, config=config_for(thread_id))
    return {"reply": result["messages"][-1].content}

@app.get("/conversations/{thread_id}")
def get_conversation(thread_id: str):
    state = graph.get_state(config_for(thread_id))
    messages = state.values.get("messages", [])
    return {"thread_id": thread_id, "messages": [{"role": m.type, "content": m.content} for m in messages]}

@app.delete("/conversations/{thread_id}", status_code=204)
def delete_conversation(thread_id: str):
    config_for(thread_id)
    checkpointer.delete_thread(thread_id)
    del conversations[thread_id]
    return Response(status_code=204)

client = TestClient(app)
thread_id = client.post("/conversations").json()["thread_id"]
print(client.get(f"/conversations/{thread_id}").json()["messages"])
client.post(f"/conversations/{thread_id}/messages", json={"message": "hello"})
client.post(f"/conversations/{thread_id}/messages", json={"message": "how are you"})
print(client.get(f"/conversations/{thread_id}").json()["messages"])
print(client.get("/conversations").json()["total"])
print(client.get("/conversations/unknown-id").status_code)
print(client.post(f"/conversations/{thread_id}/messages", json={}).status_code)
print(client.delete(f"/conversations/{thread_id}").status_code)
print(client.get(f"/conversations/{thread_id}").status_code)
```

Running the file prints the following. A fresh conversation returns an empty list. After two messages the history holds four messages. Missing conversations return 404. A body without the message field returns 422. Delete returns 204 and the deleted conversation then returns 404.

```text
[]
[{'role': 'human', 'content': 'hello'}, {'role': 'ai', 'content': 'You said: hello'}, {'role': 'human', 'content': 'how are you'}, {'role': 'ai', 'content': 'You said: how are you'}]
1
404
422
204
404
```

---

## 12. Production Tips & Debugging

- Store conversation records in a real database table with thread_id and user_id and title and created_at. The in memory dict in the project is lost on every restart.
- Use a persistent checkpointer such as the SQLite or Postgres savers from Module 11 so history survives restarts and multiple server instances.
- Log the thread_id with every request so you can find a user's conversation in LangSmith traces when something goes wrong.
- Move to WebSockets or Streaming APIs later in this module once full message responses feel too slow for a chat frontend.

> **Common mistake**
> 
> Treating an empty checkpoint as not found. A conversation that was created but has no messages yet has an empty state. If you return 404 for that case the frontend thinks a brand new chat does not exist. Check your conversation records for existence and use the checkpoint only for the messages.

---

## 13. Summary

A resource based REST design treats each conversation as its own resource tied to a Module 11 thread ID. This supports listing and resuming and deleting conversations cleanly as a product grows.

- Create maps to a new UUID and a record. Messages map to graph.invoke. History maps to graph.get_state. Delete maps to checkpointer.delete_thread.
- Status codes such as 201 and 204 and 404 and 422 tell the client exactly what happened.
- Keep your own conversation records because the checkpointer stores state and not ownership.
- The next topic WebSockets covers sending a graph's response in real time over a long lived connection.

