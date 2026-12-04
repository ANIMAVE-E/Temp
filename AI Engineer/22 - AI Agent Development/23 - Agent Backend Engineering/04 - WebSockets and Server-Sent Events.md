# WebSockets and Server-Sent Events

*AI Engineer › AI Agent Development › Agent Backend Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-websockets-and-server-sent-events

A streamed answer travels one way from server to user. Many agent screens need more. A user may want to stop a run or approve a tool call or add an instruction while the agent is still working. There are two common ways to keep a live connection to the browser. **Server sent events** keep one HTTP response open and push named text events from the server. Browsers reconnect on their own and send the id of the last event so the server can carry on from there. **WebSockets** upgrade a connection into a two way channel where both sides send messages at any time. They suit live control of a run but need their own reconnect and heartbeat logic.

![With server sent events the server pushes to the browser in one direction. With a WebSocket the browser and server both send messages on one connection](../images/aad-websockets-and-server-sent-events/overview.png)

*One way push or messages both ways.*

This lesson compares the two and shows when each fits an agent. It also covers resuming after a drop and keeping connections healthy. A Python example then builds a small server sent events stream with resume and a WebSocket that a buyer uses to steer an auction agent.

---

## 1. Understanding Live Connections

These words describe keeping a connection open between browser and server.

- **Server sent events:** A one way stream of text events over a normal HTTP response.
- **Event id:** A number sent with each event so the client can say where it stopped.
- **Last-Event-ID:** The header a reconnecting browser sends with the last id it saw.
- **WebSocket:** A two way message channel opened by upgrading an HTTP request.
- **Handshake:** The opening exchange where the server agrees to switch to WebSocket.
- **Heartbeat:** A small regular message that proves the connection is alive.

> 💡 **Think of It Like This**
> 
> Think of the fruit market yard in Navsari during the chikoo season. The announcer on the loudspeaker reads out each lot and its bid. Traders listen but cannot talk back through the speaker. If a trader steps out he asks which lot was last and listens from there.
> 
> A trader with a mobile phone call to his agent in the yard can both hear lots and say skip the small ones or stop now.
> 
> **The loudspeaker is server sent events. Asking which lot was last is Last-Event-ID. The phone call is a WebSocket.**

---

## 2. A Real Story: The Ignored Stop

Navsari is a district town in south Gujarat. Its farms are known for chikoo and mango and its market yard is busy through the fruit season.

### 2.1 The Setup

A fruit trading firm in Navsari used an agent that followed auction lots and suggested bids to buyers on a web screen. Partner Kaushik Naik wanted buyers to follow several auctions from the office. Developer Riddhi Desai first streamed lots to the screen with server sent events.

### 2.2 What Went Wrong

Buyers wanted to say skip small lots or stop bidding while the agent was running. Riddhi added a separate request for each instruction. These often arrived after the agent had moved on so a stop came too late. When the office wifi blinked the stream restarted from the first lot and some lots were shown twice while others were missed.

One buyer said stop and the agent still suggested two more bids that were placed by mistake.

![The agent streamed auction lots. A buyer wanted to change the plan. Extra requests and dropped streams followed. Lots were missed and the stop was ignored](../images/aad-websockets-and-server-sent-events/lost.png)

*Live control needs talk in both directions.*

### 2.3 Picking the Right Channel

Riddhi used each tool for what it does well.

> 💡 **Step by Step**
> 
> - The read only lot board kept server sent events with an id on each event.
> - On reconnect the server resumed after the Last-Event-ID it was sent.
> - The bidding screen moved to a WebSocket.
> - Buyer instructions went over the same socket during the run.
> - The agent checked for new messages before each lot.
> - Both sides sent heartbeats and the client reconnected with backoff.

---

## 3. Comparing the Two

Each choice brings its own strengths.

