# WebSockets in MCP

*AI Engineer › Prompting & APIs › LLM APIs Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/websockets

WebSockets turn up in two places in this course. Realtime LLM APIs use them to stream audio and events in both directions. MCP can use them as a custom transport between a client and a server. This lesson explains what a WebSocket is and how it differs from plain HTTP requests. It also shows where it fits in MCP and why the official MCP transports are stdio and Streamable HTTP rather than WebSockets.

![A client and server sharing a persistent two-way WebSocket connection](../images/websockets/1785824669044-106574051.png)

*This diagram shows a WebSocket a persistent bidirectional connection.*

---

## 1. Introduction

### 1.1 What is it?

A WebSocket is one long-lived TCP connection between a client and a server. It is defined in RFC 6455. After a short HTTP handshake both sides can send messages at any time over the same connection. Neither side has to wait for the other to ask first.

### 1.2 Why does it exist?

Plain HTTP follows a strict pattern. The client sends a request and the server sends back one response. The server cannot start a conversation on its own. Polling for updates wastes requests and adds delay. WebSockets exist for apps that need frequent small messages in both directions such as chat live dashboards and voice assistants.

### 1.3 Why should you learn it?

Realtime AI products depend on this. OpenAI's Realtime API and Google's Gemini Live API both accept WebSocket connections so audio and events can flow both ways while the user is still speaking. Knowing WebSockets also helps you pick the right MCP transport and explain the trade-offs in a design interview.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A phone call stays connected for the whole conversation letting either person speak at any moment unlike sending a new letter for every single sentence. A WebSocket connection works the same way staying open for many exchanged messages instead of setting up a new connection each time.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A voice support bot for a bank sends small audio chunks many times a second and the model replies while the customer is still talking. With plain HTTP every chunk would be a separate request with its own headers. The server would also have no way to push the reply early. A WebSocket opens one connection at the start of the call and keeps it for the whole call.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> HTTP/1.1 keep-alive and HTTP/2 already reuse TCP connections. So the real gain is not only saved connection setup. It is that every message no longer needs a full request with headers and the server can push data the moment it is ready.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Handshake | The first HTTP GET request with an Upgrade: websocket header. The server answers 101 Switching Protocols |
| Persistent connection | A single TCP connection that stays open for many messages |
| Bidirectional | Either side can send a message at any time and not only in reply to a request |
| Frame | The small unit a WebSocket message travels in. Frames can carry text or binary data |
| ws:// and wss:// | The URL schemes for plain and TLS-encrypted WebSockets. Always use wss:// in production |
| Ping and pong | Control frames used to check that the other side is still alive |

### 3.2 Fundamental principles

A WebSocket connection starts as a normal HTTP request. The client asks the server to upgrade the connection. If the server agrees it replies with status 101 Switching Protocols. From then on the same TCP connection carries WebSocket frames instead of HTTP messages.

![A client sending an HTTP upgrade request the server responding with 101 switching protocols and both sides sharing a persistent two-way channel](../images/websockets/1785823371930-447548654.png)

*This handshake process is exactly how a WebSocket connection begins as a standard HTTP request but then transforms into a completely different kind of ongoing connection.*

### 3.3 Important components

- The handshake. An HTTP upgrade request and a 101 reply that switch the connection to the WebSocket protocol.
- The persistent connection. One TCP connection that stays open until either side closes it.
- Bidirectional messaging. Text or binary messages that either side can send at any time.
- Control frames. Ping and pong to check liveness and a close frame to end the connection cleanly.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client sends an HTTP GET request with the headers Upgrade: websocket and Connection: Upgrade.
> - The server replies with 101 Switching Protocols and the connection becomes a persistent two-way channel.
> - Either side can now send a request a response or a notification at any point without opening a new connection.
> - Ping and pong frames confirm that the connection is still alive during quiet periods.
> - The connection stays open until either side sends a close frame or the network drops it.

### 4.2 Internal processing

With plain HTTP every message is a full request with a start line and headers. If the connection is not reused it also pays for a new TCP and TLS handshake. A WebSocket pays the handshake cost once. After that each message carries only a few bytes of framing overhead.

