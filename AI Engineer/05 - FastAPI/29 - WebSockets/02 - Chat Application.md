# Chat Application

*AI Engineer › FastAPI › WebSockets* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/chat-application

The previous topic built a WebSocket that talked to one client at a time. A chat application needs more. A message from one connected client must reach every other client in the same conversation.

The endpoint itself cannot do that because each handler only knows its own connection. The answer is a connection manager. It is one shared object that tracks every active connection so a broadcast can reach all of them. This lesson builds it step by step and then makes it safe for rooms and failures and more than one server.

![A connection manager tracking every connected client broadcasting to all of them](../images/chat-application/1786060457845-471605784.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A startup in Bengaluru added team chat to its project tool. The first build echoed each message back to the sender only because every WebSocket handler ran on its own. Adding a ConnectionManager that kept every open socket in one place fixed it. A message from one teammate now reached the whole team at once. Later they split the manager by project so each team only saw its own room.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A WebSocket handler holds exactly one connection. Without a shared registry of connections there is no way to forward a message from user A to users B and C. Users expect chat to feel instant and to show who joined and who left.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A connection manager is the hub of every chat style feature. It adds a socket when a client joins and removes it when the client leaves and loops over the current sockets to broadcast. Multiplayer games and live auctions and AI group assistants all build on this same hub.

---

## 2. Core Concepts

### 2.1 Tracking active connections

The manager stores the open `WebSocket` objects in a list or set or dict. A dict that maps each socket to its username is handy because the server can then say who left without trusting the client. The manager is created once at module level so every handler shares the same object inside one process.

### 2.2 Broadcasting a message

Broadcasting means looping over the stored sockets and calling `send_text` or `send_json` on each one. Many chats skip the sender because the frontend has already shown the message locally. Loop over a copy of the collection with `list(...)` so that a client joining or leaving during the loop does not break iteration.

### 2.3 Cleaning up on disconnect

When `receive_text` raises `WebSocketDisconnect` the handler must remove its socket from the manager. If it does not then the next broadcast tries to send to a closed socket. That send raises an error and in a simple loop the error stops delivery to everyone after that socket.

### 2.4 Scoping to rooms or channels

Real chat apps have many conversations. Store a dict that maps a room name to a set of sockets and broadcast only inside one room. The room name usually comes from the path such as `/rooms/{room}`. Delete a room from the dict when its last member leaves so memory does not grow forever.

| Manager action | When it happens | What can go wrong |
|---|---|---|
| Add connection | A new client connects and is accepted | Accepting before checking the user |
| Remove connection | The client disconnects | Forgetting it leaves a stale socket |
| Broadcast | Any client sends a message | One failed send stops the loop |
| Send history | A client joins a room | Unbounded history uses all memory |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a chat feature**
> 
> - Create one ConnectionManager at module level.
> - On connect accept the socket and add it to the manager with its username and room.
> - Tell the room that a new user joined.
> - On each received message validate it and broadcast it to the room.
> - On disconnect remove the socket and tell the room that the user left.

![One client sending a message the manager broadcasting it every other connected client receiving it](../images/chat-application/1786060459738-449765189.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Inside one Uvicorn process the manager is the single place that knows every socket. A disconnecting client must be removed from its list or later broadcasts fail when they reach the closed socket. The in-memory manager has one hard limit. It only knows the sockets held by its own process. If you run four workers or three servers behind a load balancer then a user on server 1 cannot reach a user on server 2. Production systems add a message broker such as Redis pub/sub so every process receives every message and forwards it to its own local sockets.

![A client disconnecting genuinely removed from the manager list](../images/chat-application/1786060461353-636777360.png)

---

## 5. Examples

### 5.1 A simple example

This is the classic manager from the FastAPI docs pattern. The test opens two clients in the same process. Note that the sender also receives its own message here because the broadcast goes to everyone.

```python
from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from fastapi.testclient import TestClient

app = FastAPI()

class ConnectionManager:
    def __init__(self):
        self.active_connections: list[WebSocket] = []

    async def connect(self, websocket: WebSocket):
        await websocket.accept()
        self.active_connections.append(websocket)

    def disconnect(self, websocket: WebSocket):
        self.active_connections.remove(websocket)

    async def broadcast(self, message: str):
        for connection in self.active_connections:
            await connection.send_text(message)

manager = ConnectionManager()

@app.websocket("/chat/{username}")
async def chat_endpoint(websocket: WebSocket, username: str):
    await manager.connect(websocket)
    try:
        while True:
            data = await websocket.receive_text()
            await manager.broadcast(f"{username}: {data}")
    except WebSocketDisconnect:
        manager.disconnect(websocket)
        await manager.broadcast(f"{username} left the chat")

client = TestClient(app)
with client.websocket_connect("/chat/asha") as asha:
    with client.websocket_connect("/chat/ravi") as ravi:
        asha.send_text("Hi Ravi")
        print("asha sees:", asha.receive_text())
        print("ravi sees:", ravi.receive_text())
    print("asha sees:", asha.receive_text())
```

Expected output:

```text
asha sees: asha: Hi Ravi
ravi sees: asha: Hi Ravi
asha sees: ravi left the chat
```

### 5.2 A slightly bigger example

This version sends structured JSON with a type field so the frontend can render joins and messages and leaves differently. It skips the sender and remembers each username on the server side.

```python
from datetime import datetime, timezone
from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from fastapi.testclient import TestClient

app = FastAPI()

class ConnectionManager:
    def __init__(self):
        self.users: dict[WebSocket, str] = {}

    async def connect(self, websocket: WebSocket, username: str):
        await websocket.accept()
        self.users[websocket] = username

    def disconnect(self, websocket: WebSocket) -> str:
        return self.users.pop(websocket, "someone")

    async def broadcast(self, payload: dict, exclude: WebSocket | None = None):
        for connection in list(self.users):
            if connection is not exclude:
                await connection.send_json(payload)

manager = ConnectionManager()

@app.websocket("/chat/{username}")
async def chat(websocket: WebSocket, username: str):
    await manager.connect(websocket, username)
    await manager.broadcast({"type": "join", "user": username}, exclude=websocket)
    try:
        while True:
            text = await websocket.receive_text()
            await manager.broadcast({
                "type": "message",
                "user": username,
                "text": text,
                "sent_at": datetime.now(timezone.utc).strftime("%H:%M"),
            }, exclude=websocket)
    except WebSocketDisconnect:
        name = manager.disconnect(websocket)
        await manager.broadcast({"type": "leave", "user": name})

client = TestClient(app)
with client.websocket_connect("/chat/asha") as asha:
    with client.websocket_connect("/chat/ravi") as ravi:
        print(asha.receive_json())
        ravi.send_text("Standup in 5 minutes")
        msg = asha.receive_json()
        print(msg["type"], msg["user"], msg["text"])
    print(asha.receive_json())
```

Expected output:

```text
{'type': 'join', 'user': 'ravi'}
message ravi Standup in 5 minutes
{'type': 'leave', 'user': 'ravi'}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer support platform scopes each conversation to its own room. The room id is the ticket id so a message from the agent reaches only that customer and any supervisor watching the ticket. Every message is also saved to the database before it is broadcast. If the customer refreshes the page the last messages are loaded from storage and nothing is lost.

---

## 6. Code Implementation

This is a room based manager that is safe to run. It validates message length and keeps the last 20 messages per room for late joiners. A failed send no longer breaks the broadcast because dead sockets are collected and removed after the loop. Empty rooms are deleted.

```python
from collections import defaultdict, deque
from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from fastapi.testclient import TestClient

app = FastAPI()

class RoomManager:
    def __init__(self, history_size: int = 20):
        self.rooms: dict[str, set[WebSocket]] = defaultdict(set)
        self.history: dict[str, deque] = defaultdict(lambda: deque(maxlen=history_size))

    async def join(self, room: str, websocket: WebSocket):
        await websocket.accept()
        self.rooms[room].add(websocket)
        for old in self.history[room]:
            await websocket.send_json(old)

    def leave(self, room: str, websocket: WebSocket):
        self.rooms[room].discard(websocket)
        if not self.rooms[room]:
            del self.rooms[room]

    async def broadcast(self, room: str, payload: dict):
        self.history[room].append(payload)
        dead = []
        for connection in list(self.rooms.get(room, ())):
            try:
                await connection.send_json(payload)
            except Exception:
                dead.append(connection)
        for connection in dead:
            self.leave(room, connection)

manager = RoomManager()

@app.websocket("/rooms/{room}/{username}")
async def room_chat(websocket: WebSocket, room: str, username: str):
    await manager.join(room, websocket)
    try:
        while True:
            text = (await websocket.receive_text()).strip()
            if not text or len(text) > 500:
                await websocket.send_json({"type": "error", "text": "Message must be 1 to 500 characters"})
                continue
            await manager.broadcast(room, {"type": "message", "user": username, "text": text})
    except WebSocketDisconnect:
        manager.leave(room, websocket)
        await manager.broadcast(room, {"type": "leave", "user": username})

client = TestClient(app)
with client.websocket_connect("/rooms/python/asha") as asha:
    with client.websocket_connect("/rooms/cricket/kabir") as kabir:
        asha.send_text("Anyone tried Python 3.14?")
        print("asha:", asha.receive_json())
        kabir.send_text("What a match")
        print("kabir:", kabir.receive_json())
        asha.send_text("")
        print("asha:", asha.receive_json())

with client.websocket_connect("/rooms/python/meera") as meera:
    print("meera history:", meera.receive_json())
    print("meera history:", meera.receive_json())
print("open rooms:", sorted(manager.rooms))
```

Expected output. Kabir never sees the Python room message because he is in a different room. Meera joins later and still gets the recent history.

```text
asha: {'type': 'message', 'user': 'asha', 'text': 'Anyone tried Python 3.14?'}
kabir: {'type': 'message', 'user': 'kabir', 'text': 'What a match'}
asha: {'type': 'error', 'text': 'Message must be 1 to 500 characters'}
meera history: {'type': 'message', 'user': 'asha', 'text': 'Anyone tried Python 3.14?'}
meera history: {'type': 'leave', 'user': 'asha'}
open rooms: []
```

---

## 7. Libraries & Ecosystem

- FastAPI and Starlette WebSockets are the base that the manager wraps.
- Redis pub/sub through `redis.asyncio` in the `redis` package fans messages out across processes and servers.
- Broadcaster style libraries and managed services such as Ably or Pusher take the fan-out job off your servers when scale grows.
- The browser `WebSocket` API on the frontend connects to the same endpoint.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- All tracking and broadcasting logic lives in one class that is easy to test.
- Messages reach every client in a room within milliseconds.
- Rooms and history and typing events are small additions on the same structure.

### 8.2 Limitations

- The in-memory manager only knows sockets in its own process. More workers or servers need a broker.
- Sending to thousands of sockets one by one in a loop gets slow. Large rooms need batching or a dedicated fan-out service.
- History in memory disappears on restart. Real chat stores messages in a database.

### 8.3 Alternatives to consider

For a multi server deployment run Redis pub/sub so each process subscribes to the room channel and forwards messages to its local sockets. The sketch below shows the idea. It needs `pip install redis` and a Redis server so it is not run here. If you would rather not run this layer yourself a managed real-time service handles fan-out and presence for you.

```python
import asyncio
import json
from fastapi import FastAPI, WebSocket, WebSocketDisconnect
import redis.asyncio as redis

app = FastAPI()
r = redis.from_url("redis://localhost:6379")

@app.websocket("/rooms/{room}/{username}")
async def room_chat(websocket: WebSocket, room: str, username: str):
    await websocket.accept()
    pubsub = r.pubsub()
    await pubsub.subscribe(f"room:{room}")

    async def forward_from_redis():
        async for item in pubsub.listen():
            if item["type"] == "message":
                await websocket.send_text(item["data"].decode())

    forward_task = asyncio.create_task(forward_from_redis())
    try:
        while True:
            text = await websocket.receive_text()
            await r.publish(f"room:{room}", json.dumps({"user": username, "text": text}))
    except WebSocketDisconnect:
        pass
    finally:
        forward_task.cancel()
        await pubsub.unsubscribe(f"room:{room}")
        await pubsub.aclose()
```

---

## 9. Best Practices

- Always remove a socket in the disconnect handler and also drop sockets whose send fails.
- Iterate over a copy of the connection collection during a broadcast.
- Take the username from the authenticated session on the server. Never trust a name the client puts in the message.
- Validate and limit message size before broadcasting.
- Save messages to a database first and then broadcast so history survives restarts.

---

## 10. Real Company Usage

Slack has written on its engineering blog about the channel servers and gateway servers that push messages to clients over WebSockets.

Discord sends chat messages and presence updates to clients over its WebSocket Gateway. Its developer docs describe the events in detail.

Redis pub/sub is a common and well documented way to share broadcasts between several WebSocket servers.

---

## 11. Hands-on Project

Take the room manager from section 6 and add these features one at a time. Test each one with two `TestClient` connections before moving on.

1. A typing event. When a client sends `{"type": "typing"}` broadcast it to the room but do not store it in history.
2. An online list. On join send the new client the list of usernames already in the room.
3. A private message. If text starts with `/msg name` send it only to that user.
4. A rate limit. Reject more than five messages per second from one socket with an error message.

For the online list you will need the manager to store usernames as well as sockets. A dict per room that maps socket to username works well. When all four pass your tests open two browser tabs against `uvicorn main:app` and chat between them.

---

## 12. Production Tips & Debugging

- If some users stop receiving messages look for a stale socket in the manager. One failed send in a plain loop skips everyone after it.
- If chat works locally but not in production check the worker count. With `--workers 4` each worker has its own manager.
- Log join and leave events with room and user so you can trace who was connected when a message went missing.
- Watch memory per room. Bound history with `deque(maxlen=...)` and delete empty rooms.

> **Common mistake**
> 
> Never removing a disconnected client from the manager. The next broadcast hits the closed socket and raises an error. In a simple for loop that error stops delivery to every client after it.

---

## 13. Summary

A chat application is a WebSocket endpoint plus a shared connection manager. The manager adds sockets on join and removes them on leave and broadcasts each message to the right room.

- Track sockets in one shared manager and remove them on disconnect.
- Broadcast over a copy and drop sockets whose send fails.
- Scope chat to rooms and delete empty rooms.
- Use Redis pub/sub or a managed service once you run more than one process.
- The next topic is Real-Time Notifications where the server pushes events to specific users.