| Point | Server Sent Events | WebSocket |
|---|---|---|
| Direction | Server to client only | Both ways |
| Protocol | Plain HTTP response | Upgrade to its own frames |
| Reconnect | Built into browsers with Last-Event-ID | You write it yourself |
| Data | Text events | Text or binary messages |
| Proxies | Work like normal HTTP but buffering must be turned off | Must allow the upgrade |
| Browser limit | About six open streams per site on HTTP/1.1 and far more on HTTP/2 | No shared limit of that kind |
| Best for | Streamed answers and status | Live control and voice |

![If only the server sends updates use server sent events. If both sides send during the run use a WebSocket](../images/aad-websockets-and-server-sent-events/choose.png)

*Pick by who needs to talk.*

> **Golden Rule**
> 
> Choose server sent events when only the server needs to push. It is simpler and gets reconnect for free.

---

## 4. Resuming After a Drop

Connections drop often on mobile and office networks. Phones switch between wifi and data and load balancers close idle connections. Plan for the reconnect from the first day.

- **Number every event:** Send an id with each server sent event.
- **Keep a short history:** Store recent events per run so they can be sent again.
- **Resume from the id:** Send only the events that came later than that id.
- **WebSocket resume:** Have the client send the last id it saw when it reconnects.
- **Set the retry time:** A `retry: 5000` line in the stream tells the browser to wait 5 seconds before it reconnects.
- **Back off:** Wait longer between reconnect tries to avoid storms.
- **Expire old history:** If the id is older than the history you kept then send a reset event so the screen reloads the full state.

---

## 5. Keeping WebSockets Healthy

A two way channel needs more care because the browser does nothing for you. Your code decides when a socket is dead and what happens to the run when it closes.

- **Heartbeats:** Send a ping every 20 to 30 seconds and close sockets that stop answering. The protocol has its own ping and pong frames for this and many proxies close idle connections after about a minute.
- **Check auth on connect:** Verify the user before accepting the upgrade. The browser WebSocket and EventSource APIs cannot set custom headers so send a session cookie or a short lived token instead of a long lived key in the URL.
- **Check the Origin header:** Browsers send it on the upgrade request. Reject origins you do not know so another site cannot open a socket with your user's cookies.
- **Limit message size:** Reject huge frames.
- **Handle messages between steps:** The agent must check its inbox often.
- **Close cleanly:** Cancel the run or keep it running by choice when the socket closes.

---

## 6. Both Channels in Python

This example uses asyncio to run two small servers. The first streams six chikoo lots as server sent events and drops the connection after lot 3. Its client reconnects with Last-Event-ID and the server resumes from lot 4. The second server speaks a minimal WebSocket with a real handshake and frames. A buyer sends skip lots under 300 kg and then stop while the agent reads lots.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The WebSocket part handles only short text frames which is enough to show the idea. In a real service you would not write frames by hand. A framework such as FastAPI has WebSocket routes and a streaming response for server sent events and the `websockets` library handles framing and ping and pong for you.