![Plain HTTP with a new connection per request causing repeated setup overhead compared with a WebSocket where one connection stays open paying setup cost once](../images/websockets/1785823374751-886982944.png)

*This one-time setup cost is exactly the performance advantage WebSockets offer for scenarios involving many messages exchanged over the same connection.*

### 4.3 Data flow

Once established either the client or the server can send a message at any time without waiting for the other side to initiate first.

![A client and server both able to send a message at any time over the same persistent connection](../images/websockets/1785823376727-416008590.png)

*This true bidirectionality is exactly what distinguishes a WebSocket from the strict request-response pattern of plain HTTP.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

WebSockets fit well when messages are frequent and small or when the server must push data without being asked. Typical examples are voice agents live token streams collaborative editors and monitoring dashboards. For a single prompt and a single reply plain HTTP is simpler.

![Frequent small messages and server initiated push as good fits for WebSockets](../images/websockets/1785823378452-432865012.png)

*These are exactly the scenarios where the one-time setup cost of a WebSocket pays off compared to repeatedly setting up new HTTP connections.*

### 5.2 Component interaction

- Server-Sent Events are the simpler one-way option. The server streams events to the client over normal HTTP. Many LLM APIs stream tokens this way.
- In MCP the official transports are stdio for local servers and Streamable HTTP for remote servers. Streamable HTTP can already push server messages using SSE. A WebSocket transport is a custom transport that both client and server must agree on.
- Long-lived connections need keep-alive checks and a reconnection plan. The MCP Transport Mechanisms module covers both in their own lessons.

### 5.3 Scalability considerations

Every open WebSocket holds a socket and some memory on the server. Load balancers must support the upgrade and long-lived connections. Scaling out usually needs sticky sessions or a shared message bus such as Redis pub/sub so that a message can reach a client connected to another server.

### 5.4 Where it fits in production

Production systems use WebSockets when message frequency or true server push justifies the extra connection management. Realtime voice and live collaboration are the common cases. Simple request and reply APIs stay on plain HTTP.

---

## 6. Examples

### 6.1 Beginner example

A minimal echo server and client. The server sends back every message it receives. Both run in the same script on a free local port so you can try it without any setup. It needs the websockets library (pip install websockets).

```python
import asyncio

from websockets.asyncio.client import connect
from websockets.asyncio.server import serve


async def echo(ws):
    async for message in ws:
        await ws.send(f"echo: {message}")


async def main():
    async with serve(echo, "localhost", 0) as server:
        port = server.sockets[0].getsockname()[1]
        async with connect(f"ws://localhost:{port}") as ws:
            for text in ["hello", "namaste"]:
                await ws.send(text)
                print(await ws.recv())


asyncio.run(main())
```

Output: the first line printed is echo: hello and the second is echo: namaste. Both messages travelled over the same connection.

### 6.2 Intermediate example

A server that pushes updates without any request from the client. This is the pattern a long-running tool uses to report progress.

```python
import asyncio
import json

from websockets.asyncio.client import connect
from websockets.asyncio.server import serve


async def push_status(ws):
    for step in ["indexing", "embedding", "done"]:
        await ws.send(json.dumps({"event": "status", "step": step}))
        await asyncio.sleep(0.1)
    await ws.close()


async def main():
    async with serve(push_status, "localhost", 0) as server:
        port = server.sockets[0].getsockname()[1]
        async with connect(f"ws://localhost:{port}") as ws:
            async for raw in ws:
                update = json.loads(raw)
                print("Server says:", update["step"])
    print("Connection closed by server")


asyncio.run(main())
```

Output: the client prints Server says: indexing then embedding then done. The last line is Connection closed by server. The client never sent a single message.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A voice assistant connects to a realtime LLM API over wss://. The app streams microphone audio as small binary messages. The model streams back audio and transcript events on the same connection. It can even interrupt itself when the user starts talking again.

---

## 7. Code Implementation

### 7.1 Complete implementation

MCP messages are JSON-RPC 2.0 objects. This example sends an MCP style tools/list request over a WebSocket. The server returns the tool list and then pushes a notification on its own. The current MCP Python SDK (2.x) ships stdio and Streamable HTTP transports but no WebSocket transport. So this example uses the websockets library directly to show what such a custom transport carries.

