# WebSocket Basics

*AI Engineer › FastAPI › WebSockets* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/websocket-basics

Every endpoint in this course so far followed the HTTP pattern of one request and one response. A WebSocket is different. It is one long-lived connection where both the client and the server can send a message at any time.

That makes it a natural fit for real-time features such as chat and live notifications and live dashboards. In this lesson you will learn how the connection is opened and how FastAPI exposes it and how to handle the moment a client leaves.

![A client connecting through a WebSocket one long-lived connection both sides sending anytime](../images/websocket-basics/1786060404211-996785514.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A small team in Pune built a support chat for their SaaS product. The first version polled an HTTP endpoint every two seconds asking whether a new message had arrived. With 2,000 open browser tabs that meant about 1,000 requests per second and almost all of them returned nothing. Messages still felt slow because a reply could wait up to two seconds. Moving to a WebSocket cut the empty traffic to zero. The server now pushed each message the moment it arrived.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Polling wastes server time and bandwidth on empty answers. It also adds a delay equal to the polling interval. Making the interval shorter reduces the delay but multiplies the load. A business that needs instant updates needs a way for the server to speak first.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A WebSocket keeps one connection open after a single handshake. Either side can then send a message whenever it has something to say. There is no new request per message and no waiting for the next poll. Many AI products also use this pattern. A voice assistant streams audio up and model output down over the same open connection.

---

## 2. Core Concepts

### 2.1 One connection many messages

A WebSocket starts life as a normal HTTP request. The client sends an `Upgrade: websocket` header and the server answers with status `101 Switching Protocols`. After that handshake the same TCP connection carries WebSocket frames in both directions until one side closes it. The URL scheme is `ws://` for plain connections and `wss://` for TLS encrypted ones. Use `wss://` in production just as you use HTTPS.

### 2.2 The accept receive send loop

In FastAPI you declare the endpoint with `@app.websocket` instead of `@app.get`. The function receives a `WebSocket` object. You call `await websocket.accept()` to finish the handshake. Then you loop. Each turn of the loop waits for a message with `receive_text` or `receive_json` or `receive_bytes` and replies with the matching `send_text` or `send_json` or `send_bytes`. Path parameters and query parameters work the same way as in HTTP routes.

### 2.3 Why async def is used

A WebSocket handler spends most of its life waiting for the next message. That is I/O-bound work. You learnt in the Async Programming module that an `await` lets the event loop serve other clients during that wait. FastAPI WebSocket handlers are written with `async def` because every receive and send call is a coroutine that must be awaited. One Uvicorn worker can hold thousands of idle connections this way.

### 2.4 Handling disconnection

A client can leave at any moment. It may close the tab or lose mobile network or call `close()` on purpose. When that happens the next `receive` call raises `WebSocketDisconnect`. The exception carries a close code. Code 1000 means a normal close and 1001 means the client went away. Catch the exception to clean up and exit the loop quietly.

| Point | HTTP | WebSocket |
|---|---|---|
| Lifetime | One request and one response then done | Stays open until either side closes it |
| Who can send first | Only the client | Client or server at any time |
| FastAPI decorator | @app.get / @app.post | @app.websocket |
| Data units | Request and response bodies | Text or binary messages |
| Typical use | CRUD APIs and forms | Chat and live feeds and voice streaming |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using a basic WebSocket**
> 
> - The client opens `ws://host/ws` and sends an HTTP Upgrade request.
> - FastAPI routes it to the function decorated with `@app.websocket`.
> - The handler calls `await websocket.accept()` and the server replies 101.
> - The handler loops on `receive_text` and answers with `send_text`.
> - When the client leaves the receive call raises `WebSocketDisconnect` and the handler cleans up.

![An HTTP request closing after one response a WebSocket keeping one connection open for many messages](../images/websocket-basics/1786060406034-566513143.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Every WebSocket connection follows the same lifecycle. It is accepted once. It then runs a loop of receive and send for as long as the client stays. Finally it reaches a disconnect where any state tied to that client is released. In a deployed system the connection passes through a load balancer or reverse proxy before it reaches Uvicorn. That proxy must allow the Upgrade header and must not cut idle connections too early.

![Accepting the connection looping to receive and send then disconnect and clean up](../images/websocket-basics/1786060407754-453801406.png)

---

## 5. Examples

### 5.1 A simple example

The smallest useful endpoint accepts one message and echoes it back. FastAPI ships a `TestClient` that can open a WebSocket in the same process so you can try it without a browser.

```python
from fastapi import FastAPI, WebSocket
from fastapi.testclient import TestClient

app = FastAPI()

@app.websocket("/ws")
async def echo(websocket: WebSocket):
    await websocket.accept()
    data = await websocket.receive_text()
    await websocket.send_text(f"Echo: {data}")
    await websocket.close()

client = TestClient(app)
with client.websocket_connect("/ws") as ws:
    ws.send_text("namaste")
    print(ws.receive_text())
```

Running the file prints `Echo: namaste`. The handler closes the connection itself after one reply.

### 5.2 A slightly bigger example

Real clients usually send JSON. This endpoint keeps a per-connection counter and handles the disconnect. The counter lives inside the function so each client gets its own copy.

```python
from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from fastapi.testclient import TestClient

app = FastAPI()

@app.websocket("/ws/orders")
async def orders(websocket: WebSocket):
    await websocket.accept()
    count = 0
    try:
        while True:
            message = await websocket.receive_json()
            count += 1
            await websocket.send_json({
                "received": message.get("item"),
                "messages_so_far": count,
            })
    except WebSocketDisconnect as exc:
        print(f"Client left with code {exc.code} after {count} messages")

client = TestClient(app)
with client.websocket_connect("/ws/orders") as ws:
    ws.send_json({"item": "masala dosa"})
    print(ws.receive_json())
    ws.send_json({"item": "filter coffee"})
    print(ws.receive_json())
```

The output is the two replies followed by the cleanup line.

```text
{'received': 'masala dosa', 'messages_so_far': 1}
{'received': 'filter coffee', 'messages_so_far': 2}
Client left with code 1000 after 2 messages
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Public crypto exchanges such as Coinbase and Binance publish their market data as WebSocket feeds. A trading bot opens one connection and subscribes to a few symbols. The exchange then pushes every price change down that connection within milliseconds. Polling a REST endpoint for the same data would be slower and would quickly hit rate limits.

---

## 6. Code Implementation

A production endpoint should check who is connecting before it accepts. Browsers cannot set custom headers on a WebSocket so a token often travels as a query parameter or in a cookie. If the check fails the handler closes with code 1008 which means policy violation. The test at the bottom shows both outcomes.

```python
from fastapi import FastAPI, WebSocket, WebSocketDisconnect, status
from fastapi.testclient import TestClient

app = FastAPI()

@app.websocket("/ws/{room}")
async def websocket_endpoint(websocket: WebSocket, room: str, token: str | None = None):
    if token != "secret-token":
        await websocket.close(code=status.WS_1008_POLICY_VIOLATION)
        return
    await websocket.accept()
    try:
        while True:
            data = await websocket.receive_text()
            await websocket.send_text(f"[{room}] Echo: {data}")
    except WebSocketDisconnect:
        print(f"Client left room {room}")

client = TestClient(app)
with client.websocket_connect("/ws/general?token=secret-token") as ws:
    ws.send_text("hello")
    print(ws.receive_text())

try:
    with client.websocket_connect("/ws/general") as ws:
        ws.receive_text()
except WebSocketDisconnect as exc:
    print("Rejected with code", exc.code)
```

Expected output:

```text
[general] Echo: hello
Client left room general
Rejected with code 1008
```

---

## 7. Libraries & Ecosystem

- Starlette provides the `WebSocket` class that FastAPI re-exports. FastAPI adds dependency injection and parameter parsing on top.
- Uvicorn serves both HTTP and WebSocket traffic. It needs the `websockets` or `wsproto` package for WebSockets so install `uvicorn[standard]`.
- The browser `WebSocket` API is the usual client. In Python the `websockets` library is a good client for scripts and tests.
- `fastapi.testclient.TestClient` has `websocket_connect` for unit tests without a running server.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Removes polling. The server pushes data the moment it exists.
- One handshake then small frames. Each message avoids the cost of HTTP headers.
- Works in both directions so the client can also stream data such as audio chunks or keystrokes.

### 8.2 Limitations

- Each open connection holds memory and a socket on the server for as long as it stays open.
- The connection is tied to one server process. Scaling across many instances needs extra work which the next lessons cover.
- Some proxies and corporate firewalls block or time out long-lived connections. HTTP caching and plain REST tooling do not apply.

### 8.3 Alternatives to consider

If only the server needs to send updates then Server-Sent Events are simpler. They run over plain HTTP and the browser reconnects on its own. You will build them in the Streaming module. If updates are rare and a few seconds of delay is fine then simple polling is still a valid choice.

---

## 9. Best Practices

- Always catch `WebSocketDisconnect` and release anything tied to that client.
- Authenticate before `accept()` and close with code 1008 when the check fails.
- Validate every incoming message. A WebSocket message is user input just like a request body.
- Never block the event loop inside the handler. Use async libraries or move heavy work to a thread or task queue.
- Use WebSockets only where real-time two-way traffic is needed. Keep normal CRUD on regular HTTP routes.

---

## 10. Real Company Usage

Discord clients keep a WebSocket connection to the Discord Gateway. Messages and presence updates and typing events arrive over it.

Coinbase and Binance document public WebSocket feeds for live order books and trades.

OpenAI documents a WebSocket option for its Realtime API so voice apps can stream audio in and model output out over one connection.

---

## 11. Hands-on Project

Build a small command assistant. It greets the client with a help line and then answers each command. The `quit` command closes the connection from the server side with code 1000.

```python
from datetime import datetime
from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from fastapi.testclient import TestClient

app = FastAPI()

@app.websocket("/ws/assistant")
async def assistant(websocket: WebSocket):
    await websocket.accept()
    await websocket.send_text("Commands: upper <text> | count <text> | time | quit")
    try:
        while True:
            raw = await websocket.receive_text()
            command, _, rest = raw.partition(" ")
            if command == "upper":
                await websocket.send_text(rest.upper())
            elif command == "count":
                await websocket.send_text(f"{len(rest.split())} words")
            elif command == "time":
                await websocket.send_text(datetime.now().strftime("%H:%M:%S"))
            elif command == "quit":
                await websocket.send_text("Bye")
                await websocket.close(code=1000)
                return
            else:
                await websocket.send_text(f"Unknown command: {command}")
    except WebSocketDisconnect:
        print("Client disconnected")

client = TestClient(app)
with client.websocket_connect("/ws/assistant") as ws:
    print(ws.receive_text())
    ws.send_text("upper fastapi websockets")
    print(ws.receive_text())
    ws.send_text("count one long lived connection")
    print(ws.receive_text())
    ws.send_text("dance")
    print(ws.receive_text())
    ws.send_text("quit")
    print(ws.receive_text())
```

Expected output (the time command is not in the test because its reply changes every second):

```text
Commands: upper <text> | count <text> | time | quit
FASTAPI WEBSOCKETS
4 words
Unknown command: dance
Bye
```

Now run it for real with `uvicorn main:app --reload` and connect from the browser console with the snippet below. Send a few commands and then close the tab and watch the server log.

```javascript
const ws = new WebSocket("ws://localhost:8000/ws/assistant");
ws.onmessage = (event) => console.log(event.data);
ws.onopen = () => ws.send("upper hello from the browser");
```

---

## 12. Production Tips & Debugging

- A 403 during the handshake usually means the route path is wrong or a dependency rejected the connection before `accept()`.
- Behind Nginx you must set `proxy_http_version 1.1` and forward the `Upgrade` and `Connection` headers or the handshake fails.
- Idle connections are often cut after 60 seconds by proxies and load balancers. Send a small ping message on a timer or raise the idle timeout.
- If Uvicorn logs that no WebSocket library was found install `uvicorn[standard]`.

> **Common mistake**
> 
> Forgetting to catch `WebSocketDisconnect`. Every client that leaves then produces an error in the logs and any cleanup code after the loop never runs.

---

## 13. Summary

A WebSocket is one long-lived connection opened by an HTTP Upgrade handshake. After `accept()` both sides can send text or JSON or binary messages at any time until one of them closes it.

- Declare the endpoint with `@app.websocket` and write it with `async def`.
- Accept then loop on receive and send then catch `WebSocketDisconnect`.
- Authenticate before accepting and close with code 1008 on failure.
- Test it with `TestClient.websocket_connect` without starting a server.
- The next topic is Chat Application where one message reaches many connected clients.

