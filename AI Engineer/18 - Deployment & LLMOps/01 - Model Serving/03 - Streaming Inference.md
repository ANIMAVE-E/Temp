# Streaming Inference

*AI Engineer › Deployment & LLMOps › Model Serving* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/streaming-inference

The previous lesson covered TGI which is Hugging Face's LLM server. This final lesson in the module covers streaming inference. Instead of waiting for the whole answer the server sends generated text back to the user token by token as soon as each piece is ready.

![A model generating text token by token with each token sent to the user as soon as it is ready so the user sees text appear progressively](../images/streaming-inference/1785874274984-265743943.png)

*This is exactly what streaming inference does: it sends each generated token to the user as soon as it is ready letting text appear progressively rather than all at once.*

---

## 1. Introduction

### 1.1 What is it?

Streaming inference sends generated text to the client in small pieces while the model is still generating. LLMs produce one token at a time anyway so the server simply forwards each new token or group of tokens over an open HTTP connection instead of collecting them all first.

Almost every LLM API does this with Server-Sent Events (SSE). The response has the content type text/event-stream and the body is a series of lines that start with data: followed by a small JSON chunk. OpenAI compatible servers such as vLLM and TGI and TensorRT-LLM end the stream with data: [DONE].

### 1.2 Why does it exist?

Generation has two phases. Prefill reads the whole prompt and produces the first token. Decode then produces one token per step. A 400 token answer at 30 ms per token takes about 12 seconds. Without streaming the user stares at a spinner for all 12 seconds. With streaming the first words appear in a fraction of a second and the user reads while the rest is generated.

### 1.3 Why should you learn it?

Streaming is the default experience in every chat product. It changes how you design the backend (long lived connections and proxies that must not buffer) and how you measure quality (time to first token and time per output token instead of one latency number).

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Watching a live typing indicator and words appearing one by one during a conversation feels far more natural and engaging than staring at a blank screen before a complete message suddenly appears. Streaming inference creates this same natural experience.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a chat product wants users to feel the assistant is responsive immediately rather than waiting silently that is exactly what streaming inference achieves.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> TGI vLLM and TensorRT-LLM all covered in earlier lessons of this module support streaming as a serving feature. This lesson explains why that feature matters so much for real user experience.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Streaming | Sending output in pieces as it is generated rather than all at once |
| Time to first token (TTFT) | How long a user waits before seeing any output. Mostly prefill time plus queueing |
| Time per output token (TPOT) | Average gap between tokens after the first. It sets how fast text appears |
| Server-Sent Events (SSE) | A simple one way HTTP streaming format of data: lines separated by blank lines |
| WebSocket | A two way connection. Useful for voice or when the client also sends data mid stream |
| Delta | One streamed chunk. In OpenAI style APIs it is choices[0].delta.content |

### 3.2 Fundamental principles

Non-streaming makes the user wait for the full response. Streaming shows each piece as soon as it is generated. Total generation time is the same in both cases. What changes is when the user sees the first word and whether they can stop a bad answer early.

![Non-streaming making the user wait for the full response compared with streaming letting the user see each piece as soon as it is generated](../images/streaming-inference/1785874276926-68562591.png)

*This comparison is exactly why streaming has become the standard expected experience for modern chat applications.*

### 3.3 Important components

- The serving engine which emits tokens as the decode loop produces them.
- Your backend which forwards chunks without buffering and handles client disconnects.
- Any proxy or load balancer in between which must allow long responses and must not buffer them.
- The client which parses SSE chunks and appends text to the screen.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The model begins generating a response.
> - Each new token gets sent immediately over an open connection.
> - The client displays tokens as they arrive.
> - The full response gets assembled progressively on the user's screen.

### 4.2 Internal processing

The engine runs prefill for the prompt and emits the first token. On every decode step it detokenises the new token and pushes the text into the response stream. Detokenisation is done incrementally because one token can be part of a word or half of a Hindi or emoji character. The engine holds back bytes until they form valid text. When the stop condition is reached it sends a final chunk with finish_reason and closes the stream.

![The model beginning generation each new token sent immediately over an open connection client displaying tokens as they arrive response assembled progressively](../images/streaming-inference/1785874278934-276153454.png)

*This flow is exactly how streaming inference delivers a response piece by piece rather than as one large delayed block.*

### 4.3 Data flow

Streaming improves perceived speed because the user sees feedback almost at once. It also lets the user press stop. If your backend cancels the request on disconnect the engine frees that batch slot and stops spending GPU time on an answer nobody reads.

![Streaming improving perceived speed because the user sees immediate feedback instead of a blank wait total wait time feeling shorter even if unchanged](../images/streaming-inference/1785874280801-615402197.png)

*This is exactly why streaming matters so much for user experience even when it does not necessarily reduce the actual total generation time.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A chat application backend serving a model has streaming inference send tokens as they are generated with the frontend displaying text progressively achieving a responsive engaging user experience.

