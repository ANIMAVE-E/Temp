# Streaming APIs

*AI Engineer › Prompting & APIs › LLM APIs Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/streaming-apis

The previous lesson covered REST APIs and the normal pattern of one request and one complete response. This lesson covers streaming APIs. With streaming the same request returns the answer piece by piece as the model generates it instead of making you wait for the whole thing.

![A long response being generated with tokens sent to the client as soon as ready resulting in the user seeing text appear progressively not all at once](../images/streaming-apis/1785910176780-569835853.png)

*This is exactly what streaming APIs do: sending each token to the client as soon as it is generated letting text appear progressively rather than all at once.*

---

## 1. Introduction

### 1.1 What is it?

A streaming API sends a model's response in small pieces while it is still being generated. You set stream=True in the SDK or "stream": true in the JSON body. The server keeps the HTTP connection open and pushes each new chunk of text as soon as the model produces it.

The OpenAI and Anthropic and Gemini APIs all stream using Server-Sent Events or SSE. SSE is a simple format where the server writes lines starting with data: and each event ends with a blank line.

### 1.2 Why does it exist?

A model generates text one token at a time. A 500 token answer can take many seconds to finish. Without streaming the user stares at a blank screen for that whole time. With streaming the first words appear in well under a second and the rest flows in as it is written.

### 1.3 Why should you learn it?

Every modern chat interface streams. Streaming also changes how you write code. You loop over events instead of reading one object. You collect the pieces yourself. And you must handle a connection that drops halfway. Knowing the event formats lets you build chat UIs and proxy streams through your own backend.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Watching someone speak in real time hearing each word as they say it feels far more natural and responsive than waiting silently for them to finish an entire long speech before hearing anything at all. Streaming gives a model's response that same natural real-time feel.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's chat application felt sluggish because users stared at a blank screen for several seconds waiting for a long response to fully generate. Switching to streaming made the same underlying response feel dramatically faster and more responsive.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> REST APIs from the previous lesson return one complete response. Streaming keeps the same REST style POST request but changes how the response is delivered. That fits the way LLMs actually produce text one token at a time.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Streaming | Receiving a response in pieces as it is generated rather than all at once |
| Chunk or delta | One small piece of the response usually a token or a few tokens |
| Server-Sent Events (SSE) | A one way HTTP streaming format. The server sends data: lines and a blank line ends each event. Content-Type is text/event-stream |
| Time to first token (TTFT) | How long it takes for the first piece of text to arrive |
| Event type | A label on each streamed event such as response.output_text.delta or content_block_delta that says what it contains |
| include_usage | An OpenAI Chat Completions stream option that adds token usage in a final chunk |

### 3.2 Fundamental principles

A blocking response waits for the entire generation to finish. A streaming response instead has tokens arrive incrementally as they're generated.

![A blocking response waiting for the entire generation to finish compared with a streaming response having tokens arrive incrementally as they are generated](../images/streaming-apis/1785910178639-829835185.png)

*This comparison shows exactly why streaming produces a far more responsive user experience especially for longer generated responses.*

### 3.3 Important components

- A stream flag on the request such as stream=True.
- An HTTP response with Content-Type text/event-stream that stays open.
- A sequence of events. Each event carries a delta of text or a status change such as start or stop or usage.
- A clear end signal. Chat Completions sends data: [DONE] while the Responses API sends response.completed and Anthropic sends message_stop.
- Client code that shows each delta and also joins them into the full text.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client requests a streaming response.
> - The server begins generating and sending tokens immediately.
> - The client receives and displays each token as it arrives.
> - The full response is assembled progressively until generation completes.

### 4.2 Internal processing

Under the hood each event is a few lines of text. A Chat Completions stream looks like this.

```text
data: {"choices":[{"index":0,"delta":{"content":"Paris"}}]}

data: {"choices":[{"index":0,"delta":{"content":" is"}}]}

data: [DONE]
```

Anthropic names its events. A stream goes message_start then content_block_start then many content_block_delta events then content_block_stop then message_delta with the stop reason and usage and finally message_stop. The OpenAI Responses API uses typed events such as response.output_text.delta and response.completed. Gemini streams through the streamGenerateContent method with alt=sse.

![Client requesting a streaming response server generating and sending tokens immediately client receiving and displaying each token as it arrives full response assembled progressively](../images/streaming-apis/1785910180140-77982704.png)

