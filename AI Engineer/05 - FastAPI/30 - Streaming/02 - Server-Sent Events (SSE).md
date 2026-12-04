# Server-Sent Events (SSE)

*AI Engineer › FastAPI › Streaming* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/server-sent-events-sse-2

The WebSockets module covered two-way real-time traffic. Server-Sent Events or SSE cover a narrower and simpler case. The server pushes updates to the client and the client never needs to send anything back on that connection.

SSE is the `text/event-stream` format mentioned in the previous topic. It is plain HTTP with a small text format on top and browsers understand it natively through the `EventSource` API. It is also how most LLM APIs stream tokens so you will see it everywhere in AI engineering.

![A data message sent as text/event-stream the browser EventSource parsing it natively](../images/server-sent-events-sse-2/1786060667837-199789783.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team in Chennai built a report export that took about a minute. Users kept refreshing the page because they could not tell whether anything was happening. The feature only needed the server to report progress so the team chose SSE over a WebSocket. There was no connection manager to build. The browser reconnected by itself after a network blip. A progress bar now moved from 0 to 100 and showed a download link at the end.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Many live features only flow one way. Progress bars and live scores and AI answers are all pushed by the server. A WebSocket can do this but brings extra work such as manual reconnects and a separate protocol that some proxies treat differently. Polling wastes requests and adds delay.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> SSE gives a standard way to push a stream of named events over a normal HTTP response. Browsers reconnect automatically and can resume from the last event id. Because it is plain HTTP it passes through most proxies and works with normal cookies and auth.

---

## 2. Core Concepts

### 2.1 The SSE message format

An SSE stream is text. Each event is a few lines followed by one blank line. The `data:` line holds the payload. An optional `event:` line names the event type. An optional `id:` line gives the event an id. An optional `retry:` line tells the browser how many milliseconds to wait before reconnecting. A line that starts with a colon is a comment and is ignored. Servers send comments as keep-alive pings. The blank line is what ends an event so forgetting it means the client never sees the message.

### 2.2 Native browser support through EventSource

In the browser `new EventSource(url)` opens the stream. Events without a name fire `onmessage`. Named events are handled with `addEventListener(name, ...)`. EventSource has two limits worth knowing. It only sends GET requests and it cannot set custom headers such as an Authorization header. Cookies do work. For POST requests or bearer tokens clients read the stream with `fetch` instead and parse the lines themselves. This is how chat UIs consume LLM streams.

### 2.3 Automatic reconnection

If the connection drops EventSource waits and reconnects on its own. On reconnect it sends a `Last-Event-ID` header with the last id it saw so the server can resume from there. There is a catch. A normal end of the response also counts as a drop. If your job stream simply ends the browser reconnects and the job may start again. Send a final `done` event and call `source.close()` in the client when it arrives.

### 2.4 SSE versus WebSockets

Use SSE when only the server sends data. Use a WebSocket when the client also sends a steady flow such as chat messages or audio. One more practical point is connection limits. Over HTTP/1.1 browsers allow about six open connections per domain and each SSE stream uses one. Over HTTP/2 many streams share one connection so the limit stops mattering.

| Need | Fitting technology | Why |
|---|---|---|
| Server pushes progress or live updates | Server-Sent Events | Plain HTTP with auto reconnect |
| LLM tokens to a chat UI | Server-Sent Events over fetch | Supports POST and headers |
| Client and server both send often | WebSocket | Full two-way channel |
| Rare updates where delay is fine | Polling | Simplest to build |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using Server-Sent Events**
> 
> - Confirm the feature only needs server to client updates.
> - Write an async generator that yields one event at a time.
> - Return it with `media_type="text/event-stream"` or use FastAPI's `EventSourceResponse`.
> - The client opens it with EventSource or fetch and handles each event.
> - The server sends a final done event and the client closes the stream.

![A WebSocket being two-way with the client able to send too Server-Sent Events being one-way server to client only](../images/server-sent-events-sse-2/1786060669720-968386104.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Each SSE message is a data field plus optional event and id fields and then a blank line. In a deployment the stream is a long HTTP response so the same rules as streaming apply. Proxies must not buffer it. Idle timeouts must be longer than the gap between events or you send comment pings to keep it alive. When several servers run behind a load balancer the event source usually lives in Redis or a queue and each server forwards events to its own open streams.

![An SSE message with data an optional event type and a blank line ending the message](../images/server-sent-events-sse-2/1786060671469-21281929.png)

---

## 5. Examples

### 5.1 A simple example

You can write SSE by hand with StreamingResponse. A tiny helper formats each event. Note the final done event that tells the client to stop.

```python
import asyncio
import json
from fastapi import FastAPI
from fastapi.responses import StreamingResponse
from fastapi.testclient import TestClient

app = FastAPI()

def sse(data: dict, event: str | None = None) -> str:
    message = ""
    if event:
        message += f"event: {event}\n"
    message += f"data: {json.dumps(data)}\n\n"
    return message

async def progress_stream():
    for percent in range(0, 101, 25):
        yield sse({"percent": percent}, event="progress")
        await asyncio.sleep(0.1)
    yield sse({"url": "/files/report.csv"}, event="done")

@app.get("/export/progress")
async def export_progress():
    return StreamingResponse(
        progress_stream(),
        media_type="text/event-stream",
        headers={"Cache-Control": "no-cache", "X-Accel-Buffering": "no"},
    )

client = TestClient(app)
with client.stream("GET", "/export/progress") as response:
    print(response.headers["content-type"])
    print(response.read().decode())
```

Expected output:

```text
text/event-stream; charset=utf-8
event: progress
data: {"percent": 0}

event: progress
data: {"percent": 25}

event: progress
data: {"percent": 50}

event: progress
data: {"percent": 75}

event: progress
data: {"percent": 100}

event: done
data: {"url": "/files/report.csv"}
```

The browser side listens for both event names and closes the stream when the job is done.

```javascript
const source = new EventSource("/export/progress");
source.addEventListener("progress", (e) => {
  console.log(JSON.parse(e.data).percent + "%");
});
source.addEventListener("done", (e) => {
  console.log("Download", JSON.parse(e.data).url);
  source.close();
});
```

### 5.2 A slightly bigger example

Recent FastAPI releases ship SSE support in `fastapi.sse`. You set `response_class=EventSourceResponse` and yield `ServerSentEvent` objects. FastAPI encodes data as JSON and sets `Cache-Control: no-cache` and `X-Accel-Buffering: no` for you. It also sends a keep-alive ping comment if the generator is quiet for 15 seconds. On older FastAPI versions the `sse-starlette` package offers a similar `EventSourceResponse`.

```python
import asyncio
from collections.abc import AsyncIterable
from fastapi import FastAPI
from fastapi.sse import EventSourceResponse, ServerSentEvent
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/jobs/{job_id}/events", response_class=EventSourceResponse)
async def job_events(job_id: str) -> AsyncIterable[ServerSentEvent]:
    steps = ["queued", "chunking", "embedding", "indexing"]
    for number, step in enumerate(steps, start=1):
        await asyncio.sleep(0.1)
        yield ServerSentEvent(data={"job": job_id, "step": step}, event="status", id=str(number))
    yield ServerSentEvent(data={"job": job_id, "ok": True}, event="done", id=str(len(steps) + 1))

client = TestClient(app)
with client.stream("GET", "/jobs/42/events") as response:
    print(response.headers["content-type"], response.headers["cache-control"])
    print(response.read().decode())
```

Expected output:

```text
text/event-stream; charset=utf-8 no-cache
event: status
data: {"job": "42", "step": "queued"}
id: 1

event: status
data: {"job": "42", "step": "chunking"}
id: 2

event: status
data: {"job": "42", "step": "embedding"}
id: 3

event: status
data: {"job": "42", "step": "indexing"}
id: 4

event: done
data: {"job": "42", "ok": true}
id: 5
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> The OpenAI and Anthropic APIs stream model output as Server-Sent Events when you set `stream` to true. Their requests are POST with an API key header so their SDKs read the stream with an HTTP client rather than EventSource. A FastAPI backend that sits between a chat UI and the model usually does the same. It reads events from the model and re-emits its own events to the browser.

---

## 6. Code Implementation

This live price feed uses ids so a client can resume. The first event is a comment plus a `retry` hint. If the client reconnects with `Last-Event-ID: 2` the server skips everything up to id 2. The loop also stops when the client disconnects. The prices are sample numbers.

```python
import asyncio
from collections.abc import AsyncIterable
from typing import Annotated
from fastapi import FastAPI, Header, Request
from fastapi.sse import EventSourceResponse, ServerSentEvent
from fastapi.testclient import TestClient

app = FastAPI()

PRICES = [("TCS", 4012.5), ("INFY", 1630.0), ("TCS", 4015.0), ("HDFCBANK", 1702.3), ("INFY", 1628.4)]

@app.get("/prices/stream", response_class=EventSourceResponse)
async def price_stream(
    request: Request,
    last_event_id: Annotated[str | None, Header()] = None,
) -> AsyncIterable[ServerSentEvent]:
    start = int(last_event_id) + 1 if last_event_id and last_event_id.isdigit() else 0
    yield ServerSentEvent(comment="connected", retry=3000)
    for index in range(start, len(PRICES)):
        if await request.is_disconnected():
            break
        symbol, price = PRICES[index]
        await asyncio.sleep(0.05)
        yield ServerSentEvent(data={"symbol": symbol, "price": price}, event="price", id=str(index))

client = TestClient(app)
with client.stream("GET", "/prices/stream") as response:
    print(response.read().decode().count("event: price"), "price events on a fresh connect")

with client.stream("GET", "/prices/stream", headers={"Last-Event-ID": "2"}) as response:
    print(response.read().decode())
```

Expected output:

```text
: connected
retry: 3000

event: price
data: {"symbol": "HDFCBANK", "price": 1702.3}
id: 3

event: price
data: {"symbol": "INFY", "price": 1628.4}
id: 4
```

The first line of real output is `5 price events on a fresh connect` which shows a new client gets the whole feed.

---

## 7. Libraries & Ecosystem

- `fastapi.sse` provides `EventSourceResponse` and `ServerSentEvent` in recent FastAPI versions.
- `sse-starlette` is a popular third-party package with its own `EventSourceResponse` for older setups.
- The browser `EventSource` API handles GET streams with automatic reconnection.
- `httpx-sse` parses SSE streams in Python clients and tests.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Simpler than a WebSocket for one-way updates. It is just an HTTP response.
- Browsers reconnect automatically and can resume using `Last-Event-ID`.
- Named events and ids give structure without inventing your own protocol.

### 8.2 Limitations

- One way only. The client must use normal HTTP requests to send anything.
- EventSource only supports GET and cannot set custom headers so token auth needs cookies or a fetch based client.
- Data is text. Binary needs encoding such as base64. Over HTTP/1.1 each stream uses one of about six connections the browser allows per domain.

### 8.3 Alternatives to consider

If the client must also send a steady stream such as chat messages or microphone audio use a WebSocket from Module 29. If the client only needs raw text and will never reconnect then a plain StreamingResponse with `text/plain` from the previous topic is enough.

---

## 9. Best Practices

- End every event with a blank line and keep `event` and `id` on single lines.
- Send a final done event and close the EventSource in the client so it does not reconnect and restart the job.
- Give events ids and support `Last-Event-ID` when missing an event matters.
- Send a comment ping every 15 to 30 seconds so proxies do not close idle streams.
- Stop the generator when `request.is_disconnected()` is true.

---

## 10. Real Company Usage

The OpenAI and Anthropic APIs document Server-Sent Events as the format for streamed responses.

The Model Context Protocol Streamable HTTP transport can return SSE streams from a POST request which is one reason FastAPI's SSE support works with any HTTP method.

Wikimedia publishes a public EventStreams service that sends live edits to Wikipedia as Server-Sent Events.

---

## 11. Hands-on Project

Build a POST chat endpoint that streams tokens as SSE and a small Python client that parses the events. This is the same shape as a real LLM proxy. The fake model stands in for an API call.

```python
import asyncio
import json
from collections.abc import AsyncIterable
from fastapi import FastAPI
from fastapi.sse import EventSourceResponse, ServerSentEvent
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Question(BaseModel):
    question: str

async def fake_llm(question: str):
    for token in ["SSE", " sends", " one", " event", " per", " token."]:
        await asyncio.sleep(0.05)
        yield token

@app.post("/chat/stream", response_class=EventSourceResponse)
async def chat_stream(body: Question) -> AsyncIterable[ServerSentEvent]:
    count = 0
    async for token in fake_llm(body.question):
        count += 1
        yield ServerSentEvent(data={"delta": token}, event="token")
    yield ServerSentEvent(data={"tokens": count}, event="done")

def parse_sse(lines):
    event, data = "message", None
    for line in lines:
        if line.startswith("event: "):
            event = line[7:]
        elif line.startswith("data: "):
            data = json.loads(line[6:])
        elif line == "" and data is not None:
            yield event, data
            event, data = "message", None

client = TestClient(app)
answer = ""
with client.stream("POST", "/chat/stream", json={"question": "What is SSE?"}) as response:
    for event, data in parse_sse(response.iter_lines()):
        if event == "token":
            answer += data["delta"]
        elif event == "done":
            print("done:", data)
print(answer)
```

Expected output:

```text
done: {'tokens': 6}
SSE sends one event per token.
```

Next steps. Replace `fake_llm` with the OpenAI streaming call from the previous topic. Add an `error` event inside a try block. Then build a small HTML page that reads the stream with `fetch` and appends each delta to the page.

---

## 12. Production Tips & Debugging

- If the client receives nothing check that each event ends with a blank line and that the content type is `text/event-stream`.
- If events arrive in bursts behind Nginx set `X-Accel-Buffering: no` or turn off `proxy_buffering` for that route.
- If a finished job starts again in the browser the stream ended without the client calling `close()` so EventSource reconnected.
- Use `curl -N` to watch the raw stream and see exactly what the server sends.

> **Common mistake**
> 
> Ending a progress stream without a done event. EventSource treats the closed response as a dropped connection and reconnects after a few seconds. The progress bar then jumps back to zero.

---

## 13. Summary

Server-Sent Events push a stream of text events over one HTTP response. Browsers read them with EventSource and reconnect on their own.

- Each event has data and optional event and id and retry fields and ends with a blank line.
- Use `fastapi.sse.EventSourceResponse` or a StreamingResponse with `text/event-stream`.
- Send a done event and close the client to stop auto reconnect.
- LLM APIs stream with SSE over POST so clients parse it with fetch or httpx.
- This completes Module 30. Module 31 covers API Documentation and starts with Swagger UI.