![A chat application backend with streaming inference sending tokens as generated frontend displaying text progressively responsive engaging user experience](../images/streaming-inference/1785874283490-714012436.png)

*This end-to-end view is exactly how streaming inference fits into building a modern responsive chat application.*

### 5.2 Component interaction

- The next module covers Production Fine-Tuning starting with MLflow and Weights and Biases for tracking experiments.
- TGI and TensorRT-LLM from earlier in this module and vLLM from the Open Source Model APIs module all support streaming through an OpenAI compatible API.
- Chat models from Module 17 are where streaming matters most because their answers are long and conversational.

### 5.3 Scalability considerations

Each streaming user holds an open connection for the whole answer. Use an async server so thousands of idle connections cost little. Set proxy and load balancer timeouts longer than your longest answer and turn off response buffering (for example X-Accel-Buffering: no for Nginx).

### 5.4 Where it fits in production

Streaming inference is the standard expected approach for nearly every production chat and conversational AI application today.

---

## 6. Examples

### 6.1 Beginner example

This small calculation shows why streaming matters. It assumes 300 ms of prefill and 30 ms per generated token which is typical for an 8B model on one GPU.

```python
prefill_ms = 300
per_token_ms = 30

for answer_tokens in [50, 200, 400]:
    total_s = (prefill_ms + per_token_ms * answer_tokens) / 1000
    first_token_s = (prefill_ms + per_token_ms) / 1000
    print(f"{answer_tokens} tokens: non-streaming wait {total_s:.2f} s, streaming first text after {first_token_s:.2f} s")
```

Output:

```text
50 tokens: non-streaming wait 1.80 s, streaming first text after 0.33 s
200 tokens: non-streaming wait 6.30 s, streaming first text after 0.33 s
400 tokens: non-streaming wait 12.30 s, streaming first text after 0.33 s
```

The total time grows with the answer length. The time to first text stays the same. That is the whole user experience win.

### 6.2 Intermediate example

This FastAPI app streams tokens as SSE and a test client reads them line by line. A fake model stands in for the real engine so the example runs anywhere.

```python
import json
from fastapi import FastAPI
from fastapi.responses import StreamingResponse
from fastapi.testclient import TestClient

app = FastAPI()


def fake_model(prompt):
    for token in ["UPI", " PIN", " can", " be", " reset", " from", " your", " bank", " app", "."]:
        yield token


@app.get("/chat")
def chat(q: str):
    def event_stream():
        for token in fake_model(q):
            yield f"data: {json.dumps({'token': token})}\n\n"
        yield "data: [DONE]\n\n"

    return StreamingResponse(event_stream(), media_type="text/event-stream")


client = TestClient(app)
answer = ""
with client.stream("GET", "/chat", params={"q": "reset upi pin"}) as response:
    print("Content-Type:", response.headers["content-type"])
    for line in response.iter_lines():
        if not line.startswith("data: "):
            continue
        payload = line[len("data: "):]
        if payload == "[DONE]":
            break
        answer += json.loads(payload)["token"]
print("Assembled answer:", answer)
```

Output:

```text
Content-Type: text/event-stream; charset=utf-8
Assembled answer: UPI PIN can be reset from your bank app.
```

Each token arrives as its own data: line. The client stops at [DONE] and joins the pieces. A browser would do the same with fetch and a stream reader.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support chat backend sits between the browser and a vLLM or TGI server. It streams tokens to the browser over SSE. It logs time to first token per request and cancels the engine request as soon as the user closes the tab.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a backend endpoint that proxies a streamed answer from any OpenAI compatible engine (vLLM or TGI or trtllm-serve on port 8000) to the browser as SSE. It needs a running engine so it was compile checked only.

```python
import json
from fastapi import FastAPI
from fastapi.responses import StreamingResponse
from openai import AsyncOpenAI
from pydantic import BaseModel

llm = AsyncOpenAI(base_url="http://localhost:8000/v1", api_key="not-needed")
app = FastAPI()


class ChatRequest(BaseModel):
    message: str


@app.post("/chat")
async def chat(request: ChatRequest):
    async def event_stream():
        stream = await llm.chat.completions.create(
            model="support-bot",
            messages=[{"role": "user", "content": request.message}],
            max_tokens=256,
            stream=True,
        )
        try:
            async for chunk in stream:
                if not chunk.choices:
                    continue
                text = chunk.choices[0].delta.content
                if text:
                    yield f"data: {json.dumps({'token': text})}\n\n"
        finally:
            await stream.close()
        yield "data: [DONE]\n\n"

    return StreamingResponse(
        event_stream(),
        media_type="text/event-stream",
        headers={"Cache-Control": "no-cache", "X-Accel-Buffering": "no"},
    )
```

### 7.2 Code explanation

- AsyncOpenAI points at your own engine. stream=True makes the call return an async iterator of chunks.
- Each chunk's choices[0].delta.content holds the new text. Some chunks have no text (for example the role chunk or the final one) so they are skipped.
- The finally block closes the upstream stream. If the browser disconnects FastAPI stops the generator and closing the stream lets the engine cancel the request.
- The Cache-Control and X-Accel-Buffering headers stop caches and Nginx from holding the response back.