*This flow is exactly the incremental process behind a genuinely responsive real-time-feeling chat experience.*

### 4.3 Data flow

Streaming improves perceived speed rather than total speed. Text appears almost at once and users start reading before generation finishes. The last token arrives at about the same time as it would without streaming. So the metric that improves is time to first token.

![Why streaming matters for user experience including lower perceived latency with text appearing immediately users starting to read before generation finishes and long responses feeling faster](../images/streaming-apis/1785910181624-7626268.png)

*These benefits together are exactly why streaming has become the standard approach for any user-facing conversational AI application.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A chat application needing a responsive user experience has the API stream tokens as they generate. The client displays text progressively as it arrives so the user perceives a fast responsive conversation.

![A chat application needing a responsive user experience API streaming tokens as they generate client displaying text progressively as it arrives user perceiving a fast responsive conversation](../images/streaming-apis/1785910183094-165879633.png)

*This end-to-end view is exactly how streaming turns the same underlying generation process into a dramatically more pleasant real-time experience.*

### 5.2 Component interaction

- The previous lesson REST APIs explained the request and response pattern that streaming builds on.
- The next lesson WebSockets covers two way connections used for realtime voice where SSE is not enough.
- Streaming Responses in Module 13 and Streaming in Module 14 cover OpenAI and Anthropic streaming in more depth.

### 5.3 Scalability considerations

A streaming response holds a connection open for the full generation time which can be tens of seconds. Your servers and proxies must allow long lived connections and enough of them at once. Use async code such as FastAPI with async generators so one worker can serve many streams. Some proxies buffer responses by default which hides the streaming effect so turn buffering off for these routes.

### 5.4 Where it fits in production

Production chat apps stream by default. A common pattern is browser to your backend over SSE and your backend to the provider over SSE. The backend forwards each delta as it arrives. Non streaming calls are kept for background jobs that need the whole answer before doing anything with it.

---

## 6. Examples

### 6.1 Beginner example

With the OpenAI Responses API set stream=True and loop over events. Print only the text delta events. This needs a real key so no output is shown.

```python
from openai import OpenAI

client = OpenAI()

stream = client.responses.create(
    model="gpt-5-mini",
    input="Write four lines about the Mumbai monsoon",
    stream=True,
)
for event in stream:
    if event.type == "response.output_text.delta":
        print(event.delta, end="", flush=True)
    elif event.type == "response.completed":
        print()
        print("tokens used:", event.response.usage.total_tokens)
```

Each response.output_text.delta event carries a small piece of text in event.delta. The response.completed event arrives once at the end with the full response object including usage.

### 6.2 Intermediate example

The Anthropic SDK has a helper that hides the event types. text_stream yields only the text and get_final_message returns the complete message once the stream ends. This needs a real key so no output is shown.

```python
from anthropic import Anthropic

client = Anthropic()

with client.messages.stream(
    model="claude-sonnet-4-5",
    max_tokens=300,
    messages=[{"role": "user", "content": "Explain streaming in three short lines"}],
) as stream:
    for text in stream.text_stream:
        print(text, end="", flush=True)
    final = stream.get_final_message()

print()
print("stop reason:", final.stop_reason)
print("output tokens:", final.usage.output_tokens)
```

The with block makes sure the connection is closed even if your loop raises an error halfway.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support chatbot built with FastAPI receives a question from the browser and opens a streaming call to the LLM provider. It forwards every text delta to the browser as its own SSE event. It also collects the deltas so the full answer and token usage can be saved to the database when the stream ends. If the provider stream breaks the backend sends an error event so the UI can show a retry button instead of a half sentence.

---

## 7. Code Implementation

### 7.1 Complete implementation

This example runs the real OpenAI SDK in streaming mode against a small fake SSE server on your machine. The server sends one word every 0.2 seconds like a real model would. No key or internet is needed.

