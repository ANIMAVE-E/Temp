# Streaming APIs

*AI Engineer › LangGraph › APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/streaming-apis-2

WebSockets from the previous topic give real two way communication. Many chat products only ever need one direction though. Tokens flow from the server to the client and the client sends one request per answer. Server-Sent Events (SSE) cover exactly that case and stream Module 13's tokens over a plain HTTP response without the WebSocket handshake or connection management.

If a graph only needs to push tokens to the client and never receives messages on the same connection SSE is usually the lighter choice. Most hosted LLM APIs stream their answers this way too.

![Server-Sent Events one-directional streaming over plain HTTP no WebSocket connection needed](../images/streaming-apis-2/1786092378438-496461787.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team in Hyderabad built a Q&A widget for their product docs on WebSockets. After a few weeks they noticed they never used the two way part. Every interaction was one question followed by one streamed answer. They moved to a POST endpoint that returns Server-Sent Events. The reconnect and heartbeat code for sockets went away and users saw the same word by word answer as before.

### 1.2 The business problem

> 💡 **The business problem**
> 
> WebSockets add connection management and proxy configuration and custom auth handling. That effort is wasted when the graph only needs to stream tokens in one direction.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Server-Sent Events stream Module 13's tokens over an ordinary HTTP response. You keep normal HTTP auth headers and normal routing and still get live token delivery.

---

## 2. Core Concepts

### 2.1 Plain HTTP kept open

SSE is an ordinary HTTP response with the content type text/event-stream. Instead of sending the whole body at once the server keeps the response open and writes small events over time. There is no protocol upgrade like the WebSocket handshake from the previous topic.

### 2.2 The event format

Each event is a few text lines followed by a blank line. A data: line carries the payload. An optional event: line gives the event a name and an optional id: line lets the client resume after a reconnect. Lines that start with a colon are comments and are often used as keep alive pings. A payload that contains a newline must be split across several data: lines so most apps simply send JSON on one line.

```text
event: token
data: {"token": "Hello"}

event: done
data: {"thread_id": "demo"}
```

### 2.3 One direction by design

Events only flow from server to client. The client sends its message in the request that opens the stream. For the next message it makes a new request. That fits a chat where each turn is one question and one answer.

### 2.4 Streaming Module 13's tokens as SSE events

graph.astream with stream_mode set to messages still produces the token chunks exactly as in the previous topic. Here each chunk becomes an SSE event instead of a WebSocket message.

### 2.5 EventSource versus fetch on the client

Browsers have a built in EventSource class that reads SSE and reconnects automatically. It only supports GET requests and cannot send custom headers such as Authorization. Chat apps usually need POST with a JSON body and a bearer token so they read the stream with fetch and a ReadableStream instead. You will see both in this lesson.

| Approach | Best fit |
|---|---|
| WebSocket from the previous topic | Two way messages on one connection such as voice or interrupts |
| SSE from this topic | One question then one streamed answer over plain HTTP |
| Plain REST | Short answers where streaming adds nothing |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow streaming a graph as Server-Sent Events**
> 
> - The client sends one HTTP request with the message and the thread ID.
> - The server replies with status 200 and content type text/event-stream and keeps the response open.
> - The server loops over graph.astream and writes each token as an SSE event.
> - The server writes a final done event and closes the response.
> - For the next message the client sends a new request on the same thread ID.

![WebSocket two-way and needing a special connection versus SSE one-way over a plain HTTP request](../images/streaming-apis-2/1786092380897-483343017.png)

---

## 4. Architecture & System Design

### 4.1 A held open HTTP response not a new protocol

SSE reuses ordinary HTTP. Each answer is its own request so any server instance can handle it and normal auth middleware and rate limits apply as usual. Conversation state lives in the checkpointer keyed by thread ID exactly like the REST design two topics ago.

Proxies still need care. Some proxies such as nginx buffer responses by default which turns a stream into one late blob. Send the header X-Accel-Buffering: no or turn buffering off for that route. Long answers can also hit idle timeouts so a comment ping every 15 seconds or so keeps the connection alive.

---

## 5. Examples

### 5.1 A simple example

This endpoint writes the SSE format by hand with StreamingResponse. It sends three JSON events half a second apart and then a done event. The extra headers stop caching and stop nginx from buffering.

```python
import asyncio
import json
from fastapi import FastAPI
from fastapi.responses import StreamingResponse

app = FastAPI()

async def countdown():
    for n in [3, 2, 1]:
        yield f"data: {json.dumps({'count': n})}\n\n"
        await asyncio.sleep(0.5)
    yield "event: done\ndata: {}\n\n"

@app.get("/countdown")
async def countdown_stream():
    return StreamingResponse(
        countdown(),
        media_type="text/event-stream",
        headers={"Cache-Control": "no-cache", "X-Accel-Buffering": "no"},
    )
```

Calling it returns this body.

```text
data: {"count": 3}

data: {"count": 2}

data: {"count": 1}

event: done
data: {}
```

### 5.2 A slightly bigger example

Recent FastAPI versions also have built in SSE support in fastapi.sse. You set response_class to EventSourceResponse and yield ServerSentEvent objects or plain dicts. FastAPI JSON encodes the data and sets the no cache and no buffering headers for you and sends a ping comment when the stream is quiet for 15 seconds. Section 6 uses this approach with named token and done events. If you are on an older FastAPI the sse-starlette package offers a similar EventSourceResponse.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> The OpenAI and Anthropic APIs both stream model output as Server-Sent Events when you set stream to true. Anthropic sends named events such as message_start and content_block_delta and message_stop. LangGraph's own Agent Server also streams runs as SSE. The same pattern works for your own LangGraph endpoint.

---

## 6. Code Implementation

Here is a FastAPI POST endpoint that streams a graph's tokens as named SSE events. It uses GenericFakeChatModel so it runs without an API key. Swap in init_chat_model from langchain.chat_models for a real model. Save it as server.py.

```python
from itertools import cycle
from collections.abc import AsyncIterable
from fastapi import FastAPI
from fastapi.sse import EventSourceResponse, ServerSentEvent
from pydantic import BaseModel
from langchain_core.language_models import GenericFakeChatModel
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.memory import InMemorySaver

model = GenericFakeChatModel(messages=cycle([AIMessage(content="SSE sends tokens over plain HTTP.")]))

def respond(state: MessagesState) -> dict:
    return {"messages": [model.invoke(state["messages"])]}

builder = StateGraph(MessagesState)
builder.add_node("respond", respond)
builder.add_edge(START, "respond")
builder.add_edge("respond", END)
graph = builder.compile(checkpointer=InMemorySaver())

app = FastAPI()

class ChatRequest(BaseModel):
    message: str

@app.post("/conversations/{thread_id}/stream", response_class=EventSourceResponse)
async def stream(thread_id: str, request: ChatRequest) -> AsyncIterable[ServerSentEvent]:
    config = {"configurable": {"thread_id": thread_id}}
    async for chunk, metadata in graph.astream(
        {"messages": [("user", request.message)]}, config=config, stream_mode="messages"
    ):
        if chunk.content and metadata["langgraph_node"] == "respond":
            yield ServerSentEvent(data={"token": chunk.content}, event="token")
    yield ServerSentEvent(data={"thread_id": thread_id}, event="done")
```

Because the endpoint is POST the message travels in a JSON body instead of the URL. Messages in query strings end up in server logs and browser history and have length limits.

---

## 7. Libraries & Ecosystem

- fastapi.sse with EventSourceResponse and ServerSentEvent for built in SSE in recent FastAPI versions.
- fastapi.responses.StreamingResponse for writing the event format by hand.
- sse-starlette as a widely used third party alternative.
- graph.astream from Module 13 with stream_mode set to messages.
- The browser's EventSource for simple GET streams and fetch with a ReadableStream for POST streams with auth headers.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Simpler than WebSockets because it is plain HTTP from end to end.
- Works with normal auth headers and middleware and rate limiting.
- Each answer is a separate request so any server instance can serve it.
- EventSource reconnects automatically and sends the last event ID back so a server can resume.

### 8.2 Limitations

- One direction only so the client cannot send a stop or new input on the same connection. A stop button needs a separate request or simply closing the stream.
- EventSource supports only GET without custom headers so POST and auth need a fetch based reader.
- Over HTTP/1.1 browsers allow only about six open connections per domain which matters if a page opens many streams. HTTP/2 removes this limit in practice.
- Proxies may buffer the stream unless buffering is turned off.

### 8.3 Alternatives to consider

For an ongoing two way conversation on one persistent connection such as voice input or mid answer interrupts the WebSockets approach from the previous topic remains the better fit.

---

## 9. Best Practices

- Choose SSE when streaming only flows from server to client which is true for most text chat.
- Send JSON in each data line so tokens with newlines or quotes never break the format.
- End every stream with a named done event and send an error event if the graph fails part way.
- Use POST with a JSON body for chat messages rather than putting them in the query string.
- Filter chunks on metadata langgraph_node so only the user facing node's tokens are streamed.

---

## 10. Real Company Usage

The OpenAI Chat Completions and Responses APIs and the Anthropic Messages API all stream output as Server-Sent Events.

LangGraph's Agent Server streams run output to clients as SSE using the same stream modes you met in Module 13.

The MCP Streamable HTTP transport also uses SSE over POST to stream responses from server to client. That is why FastAPI's EventSourceResponse supports any HTTP method.

---

## 11. Hands-on Project

Save the section 6 code as server.py. This test opens the stream with TestClient and reads it line by line the same way a frontend would.

```python
import json
from fastapi.testclient import TestClient
from server import app

client = TestClient(app)
with client.stream("POST", "/conversations/demo/stream", json={"message": "hello"}) as response:
    print(response.status_code, response.headers["content-type"])
    raw_lines = [line for line in response.iter_lines() if line]

print(raw_lines[:2])
tokens = [json.loads(line[len("data: "):])["token"] for line in raw_lines if line.startswith("data: {\"token\"")]
print(len(tokens), "tokens:", "".join(tokens))
print(raw_lines[-2:])
```

Running it prints the following. The fake model splits its reply at spaces so words and spaces arrive as separate tokens and 11 tokens rebuild the sentence.

```text
200 text/event-stream; charset=utf-8
['event: token', 'data: {"token": "SSE"}']
11 tokens: SSE sends tokens over plain HTTP.
['event: done', 'data: {"thread_id": "demo"}']
```

In a browser you read a POST stream with fetch. This small reader splits the text on blank lines and parses each data line.

```javascript
const response = await fetch("/conversations/demo/stream", {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify({ message: "hello" }),
});
const reader = response.body.pipeThrough(new TextDecoderStream()).getReader();
let buffer = "";
while (true) {
  const { value, done } = await reader.read();
  if (done) break;
  buffer += value;
  const events = buffer.split("\n\n");
  buffer = events.pop();
  for (const block of events) {
    const dataLine = block.split("\n").find((line) => line.startsWith("data: "));
    if (dataLine) console.log(JSON.parse(dataLine.slice(6)));
  }
}
```

---

## 12. Production Tips & Debugging

- If tokens arrive all at once at the end a proxy is buffering. Check for X-Accel-Buffering: no and turn off buffering or compression on that route.
- Use curl -N to watch a stream without buffering while debugging.
- Send an error event before closing if the graph raises so the frontend can show a message instead of hanging.
- When a user closes the tab the server stops reading. Starlette cancels the generator so avoid starting work that must finish inside it.
- Choose WebSockets instead the moment a feature needs the client to send messages on the same open connection.

> **Common mistake**
> 
> Using EventSource on a stream that ends normally without closing it on the client. EventSource treats the closed response as a dropped connection and reconnects after a few seconds which sends the same request again and can run the graph twice. Call close() on the done event or use fetch.

---

## 13. Summary

Server-Sent Events stream Module 13's tokens over a plain HTTP response in one direction. They avoid WebSocket's connection management when two way communication is not needed.

- Each event is data lines plus a blank line and JSON payloads keep the format safe.
- FastAPI's EventSourceResponse or a hand written StreamingResponse both work.
- Use fetch for POST streams with auth headers and watch out for proxy buffering.
- The next topic Authentication covers securing these endpoints so only real users can reach the graph.