### 7.3 Best coding practices

- Use the engine's built-in streaming and forward it. Do not split a finished answer into fake chunks.
- Cancel upstream generation when the client disconnects.
- Send a final event with the finish reason and token usage so the client knows the answer is complete.
- Run any moderation or JSON validation on the complete text as well because partial chunks cannot be validated.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- TGI and TensorRT-LLM from this module and vLLM all stream through an OpenAI compatible API.
- The openai and huggingface_hub Python clients which return streamed chunks as iterators.
- FastAPI StreamingResponse and sse-starlette for serving SSE from Python.

### 8.2 Frameworks

LangChain and LangGraph from later sub courses expose .stream() and .astream() so the same streaming flows through agent pipelines.

### 8.3 Tools

curl -N shows raw SSE lines and is the quickest way to check that a proxy is not buffering. Browser dev tools show event stream responses as they arrive.

### 8.4 When to use each

Use SSE for normal chat because it is simple and works over plain HTTP. Use WebSockets when the client must also send data during the response such as voice or interrupt signals. Skip streaming for batch jobs and for calls whose output is parsed by code as one JSON object.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Streaming significantly improves perceived responsiveness for the user.
- It lets users start reading a response before generation fully completes.

### 9.2 Drawbacks

- Long open connections need proxies and load balancers configured for them.
- It does not reduce total generation time. It only changes when the user sees output.
- Errors can happen after the HTTP 200 has been sent so they must be reported inside the stream.

### 9.3 Trade-offs

Streaming trades some added infrastructure complexity for a significantly more responsive and engaging user experience.

### 9.4 Common mistakes

- A proxy or gateway buffers the whole response so the user sees everything at once anyway.
- Not cancelling generation when the user leaves so GPUs keep working for nobody.
- Parsing structured JSON output from partial chunks instead of waiting for the full text.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses a serving engine's built-in streaming support as the standard approach for chat applications.

### 10.2 Optimization techniques

Minimise time to first token because that first delay shapes how fast the product feels. Shorter system prompts and prefix caching and keeping queues short all cut prefill time.

### 10.3 Performance recommendations

Test streaming behavior under realistic network conditions including interruptions to confirm graceful handling.

---

## 11. Real Company Usage

### 11.1 OpenAI

The OpenAI API streams responses as server sent events when stream is set to true and ChatGPT shows answers as they are generated.

### 11.2 Anthropic and Google

The Claude API and the Gemini API both offer streaming endpoints that send partial output as events so apps can show text as it arrives.

### 11.3 Open source engines

vLLM and TGI and TensorRT-LLM all expose OpenAI style streaming. That is why a backend written against the OpenAI SDK can switch engines without code changes.

### 11.4 Production architecture

A typical production chat application uses streaming inference as its standard approach for delivering responsive engaging conversations.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a tiny chat page that calls the FastAPI streaming endpoint from 6.2 and appends tokens to the screen. Add a Stop button that aborts the request.

### 12.2 Step-by-step implementation

1. Run the FastAPI app with uvicorn and replace the fake model with a small model or an OpenAI compatible engine.
2. In the browser use fetch and response.body.getReader() to read chunks and split them on blank lines.
3. Append each token to the page and stop at [DONE].
4. Add an AbortController for the Stop button and check that the server stops generating.

### 12.3 Production-ready approach

A production-ready approach uses a serving engine's built-in streaming support minimizes time to first token and handles connection interruptions gracefully.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a dropped connection mid stream which leaves a half answer on screen with no error. Another is a reverse proxy that buffers responses so streaming silently stops working in production even though it worked locally.

### 13.2 Debugging techniques

When streaming responses cut off unexpectedly review connection timeout settings and error handling in the streaming implementation.

### 13.3 Monitoring

Track time to first token and time per output token and the share of streams that end with a proper finish reason. A rise in streams without a finish reason points to timeouts or crashes.

### 13.4 Logging

Log streaming session details including completion status and any interruptions for debugging and quality tracking.

### 13.5 Security

Ensure streaming connections are properly authenticated and secured especially for long-lived open connections.

### 13.6 Cost optimization

Streaming adds almost no compute cost. It can even save money when users stop bad answers early and your backend cancels the generation.

---

## 14. Summary

### 14.1 Key takeaways

- Streaming inference sends tokens to the client as they are generated. It usually uses Server-Sent Events.
- It cuts the wait before the first word from many seconds to under a second without changing total generation time.
- Production streaming needs non buffering proxies and cancellation on disconnect and errors reported inside the stream.

### 14.2 Important points to remember

- Measure time to first token and time per output token separately.
- Cancel generation when the user disconnects.
- The next module covers Production Fine-Tuning starting with MLflow for experiment tracking.

### 14.3 Quick revision

Streaming inference forwards each generated token to the client over an open connection so users see text almost at once. The next module covers Production Fine-Tuning starting with MLflow.