```python
import json
import threading
import time
from http.server import BaseHTTPRequestHandler, HTTPServer

from openai import OpenAI

PIECES = ["Paris", " is", " the", " capital", " of", " France."]


class FakeStreamingServer(BaseHTTPRequestHandler):
    def do_POST(self):
        self.rfile.read(int(self.headers["Content-Length"]))
        self.send_response(200)
        self.send_header("Content-Type", "text/event-stream")
        self.end_headers()
        for piece in PIECES:
            self.send_event({"choices": [{"index": 0, "delta": {"content": piece}, "finish_reason": None}]})
            time.sleep(0.2)
        self.send_event({"choices": [{"index": 0, "delta": {}, "finish_reason": "stop"}]})
        self.send_event({"choices": [], "usage": {"prompt_tokens": 14, "completion_tokens": 6, "total_tokens": 20}})
        self.wfile.write(b"data: [DONE]\n\n")

    def send_event(self, payload):
        chunk = {"id": "chatcmpl-demo", "object": "chat.completion.chunk", "created": 0, "model": "gpt-5-mini", **payload}
        self.wfile.write(f"data: {json.dumps(chunk)}\n\n".encode())
        self.wfile.flush()

    def log_message(self, *args):
        pass


server = HTTPServer(("127.0.0.1", 0), FakeStreamingServer)
threading.Thread(target=server.serve_forever, daemon=True).start()
client = OpenAI(api_key="sk-demo", base_url=f"http://127.0.0.1:{server.server_port}/v1")

start = time.perf_counter()
first_token_at = None
parts = []
usage = None

stream = client.chat.completions.create(
    model="gpt-5-mini",
    messages=[{"role": "user", "content": "What is the capital of France?"}],
    stream=True,
    stream_options={"include_usage": True},
)
for chunk in stream:
    if chunk.usage:
        usage = chunk.usage
    if chunk.choices and chunk.choices[0].delta.content:
        if first_token_at is None:
            first_token_at = time.perf_counter() - start
        parts.append(chunk.choices[0].delta.content)
        print(chunk.choices[0].delta.content, end="", flush=True)

total = time.perf_counter() - start
print()
print("chunks with text:", len(parts))
print("full text:", "".join(parts))
print("first token came well before the end:", first_token_at < total / 2)
print("total tokens:", usage.total_tokens)
server.shutdown()
```

Output (the first line appears word by word):

```text
Paris is the capital of France.
chunks with text: 6
full text: Paris is the capital of France.
first token came well before the end: True
total tokens: 20
```

### 7.2 Code explanation

- FakeStreamingServer replies with Content-Type text/event-stream and writes one data: line per chunk followed by data: [DONE] which is exactly the Chat Completions wire format.
- stream=True makes the SDK return an iterator of ChatCompletionChunk objects instead of one ChatCompletion.
- Each chunk holds text in choices[0].delta.content. Some chunks have no text so the code checks before printing.
- stream_options with include_usage adds a final chunk with empty choices and a usage object. Without it a Chat Completions stream reports no token usage.
- first_token_at is measured when the first text arrives. It is tiny compared with the total time which is the whole point of streaming.

### 7.3 Best coding practices

- Collect the deltas into a full string while you display them so you can save or post process the final answer.
- Close streams properly. Use the SDK's with block or let the loop finish.
- Handle errors that arrive mid stream and show the user that the answer was cut off.
- Ask for usage in the stream so cost tracking still works.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The openai and anthropic and google-genai SDKs all support streaming with iterators and async iterators.
- FastAPI's StreamingResponse and the sse-starlette package help you forward SSE from your own backend.
- httpx-sse can parse SSE streams when you call an API without an SDK.

### 8.2 Frameworks

Frontend toolkits such as the Vercel AI SDK provide hooks that read a streamed response and render text as it arrives. In plain JavaScript the browser fetch API can read a streamed body chunk by chunk.

### 8.3 Tools

curl with the -N flag turns off buffering so you can watch raw SSE events arrive in the terminal. Browser developer tools show the event stream of a request in the network tab.

### 8.4 When to use each

Stream any answer a person is waiting to read. Use a normal response for background jobs and for short structured outputs that your code needs complete before it can parse them. Use WebSockets from the next lesson when audio or messages must flow both ways at the same time.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Streaming dramatically improves perceived responsiveness for user-facing applications.
- It lets users start reading and reacting to a response before it fully finishes generating.

### 9.2 Drawbacks

- Code is more complex. You handle a sequence of events instead of one object.
- A connection can drop partway and leave a partial answer.
- Long lived connections need servers and proxies that allow them and do not buffer.
- Content checks such as moderation are harder because you show text before the full answer exists.

### 9.3 Trade-offs

Streaming trades some added implementation complexity for a dramatically more responsive pleasant user experience especially valuable for longer responses.

### 9.4 Common mistakes

