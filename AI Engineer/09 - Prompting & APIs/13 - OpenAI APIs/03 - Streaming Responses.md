# Streaming Responses

*AI Engineer › Prompting & APIs › OpenAI APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/streaming-responses

The previous lessons covered Chat Completions and the Responses API. Both return the whole answer at the end by default. This lesson applies the streaming APIs idea from the LLM APIs Fundamentals module to OpenAI. You will see exactly what arrives on the wire and how to read it with the Python SDK for both APIs.

![A chat completions or Responses API request with the stream flag set to true resulting in tokens arriving incrementally as separate chunks](../images/streaming-responses/1785911319175-589249318.png)

*This is exactly what streaming responses means for OpenAI: setting a stream flag on the request and receiving generated tokens incrementally as separate chunks.*

---

## 1. Introduction

### 1.1 What is it?

Streaming means asking the API to send the answer in small pieces while the model is still generating it. You set stream=True on the request. The server keeps the HTTP connection open and sends a series of server sent events. Each event carries a few new characters (a delta) or a status change. Your code shows each piece as it arrives.

### 1.2 Why does it exist?

A model generates text token by token. A 500 word answer can take 10 seconds or more. Without streaming the user stares at a spinner for all of it. With streaming the first words usually appear within a second or two. The total time is about the same but it feels much faster because the user can start reading at once.

### 1.3 Why should you learn it?

Almost every chat interface streams. The details differ between the two OpenAI APIs. Chat Completions sends chunk objects with a delta field. The Responses API sends named events such as response.output_text.delta. Mixing them up or missing the final event are common bugs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of live cricket commentary versus reading the match report next morning. The report is complete but you wait hours. The commentary arrives ball by ball and you follow the match as it happens. A streamed response is ball by ball commentary from the model. The last event is the final scorecard with the result and the token count.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An ed tech company's doubt solving bot gave long step by step solutions. Without streaming students waited 12 to 15 seconds and many tapped refresh which sent the request again and doubled the cost. After turning on streaming the first line appeared in about a second. Refreshes dropped and so did duplicate requests.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The streaming APIs lesson explained the general idea and server sent events. This lesson covers the exact OpenAI formats. You need them to assemble the full text correctly and to know when the stream has finished and to get token usage which arrives only at the end.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| stream=True | The request option that turns on streaming for both Chat Completions and the Responses API |
| Server sent events (SSE) | A simple HTTP format where the server sends lines starting with data: over one open connection |
| Chunk | In Chat Completions one chat.completion.chunk object with choices[0].delta |
| Delta | The new piece of text in a chunk or event. You join deltas to build the full answer |
| Semantic event | In the Responses API a typed event such as response.output_text.delta or response.completed |
| Time to first token (TTFT) | How long until the first piece of text arrives. This is what the user feels |

### 3.2 Fundamental principles

Without streaming the client sends a request and waits for one JSON body with the complete answer. With streaming the response header says text/event-stream and the body arrives as many small events. In Chat Completions the stream ends with a special line data: [DONE]. In the Responses API the last useful event is response.completed (or response.incomplete or response.failed) which also carries the full response object.

![Non-streaming waiting for the complete response in one payload compared with streaming receiving chunks progressively via server-sent events](../images/streaming-responses/1785911321253-137275884.png)

*This comparison shows exactly the mechanism OpenAI uses to deliver a response progressively rather than all at once.*

### 3.3 Important components

- Chat Completions chunks: each has choices[0].delta.content (often None for the first and last chunks) and a finish_reason that is set only on the last content chunk.
- Chat Completions usage: only sent if you pass stream_options={"include_usage": True}. It arrives in one extra final chunk whose choices list is empty.
- Responses API events: response.created then response.output_text.delta events then response.output_text.done and finally response.completed with usage.
- Tool calls stream too. Chat Completions sends tool call arguments as deltas and the Responses API sends response.function_call_arguments.delta events.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Send the request with stream=True.
> - Loop over the stream object the SDK returns.
> - For each chunk or text delta event append the new text and show it.
> - Watch for the end: finish_reason in Chat Completions or response.completed in the Responses API.
> - Read usage from the final chunk or the completed event and log it.
> - Handle errors or a dropped connection by showing what you have and offering a retry.

### 4.2 Internal processing

On the wire a Chat Completions stream is plain text. Each event is one line that starts with data: followed by a JSON chunk and then a blank line. The SDK reads these lines and turns each into a ChatCompletionChunk object. It stops at data: [DONE]. You rarely need to parse SSE yourself. When you do (for example in a browser with fetch) remember that one network read can hold half an event so you must buffer until the blank line.

