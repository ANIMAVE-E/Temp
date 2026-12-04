# Streaming Responses

*AI Engineer › AI Agent Development › Agent Backend Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-streaming-responses

A model writes its answer a few words at a time. A long answer with tool calls can take twenty or thirty seconds. If the server waits for the whole answer before sending anything the user stares at a blank screen. Many give up or tap again and start a second run. Mobile networks and gateways often close a request when no bytes arrive for a few seconds. **Streaming responses** means sending the answer in pieces as the model writes it. The first words reach the user in about a second. Status events show that work is happening during tool calls. A final event tells the client the answer is complete. The total time does not change but the wait feels far shorter.

![The user asks a question. The server sends a status event. Words are sent as the model writes them. A done event closes the stream. The user reads from the first second](../images/aad-streaming-responses/overview.png)

*Same total time with a much shorter wait.*

This lesson covers how streaming works over HTTP and which events to send. It also covers the traps that quietly stop streams. A Python example then sends a dairy advice answer both whole and streamed through a gateway that closes idle requests.

---

## 1. Understanding Streaming

These words describe sending an answer while it is still being written.

- **Streaming:** Sending a reply in pieces before it is complete.
- **Time to first token:** How long until the first words reach the user.
- **Chunked transfer:** An HTTP/1.1 way to send a body in pieces without knowing its full length. HTTP/2 and HTTP/3 send bodies as frames so they stream without it.
- **Server sent events:** A simple text format for a stream of named events over HTTP.
- **Idle timeout:** A gateway rule that closes a request when no bytes arrive for some seconds.
- **Buffering:** Holding data back until there is a lot of it which can stop a stream.

> 💡 **Think of It Like This**
> 
> Think of a vet at the dairy society office in Modasa answering farmers on the phone. One vet goes silent for half a minute while he writes the full advice and then reads it out. Many callers think the line dropped and hang up.
> 
> Another vet says let me check and then gives the advice line by line as he thinks. Callers stay on the line and start acting on the first tip.
> 
> **Let me check is a status event. Speaking line by line is streaming. Hanging up after silence is the idle timeout.**

---

## 2. A Real Story: The Blank Screen

Modasa is the headquarters of Aravalli district in north east Gujarat. Dairy farming is a main source of income in its villages.

### 2.1 The Setup

A milk cooperative near Modasa ran an advice agent in its member app. Farmers asked about feed and cattle health and got detailed answers. Chairman Ramesh Chaudhary wanted the app to replace long queues at the society office. Developer Dhara Prajapati returned each answer only when it was complete.

### 2.2 What Went Wrong

Good answers took around thirty seconds because the agent checked records and wrote several steps. The screen stayed blank the whole time. Farmers tapped send again and started extra runs that cost money. On mobile data the gateway closed any request that sent nothing for ten seconds.

Most long answers never arrived at all and app ratings fell to two stars.

![The answer took 29 seconds. The screen stayed blank. The gateway cut the request at 10 seconds. Farmers tapped again and gave up](../images/aad-streaming-responses/wait.png)

*Silence looks like failure.*

### 2.3 Streaming the Answer

Dhara changed the endpoint to stream.

> 💡 **Step by Step**
> 
> - The reply used server sent events over a chunked response.
> - A status event went out at once saying the agent was thinking.
> - Each new piece of text went out as soon as the model wrote it.
> - A done event marked the end so the app could stop the spinner.
> - Proxy buffering was turned off for the stream path.
> - The send button was disabled while a stream was open.

---

## 3. Events Worth Sending

A stream carries more than words.

![The client screen receives status events like thinking and message events with the next words and error events and a done event at the end](../images/aad-streaming-responses/events.png)

*Name each kind of event.*

| Event | Example Data | Client Action |
|---|---|---|
| status | checking milk records | Show a small line under the input |
| message | next few words | Add the words to the answer |
| tool | calling weather service | Show which step is running |
| error | records service down | Show the problem and stop |
| done | run id and token count | Stop the spinner and enable send |

> **Golden Rule**
> 
> Always send a final done or error event. Without it the client cannot tell a finished answer from a broken connection.

---

## 4. Traps That Stop Streams

Streams often work locally and fail behind real infrastructure.

- **Proxy buffering:** Some proxies hold the whole body before passing it on. Turn buffering off for stream paths. In nginx use proxy_buffering off or send the X-Accel-Buffering: no header.
- **Compression:** Gzip can hold bytes back until a block fills.
- **Content-Length:** A fixed length header means the body is not a stream.
- **Long silent tool calls:** Send status events or small keep alive comments.
- **Client gone:** End the model call when the user closes the screen to save tokens.
- **Raw new lines in data:** A blank line ends an SSE event. Model text often holds new lines so JSON encode each data value before sending it.