- Assuming every chunk has text and crashing on chunks with an empty delta or empty choices.
- Forgetting include_usage on Chat Completions streams and losing token counts for billing.
- A proxy or server buffering the response so the user still waits for the full answer.
- Streaming structured JSON to code that tries to parse each partial chunk.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses streaming as the default for user-facing chat interfaces given its significant responsiveness benefit.

### 10.2 Optimization techniques

Use the SDK's streaming helpers instead of parsing SSE by hand. Keep prompts short and pick faster models when time to first token matters because a long prompt must be read before the first token can be produced.

### 10.3 Performance recommendations

Handle connection drops and errors gracefully mid-stream providing a clear fallback rather than leaving the user with a silently truncated response.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini API streams through a separate streamGenerateContent method. With the REST API you add alt=sse to get Server-Sent Events. The google-genai SDK exposes this as generate_content_stream.

### 11.2 OpenAI

OpenAI's Chat Completions API streams chunk objects over SSE and ends with data: [DONE]. Its Responses API streams typed semantic events such as response.output_text.delta and response.completed.

### 11.3 Meta

Servers that host open Llama models such as vLLM and Ollama's OpenAI compatible endpoint support stream=True with the same SSE chunk format as OpenAI Chat Completions so existing streaming client code keeps working.

### 11.4 Anthropic

The Claude Messages API streams named SSE events from message_start through content_block_delta to message_stop. It may also send ping events and error events in the middle of a stream which clients must handle.

### 11.5 Amazon

Amazon Bedrock offers ConverseStream and InvokeModelWithResponseStream. These use AWS's own event stream encoding which boto3 turns into an iterator of events.

### 11.6 Microsoft

Azure OpenAI supports the same stream parameter and SSE format as OpenAI. One difference is that its content filtering can run on streamed output and affect how chunks are delivered.

### 11.7 Production architecture

A typical production chat app streams from the provider to its backend and from the backend to the browser over SSE. It saves the joined text and usage when the stream ends and reports mid stream errors to the UI. It tracks time to first token and stream completion rate as key metrics.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small FastAPI endpoint that streams an LLM answer to the browser and saves the full answer when it finishes.

### 12.2 Step-by-step implementation

1. Start with the fake SSE server from section 7 so you can work without a key.
2. Write an async FastAPI route that calls the SDK with stream=True and yields each delta as an SSE data: line using StreamingResponse.
3. Collect the deltas and store the full text and usage when the stream ends.
4. Make the fake server stop halfway and send an error event to the browser so the UI can show it.
5. Switch base_url to the real provider and test with curl -N.

### 12.3 Production-ready approach

A production ready version uses async clients and disables proxy buffering on streaming routes. It sets sensible timeouts and records time to first token. It saves partial answers with a flag when a stream is interrupted.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a stream that works locally but arrives all at once in production because a reverse proxy such as Nginx buffers the response. Another is code that reads chunk.choices[0] on the final usage chunk where choices is empty and crashes at the very end.

### 13.2 Debugging techniques

Call the endpoint with curl -N and watch whether events arrive one by one. Log each event type during development. Check that the final event such as [DONE] or message_stop or response.completed actually arrives. If not the stream was cut.

### 13.3 Monitoring

Monitor time to first token and overall stream completion rate since these directly reflect the user-facing responsiveness of a streaming implementation.

### 13.4 Logging

Log streaming session starts completions and any errors supporting debugging of connection-related issues.

### 13.5 Security

Apply the same authentication and rate limiting protections to streaming connections as to standard API requests since they carry the same security considerations.

### 13.6 Cost optimization

Streaming does not change the price. You pay for the same input and output tokens either way. If a user stops reading you can close the stream early and the provider stops generating. Output tokens already generated are still billed.

---

## 14. Summary

### 14.1 Key takeaways

- Streaming sends a response in small pieces as it is generated using Server-Sent Events.
- It cuts time to first token and makes chat feel fast while total time stays about the same.
- Each provider has its own event format so use the SDK helpers where possible.
- Handle empty chunks and mid stream errors and ask for usage in the stream.

### 14.2 Important points to remember

- Collect the deltas so you still have the full answer at the end.
- Turn off buffering in proxies for streaming routes.
- The next lesson covers WebSockets for two way realtime connections.

### 14.3 Quick revision

Streaming APIs deliver a model's answer piece by piece over Server-Sent Events. Users see the first words almost immediately and the full text arrives at about the same time as before. Use SDK helpers and collect the deltas and handle mid stream errors. The next lesson covers WebSockets.

