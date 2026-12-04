# WebSockets

*AI Engineer › LangGraph › APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/websockets-2

The REST API from the previous topic returns one full response only after the graph finishes. That was the limitation flagged at its end. WebSockets solve it by opening a persistent two way connection so the token streaming you built in Module 13 reaches the client as it happens.

This is the same stream_mode="messages" streaming from Module 13. The only change is where the chunks go. Instead of printing them in a script the server sends them over a network connection to a real frontend.

![WebSockets a persistent two-way connection tokens arrive as they are generated](../images/websockets-2/1786092323621-139403863.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A chat product built on the REST API from the previous topic felt sluggish. Users stared at a blank screen for eight or ten seconds while a long answer was generated and then the whole answer appeared at once. The team switched the message endpoint to a WebSocket that streams Module 13's tokens as they are produced. The first words now appear in under a second. The graph and the agent logic did not change at all.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A REST endpoint that returns only after the graph fully finishes feels slow for any answer that takes more than a second or two. Users think the app is stuck and refresh or leave.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> WebSockets keep one connection open in both directions. The server can push many small messages such as tokens and the client can send new messages on the same connection without making a fresh request each time.

---

## 2. Core Concepts

### 2.1 A persistent connection not one off requests

A WebSocket starts life as a normal HTTP request with an Upgrade header. If the server agrees it replies with status 101 Switching Protocols and from then on the same TCP connection carries WebSocket frames in both directions. The URL scheme is ws:// or wss:// for the encrypted version. Always use wss:// in production.

### 2.2 Streaming Module 13's tokens over the wire

graph.astream with stream_mode="messages" yields pairs of a message chunk and a metadata dict. The chunk holds the newest piece of text in chunk.content. The metadata tells you which node produced it in metadata["langgraph_node"]. The server sends each non empty chunk over the WebSocket as a small JSON message.

### 2.3 Bidirectional by nature

The client can send messages over the same open connection at any time. That suits a back and forth chat and also extras such as a stop button or a typing indicator.

### 2.4 A simple message protocol

WebSockets only move raw messages. You decide what they mean. A small JSON protocol keeps both sides in sync. The client sends {"message": "..."}. The server replies with many {"token": "..."} messages and finishes with {"done": true}. Without that final message the frontend cannot tell a finished answer from a slow one.

### 2.5 When REST remains simpler

For requests that finish quickly or clients that do not need live updates the REST API from the previous topic is simpler to build and debug and cache.

| Approach | Best fit |
|---|---|
| REST from the previous topic | Quick responses and simple request and response needs |
| WebSocket from this topic | Long answers with live token delivery and two way chat |
| Server-Sent Events from the next topic | Server to client streaming over plain HTTP |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow streaming a graph over a WebSocket**
> 
> - The client opens a WebSocket connection to the server with the thread ID in the URL.
> - The server accepts the connection.
> - The client sends a message as JSON.
> - The server calls graph.astream with stream_mode set to messages and sends each token chunk back.
> - The server sends a done message when the graph finishes.
> - The connection stays open for the next message until the client disconnects.

![REST one request and one full response versus WebSocket one connection carrying many small streamed messages](../images/websockets-2/1786092325648-171124760.png)

---

## 4. Architecture & System Design

### 4.1 A long lived connection per active chat

Each open chat tab holds its own WebSocket connection to one server process for as long as the user stays on the page. This is a different lifecycle from REST where each request is short and any server can answer it.

This has real consequences when you deploy. Load balancers and proxies such as nginx must be configured to pass the Upgrade header and to allow long idle times or they will cut connections. When you run several server instances keep conversation state in a shared checkpointer such as Postgres so a reconnect that lands on a different instance still finds the thread.

---

## 5. Examples

### 5.1 A simple example

The smallest useful WebSocket endpoint accepts the connection and echoes each message back. It shows the accept and receive and send steps before adding a graph.

```python
from fastapi import FastAPI, WebSocket, WebSocketDisconnect

app = FastAPI()

@app.websocket("/ws/echo")
async def echo(websocket: WebSocket):
    await websocket.accept()
    try:
        while True:
            text = await websocket.receive_text()
            await websocket.send_text(f"echo: {text}")
    except WebSocketDisconnect:
        pass
```

### 5.2 A slightly bigger example

The code in section 6 takes the thread ID from the URL path and keeps a loop running so several back and forth messages share one connection and one checkpointed thread.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> OpenAI's Realtime API is a well known public example of this pattern. Clients open a WebSocket and exchange JSON events in both directions while the model streams text and audio back. A chat product built on LangGraph can use the same shape on a smaller scale for its own tokens.

---

## 6. Code Implementation

Here is a FastAPI WebSocket endpoint that streams a graph's tokens. It uses GenericFakeChatModel from langchain_core so it runs without an API key. For a real model replace that one line with init_chat_model from langchain.chat_models and a model name of your choice. Save it as server.py.

```python
from itertools import cycle
from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from langchain_core.language_models import GenericFakeChatModel
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.memory import InMemorySaver

model = GenericFakeChatModel(messages=cycle([AIMessage(content="Namaste! Streaming works token by token.")]))

def respond(state: MessagesState) -> dict:
    return {"messages": [model.invoke(state["messages"])]}

builder = StateGraph(MessagesState)
builder.add_node("respond", respond)
builder.add_edge(START, "respond")
builder.add_edge("respond", END)
graph = builder.compile(checkpointer=InMemorySaver())

app = FastAPI()

@app.websocket("/ws/chat/{thread_id}")
async def chat_websocket(websocket: WebSocket, thread_id: str):
    await websocket.accept()
    config = {"configurable": {"thread_id": thread_id}}
    try:
        while True:
            data = await websocket.receive_json()
            async for chunk, metadata in graph.astream(
                {"messages": [("user", data["message"])]}, config=config, stream_mode="messages"
            ):
                if chunk.content and metadata["langgraph_node"] == "respond":
                    await websocket.send_json({"token": chunk.content})
            await websocket.send_json({"done": True})
    except WebSocketDisconnect:
        print(f"client left thread {thread_id}")
```

The check on metadata["langgraph_node"] matters once a graph has several LLM nodes. Without it a router or a summariser node would also stream its private tokens to the user.

---

## 7. Libraries & Ecosystem

- fastapi and its WebSocket and WebSocketDisconnect classes which come from Starlette underneath.
- uvicorn as the server. Install uvicorn[standard] or the websockets package so it can handle WebSocket connections.
- graph.astream from Module 13 with stream_mode set to messages.
- fastapi.testclient whose websocket_connect method lets you test the endpoint without a browser.
- The browser's built in WebSocket API on the frontend.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Delivers Module 13's token streaming to a real frontend so long answers start appearing immediately.
- Supports real two way communication such as stop buttons over one persistent connection.
- Avoids repeated connection setup for a long multi turn conversation.

### 8.2 Limitations

- More complex to build and test and debug than REST's request and response model.
- You must handle reconnects and dropped connections yourself.
- Browsers cannot set custom headers such as Authorization on a WebSocket so authentication needs a token in the query string or a cookie or a first message.
- Proxies and load balancers need extra configuration for long lived connections.

### 8.3 Alternatives to consider

When only the server needs to stream and the client sends one request per answer the next topic Streaming APIs covers Server-Sent Events. It runs over plain HTTP and is easier to deploy.

---

## 9. Best Practices

- Use WebSockets when answers take long enough that live streaming improves the experience or when you need true two way messages.
- Always send a final done message so the client knows the answer is complete.
- Catch WebSocketDisconnect and clean up. Do not call close on a socket the client already closed.
- Filter streamed chunks by node name so only the user facing node's tokens are sent.
- Authenticate before calling accept or immediately after it and close with code 1008 when the check fails.

---

## 10. Real Company Usage

OpenAI's Realtime API uses WebSockets so clients can stream audio and text in both directions with low delay.

Many chat products use Server-Sent Events instead for plain text answers because only the server needs to stream. WebSockets are chosen when the client must also send events during a response such as voice audio or interrupts.

Sending an explicit completion event at the end of a stream is standard in both styles. The OpenAI streaming API ends its event stream with a final marker for the same reason.

---

## 11. Hands-on Project

Save the section 6 code as server.py. This test connects with FastAPI's TestClient and sends two questions on the same connection. It prints how many tokens came back and then confirms that the checkpointer saved all four messages in the thread.

```python
from fastapi.testclient import TestClient
from server import app, graph

client = TestClient(app)
with client.websocket_connect("/ws/chat/demo-thread") as ws:
    for question in ["hello", "are you still there"]:
        ws.send_json({"message": question})
        tokens = []
        while True:
            event = ws.receive_json()
            if event.get("done"):
                break
            tokens.append(event["token"])
        print(len(tokens), "tokens:", "".join(tokens))

state = graph.get_state({"configurable": {"thread_id": "demo-thread"}})
print(len(state.values["messages"]), "messages saved in the thread")
```

Running it prints the following. The fake model splits its reply at spaces so words and spaces arrive as separate chunks and 11 tokens rebuild the sentence. The disconnect line comes from the server when the with block closes the socket.

```text
11 tokens: Namaste! Streaming works token by token.
11 tokens: Namaste! Streaming works token by token.
client left thread demo-thread
4 messages saved in the thread
```

To try it from a browser run uvicorn server:app and paste this into the browser console.

```javascript
const ws = new WebSocket("ws://localhost:8000/ws/chat/demo-thread");
ws.onmessage = (event) => {
  const data = JSON.parse(event.data);
  if (data.done) console.log("\n[done]");
  else console.log(data.token);
};
ws.onopen = () => ws.send(JSON.stringify({ message: "hello" }));
```

---

## 12. Production Tips & Debugging

- Always send an explicit completion message so the frontend can tell a finished answer from a stalled connection.
- Catch WebSocketDisconnect around the receive loop. If a stream fails for another reason send an error message such as {"error": "..."} before closing.
- Behind nginx set proxy_http_version 1.1 and pass the Upgrade and Connection headers or the handshake fails.
- Send a small ping every 20 to 30 seconds on idle connections because many load balancers drop silent connections after about a minute.
- Use a persistent checkpointer so a user who reconnects on another instance continues the same thread.

> **Common mistake**
> 
> Catching every Exception and then calling websocket.close(). When the client has already disconnected that close call raises a second error and hides the first one. Catch WebSocketDisconnect for normal exits and handle real errors separately.

---

## 13. Summary

WebSockets open a persistent two way connection that delivers Module 13's token streaming to a real frontend as it happens rather than after the graph finishes.

- The server loops over graph.astream with stream_mode set to messages and sends each chunk as JSON.
- A small protocol with token and done messages keeps client and server in sync.
- They suit long multi turn chats but need extra care with auth and proxies and disconnects.
- The next topic Streaming APIs covers a simpler one way alternative using Server-Sent Events.

