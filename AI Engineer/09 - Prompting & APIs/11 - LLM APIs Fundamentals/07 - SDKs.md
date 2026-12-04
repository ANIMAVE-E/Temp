# SDKs

*AI Engineer › Prompting & APIs › LLM APIs Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/sdks

The previous lesson covered quotas. The last few lessons showed headers and keys and limits and status codes. This lesson covers SDKs which are the official libraries that handle all of those details for you so you can call an LLM API in a few lines of code.

![A raw HTTP request constructed by hand compared with an SDK providing a simple typed function call instead resulting in the same API call with far less code and fewer mistakes](../images/sdks/1785909982793-366074158.png)

*This is exactly what an SDK provides: turning a raw manually constructed HTTP request into a simple typed function call that does the same job with far less code.*

---

## 1. Introduction

### 1.1 What is it?

An SDK or software development kit is an official library from a provider that wraps its HTTP API in simple functions for one programming language. For Python the main ones are openai for OpenAI and anthropic for Claude and google-genai for Gemini.

Instead of building a URL and headers and a JSON body yourself you create a client object and call a method such as client.responses.create or client.messages.create. The SDK sends the HTTP request and returns a typed Python object.

### 1.2 Why does it exist?

Calling an LLM API by hand means repeating the same work everywhere. You must add the right auth header and serialise JSON and set timeouts and retry 429 and 5xx errors with backoff and parse the response and read streamed events. Every team that writes this by hand writes slightly different and slightly buggy versions. An SDK does it once and the provider tests it.

### 1.3 Why should you learn it?

Almost every LLM code sample and production app uses an SDK. Knowing what the SDK does underneath helps you configure it well. You can set retries and timeouts. You can point it at a different base URL. You can read raw headers when you need them. And you can understand its error types.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Using a pre-built furniture kit with clear instructions and matched parts is far easier than sourcing raw lumber and building the same piece entirely from scratch. An SDK provides that same pre-built well-matched convenience for calling an API.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building raw HTTP requests by hand kept running into subtle bugs around retry logic and response parsing. Switching to the provider's official SDK eliminated an entire category of these self-inflicted issues.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> What is an LLM API and API Architecture earlier in this module described the system behind the endpoint. Authentication and Rate Limiting and Quotas described the rules it enforces. An SDK is the practical tool that follows all of those rules for you on every call.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| SDK | An official library wrapping an API in simple language specific functions |
| Client object | The main object you create once such as OpenAI() or Anthropic(). It holds the key and settings and a connection pool |
| Typed response | A Python object with attributes such as completion.choices[0].message.content instead of a raw JSON dictionary |
| max_retries | How many times the SDK retries failed requests such as 429 and 5xx errors. The default is 2 in the OpenAI and Anthropic SDKs |
| timeout | How long the SDK waits for a response before giving up |
| base_url | The address the SDK sends requests to. Changing it lets the OpenAI SDK talk to any OpenAI compatible server |

### 3.2 Fundamental principles

Raw HTTP requests require manually handling every detail yourself. An official SDK instead handles authentication retries and formatting for you.

![Raw HTTP requests requiring manually handling every detail compared with an official SDK handling authentication retries and formatting for you](../images/sdks/1785909985238-290448834.png)

*This comparison shows exactly why using an official SDK is almost always preferable to constructing raw API requests by hand.*

### 3.3 Important components

- A client object created once and reused for every request.
- Resource methods that mirror API endpoints such as client.chat.completions.create and client.responses.create and client.messages.create.
- Typed request and response models built on Pydantic in the Python SDKs.
- Exception classes such as AuthenticationError and RateLimitError and APIConnectionError and APIStatusError.
- Built in retries and timeouts and streaming helpers and an async client such as AsyncOpenAI.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Install the provider's official SDK.
> - Call a simple documented function in your language.
> - The SDK handles authentication formatting and the network call.
> - A structured response is returned directly as a usable object.

### 4.2 Internal processing

When you call a method the SDK builds the URL from base_url and the endpoint path. It adds the API key header and a JSON body. It sends the request over a pooled HTTP connection. If the response is a 408 or 409 or 429 or 5xx error it waits and retries up to max_retries times using retry-after when present. Finally it turns the JSON into a typed object or raises a typed exception.