---

## 5. What Not to Stream

Some output should wait until it is complete.

- **Tool call arguments:** Half written JSON cannot be acted on.
- **Structured results:** Send fields once every value is known.
- **Unchecked text:** If a guardrail must check the answer stream after the check or in checked blocks.
- **Money or actions:** Confirm them only in the final event.

---

## 6. Streaming in Python

This example serves a 29 word dairy answer from a fake model that writes one word per second. The plain endpoint sends the answer only when it is complete. The stream endpoint sends a status event and then each word as a server sent event and a done event at the end. Each client acts like a mobile gateway that closes a request after ten seconds with no bytes.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Time is scaled by SCALE so one second in the story is 50 milliseconds.

```python
import http.client
import socket
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

SCALE = 0.05
GATEWAY_IDLE_LIMIT = 10
ANSWER = (
    "Mix 2 kg of mineral mixture in the feed each week "
    "and give clean water three times a day "
    "and call the cooperative vet if the yield stays low"
).split()


def fake_model():
    start = time.perf_counter()
    for i, word in enumerate(ANSWER, 1):
        time.sleep(max(0, start + i * SCALE - time.perf_counter()))
        yield word


class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def log_message(self, *args):
        pass

    def chunk(self, text):
        data = text.encode()
        self.wfile.write(f"{len(data):X}\r\n".encode() + data + b"\r\n")
        self.wfile.flush()

    def do_GET(self):
        try:
            if self.path == "/answer":
                text = " ".join(fake_model())
                body = text.encode()
                self.send_response(200)
                self.send_header("Content-Type", "text/plain")
                self.send_header("Content-Length", str(len(body)))
                self.end_headers()
                self.wfile.write(body)
            elif self.path == "/answer/stream":
                self.send_response(200)
                self.send_header("Content-Type", "text/event-stream")
                self.send_header("Cache-Control", "no-cache")
                self.send_header("Transfer-Encoding", "chunked")
                self.end_headers()
                self.chunk("event: status\ndata: thinking\n\n")
                for word in fake_model():
                    self.chunk(f"data: {word}\n\n")
                self.chunk("event: done\ndata: end\n\n")
                self.wfile.write(b"0\r\n\r\n")
        except (BrokenPipeError, ConnectionResetError):
            pass


class QuietServer(ThreadingHTTPServer):
    def handle_error(self, request, client_address):
        pass


def seconds(start):
    return round((time.perf_counter() - start) / SCALE)


def plain_client(port):
    conn = http.client.HTTPConnection("127.0.0.1", port, timeout=GATEWAY_IDLE_LIMIT * SCALE)
    start = time.perf_counter()
    try:
        conn.request("GET", "/answer")
        resp = conn.getresponse()
        text = resp.read().decode()
        print(f"  first words after {seconds(start)} s  full answer after {seconds(start)} s")
        print(f"  {text}")
    except socket.timeout:
        print(f"  nothing came back in {GATEWAY_IDLE_LIMIT} s so the gateway closed the request (504)")
    conn.close()


def stream_client(port):
    conn = http.client.HTTPConnection("127.0.0.1", port, timeout=GATEWAY_IDLE_LIMIT * SCALE)
    start = time.perf_counter()
    conn.request("GET", "/answer/stream")
    resp = conn.getresponse()
    words, first, event = [], None, "message"
    while True:
        line = resp.readline().decode().rstrip("\n")
        if line.startswith("event: "):
            event = line[7:]
        elif line.startswith("data: "):
            data = line[6:]
            if event == "status":
                print(f"  status at {seconds(start)} s: {data}")
            elif event == "done":
                break
            else:
                if first is None:
                    first = seconds(start)
                words.append(data)
                if len(words) in (1, 10, 20):
                    print(f"  at {seconds(start):>2} s screen shows: {' '.join(words)}")
        elif line == "":
            event = "message"
    print(f"  first words after {first} s  full answer after {seconds(start)} s")
    conn.close()


def main():
    server = QuietServer(("127.0.0.1", 0), Handler)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    port = server.server_port
    print(f"Answer has {len(ANSWER)} words and the model writes one per second")
    print(f"The mobile gateway closes a request after {GATEWAY_IDLE_LIMIT} s with no bytes")
    print()
    print("Whole answer at once")
    plain_client(port)
    print()
    print("Streamed with server sent events")
    stream_client(port)
    server.shutdown()


main()
```

### 6.2 What You Will See

Save the file as streaming.py and run `python streaming.py`.

