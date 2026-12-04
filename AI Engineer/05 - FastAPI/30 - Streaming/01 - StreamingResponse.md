# StreamingResponse

*AI Engineer › FastAPI › Streaming* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/streamingresponse-2

You first met StreamingResponse in the Response Models module where it sent exports and large files in pieces. This topic uses the same tool for a newer and very common job. It streams output while it is still being produced such as an AI answer arriving token by token.

The mechanism is unchanged. A generator yields pieces and FastAPI sends each piece to the client as soon as it is yielded. The payoff here is different. It is about the user seeing the first words in a fraction of a second instead of staring at a spinner.

![A generator yielding chunks through StreamingResponse the client seeing output as it is genuinely produced](../images/streamingresponse-2/1786060613811-435694018.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team in Hyderabad built an AI writing assistant. Each answer took about eight seconds to generate and the first version showed nothing until the whole answer was ready. Users thought the tool had hung and many clicked the button again which doubled the model cost. Switching to StreamingResponse showed the first words within half a second. Total time did not change but complaints and duplicate clicks dropped sharply.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Large language models produce text one token at a time and a long answer can take many seconds. If the server waits for the full answer the user sees a blank screen for that whole time. Silence feels like failure and leads to retries and drop-offs.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> StreamingResponse lets the server send each piece the moment it exists. The key number becomes time to first token rather than total time. Almost every AI chat product streams its answers for this reason.

---

## 2. Core Concepts

### 2.1 The same generator pattern as before

You pass StreamingResponse an iterator. It can be an `async def` generator or a normal generator. Each `yield` becomes one chunk written to the response. FastAPI runs async generators on the event loop and runs plain generators in a thread pool so a blocking SDK call does not freeze the server. Because the body is sent in chunks the response has no `Content-Length` header and uses chunked transfer encoding on HTTP/1.1.

### 2.2 Perceived versus actual performance

Streaming does not make the model faster. If an answer needs eight seconds it still needs eight seconds. What changes is when the user sees the first piece. Teams track two numbers. Time to first token is how long until anything appears. Total latency is how long until the answer is complete. Streaming improves the first number and leaves the second one alone.

### 2.3 Choosing the right media_type

Use `text/plain; charset=utf-8` when the client only needs to append raw text. Use `application/x-ndjson` when each chunk is a small JSON object on its own line. NDJSON lets you send tokens and a final summary and errors in one stream. Use `text/event-stream` for Server-Sent Events which is the next topic.

### 2.4 Client-side handling

The client must read the body incrementally. In the browser that means `fetch` with `response.body.getReader()`. In Python it means `httpx` with `client.stream(...)` and `iter_text()` or `iter_lines()`. A plain `response.json()` or `requests.get` without `stream=True` waits for the whole body and the streaming benefit is lost.

| Approach | First thing the user sees | Total time | Best for |
|---|---|---|---|
| Full response first | After the whole answer is ready | Same | Short fast answers |
| Stream plain text | After the first chunk | Same | Simple chat output |
| Stream NDJSON | After the first chunk | Same | Tokens plus status and errors |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow streaming incremental output**
> 
> - Write an async generator that yields each piece as soon as it is produced.
> - Return `StreamingResponse(generator, media_type=...)` from the route.
> - FastAPI sends the status code and headers at once and then writes each yielded chunk.
> - The client reads chunks as they arrive and appends them to the screen.
> - When the generator ends the response ends.

![A full answer computed first meaning a long silent wait tokens streamed as generated genuinely feeling alive and immediate](../images/streamingresponse-2/1786060615889-217521637.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The media type depends on what the client needs. Plain text suits a simple typing effect. Structured events suit clients that also need status and errors. Everything between the server and the browser must pass chunks through without collecting them. Nginx buffers proxied responses by default so a stream can arrive in one lump unless you set `X-Accel-Buffering: no` on the response or turn off `proxy_buffering`. Gzip middleware can also hold chunks back so many teams skip compression for streaming routes.

![StreamingResponse with media_type text/event-stream for structured events or text/plain for simple incremental text](../images/streamingresponse-2/1786060617541-290972480.png)

---

## 5. Examples

### 5.1 A simple example

This endpoint fakes a model by yielding one word every 100 milliseconds. The test reads the stream and prints the time each chunk arrived.

```python
import asyncio
import time
from fastapi import FastAPI
from fastapi.responses import StreamingResponse
from fastapi.testclient import TestClient

app = FastAPI()

async def generate_answer(prompt: str):
    words = f"Here is a short answer to: {prompt}".split()
    for word in words:
        yield word + " "
        await asyncio.sleep(0.1)

@app.get("/ask")
async def ask(prompt: str):
    return StreamingResponse(generate_answer(prompt), media_type="text/plain")

client = TestClient(app)
start = time.perf_counter()
with client.stream("GET", "/ask", params={"prompt": "What is FastAPI?"}) as response:
    for chunk in response.iter_text():
        print(f"{time.perf_counter() - start:.1f}s {chunk!r}")
```

Expected output. Exact timings can differ by a few milliseconds on your machine.

```text
0.0s 'Here '
0.1s 'is '
0.2s 'a '
0.3s 'short '
0.4s 'answer '
0.5s 'to: '
0.6s 'What '
0.7s 'is '
0.8s 'FastAPI? '
```

### 5.2 A slightly bigger example

This endpoint forwards real model output from the OpenAI Python SDK. With `stream=True` the SDK returns an async iterator of chunks and each chunk carries a small piece of text in `choices[0].delta.content`. It needs an API key so it is shown without a run. Set `OPENAI_MODEL` to any chat model your account can use.

```python
import os
from fastapi import FastAPI
from fastapi.responses import StreamingResponse
from openai import AsyncOpenAI

app = FastAPI()
client = AsyncOpenAI(api_key=os.environ["OPENAI_API_KEY"])
MODEL = os.environ.get("OPENAI_MODEL", "gpt-4.1-mini")

async def stream_llm(prompt: str):
    stream = await client.chat.completions.create(
        model=MODEL,
        messages=[{"role": "user", "content": prompt}],
        stream=True,
    )
    async for chunk in stream:
        if chunk.choices and chunk.choices[0].delta.content:
            yield chunk.choices[0].delta.content

@app.get("/chat")
async def chat(prompt: str):
    return StreamingResponse(stream_llm(prompt), media_type="text/plain; charset=utf-8")
```

Some chunks have no text such as the first role chunk and the last one. The `if` check skips them so the client never receives the word None.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> OpenAI and Anthropic both document a `stream` option in their APIs that sends output as it is generated. A typical AI product backend calls the model with streaming on and forwards each piece through its own FastAPI route. The backend also counts tokens for billing and saves the final answer to the database once the stream ends.

---

## 6. Code Implementation

A production stream needs three more things. It should stop generating when the client leaves so you do not pay for tokens nobody reads. It should report errors inside the stream because the 200 status has already been sent. It should tell proxies not to buffer. This version streams NDJSON and does all three. `LOG` records when each stream closes.

```python
import asyncio
import json
from fastapi import FastAPI, Request
from fastapi.responses import StreamingResponse
from fastapi.testclient import TestClient

app = FastAPI()
LOG: list[str] = []

FAKE_TOKENS = ["FastAPI", " streams", " each", " token", " as", " soon", " as", " it", " is", " ready."]

async def fake_model(prompt: str, fail_after: int | None = None):
    for i, token in enumerate(FAKE_TOKENS):
        if fail_after is not None and i == fail_after:
            raise RuntimeError("model timed out")
        await asyncio.sleep(0.05)
        yield token

async def ndjson_stream(request: Request, prompt: str, fail_after: int | None):
    sent = 0
    try:
        async for token in fake_model(prompt, fail_after):
            if await request.is_disconnected():
                LOG.append("client left early")
                return
            sent += 1
            yield json.dumps({"type": "token", "text": token}) + "\n"
        yield json.dumps({"type": "done", "tokens": sent}) + "\n"
    except Exception as exc:
        yield json.dumps({"type": "error", "message": str(exc)}) + "\n"
    finally:
        LOG.append(f"stream closed after {sent} tokens")

@app.get("/generate")
async def generate(request: Request, prompt: str, fail_after: int | None = None):
    return StreamingResponse(
        ndjson_stream(request, prompt, fail_after),
        media_type="application/x-ndjson",
        headers={"Cache-Control": "no-cache", "X-Accel-Buffering": "no"},
    )

client = TestClient(app)
with client.stream("GET", "/generate", params={"prompt": "hi"}) as response:
    text = ""
    for line in response.iter_lines():
        event = json.loads(line)
        if event["type"] == "token":
            text += event["text"]
        else:
            print(event)
    print(text)

with client.stream("GET", "/generate", params={"prompt": "hi", "fail_after": 3}) as response:
    print(response.status_code, [json.loads(l)["type"] for l in response.iter_lines()][-2:])

print(LOG)
```

Expected output. The failing request still has status 200 because the error happened after the headers were sent. The client learns about it from the error line.

```text
{'type': 'done', 'tokens': 10}
FastAPI streams each token as soon as it is ready.
200 ['token', 'error']
['stream closed after 10 tokens', 'stream closed after 3 tokens']
```

---

## 7. Libraries & Ecosystem

- Starlette provides `StreamingResponse` and FastAPI re-exports it from `fastapi.responses`.
- The OpenAI and Anthropic Python SDKs both support `stream=True` and return iterators you can forward directly.
- `httpx` reads streams in Python with `client.stream` and `iter_text` or `iter_lines`.
- In the browser use `fetch` with `response.body.getReader()` and a `TextDecoder`.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- The first words appear almost at once which makes long answers feel fast.
- The server never holds the full answer in memory before sending it.
- Users can stop a bad answer early and the server can stop generating.

### 8.2 Limitations

- Total generation time does not change. Only perceived speed improves.
- The status code is sent before the body so a mid-stream error cannot become a 500. It must be signalled inside the stream.
- Proxies and compression can buffer the stream. Response caching does not fit streamed answers.

### 8.3 Alternatives to consider

Server-Sent Events add a standard event format with named events and ids and automatic browser reconnection. That is the next topic. For two-way traffic such as a voice assistant use the WebSockets from the previous module. For very long jobs that run for minutes return a job id at once and let the client poll or receive a notification when the job finishes.

---

## 9. Best Practices

- Use streaming where output takes more than a second or two to complete.
- Yield each piece as soon as it exists. Never build the whole string first.
- Send a final done message so the client knows the answer is complete and was not cut off.
- Report errors as an in-stream message and log them on the server.
- Check `request.is_disconnected()` and stop calling the model once the client has gone.

---

## 10. Real Company Usage

The OpenAI and Anthropic APIs both document streaming responses so apps can show text as it is generated.

Hugging Face Text Generation Inference offers a streaming endpoint that returns tokens as they are generated.

CI tools such as GitHub Actions show live build logs that grow as the job runs instead of waiting for the job to finish.

---

## 11. Hands-on Project

Build a page summariser that streams one line per page. Each page takes 200 milliseconds to process to imitate a slow model call. The test measures time to first line against total time.

```python
import asyncio
import time
from fastapi import FastAPI
from fastapi.responses import StreamingResponse
from fastapi.testclient import TestClient

app = FastAPI()

async def summarise_pages(pages: list[str]):
    yield f"Summarising {len(pages)} pages\n"
    for number, page in enumerate(pages, start=1):
        await asyncio.sleep(0.2)
        first_sentence = page.split(".")[0].strip()
        yield f"Page {number}: {first_sentence}.\n"
    yield "Done\n"

PAGES = [
    "FastAPI is a Python web framework. It is built on Starlette.",
    "StreamingResponse sends data in pieces. Each yield becomes a chunk.",
    "Clients can show each piece at once. Users stop staring at a spinner.",
]

@app.get("/summary")
async def summary():
    return StreamingResponse(summarise_pages(PAGES), media_type="text/plain; charset=utf-8")

client = TestClient(app)
start = time.perf_counter()
first_chunk_at = None
with client.stream("GET", "/summary") as response:
    for line in response.iter_lines():
        if first_chunk_at is None:
            first_chunk_at = time.perf_counter() - start
        print(line)
total = time.perf_counter() - start
print(f"first line after {first_chunk_at:.1f}s, full answer after {total:.1f}s")
```

Expected output:

```text
Summarising 3 pages
Page 1: FastAPI is a Python web framework.
Page 2: StreamingResponse sends data in pieces.
Page 3: Clients can show each piece at once.
Done
first line after 0.0s, full answer after 0.6s
```

Now extend it. Switch the output to NDJSON with a progress field such as `{"page": 2, "of": 3}`. Then run it with `uvicorn` and open it with `curl -N http://localhost:8000/summary`. The `-N` flag turns off curl's own buffering so you can watch lines appear one by one.

---

## 12. Production Tips & Debugging

- If the stream arrives all at once in production but works locally check Nginx buffering and add `X-Accel-Buffering: no`.
- If the stream arrives all at once locally check the client. It must use a streaming read such as `curl -N` or `httpx` stream.
- If CPU stays high after users close the tab your generator is not stopping. Check `is_disconnected` or handle cancellation.
- Measure time to first token in your metrics. It is the number users actually feel.

> **Common mistake**
> 
> Building the whole answer as one string and then wrapping it in StreamingResponse. The response is technically streamed but the user still waits for the full answer before seeing anything.

---

## 13. Summary

StreamingResponse sends each piece of output as soon as a generator yields it. Total time stays the same but the user sees progress almost at once.

- Yield pieces from an async generator and return them in StreamingResponse.
- Pick `text/plain` for raw text or `application/x-ndjson` for structured chunks.
- Signal errors and completion inside the stream and stop when the client disconnects.
- Turn off proxy buffering for streaming routes.
- The next topic is Server-Sent Events which adds a standard event format on top of streaming.

