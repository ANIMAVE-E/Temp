# StreamingResponse

*AI Engineer › FastAPI › Response Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/streamingresponse

FileResponse sends a file that already sits on disk. StreamingResponse goes further. It sends data that is produced on the fly piece by piece so no complete file or string ever has to exist.

This fits large generated exports and live output such as tokens coming from an LLM. It is also the base class that FileResponse and the Server Sent Events response in FastAPI build on.

![A generator yielding chunks StreamingResponse sending them to the client as they are produced](../images/streamingresponse/1786054503186-125780804.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building an export feature for a large dataset found that generating the entire CSV in memory before returning it used a large amount of memory and made users wait until the whole file was ready. Switching to StreamingResponse yielding rows as they were generated let the download start immediately and kept memory usage flat regardless of how large the export actually got.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Building an entire large response in memory before sending anything wastes memory and delays the first byte reaching the client when the data could be sent as it becomes available.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> StreamingResponse sends data to the client incrementally as a generator produces it instead of waiting for the entire response to be ready first.

---

## 2. Core Concepts

### 2.1 Backed by a generator

StreamingResponse takes an iterator. Usually that is a generator function with yield or an async generator with async def and yield. Each yielded chunk is sent to the client as soon as it is produced. A normal def generator is run in a thread pool so it does not block the event loop. An async generator runs on the event loop and is the right choice when each chunk waits on network calls such as an LLM API.

### 2.2 Memory stays flat

Only the current chunk lives in memory. The one million row export in this lesson is about 32 MB as one string. Streamed in batches of 1000 rows the working memory stays at a few tens of kilobytes.

### 2.3 The client starts receiving data sooner

The first chunk reaches the client as soon as it is produced. For a chat answer that takes eight seconds to finish the user can start reading after a fraction of a second. Time to first byte drops even though the total time stays the same.

### 2.4 StreamingResponse versus FileResponse

FileResponse fits a file that already exists. StreamingResponse fits data generated on demand. Since FileResponse is itself built on the same streaming idea you never need to wrap a file on disk in StreamingResponse by hand.

| Response Type | Data Source | Typical media_type |
|---|---|---|
| FileResponse | A file already on disk | Guessed from the file extension |
| StreamingResponse | Chunks produced by a generator | text/csv or text/plain or application/x-ndjson |
| StreamingResponse for SSE | Events produced over time | text/event-stream |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using StreamingResponse**
> 
> - Write a generator that yields chunks as they become ready. Use async def when it awaits network calls.
> - Pass the generator object into StreamingResponse. Call the function so you pass generate_csv() and not generate_csv.
> - Set a media_type that matches the content and add a Content-Disposition header if it should download as a file.
> - The client receives chunks one by one until the generator finishes.

![A static file on disk fitting FileResponse data produced on the fly fitting StreamingResponse](../images/streamingresponse/1786054505059-732382846.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Large generated exports and live LLM output are the two strongest fits for StreamingResponse. The first saves memory on the server. The second makes the product feel fast to the user.

![StreamingResponse used for a large generated CSV export and for live token by token LLM output](../images/streamingresponse/1786054506953-543527611.png)

---

## 5. Examples

### 5.1 A simple example

A small CSV export streamed line by line. The Content-Disposition header makes a browser save it as products.csv. TestClient collects the whole stream into response.text so you can see every line.

```python
from fastapi import FastAPI
from fastapi.responses import StreamingResponse
from fastapi.testclient import TestClient

app = FastAPI()

def generate_csv():
    yield "id,name,price\n"
    for i in range(1, 6):
        yield f"{i},Product {i},{i * 1.5}\n"

@app.get("/export")
def export_products():
    return StreamingResponse(
        generate_csv(),
        media_type="text/csv",
        headers={"Content-Disposition": 'attachment; filename="products.csv"'},
    )

client = TestClient(app)
response = client.get("/export")
print(response.headers["content-type"])
print(response.text)

# text/csv; charset=utf-8
# id,name,price
# 1,Product 1,1.5
# 2,Product 2,3.0
# 3,Product 3,4.5
# 4,Product 4,6.0
# 5,Product 5,7.5
```

### 5.2 A slightly bigger example

A long running job sends progress updates while it works. Each update is a Server Sent Event which is a line that starts with data: followed by a blank line. Browsers read this format with the built in EventSource API. client.stream lets the test read the events one by one as they arrive.

```python
import asyncio
import json
from fastapi import FastAPI
from fastapi.responses import StreamingResponse
from fastapi.testclient import TestClient

app = FastAPI()

async def progress_events(total_steps: int):
    for step in range(1, total_steps + 1):
        await asyncio.sleep(0.1)
        event = {"step": step, "total": total_steps, "done": step == total_steps}
        yield f"data: {json.dumps(event)}\n\n"

@app.get("/jobs/{job_id}/progress")
async def job_progress(job_id: int):
    return StreamingResponse(progress_events(3), media_type="text/event-stream")

client = TestClient(app)
with client.stream("GET", "/jobs/7/progress") as response:
    for line in response.iter_lines():
        if line:
            print(line)

# data: {"step": 1, "total": 3, "done": false}
# data: {"step": 2, "total": 3, "done": false}
# data: {"step": 3, "total": 3, "done": true}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Chat products built on LLM APIs such as the OpenAI and Anthropic APIs ask the model for a streamed reply. A FastAPI backend reads each token from the model stream inside an async generator and yields it straight to the browser through StreamingResponse. The user sees the typing effect instead of a long silent wait. The backend never holds more than one small piece of the answer at a time.

---

## 6. Code Implementation

A streaming CSV export of one million rows. The csv module handles quoting correctly and rows are sent in batches of one thousand. Yielding one tiny string per row also works but sends far more small chunks over the network.

```python
import csv
import io
from fastapi import FastAPI
from fastapi.responses import StreamingResponse

app = FastAPI()

def generate_csv(total_rows: int):
    buffer = io.StringIO()
    writer = csv.writer(buffer)
    writer.writerow(["id", "name", "price"])
    for i in range(1, total_rows + 1):
        writer.writerow([i, f"Product {i}", round(i * 1.5, 2)])
        if i % 1000 == 0:
            yield buffer.getvalue()
            buffer.seek(0)
            buffer.truncate(0)
    yield buffer.getvalue()

@app.get("/export")
def export_products():
    return StreamingResponse(
        generate_csv(1_000_000),
        media_type="text/csv",
        headers={"Content-Disposition": 'attachment; filename="products.csv"'},
    )
```

---

## 7. Libraries & Ecosystem

- Starlette provides the StreamingResponse class that FastAPI re-exports from fastapi.responses.
- Python generators and async generators produce the chunks.
- Recent FastAPI versions also ship fastapi.sse with EventSourceResponse for Server Sent Events. It is a StreamingResponse subclass that formats each event for you.
- The OpenAI and Anthropic Python SDKs both offer streamed replies that you can loop over inside an async generator.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps memory usage flat regardless of total response size.
- Delivers the first byte to the client much sooner than building the full response first.
- Fits real-time or incremental data naturally like live LLM output.

### 8.2 Limitations

- Harder to retry or resume a partially failed stream compared to a single complete response.
- Error handling mid-stream is trickier since headers may already be sent by the time an error occurs.
- Not every client library handles streaming responses equally well.

### 8.3 Alternatives to consider

For small fixed responses a normal return is simpler. For two way live chat where the client also sends messages over the same connection a WebSocket fits better. For very large exports that many people download writing the file once to object storage and sharing a link can beat generating it on every request.

---

## 9. Best Practices

- Use StreamingResponse for large or incrementally produced data and not for small fixed responses.
- Use an async generator when each chunk waits on a network call and a normal generator for CPU work or file reads.
- Handle errors inside the generator. Once the first chunk is sent the 200 status cannot be changed.
- Set a media_type that matches the content and batch tiny chunks together.

---

## 10. Real Company Usage

Chat interfaces on top of LLM APIs stream tokens to the browser. The OpenAI and Anthropic APIs both send streamed replies as Server Sent Events which a FastAPI backend can pass on with StreamingResponse.

Admin panels and analytics tools stream large CSV exports so the download starts at once and server memory stays flat.

Build and deploy dashboards stream live logs to the browser while a job runs instead of showing them only at the end.

---

## 11. Hands-on Project

This project has two endpoints. The export streams one million CSV rows in batches. The chat endpoint fakes an LLM with an async generator so you can see token streaming without an API key. The test reads both streams chunk by chunk.

```python
import asyncio
import csv
import io
from fastapi import FastAPI
from fastapi.responses import StreamingResponse
from fastapi.testclient import TestClient

app = FastAPI()

def generate_csv(total_rows: int):
    buffer = io.StringIO()
    writer = csv.writer(buffer)
    writer.writerow(["id", "name", "price"])
    for i in range(1, total_rows + 1):
        writer.writerow([i, f"Product {i}", round(i * 1.5, 2)])
        if i % 1000 == 0:
            yield buffer.getvalue()
            buffer.seek(0)
            buffer.truncate(0)
    yield buffer.getvalue()

@app.get("/export")
def export_products(rows: int = 1_000_000):
    return StreamingResponse(generate_csv(rows), media_type="text/csv")

async def fake_llm_tokens(prompt: str):
    for token in ["FastAPI ", "streams ", "this ", "answer ", "token ", "by ", "token."]:
        await asyncio.sleep(0.05)
        yield token

@app.get("/chat")
async def chat(prompt: str):
    return StreamingResponse(fake_llm_tokens(prompt), media_type="text/plain")

client = TestClient(app)

with client.stream("GET", "/export", params={"rows": 1_000_000}) as response:
    chunks = 0
    lines = 0
    for chunk in response.iter_text():
        chunks += 1
        lines += chunk.count("\n")
        if chunks == 1:
            print(chunk.splitlines()[:3])
print("chunks:", chunks, "lines:", lines)

with client.stream("GET", "/chat", params={"prompt": "hi"}) as response:
    pieces = [piece for piece in response.iter_text()]
print(len(pieces), "".join(pieces))

# ['id,name,price', '1,Product 1,1.5', '2,Product 2,3.0']
# chunks: 1000 lines: 1000001
# 7 FastAPI streams this answer token by token.
```

Run the file and look at the counts. The export arrived as 1000 chunks of 1000 rows each plus the header line. The chat answer arrived as 7 separate pieces. To use a real model replace fake_llm_tokens with an async generator that loops over the streamed reply from your LLM SDK and yields each text delta.

---

## 12. Production Tips & Debugging

- If memory spikes on a large export check that the generator yields as it goes and does not build a list or a big string first.
- If chunks arrive all at once behind a proxy check proxy buffering. Nginx buffers responses by default and needs proxy_buffering off or the X-Accel-Buffering: no header for live streams.
- Test failures in the middle of a stream. The client sees a cut off response and not a clean error code.
- If upstream work keeps running after the user closes the tab check how your generator stops. Starlette stops pulling from the generator once it detects the client has gone so put cleanup in a try and finally block inside the generator.

> **Common mistake**
> 
> Building the full response as one large string or list and then wrapping it in StreamingResponse. The memory and latency benefits are lost because nothing is sent until everything is built.

---

## 13. Summary

StreamingResponse sends data to the client chunk by chunk as a generator produces it. Memory stays flat and the first byte arrives early.

- It fits large generated exports and live data like LLM tokens and progress events.
- Errors after the first chunk cannot change the status code so handle them inside the generator.
- This completes Module 7. The next module covers Validation and starts with Field Validation.

