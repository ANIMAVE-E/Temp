# Real-Time Notifications

*AI Engineer › FastAPI › WebSockets* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/real-time-notifications

The previous topic broadcast each message to everyone in a room. Notifications are different. They target one user. When Asha's order ships only Asha should hear about it.

That needs a different data structure. Instead of a list of sockets per room you keep a map from each user id to that user's open sockets. This lesson builds that map and then makes it safe. The user id comes from a token and not from the URL. One user can have many devices. A user who is offline still gets the notification later.

![A server-side event happening the user connection looked up a notification pushed instantly](../images/real-time-notifications/1786060518827-959994675.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A food delivery startup wanted the customer screen to update the moment a rider picked up the order. Broadcasting every order event to every connected customer would have leaked other people's orders and wasted bandwidth. They mapped each logged in customer to their open sockets. When the rider app called the pickup endpoint the server looked up that one customer and pushed the update to their phone and laptop together.

### 1.2 The business problem

> 💡 **The business problem**
> 
> An event such as order shipped or payment failed matters to one person. Sending it to everyone is wrong and can leak private data. Sending it only to a live socket is also not enough because the user may be offline at that moment and would miss it.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A user to connection map gives the server a direct lookup to reach exactly the right person. Pair it with a stored inbox and the notification is never lost. It is shown live if the user is online and delivered on the next connect if not. AI apps use the same pattern to tell a user that a long running job such as a document index or fine-tuning run has finished.

---

## 2. Core Concepts

### 2.1 A user-to-connection mapping

The manager keeps a dict whose key is the user id. A lookup by key is constant time so the server does not loop over every connection to find one user. The user id must come from something the server trusts such as a verified token or session cookie. If you take it from the URL path then anyone can open `/notifications/u1` and read another user's alerts.

### 2.2 Triggering a notification from elsewhere

A notification is usually triggered by an ordinary HTTP endpoint or a background job and not by the socket itself. The ship order endpoint calls `manager.notify_user` and the manager finds the right sockets. The WebSocket handler just keeps the connection open and listens for small client actions such as mark as read.

### 2.3 Handling an offline user

If the user has no open socket the live push cannot happen. The safe design is to save every notification first in an inbox table and then push it if the user is online. When the user connects again the server sends any unread items. A push notification or email can also be sent for important events.

### 2.4 Multiple connections per user

People keep the app open on a phone and a laptop at the same time. If the map stores one socket per user then the second device overwrites the first and only one device gets alerts. Store a set of sockets per user and remove only the socket that disconnected. Delete the key when the set becomes empty.

| Pattern | Data structure | Who receives it |
|---|---|---|
| Broadcast (chat) | Room name to a set of sockets | Everyone in the room |
| Targeted notification | User id to a set of sockets | Every device of one user |
| Offline delivery | Stored inbox per user | The user on next connect |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow sending a targeted notification**
> 
> - The client connects with a token. The server verifies it and gets the user id.
> - The socket is added to that user's set and any unread inbox items are sent.
> - Some other part of the app such as an order endpoint calls `notify_user`.
> - The manager saves the item to the inbox and then pushes it to every open socket of that user.
> - On disconnect only that one socket is removed.

![A chat broadcast reaching everyone in the room a notification reaching one specific targeted user](../images/real-time-notifications/1786060520938-73697450.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The user id to socket map gives a direct lookup rather than a scan over every connection. In a real deployment the event often happens on a different process from the one holding the socket. A payment webhook may land on server 2 while the user is connected to server 1. Teams solve this with Redis pub/sub on a per user channel or with a queue that every WebSocket server consumes. The inbox lives in the main database so it survives restarts.

![A user_id to WebSocket map enabling a direct lookup not a loop](../images/real-time-notifications/1786060522503-124429580.png)

---

## 5. Examples

### 5.1 A simple example

This first version maps one user id to one socket. It shows the basic idea of a lookup and a boolean result that tells the caller whether the user was online.

```python
from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from fastapi.testclient import TestClient

app = FastAPI()

class NotificationManager:
    def __init__(self):
        self.user_connections: dict[str, WebSocket] = {}

    async def connect(self, user_id: str, websocket: WebSocket):
        await websocket.accept()
        self.user_connections[user_id] = websocket

    def disconnect(self, user_id: str):
        self.user_connections.pop(user_id, None)

    async def notify_user(self, user_id: str, message: str) -> bool:
        connection = self.user_connections.get(user_id)
        if connection is None:
            return False
        await connection.send_text(message)
        return True

manager = NotificationManager()

@app.websocket("/notifications/{user_id}")
async def notifications_endpoint(websocket: WebSocket, user_id: str):
    await manager.connect(user_id, websocket)
    try:
        while True:
            await websocket.receive_text()
    except WebSocketDisconnect:
        manager.disconnect(user_id)

@app.post("/orders/{order_id}/ship")
async def ship_order(order_id: int, user_id: str):
    delivered = await manager.notify_user(user_id, f"Order {order_id} has shipped")
    return {"order_id": order_id, "notified": delivered}

client = TestClient(app)
with client.websocket_connect("/notifications/u1") as ws:
    print(client.post("/orders/501/ship", params={"user_id": "u1"}).json())
    print(ws.receive_text())
print(client.post("/orders/502/ship", params={"user_id": "u2"}).json())
```

Expected output:

```text
{'order_id': 501, 'notified': True}
Order 501 has shipped
{'order_id': 502, 'notified': False}
```

This version has two problems you will fix next. A second device replaces the first. The user id in the path is not verified.

### 5.2 A slightly bigger example

Here each user maps to a set of sockets. A failed send removes only that socket. The endpoint returns how many devices were reached.

```python
from collections import defaultdict
from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from fastapi.testclient import TestClient

app = FastAPI()

class NotificationManager:
    def __init__(self):
        self.user_connections: dict[str, set[WebSocket]] = defaultdict(set)

    async def connect(self, user_id: str, websocket: WebSocket):
        await websocket.accept()
        self.user_connections[user_id].add(websocket)

    def disconnect(self, user_id: str, websocket: WebSocket):
        self.user_connections[user_id].discard(websocket)
        if not self.user_connections[user_id]:
            del self.user_connections[user_id]

    async def notify_user(self, user_id: str, payload: dict) -> int:
        sent = 0
        for connection in list(self.user_connections.get(user_id, ())):
            try:
                await connection.send_json(payload)
                sent += 1
            except Exception:
                self.disconnect(user_id, connection)
        return sent

manager = NotificationManager()

@app.websocket("/notifications/{user_id}")
async def notifications_endpoint(websocket: WebSocket, user_id: str):
    await manager.connect(user_id, websocket)
    try:
        while True:
            await websocket.receive_text()
    except WebSocketDisconnect:
        manager.disconnect(user_id, websocket)

@app.post("/orders/{order_id}/ship")
async def ship_order(order_id: int, user_id: str):
    devices = await manager.notify_user(user_id, {"type": "order_shipped", "order_id": order_id})
    return {"order_id": order_id, "devices_notified": devices}

client = TestClient(app)
with client.websocket_connect("/notifications/u1") as phone:
    with client.websocket_connect("/notifications/u1") as laptop:
        print(client.post("/orders/501/ship", params={"user_id": "u1"}).json())
        print("phone:", phone.receive_json())
        print("laptop:", laptop.receive_json())
    print(client.post("/orders/502/ship", params={"user_id": "u1"}).json())
    print("phone:", phone.receive_json())
```

Expected output. After the laptop disconnects only the phone is notified.

```text
{'order_id': 501, 'devices_notified': 2}
phone: {'type': 'order_shipped', 'order_id': 501}
laptop: {'type': 'order_shipped', 'order_id': 501}
{'order_id': 502, 'devices_notified': 1}
phone: {'type': 'order_shipped', 'order_id': 502}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A logistics platform saves each delivery update to a notifications table and then publishes it on a per customer channel. Whichever WebSocket server holds that customer's socket forwards it at once. If no socket is open a mobile push is sent through Firebase Cloud Messaging or Apple Push Notification service. When the app opens it fetches unread items so the timeline is always complete.

---

## 6. Code Implementation

This is the full pattern. The user id comes from a token. A small dict stands in for your real auth check. Every notification goes into an inbox first. On connect the server replays unread items. The client can mark an item as read over the same socket. A plain HTTP route also lists unread items for clients that are not connected.

```python
import itertools
from collections import defaultdict
from fastapi import Depends, FastAPI, HTTPException, WebSocket, WebSocketDisconnect, status
from fastapi.testclient import TestClient

app = FastAPI()

TOKENS = {"tok-asha": "u1", "tok-ravi": "u2"}
INBOX: dict[str, list[dict]] = defaultdict(list)
next_id = itertools.count(1)

def user_from_token(token: str | None) -> str | None:
    return TOKENS.get(token or "")

def current_user(token: str) -> str:
    user_id = user_from_token(token)
    if user_id is None:
        raise HTTPException(status_code=401, detail="Invalid token")
    return user_id

class NotificationManager:
    def __init__(self):
        self.user_connections: dict[str, set[WebSocket]] = defaultdict(set)

    async def connect(self, user_id: str, websocket: WebSocket):
        await websocket.accept()
        self.user_connections[user_id].add(websocket)
        unread = [n for n in INBOX[user_id] if not n["read"]]
        for item in unread:
            await websocket.send_json(item)

    def disconnect(self, user_id: str, websocket: WebSocket):
        self.user_connections[user_id].discard(websocket)
        if not self.user_connections[user_id]:
            del self.user_connections[user_id]

    async def notify_user(self, user_id: str, text: str) -> dict:
        item = {"id": next(next_id), "text": text, "read": False}
        INBOX[user_id].append(item)
        for connection in list(self.user_connections.get(user_id, ())):
            try:
                await connection.send_json(item)
            except Exception:
                self.disconnect(user_id, connection)
        return item

manager = NotificationManager()

@app.websocket("/ws/notifications")
async def notifications(websocket: WebSocket, token: str | None = None):
    user_id = user_from_token(token)
    if user_id is None:
        await websocket.close(code=status.WS_1008_POLICY_VIOLATION)
        return
    await manager.connect(user_id, websocket)
    try:
        while True:
            message = await websocket.receive_json()
            if message.get("action") == "mark_read":
                for item in INBOX[user_id]:
                    if item["id"] == message.get("id"):
                        item["read"] = True
    except WebSocketDisconnect:
        manager.disconnect(user_id, websocket)

@app.post("/orders/{order_id}/ship")
async def ship_order(order_id: int, customer_id: str):
    item = await manager.notify_user(customer_id, f"Order {order_id} has shipped")
    return {"order_id": order_id, "notification_id": item["id"]}

@app.get("/notifications/unread")
def unread(user_id: str = Depends(current_user)):
    return [n for n in INBOX[user_id] if not n["read"]]

client = TestClient(app)
print(client.post("/orders/701/ship", params={"customer_id": "u1"}).json())
with client.websocket_connect("/ws/notifications?token=tok-asha") as ws:
    missed = ws.receive_json()
    print("on connect:", missed)
    client.post("/orders/702/ship", params={"customer_id": "u1"})
    live = ws.receive_json()
    print("live:", live)
    ws.send_json({"action": "mark_read", "id": missed["id"]})
    ws.send_json({"action": "ping"})
print("unread:", client.get("/notifications/unread", params={"token": "tok-asha"}).json())
print("ravi unread:", client.get("/notifications/unread", params={"token": "tok-ravi"}).json())
try:
    with client.websocket_connect("/ws/notifications?token=bad") as ws:
        ws.receive_json()
except WebSocketDisconnect as exc:
    print("bad token closed with", exc.code)
```

Expected output. The first notification was sent while Asha was offline and arrives as soon as she connects.

```text
{'order_id': 701, 'notification_id': 1}
on connect: {'id': 1, 'text': 'Order 701 has shipped', 'read': False}
live: {'id': 2, 'text': 'Order 702 has shipped', 'read': False}
unread: [{'id': 2, 'text': 'Order 702 has shipped', 'read': False}]
ravi unread: []
bad token closed with 1008
```

---

## 7. Libraries & Ecosystem

- FastAPI WebSockets from the earlier topics carry the live push.
- Redis pub/sub or Redis Streams route an event to whichever server holds the user's socket.
- Firebase Cloud Messaging and Apple Push Notification service deliver alerts to mobile devices when no socket is open.
- A normal database table stores the inbox with user id and text and read flag and created time.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Only the right user receives the event so no data leaks to others.
- A dict lookup by user id is fast even with many connected users.
- With an inbox the same code serves online users live and offline users later.

### 8.2 Limitations

- The in-memory map only knows sockets on its own process. More servers need Redis or a queue.
- A send can succeed into the network buffer just before the socket dies. Only a read receipt or a later fetch confirms that the user saw it.
- Very chatty notifications can annoy users. Group them or let users choose what they get.

### 8.3 Alternatives to consider

If the client never needs to send anything back then Server-Sent Events are simpler and you will build them in the next module. For mobile apps that are often closed platform push services are the main channel and the socket only adds instant updates while the app is open. Some teams skip sockets entirely and have the client fetch the unread list every 30 seconds when instant delivery is not needed.

---

## 9. Best Practices

- Derive the user id from a verified token or cookie. Never trust a user id in the URL.
- Store the notification first and push second so nothing is lost when the user is offline.
- Keep a set of sockets per user and remove only the one that closed.
- Send a small JSON payload with a type and id so the client can render and mark it read.
- Return a 401 or close with 1008 when authentication fails.

---

## 10. Real Company Usage

GitHub keeps a stored notifications inbox per user and its REST API exposes it so clients can fetch unread items at any time.

Firebase Cloud Messaging and Apple Push Notification service are the standard way Android and iOS apps receive alerts when they are not running.

Slack combines live updates over WebSockets with mobile push when the user is away from the desktop app.

---

## 11. Hands-on Project

Build an AI job notifier on top of the section 6 code. A `POST /jobs` endpoint should start a fake background job with `asyncio.sleep(2)` and return a job id at once. When the job finishes it should call `notify_user` with a message such as `Your document index is ready`.

1. Start the job with FastAPI `BackgroundTasks` so the HTTP response returns before the job ends.
2. Connect a TestClient socket and confirm the finished message arrives after about two seconds.
3. Disconnect first then finish a job and confirm the message is replayed on the next connect.
4. Add a `mark_all_read` action and check that the unread route returns an empty list afterwards.

---

## 12. Production Tips & Debugging

- If one device stops getting alerts check whether a newer connection overwrote it in a single socket map.
- If users see someone else's alerts check where the user id comes from. It must be the verified token.
- If alerts work on one server but not another the event and the socket are on different processes. Add pub/sub.
- Log notification id and user id and number of devices reached for every push so missing alerts can be traced.

> **Common mistake**
> 
> Pushing only to a live socket with no stored inbox. Any user who was offline at that moment silently misses the notification forever.

---

## 13. Summary

A targeted notification uses a map from a verified user id to that user's open sockets. The server saves the notification first and then pushes it to every device that is online.

- Take the user id from a token and never from the path.
- Store a set of sockets per user so every device is notified.
- Keep an inbox so offline users get unread items on the next connect.
- Use pub/sub or a queue once events and sockets live on different servers.
- This completes Module 29. The next module is Streaming and starts with StreamingResponse.