```text
Answer has 29 words and the model writes one per second
The mobile gateway closes a request after 10 s with no bytes

Whole answer at once
  nothing came back in 10 s so the gateway closed the request (504)

Streamed with server sent events
  status at 0 s: thinking
  at  1 s screen shows: Mix
  at 10 s screen shows: Mix 2 kg of mineral mixture in the feed each
  at 20 s screen shows: Mix 2 kg of mineral mixture in the feed each week and give clean water three times a day and
  first words after 1 s  full answer after 29 s
```

### 6.3 How the Code Works

1. **fake_model.** Yields one word per scaled second.
2. **Handler.chunk.** Writes one piece of a chunked body and flushes it at once.
3. **Handler.do_GET.** Serves the whole answer or a stream of status and message and done events.
4. **plain_client.** Waits for the full body with a ten second idle limit.
5. **stream_client.** Reads event lines and prints what the screen shows over time.

Look at the whole answer client. Nothing came back in ten seconds so the request was closed and the farmer got nothing. The stream client showed thinking at once and the first word after one second. By ten seconds the screen held a full sentence. The answer finished at 29 seconds and the gateway never closed it because bytes kept arriving.

### 6.4 Try These Changes Yourself

1. Add a tool event in the middle of the stream.
2. Make the client stop after ten words and see the server keep writing.
3. Send an error event halfway and show it on screen.

### 6.5 Streaming From a Real Model

The demo writes chunks by hand so you can see every byte. In a real backend a framework does that part. This FastAPI endpoint streams an answer from the OpenAI Responses API as server sent events. It sends the same status and message and done events as the demo.

```python
import json

from fastapi import FastAPI, Request
from fastapi.responses import StreamingResponse
from openai import AsyncOpenAI

app = FastAPI()
client = AsyncOpenAI()


def sse(event, data):
    return f"event: {event}\ndata: {json.dumps(data)}\n\n"


async def answer_events(question, request):
    yield sse("status", "thinking")
    stream = await client.responses.create(model="gpt-5-mini", input=question, stream=True)
    try:
        async for event in stream:
            if await request.is_disconnected():
                return
            if event.type == "response.output_text.delta":
                yield sse("message", event.delta)
            elif event.type == "response.completed":
                yield sse("done", {"run_id": event.response.id})
            elif event.type in ("response.failed", "error"):
                yield sse("error", "the model could not finish this answer")
                return
    finally:
        await stream.close()


@app.get("/answer/stream")
async def answer_stream(q: str, request: Request):
    headers = {"Cache-Control": "no-cache", "X-Accel-Buffering": "no"}
    return StreamingResponse(answer_events(q, request), media_type="text/event-stream", headers=headers)
```

It needs fastapi and uvicorn and openai and an OPENAI_API_KEY. Run it with `uvicorn app:app` after saving it as app.py.

- **sse.** JSON encodes every data value so a new line inside the model text cannot end the event early.
- **stream=True.** Makes the SDK return typed events. Text arrives in response.output_text.delta events and response.completed marks the end.
- **is_disconnected.** Stops reading when the farmer closes the app. The finally block closes the model stream so no more tokens are generated or billed.
- **X-Accel-Buffering.** Tells nginx not to buffer this response.

---

## 7. Common Mistakes

These mistakes make streams feel broken.

### 7.1 Mistakes Teams Make

- Waiting for the full answer before sending anything.
- No done event at the end.
- Proxy buffering left on.
- Silent gaps during long tool calls.
- Streaming half written tool arguments to the client.
- Leaving the model running after the user leaves.

> **Golden Rule**
> 
> Stop the model when the client disconnects. A stream nobody reads still costs tokens.

---

## 8. Interview Questions

These questions check whether you understand streaming responses.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why stream answers? | Users see words in about a second and gateways do not time out. |
| What is time to first token? | The wait until the first words arrive. |
| What are server sent events? | A text format for named events over one HTTP response. |
| Why send a done event? | So the client knows the answer is complete. |
| Name one thing that blocks streams. | Proxy buffering or compression. |
| What should not be streamed? | Half written tool arguments and unchecked actions. |
| Why JSON encode SSE data? | Model text can hold new lines and a blank line would end the event early. |
| How do you stop paying for an abandoned stream? | Check for a client disconnect and close the model stream. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Stream text as the model writes.
- Send status during slow steps.
- End with done or error.
- JSON encode data so new lines cannot break events.
- Turn off buffering on stream paths.
- Cancel the model call once the client leaves.

### 9.2 What Comes Next

Some apps need messages both ways. The next lesson **WebSockets and Server-Sent Events** compares the two main ways to keep a live connection.