![Installing the provider's official SDK calling a simple documented function SDK handling authentication formatting and the network call structured response returned as a usable object](../images/sdks/1785909986860-937513340.png)

*This flow is exactly the simple reliable process an SDK provides on top of the more complex underlying API architecture.*

### 4.3 Data flow

A good SDK provides more than raw HTTP. It gives automatic retries and typed errors. It gives typed objects instead of raw JSON. And it supports streaming and structured outputs.

![What a good SDK provides beyond raw HTTP including automatic retries and error handling typed objects instead of raw JSON and built-in support for streaming and structured outputs](../images/sdks/1785909988643-37837947.png)

*These benefits together are exactly why nearly every developer prefers using an official SDK over hand-rolled HTTP requests.*

| Provider | Install | Client | Main call |
|---|---|---|---|
| OpenAI | pip install openai | OpenAI() reads OPENAI_API_KEY | client.responses.create(model=..., input=...) |
| Anthropic | pip install anthropic | Anthropic() reads ANTHROPIC_API_KEY | client.messages.create(model=..., max_tokens=..., messages=[...]) |
| Google Gemini | pip install google-genai | genai.Client() reads GEMINI_API_KEY | client.models.generate_content(model=..., contents=...) |

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A developer writing application code uses an SDK that wraps the underlying HTTP API in a clean interface. The SDK handles auth retries and serialization internally letting the developer work with simple typed function calls and objects.

![A developer writing application code SDK wrapping the underlying HTTP API in a clean interface SDK handling auth retries and serialization internally developer working with simple typed function calls](../images/sdks/1785909990261-874326009.png)

*This end-to-end view is exactly how an SDK simplifies working with the layered API architecture covered earlier in this module.*

### 5.2 Component interaction

- The next lesson covers REST APIs which is the HTTP style that SDKs wrap. Knowing it helps when you need to call an endpoint without an SDK.
- Authentication and API Keys earlier in this module explained the headers and environment variables that the SDK sets up for you.
- OpenAI APIs and Anthropic APIs and Google Gemini APIs in Modules 13 to 15 use these SDKs in depth.

### 5.3 Scalability considerations

The client keeps a pool of HTTP connections. Creating one client and reusing it avoids a new TLS handshake for every call. For high concurrency use the async clients such as AsyncOpenAI and AsyncAnthropic with asyncio so one process can wait on many requests at once.

### 5.4 Where it fits in production

Production applications almost universally use an official SDK for LLM API integration reserving raw HTTP requests for unusual unsupported edge cases.

---

## 6. Examples

### 6.1 Beginner example

Install the SDKs and set the keys as environment variables as shown in the API Keys lesson.

```bash
pip install openai anthropic
```

```python
from anthropic import Anthropic
from openai import OpenAI

openai_client = OpenAI()
anthropic_client = Anthropic()

openai_reply = openai_client.responses.create(
    model="gpt-5-mini",
    input="Explain an SDK in one line",
)
print("OpenAI:", openai_reply.output_text)

claude_reply = anthropic_client.messages.create(
    model="claude-sonnet-4-5",
    max_tokens=100,
    messages=[{"role": "user", "content": "Explain an SDK in one line"}],
)
print("Claude:", claude_reply.content[0].text)
```

Both clients find their keys on their own. The OpenAI Responses API returns output_text and Claude returns a list of content blocks where the first holds the text. These calls need real keys so no output is shown.

### 6.2 Intermediate example

SDKs also give you features that would be a lot of work by hand. Here the OpenAI SDK turns the model's answer straight into a Pydantic object. Structured outputs are covered in depth in Module 13 OpenAI APIs.

```python
from openai import OpenAI
from pydantic import BaseModel


class Ticket(BaseModel):
    category: str
    urgent: bool
    summary: str


client = OpenAI()
response = client.responses.parse(
    model="gpt-5-mini",
    input="Customer says: my UPI payment was debited twice and I need the money back today.",
    text_format=Ticket,
)
ticket = response.output_parsed
print(ticket.category, ticket.urgent, ticket.summary)
```

output_parsed is a Ticket instance. You never write JSON parsing or validation code yourself. This needs a real key so no output is shown.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production backend creates one AsyncOpenAI client at startup with max_retries set to 3 and a 30 second timeout. Every route reuses it. Errors are caught by type so RateLimitError triggers a polite busy message and AuthenticationError pages the on call engineer. The team never writes HTTP code for the provider.

---

## 7. Code Implementation

### 7.1 Complete implementation

This example runs the real OpenAI SDK against a tiny fake server on your own machine so it needs no key and no internet. The fake server returns 429 on the first call and a normal answer on the second. Watch the SDK retry on its own and return a typed object.

```python
import json
import threading
from http.server import BaseHTTPRequestHandler, HTTPServer

from openai import OpenAI

attempts = []


class FakeOpenAI(BaseHTTPRequestHandler):
    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        attempts.append(self.headers["Authorization"][:10])
        if len(attempts) == 1:
            self.reply(429, {"error": {"message": "Rate limit reached", "type": "requests", "code": "rate_limit_exceeded"}}, {"retry-after": "1"})
            return
        self.reply(200, {
            "id": "chatcmpl-demo",
            "object": "chat.completion",
            "created": 0,
            "model": body["model"],
            "choices": [{"index": 0, "message": {"role": "assistant", "content": "Paris"}, "finish_reason": "stop"}],
            "usage": {"prompt_tokens": 14, "completion_tokens": 1, "total_tokens": 15},
        })

    def reply(self, status, payload, headers=None):
        data = json.dumps(payload).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        for name, value in (headers or {}).items():
            self.send_header(name, value)
        self.end_headers()
        self.wfile.write(data)

    def log_message(self, *args):
        pass


server = HTTPServer(("127.0.0.1", 0), FakeOpenAI)
threading.Thread(target=server.serve_forever, daemon=True).start()

client = OpenAI(api_key="sk-demo-key", base_url=f"http://127.0.0.1:{server.server_port}/v1")
completion = client.chat.completions.create(
    model="gpt-5-mini",
    messages=[{"role": "user", "content": "What is the capital of France?"}],
)

print("HTTP attempts made by the SDK:", len(attempts))
print("auth header sent:", attempts[0] + "...")
print("response type:", type(completion).__name__)
print("answer:", completion.choices[0].message.content)
print("tokens used:", completion.usage.total_tokens)
server.shutdown()
```

Output:

```text
HTTP attempts made by the SDK: 2
auth header sent: Bearer sk-...
response type: ChatCompletion
answer: Paris
tokens used: 15
```

### 7.2 Code explanation

- FakeOpenAI is a small HTTP server that copies the shape of the chat completions endpoint. Its first reply is 429 with retry-after set to 1 second.
- base_url points the real OpenAI client at that server. The same setting is how you use the OpenAI SDK with OpenAI compatible servers such as Ollama or vLLM later in this course.
- The SDK retried after the 429 without any code from us so the server saw two attempts.
- The auth header shows the SDK added Authorization Bearer with the key for us.
- completion is a ChatCompletion object so you read completion.choices[0].message.content and completion.usage.total_tokens as attributes.

### 7.3 Best coding practices

- Create one client per process and reuse it.
- Set timeout and max_retries on the client to match your app instead of relying on the defaults.
- Catch specific exceptions such as RateLimitError and APIConnectionError instead of a bare except.
- Pin the SDK version in requirements.txt and read the changelog before upgrading.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- openai and anthropic and google-genai are the official Python SDKs for the three biggest providers. Each also has a JavaScript or TypeScript version.
- boto3 is the AWS SDK used for Amazon Bedrock.
- LiteLLM gives one OpenAI style interface across many providers. It is covered in Module 21 Frameworks & Tools.

### 8.2 Frameworks

LangChain builds on top of provider SDKs to offer chains and agents and tool calling with one interface. It is covered in Module 21 Frameworks & Tools of this course.

### 8.3 Tools

Use pip or uv to install SDKs and pin their versions. The OpenAI SDK also installs an openai command line tool which is handy for quick tests from the terminal.

### 8.4 When to use each

Use the official SDK for nearly all application code. Use raw HTTP only when no SDK exists for your language or when you need a brand new endpoint before the SDK supports it. Use LiteLLM or LangChain when you deliberately want to switch between providers.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- An SDK dramatically reduces the amount of boilerplate code needed to integrate an LLM API.
- It provides built-in reliability features like retries that would otherwise need to be written manually.

### 9.2 Drawbacks

- An SDK adds a dependency that must be updated and tested.
- Major versions sometimes rename methods so old tutorials break. Code written for the old openai.ChatCompletion.create stopped working when the SDK moved to client objects.
- Each provider's SDK has a different shape so switching providers means changing code.

### 9.3 Trade-offs

SDKs trade a small dependency management overhead for dramatically reduced boilerplate and improved reliability compared to raw HTTP requests.

### 9.4 Common mistakes

- Creating a new client inside every function call which wastes connections.
- Copying old tutorial code such as openai.ChatCompletion.create that no longer exists in current SDK versions.
- Wrapping SDK calls in your own retry loop on top of the SDK retries so one failure turns into many requests.
- Not pinning the SDK version so a deploy picks up a breaking change.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses the official provider SDK as the default integration method for any application calling an LLM API.

### 10.2 Optimization techniques

Use SDK features such as streaming and structured outputs and the async client instead of reimplementing them. Use with_raw_response when you need headers such as rate limit information without giving up typed objects.

### 10.3 Performance recommendations

Reuse a single SDK client instance across requests where possible rather than creating a new one for every call for better connection efficiency.

---

## 11. Real Company Usage

### 11.1 Google

Google's current Gemini SDK is google-genai for Python with matching SDKs for JavaScript and Go and Java. The same client can talk to the Gemini Developer API or to Vertex AI by changing its settings. It replaced the older google-generativeai package.

### 11.2 OpenAI

OpenAI's openai packages for Python and JavaScript are generated from its OpenAPI specification. They include built in retries with a default of 2 and typed errors and an async client and helpers for streaming and structured outputs.

### 11.3 Meta

Most hosts of open Llama models such as Groq and Together AI and vLLM servers expose an OpenAI compatible API. That means you can often use the openai SDK with a different base_url instead of learning a new library.

### 11.4 Anthropic

Anthropic publishes the anthropic SDK for Python and TypeScript and other languages with the same pattern of a client and messages.create and typed errors and automatic retries. Its Python SDK also has clients for Claude on Amazon Bedrock and Google Vertex AI.

### 11.5 Amazon

Amazon Bedrock is called through the general AWS SDK such as boto3 for Python. The bedrock-runtime client offers the Converse API which gives one request shape for many model providers.

### 11.6 Microsoft

Azure OpenAI can be called with the official openai Python SDK by pointing it at your Azure endpoint. The SDK includes an AzureOpenAI client for this.

### 11.7 Production architecture

A typical production setup pins the SDK version and creates one configured client at startup with sensible timeouts and retries. It catches SDK exceptions by type and logs request IDs. Upgrades go through a staging environment first.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small command line assistant that calls a real LLM through the official SDK and handles errors properly.

### 12.2 Step-by-step implementation

1. Install openai or anthropic and set the API key in a .env file.
2. Create one client with timeout=30 and max_retries=3.
3. Read a question from the terminal and send it with the SDK and print the answer and the token usage.
4. Catch AuthenticationError and RateLimitError and APIConnectionError separately with clear messages.
5. Run the fake server example from section 7 with your client settings to see the retries happen.

### 12.3 Production-ready approach

A production ready version uses the async client and pins the SDK version. It logs request IDs and token usage for every call and wraps the SDK in a thin module of your own so the rest of the app does not depend on one provider's shapes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A very common bug is running tutorial code written for an old SDK version. Calls such as openai.ChatCompletion.create were removed when the OpenAI SDK moved to client objects and they now fail with an error that points you to the migration guide. Another is mixing up the response shapes so code reads output_text from a Chat Completions response.

### 13.2 Debugging techniques

Print the installed version with pip show openai and compare it with the docs you are reading. Turn on debug logging with the OPENAI_LOG=debug or ANTHROPIC_LOG=debug environment variable to see the exact requests and retries.

### 13.3 Monitoring

Monitor for SDK-level errors distinctly from application logic errors since the SDK typically surfaces clear specific error types.

### 13.4 Logging

Log SDK version alongside application errors making it easier to correlate an issue with a specific dependency version.

### 13.5 Security

Keep the SDK updated to receive security patches and never bypass its built-in authentication handling with manual insecure alternatives.

### 13.6 Cost optimization

SDK retries are limited and use backoff so a failure does not turn into a flood of billed retries. Do not add your own retry loop on top unless you lower max_retries to match.

---

## 14. Summary

### 14.1 Key takeaways

- An SDK is an official library that wraps an LLM API in simple typed functions.
- It adds the auth header and retries 429 and 5xx errors and parses responses into typed objects.
- Create one client and reuse it and configure timeout and max_retries.
- base_url lets the OpenAI SDK talk to any OpenAI compatible server.

### 14.2 Important points to remember

- Prefer the official SDK over raw HTTP in almost all cases.
- Pin and update the SDK deliberately because old tutorial code may use removed APIs.
- The next lesson covers REST APIs which is the HTTP standard that SDKs wrap.

### 14.3 Quick revision

An SDK is an official library wrapping an LLM API in simple typed functions handling authentication retries and parsing to dramatically reduce boilerplate code. The next lesson covers REST APIs the underlying HTTP standard most LLM APIs are built on.