```python
import asyncio
import base64
import hashlib
import os
import struct

GUID = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11"
LOTS = [f"lot {n} chikoo {w} kg bid Rs {p}" for n, w, p in [(1, 400, 31), (2, 250, 29), (3, 600, 33), (4, 300, 30), (5, 500, 34), (6, 350, 32)]]


async def sse_server(reader, writer):
    headers = {}
    await reader.readline()
    while (line := (await reader.readline()).decode().strip()):
        k, v = line.split(": ", 1)
        headers[k.lower()] = v
    start = int(headers.get("last-event-id", "0"))
    writer.write(b"HTTP/1.1 200 OK\r\nContent-Type: text/event-stream\r\nCache-Control: no-cache\r\n\r\n")
    for i in range(start + 1, len(LOTS) + 1):
        writer.write(f"id: {i}\ndata: {LOTS[i - 1]}\n\n".encode())
        await writer.drain()
        await asyncio.sleep(0.01)
        if start == 0 and i == 3:
            break
    writer.close()


async def sse_client(port):
    last_id, seen, connects = None, [], 0
    while len(seen) < len(LOTS):
        connects += 1
        reader, writer = await asyncio.open_connection("127.0.0.1", port)
        extra = f"Last-Event-ID: {last_id}\r\n" if last_id else ""
        writer.write(f"GET /lots HTTP/1.1\r\nHost: x\r\n{extra}\r\n".encode())
        print(f"  connect {connects} sends Last-Event-ID {last_id or 'none'}")
        while (line := (await reader.readline()).decode()):
            if line.startswith("id: "):
                last_id = line[4:].strip()
            elif line.startswith("data: "):
                seen.append(line[6:].strip())
                print(f"    event {last_id}: {seen[-1]}")
        writer.close()
        if len(seen) < len(LOTS):
            print("  connection dropped so the browser reconnects")
    print(f"  got {len(seen)} of {len(LOTS)} lots with no gaps: {len(set(seen)) == len(LOTS)}")


def frame(text, mask):
    data = text.encode()
    head = bytes([0x81])
    if mask:
        key = os.urandom(4)
        body = bytes(b ^ key[i % 4] for i, b in enumerate(data))
        return head + bytes([0x80 | len(data)]) + key + body
    return head + bytes([len(data)]) + data


async def read_frame(reader):
    b1, b2 = await reader.readexactly(2)
    size = b2 & 0x7F
    if size == 126:
        size = struct.unpack(">H", await reader.readexactly(2))[0]
    key = await reader.readexactly(4) if b2 & 0x80 else None
    data = await reader.readexactly(size)
    if key:
        data = bytes(b ^ key[i % 4] for i, b in enumerate(data))
    return data.decode()


async def ws_server(reader, writer):
    headers = {}
    await reader.readline()
    while (line := (await reader.readline()).decode().strip()):
        k, v = line.split(": ", 1)
        headers[k.lower()] = v
    accept = base64.b64encode(hashlib.sha1((headers["sec-websocket-key"] + GUID).encode()).digest()).decode()
    writer.write(
        "HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n"
        f"Sec-WebSocket-Accept: {accept}\r\n\r\n".encode()
    )
    inbox = asyncio.Queue()

    async def listen():
        while True:
            try:
                await inbox.put(await read_frame(reader))
            except asyncio.IncompleteReadError:
                return

    listener = asyncio.create_task(listen())
    for lot in LOTS:
        while not inbox.empty():
            msg = await inbox.get()
            if msg == "stop":
                writer.write(frame("agent stopped before the next lot", False))
                await writer.drain()
                listener.cancel()
                writer.close()
                return
            writer.write(frame(f"noted: {msg}", False))
        writer.write(frame(f"agent read {lot}", False))
        await writer.drain()
        await asyncio.sleep(0.02)
    listener.cancel()
    writer.close()


async def ws_client(port):
    reader, writer = await asyncio.open_connection("127.0.0.1", port)
    key = base64.b64encode(os.urandom(16)).decode()
    writer.write(
        f"GET /auction HTTP/1.1\r\nHost: x\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n"
        f"Sec-WebSocket-Key: {key}\r\nSec-WebSocket-Version: 13\r\n\r\n".encode()
    )
    status = (await reader.readline()).decode().strip()
    expected = base64.b64encode(hashlib.sha1((key + GUID).encode()).digest()).decode()
    accept = ""
    while (line := (await reader.readline()).decode().strip()):
        if line.lower().startswith("sec-websocket-accept"):
            accept = line.split(": ", 1)[1]
    print(f"  handshake: {status}  accept key valid: {accept == expected}")
    count = 0
    while True:
        try:
            msg = await read_frame(reader)
        except asyncio.IncompleteReadError:
            break
        print(f"    server -> {msg}")
        count += 1
        if count == 2:
            writer.write(frame("skip lots under 300 kg", True))
            print("    client -> skip lots under 300 kg")
        if count == 4:
            writer.write(frame("stop", True))
            print("    client -> stop")
        await writer.drain()
    writer.close()


async def main():
    sse = await asyncio.start_server(sse_server, "127.0.0.1", 0)
    ws = await asyncio.start_server(ws_server, "127.0.0.1", 0)
    print("Server sent events: one way with resume")
    await sse_client(sse.sockets[0].getsockname()[1])
    print()
    print("WebSocket: both ways on one connection")
    await ws_client(ws.sockets[0].getsockname()[1])
    sse.close()
    ws.close()


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as live_channels.py and run `python live_channels.py`.

```text
Server sent events: one way with resume
  connect 1 sends Last-Event-ID none
    event 1: lot 1 chikoo 400 kg bid Rs 31
    event 2: lot 2 chikoo 250 kg bid Rs 29
    event 3: lot 3 chikoo 600 kg bid Rs 33
  connection dropped so the browser reconnects
  connect 2 sends Last-Event-ID 3
    event 4: lot 4 chikoo 300 kg bid Rs 30
    event 5: lot 5 chikoo 500 kg bid Rs 34
    event 6: lot 6 chikoo 350 kg bid Rs 32
  got 6 of 6 lots with no gaps: True