```python
import asyncio
import json

from websockets.asyncio.client import connect
from websockets.asyncio.server import serve

TOOLS = [{"name": "get_weather", "description": "Weather for a city"}]


async def handle(ws):
    async for raw in ws:
        msg = json.loads(raw)
        if msg["method"] == "tools/list":
            await ws.send(json.dumps({"jsonrpc": "2.0", "id": msg["id"], "result": {"tools": TOOLS}}))
            await ws.send(json.dumps({"jsonrpc": "2.0", "method": "notifications/tools/list_changed"}))


async def main():
    async with serve(handle, "localhost", 0) as server:
        port = server.sockets[0].getsockname()[1]
        async with connect(f"ws://localhost:{port}") as ws:
            await ws.send(json.dumps({"jsonrpc": "2.0", "id": 1, "method": "tools/list"}))
            reply = json.loads(await ws.recv())
            print("Response id:", reply["id"])
            print("Tools:", [t["name"] for t in reply["result"]["tools"]])
            pushed = json.loads(await ws.recv())
            print("Server pushed:", pushed["method"])


asyncio.run(main())
```

Output: Response id: 1 then Tools: ['get_weather'] then Server pushed: notifications/tools/list_changed.

### 7.2 Code explanation

- serve starts a WebSocket server and connect opens a client connection. The library performs the upgrade handshake internally.
- Port 0 asks the operating system for any free port. The script then reads the real port from server.sockets.
- The request has an id so the client can match the response to it. The notification has no id because nobody asked for it and no reply is expected.
- After the reply the server sends notifications/tools/list_changed without any request. Plain HTTP request and response cannot do this.

### 7.3 Best coding practices

- Reuse one WebSocket connection for the whole session rather than reconnecting for every message.
- Always use wss:// outside your laptop so traffic is encrypted.
- Give every request an id and match responses by id because messages can arrive in any order.
- Plan for reconnection because a persistent connection can still drop on mobile networks or load balancer timeouts.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- websockets for Python. It provides an asyncio client and server and is the library used in this lesson.
- FastAPI and Starlette. Both support WebSocket endpoints on the same app that serves your HTTP routes.
- The official MCP SDKs. They ship stdio and Streamable HTTP transports. A WebSocket transport for MCP is custom code you write or a community package.

### 8.2 Frameworks

FastAPI and Starlette expose WebSocket routes with the @app.websocket decorator. Socket.IO is a popular layer on top of WebSockets with rooms and automatic reconnection. It uses its own protocol so a plain WebSocket client cannot talk to it directly.

### 8.3 Tools

Browser developer tools show every WebSocket frame under the Network tab. Command line clients such as websocat let you connect and send messages by hand. MCP Inspector can test MCP servers over stdio and Streamable HTTP.

### 8.4 When to use each

Use WebSockets for frequent two-way traffic such as voice or live collaboration. Use Server-Sent Events when only the server needs to stream. Use plain HTTP for simple request and reply calls. For MCP prefer stdio or Streamable HTTP unless both sides control a custom WebSocket transport.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Each message after the handshake carries only a few bytes of framing instead of full HTTP headers.
- True bidirectional communication lets the server push messages without a prior client request.
- Text and binary messages are both supported which suits audio streaming.

### 9.2 Drawbacks

- The server must keep state for every open connection unlike stateless HTTP requests.
- Some proxies firewalls and load balancers close idle or long connections and need extra configuration.
- Reconnection and message ordering after a drop add implementation complexity.
- WebSocket is not one of the standard MCP transports so clients and servers must both support your custom choice.

### 9.3 Trade-offs

WebSockets trade extra server state and connection management for low per-message overhead and true server push. When only the server streams data Server-Sent Events give most of the benefit with less complexity.

### 9.4 Common mistakes

- Using WebSockets for a simple infrequent request and reply where plain HTTP would be simpler.
- Not handling reconnection so the app breaks after a short network drop.
- Assuming every MCP client supports a WebSocket transport when the specification only defines stdio and Streamable HTTP.
- Sending secrets in the WebSocket URL query string where they can end up in server logs.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reserves WebSockets for high-frequency or bidirectional push scenarios. Plain HTTP and Server-Sent Events remain the default for most LLM API calls.