![Setting stream to true in the API request server sending response chunks as server-sent events client reading each event and extracting the token delta full response assembled progressively](../images/streaming-responses/1785911322923-909811421.png)

*This flow is exactly the specific concrete mechanics behind OpenAI's streaming response implementation.*

### 4.3 Data flow

The Responses API sends richer events. Besides text deltas you get events when an output item starts and ends and when a web search starts and finishes and when reasoning summaries arrive. This lets a UI show messages such as Searching the web while it waits. If you only want text listen for response.output_text.delta and the final completed event and ignore the rest.

![Specific details of OpenAI's streaming implementation including each chunk containing a delta not the full text a final chunk signaling completion and the SDK providing a convenient iterator over chunks](../images/streaming-responses/1785911324734-682785200.png)

*Understanding these specific details is exactly what a developer needs to correctly handle streaming responses from OpenAI's API.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a web app the browser does not call OpenAI directly because that would expose your API key. Your backend opens the stream to OpenAI and forwards each text delta to the browser. It does this over its own SSE response or a WebSocket. FastAPI's StreamingResponse is a common way to do it in Python.

![An OpenAI-based chat application needing a responsive UI request sent with stream set to true SDK iterator yielding each token delta as it arrives UI updating progressively displaying text as it generates](../images/streaming-responses/1785911326443-890361982.png)

*This end-to-end view is exactly how OpenAI's specific streaming implementation fits into a real responsive chat application.*

### 5.2 Component interaction

- It applies the streaming APIs lesson from the LLM APIs Fundamentals module to OpenAI's exact formats.
- It works with both Chat Completions and the Responses API from the previous two lessons.
- The next lesson covers structured outputs. Structured JSON can also be streamed but you can only parse it fully once the stream completes.

### 5.3 Scalability considerations

Each stream holds an HTTP connection open for the length of the answer. A server that forwards streams to many users must handle many long lived connections at once. Async code (AsyncOpenAI with async for) handles this far better than one thread per request. Also set proxy and load balancer timeouts high enough that long streams are not cut off.

### 5.4 Where it fits in production

Use streaming for anything a person waits on such as chat and writing help and code assistants. Skip it for background jobs where code needs the whole answer anyway such as extraction pipelines and batch scoring.

---

## 6. Examples

### 6.1 Beginner example

Here is the simplest Chat Completions stream. Each chunk may have no content (the first chunk carries only the role and the last one only the finish_reason) so the code checks before printing.

```python
from openai import OpenAI

client = OpenAI()

stream = client.chat.completions.create(
    model="gpt-5-mini",
    messages=[{"role": "user", "content": "Explain recursion to a first year student in 5 lines."}],
    stream=True,
)

for chunk in stream:
    if chunk.choices and chunk.choices[0].delta.content:
        print(chunk.choices[0].delta.content, end="", flush=True)
print()
```

The answer appears a few words at a time and then the loop ends. The text will vary from run to run.

### 6.2 Intermediate example

Here is the same idea with the Responses API. You loop over typed events and pick the ones you care about. The final response.completed event gives you the status and token usage. The code also handles response.incomplete (for example when max_output_tokens is reached) and failures.

```python
from openai import OpenAI

client = OpenAI()

stream = client.responses.create(
    model="gpt-5-mini",
    input="Write a four line poem about Mumbai rains.",
    stream=True,
)

for event in stream:
    if event.type == "response.output_text.delta":
        print(event.delta, end="", flush=True)
    elif event.type == "response.completed":
        print("\nstatus:", event.response.status)
        print("output tokens:", event.response.usage.output_tokens)
    elif event.type == "response.incomplete":
        print("\nstopped early:", event.response.incomplete_details)
    elif event.type in ("response.failed", "error"):
        print("\nstream failed:", event)
```

The SDK also has a helper. client.responses.stream(...) used in a with block gives the same events and a get_final_response() method that returns the assembled response at the end.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A coding help site in Bengaluru streams answers from the Responses API through a FastAPI backend. The backend forwards every response.output_text.delta to the browser over SSE. It shows a Searching docs badge when a file_search event arrives. It logs time to first token and usage from response.completed. If the browser disconnects the backend stops reading so it does not keep a stream open for nobody.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a full streaming consumer for Chat Completions that collects the text and the finish_reason and the token usage. To run offline the code plugs a fake server into the real SDK through httpx.MockTransport. The fake sends real SSE lines in the same order OpenAI uses: a role chunk then content chunks then a finish chunk then a usage chunk with no choices and then data: [DONE].

```python
import json

import httpx
from openai import OpenAI


def sse(payload):
    return f"data: {json.dumps(payload)}\n\n"


def fake_streaming_api(request):
    words = ["Paris ", "is ", "the ", "capital ", "of ", "France."]
    base = {"id": "chatcmpl-demo", "object": "chat.completion.chunk", "created": 0, "model": "fake-model"}
    body = sse({**base, "choices": [{"index": 0, "delta": {"role": "assistant", "content": ""}, "finish_reason": None}]})
    for word in words:
        body += sse({**base, "choices": [{"index": 0, "delta": {"content": word}, "finish_reason": None}]})
    body += sse({**base, "choices": [{"index": 0, "delta": {}, "finish_reason": "stop"}]})
    body += sse({**base, "choices": [], "usage": {"prompt_tokens": 12, "completion_tokens": 6, "total_tokens": 18}})
    body += "data: [DONE]\n\n"
    print("first raw SSE line:", body.splitlines()[0][:60], "...")
    return httpx.Response(200, headers={"content-type": "text/event-stream"}, content=body.encode())


client = OpenAI(
    api_key="test-key",
    base_url="http://fake.local/v1",
    http_client=httpx.Client(transport=httpx.MockTransport(fake_streaming_api)),
)

stream = client.chat.completions.create(
    model="gpt-5-mini",
    messages=[{"role": "user", "content": "What is the capital of France?"}],
    stream=True,
    stream_options={"include_usage": True},
)

parts = []
finish_reason = None
usage = None
for chunk in stream:
    if chunk.usage:
        usage = chunk.usage
    if not chunk.choices:
        continue
    choice = chunk.choices[0]
    if choice.delta.content:
        parts.append(choice.delta.content)
        print(choice.delta.content, end="", flush=True)
    if choice.finish_reason:
        finish_reason = choice.finish_reason

print()
print("full text:", "".join(parts))
print("finish_reason:", finish_reason, "| total tokens:", usage.total_tokens)
```

Output:

```text
first raw SSE line: data: {"id": "chatcmpl-demo", "object": "chat.completion.chu ...
Paris is the capital of France.
full text: Paris is the capital of France.
finish_reason: stop | total tokens: 18
```

### 7.2 Code explanation

- fake_streaming_api builds the body exactly as SSE: each event is data: plus JSON plus a blank line and the stream ends with data: [DONE].
- stream_options include_usage makes the server add a last chunk with usage and an empty choices list. The loop checks chunk.usage first and then skips chunks with no choices.
- Content is appended only when delta.content is not empty because the role chunk and the finish chunk carry no text.
- finish_reason is saved when it appears so the code knows whether the answer ended normally or was cut off at length.
- To use the real API remove base_url and http_client and set OPENAI_API_KEY.

### 7.3 Best coding practices

- Use the SDK's stream iterator instead of parsing SSE by hand.
- Guard against empty deltas and empty choices lists.
- Turn on include_usage for Chat Completions or read usage from response.completed so streamed calls are counted in cost reports.
- Keep the partial text if the stream breaks and tell the user the answer was interrupted.
- Use AsyncOpenAI in async web servers.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official openai Python and JavaScript SDKs which turn SSE into chunk and event objects.
- FastAPI StreamingResponse or sse-starlette for forwarding streams from your backend to the browser.
- The browser EventSource API or fetch with a ReadableStream reader on the frontend.

### 8.2 Frameworks

Frameworks also stream. LangChain chat models have a stream method and LangGraph can stream tokens and node updates. The Vercel AI SDK is popular on the JavaScript side for streaming into React apps.

### 8.3 Tools

Use curl with the -N flag to see the raw events from the API. Browser developer tools show streamed responses under the network tab which helps when a frontend shows nothing.

### 8.4 When to use each

Stream for every user facing chat or writing feature. Do not stream for backend jobs that need the complete text or JSON before they can continue. For structured output you can stream to show progress but parse only at the end.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Users see the first words in about a second instead of waiting for the whole answer.
- Long answers no longer risk client side timeouts while waiting for one big body.
- The Responses API events let you show progress for tool calls and searches.

### 9.2 Drawbacks

- More code than a single response because you must assemble deltas and catch the end event.
- Token usage arrives only at the end and only if you ask for it in Chat Completions.
- Content moderation on the full text can only run after the stream ends unless you check partial text.
- Long open connections need suitable proxy and load balancer timeouts.

### 9.3 Trade-offs

Streaming adds some code and connection handling in return for a much faster feeling product. The token cost is the same as a normal request.

### 9.4 Common mistakes

- Printing delta.content without checking for None which prints None or crashes on concatenation.
- Reading chunk.choices[0] on the final usage chunk whose choices list is empty.
- Forgetting include_usage so streamed calls show zero tokens in your cost logs.
- Calling OpenAI from the browser to stream directly and exposing the API key.
- Treating the stream as finished when the connection closes without a finish_reason or completed event.

---

## 10. Best Practices

### 10.1 Industry standards

Production chat apps stream by default. The common pattern is backend to OpenAI streaming and backend to browser streaming over SSE with usage logged from the final event.

### 10.2 Optimization techniques

Send text deltas to the browser as they arrive with no extra buffering. Batch very small deltas only if your UI updates are expensive. Measure time to first token separately from total time.

### 10.3 Performance recommendations

Use async clients and set long enough read timeouts. Make sure proxies such as Nginx do not buffer the stream. Nginx buffers by default which makes a streamed reply arrive all at once.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's API reference documents stream=True for both APIs. Chat Completions streams chat.completion.chunk objects ending with data: [DONE]. The Responses API streams typed events such as response.output_text.delta and response.completed.

### 11.2 Anthropic

Anthropic's Messages API also streams over SSE with named events such as message_start and content_block_delta and message_stop. The Anthropic APIs module covers it in its own streaming lesson.

### 11.3 Google

The Gemini API has a separate streamGenerateContent method that returns partial responses. Its OpenAI compatible endpoint accepts stream=True in the Chat Completions format.

### 11.4 Open source servers

vLLM and Ollama and llama.cpp's server stream in the OpenAI Chat Completions chunk format. The same client code in section 7 works against them by changing base_url.

### 11.5 Vercel

Vercel's open source AI SDK provides helpers to stream model output into React and Next.js apps. It is widely used to build chat UIs on top of OpenAI and other providers.

### 11.6 Microsoft

Azure OpenAI supports streaming with the same chunk and event formats so the same SDK code works against an Azure endpoint.

### 11.7 Production architecture

A typical production setup has a backend that opens an async stream to OpenAI and forwards text deltas to the browser over SSE. It records time to first token and total time and usage from the final event and handles disconnects on both sides.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small streaming chat endpoint with FastAPI that forwards OpenAI deltas to the browser.

### 12.2 Step-by-step implementation

1. Create a FastAPI POST /chat endpoint that returns a StreamingResponse with media type text/event-stream.
2. Inside a generator call the OpenAI SDK with stream=True and yield each text delta as an SSE line.
3. Add stream_options include_usage (or read response.completed) and log usage at the end.
4. Write a small HTML page that reads the stream with fetch and appends text as it arrives.
5. Test it offline first by pointing the client at the fake streaming server from section 7.

### 12.3 Production-ready approach

A production ready version uses AsyncOpenAI and handles client disconnects and stream errors. It logs time to first token and usage and sets proxy buffering off for the streaming route.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a crash on the empty choices list in the final usage chunk and text that shows None in the middle. Another is a reply that appears all at once because a proxy buffered the stream.

### 13.2 Debugging techniques

Use curl -N against your own endpoint to check whether events arrive one by one. If they do then the problem is in the frontend. If they arrive together look for buffering in your server or proxy.

### 13.3 Monitoring

Track time to first token and total stream time and the share of streams that end without a completed event. Users judge speed mostly by time to first token.

### 13.4 Logging

Log one line per stream with the request id and model and time to first token and total time and usage and how the stream ended. Do not log every delta in production.

### 13.5 Security

Keep the API key on the server. Apply your output filters to the assembled text and decide whether to show partial text before checks finish. For sensitive apps check text in small batches as it streams.

### 13.6 Cost optimization

Streaming does not change the price of tokens. The cost risk is double requests from users who refresh while waiting. Streaming reduces that. Always record usage from the final event so streamed calls appear in your cost reports.

---

## 14. Summary

### 14.1 Key takeaways

- Set stream=True to receive the answer as server sent events while it is generated.
- Chat Completions sends chunks with delta.content and ends with data: [DONE]. The Responses API sends typed events and ends with response.completed.
- Usage arrives at the end: with include_usage in Chat Completions or in the completed event in the Responses API.

### 14.2 Important points to remember

- Check for empty deltas and empty choices.
- Stream through your backend and never expose the API key in the browser.
- Turn off proxy buffering for streaming routes.
- The next lesson covers structured outputs which make the model reply in JSON that matches your schema.

### 14.3 Quick revision

Streaming sends the answer as it is generated so users see text quickly. Join the deltas and watch for the final event and record usage. The next lesson covers structured outputs.