WebSocket: both ways on one connection
  handshake: HTTP/1.1 101 Switching Protocols  accept key valid: True
    server -> agent read lot 1 chikoo 400 kg bid Rs 31
    server -> agent read lot 2 chikoo 250 kg bid Rs 29
    client -> skip lots under 300 kg
    server -> noted: skip lots under 300 kg
    server -> agent read lot 3 chikoo 600 kg bid Rs 33
    client -> stop
    server -> agent stopped before the next lot
```

### 6.3 How the Code Works

1. **sse_server.** Sends events with ids and starts after Last-Event-ID when it is given.
2. **sse_client.** Reads events and reconnects with the last id after a drop.
3. **frame and read_frame.** Build and read WebSocket text frames with masking from the client.
4. **ws_server.** Accepts the upgrade and reads buyer messages before each lot.
5. **ws_client.** Checks the accept key and sends an instruction and then stop.

Look at the first part. The stream dropped after lot 3 and the second connection sent Last-Event-ID 3. Lots 4 to 6 followed with no gaps or repeats. In the second part the handshake returned 101 with a valid accept key. The agent noted the skip instruction during the run. After the stop it ended before the next lot.

### 6.4 Try These Changes Yourself

1. Drop the stream after lot 5 and check the resume.
2. Add a ping message from the server every two lots.
3. Make the agent actually skip lots under 300 kg after the instruction.

---

## 7. Common Mistakes

These mistakes make live agent screens unreliable.

### 7.1 Mistakes Teams Make

- Using WebSockets when a one way stream is enough.
- Events with no ids so reconnects start from the beginning.
- Sending control messages on separate requests that race the run.
- No heartbeat so dead sockets stay open.
- Reconnecting in a tight loop.
- Skipping auth checks on the upgrade request.
- Leaving proxy buffering on so a server sent events stream arrives all at once at the end. With nginx send the header `X-Accel-Buffering: no` or turn buffering off for that route.

> **Golden Rule**
> 
> Put an id on every streamed event. Without ids a reconnect either repeats work or loses it.

---

## 8. Interview Questions

These questions check whether you can choose between the two.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is the main difference? | Server sent events go one way and WebSockets go both ways. |
| How do server sent events resume? | The browser sends Last-Event-ID on reconnect. |
| When is a WebSocket the better fit? | When the user steers the run while it works. |
| What does the handshake return? | 101 Switching Protocols with an accept key. |
| Why send heartbeats? | To find and close dead connections. |
| What must an agent do to obey a stop? | Check its inbox between steps. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Server sent events push one way.
- WebSockets carry messages both ways.
- Give every event an id.
- Resume from the last id the client saw.
- Heartbeat and check auth on sockets.

### 9.2 What Comes Next

Every connection must know who sits on the other end. The next lesson **Authentication and Authorization** covers checking callers and the actions each one may take.