### 10.2 Optimization techniques

Enable ping and pong frames so a silently dropped connection is detected quickly. The websockets library sends pings every 20 seconds by default.

### 10.3 Performance recommendations

Reuse an established connection for the full session. Batch tiny messages when the use case allows it and prefer binary frames for audio instead of base64 text.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's Realtime API accepts WebSocket connections. Server-side apps use it to stream audio and events to and from speech-capable models with low latency.

### 11.2 Google

Google's Gemini Live API runs over a WebSocket connection. It lets an app stream voice or video input and receive model output while the session is still in progress.

### 11.3 Amazon

Amazon API Gateway offers WebSocket APIs. Teams use them to build chat apps and live dashboards on AWS without running their own socket servers.

### 11.4 Microsoft

Microsoft offers Azure Web PubSub and SignalR. Both are managed services built on WebSockets for real-time features such as notifications and collaboration.

### 11.5 Slack

Slack apps can use Socket Mode. The app opens a WebSocket to Slack and receives events over it so it does not need a public HTTP endpoint.

### 11.6 The MCP specification

The MCP specification defines two standard transports. They are stdio and Streamable HTTP. It also allows custom transports. A WebSocket transport falls in that custom group so both client and server must support it.

### 11.7 Production architecture

A typical production system uses WebSockets only at the edge that needs real-time two-way traffic such as a voice channel. Ordinary API calls and MCP tool calls stay on plain HTTP or Streamable HTTP.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small WebSocket server that receives a JSON-RPC request and also pushes progress notifications to the client while a slow job runs.

### 12.2 Step-by-step implementation

1. Start a server with websockets.asyncio.server.serve on a local port.
2. Connect a client with websockets.asyncio.client.connect and send a request that has an id.
3. Have the server send two or three notifications without an id while it works and then send the final response with the same id.
4. Make the client print notifications as they arrive and stop when the response with the matching id arrives.
5. Kill the server midway and add a retry loop with exponential backoff to the client.

### 12.3 Production-ready approach

A production-ready approach uses wss:// with authentication during the handshake. It also enables ping and pong checks and reconnects with exponential backoff and jitter. Finally it resends or reconciles any request that did not get a response before the drop.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a silently dropped connection that the client does not notice until a send fails. Another is a load balancer that closes idle connections after a fixed timeout such as 60 seconds.

### 13.2 Debugging techniques

Open the browser Network tab or a websocat session and watch the frames. Check whether the handshake returned 101. If it returned 400 or 426 the upgrade failed. Then check whether ping and pong frames are flowing.

### 13.3 Monitoring

Track the number of currently open WebSocket connections and their average lifetime giving visibility into connection stability.

### 13.4 Logging

Log connection open close and reconnection events specifically for WebSocket-based transports.

### 13.5 Security

Use wss:// so traffic is encrypted. Authenticate during the handshake with a header or a short-lived token. Check the Origin header on browser connections to block cross-site WebSocket hijacking. Limit message size so one client cannot exhaust server memory.

### 13.6 Cost optimization

Each open connection costs memory on the server and some cloud services bill per connection minute. Close idle connections and use WebSockets only where real-time traffic justifies them.

---

## 14. Summary

### 14.1 Key takeaways

- A WebSocket is one persistent bidirectional connection defined in RFC 6455.
- It starts as an HTTP upgrade request that the server accepts with 101 Switching Protocols.
- It fits frequent small messages and server push such as voice agents and live dashboards.
- Realtime LLM APIs from OpenAI and Google use WebSockets.

### 14.2 Important points to remember

- WebSockets need more server-side state than stateless HTTP requests.
- Robust reconnection and ping checks are essential because persistent connections can still drop.
- The MCP standard transports are stdio and Streamable HTTP. WebSocket is a custom MCP transport.
- Server-Sent Events are a simpler one-way streaming alternative.

### 14.3 Quick revision

WebSockets give one persistent two-way connection that starts with an HTTP upgrade. They avoid per-message HTTP overhead and let the server push data at any time. Use them for real-time traffic such as voice and live updates. Remember that MCP standardises stdio and Streamable HTTP and treats WebSocket as a custom transport.

