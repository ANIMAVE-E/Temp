# REST APIs

*AI Engineer › Prompting & APIs › LLM APIs Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/rest-apis

The previous lesson covered SDKs the convenient layer on top of an API. This lesson covers REST APIs the underlying HTTP-based standard most LLM APIs and SDKs themselves are actually built on.

![A standard HTTP request with a method URL and body the server responding with a standard HTTP status and body resulting in a predictable widely understood communication pattern](../images/rest-apis/1785910080763-61377588.png)

*This is exactly what REST provides: a predictable widely understood pattern for how a client and server communicate over standard HTTP.*

---

## 1. Introduction

### 1.1 What is it?

REST short for Representational State Transfer is an architectural style for building APIs on top of HTTP. A REST API exposes resources at URLs such as /v1/models or /v1/messages. Clients act on them with standard HTTP methods such as GET to read and POST to create. Data travels as JSON and the result is reported with a standard HTTP status code.

Nearly every LLM API is a REST style API. Asking a model a question is a POST of a JSON body to an endpoint like https://api.openai.com/v1/chat/completions or https://api.anthropic.com/v1/messages. The answer comes back as JSON.

### 1.2 Why does it exist?

If every API invented its own rules each integration would need new tools and new learning. REST reuses what the web already has. That means HTTP methods and URLs and headers and status codes and JSON. So any language with an HTTP library can call any REST API and tools such as curl and Postman work with all of them.

### 1.3 Why should you learn it?

The SDK from the previous lesson is a wrapper over these REST calls. When something breaks you will read raw requests and status codes and error JSON. Some languages and tools have no official SDK. New endpoints sometimes appear in the HTTP docs before SDKs support them. In those cases you call the REST API directly.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Standardized electrical outlets let any compatible device plug in and work reliably rather than every appliance needing its own unique connector. REST provides that same kind of standardized interoperable connection pattern for web APIs.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A developer new to a team quickly understood how to call a new internal API because it followed standard REST conventions they already knew from working with other systems. A custom non-standard protocol would have required learning entirely new rules.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> SDKs covered in the previous lesson provide a convenient wrapper. REST is the underlying standard that wrapper is actually built around worth understanding for anyone debugging or working close to the raw API.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| REST | An architectural style for building APIs on HTTP using resources and standard methods |
| Resource | A thing the API exposes such as a model or a file or a batch job identified by a URL |
| Endpoint | A specific method and URL pair such as POST /v1/messages |
| HTTP method | A verb like GET or POST or DELETE that says what action is requested |
| Status code | A three digit number in the response. 2xx means success and 4xx means a client mistake and 5xx means a server problem |
| Stateless | Each request carries everything the server needs. The server does not remember earlier requests |

### 3.2 Fundamental principles

A custom protocol has every API define its own unique rules. REST instead offers a shared standard set of HTTP-based conventions.

![A custom protocol having every API define its own unique rules compared with REST offering a shared standard set of HTTP-based conventions](../images/rest-apis/1785910083344-456046015.png)

*This comparison shows exactly why REST has become the dominant standard: shared conventions make integration dramatically easier than custom one-off protocols.*

### 3.3 Important components

- HTTP methods. LLM APIs mostly use POST to generate and GET to list or fetch and DELETE to remove resources such as files.
- Endpoints that name resources such as /v1/models and /v1/files and /v1/batches.
- Headers for authentication and content type and API version.
- A JSON request body and a JSON response body.
- Status codes and a JSON error object when something fails. Methods and headers and status codes are covered in depth in Module 12 API Request & Response.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client sends an HTTP request to a specific endpoint.
> - The request uses a standard method like POST.
> - The server processes the request and generates a response.
> - The response is returned with a standard status code and JSON body.

### 4.2 Internal processing

For an LLM call the request line is POST with the endpoint URL. Headers carry the API key and Content-Type: application/json. The body holds the model name and the messages and settings like max_tokens. The server answers with a status code and a JSON body holding the generated text and token usage. If anything is wrong you get a 4xx or 5xx code and a JSON error object instead.

![Client sending an HTTP request to a specific endpoint using a standard method like POST server processing and generating a response response returned with standard status code and JSON body](../images/rest-apis/1785910084892-543341152.png)

*This flow is exactly the standard REST pattern underlying nearly every LLM API call made in practice whether through an SDK or directly.*

### 4.3 Data flow

Statelessness has a big practical effect on chat apps. A Chat Completions or Messages request does not remember your earlier turns. To continue a conversation you send the whole history again in the messages list on every request. That is why long chats cost more input tokens each turn.

```json
{
  "model": "gpt-5-mini",
  "messages": [
    {"role": "user", "content": "My name is Priya"},
    {"role": "assistant", "content": "Nice to meet you Priya"},
    {"role": "user", "content": "What is my name?"}
  ]
}
```

Some newer endpoints such as the OpenAI Responses API can store conversation state on the server and continue from a previous response ID. That is a deliberate exception to plain REST statelessness and is covered in Module 13.

![Core REST principles including standard HTTP methods like GET and POST resources identified by URLs and structured data typically JSON](../images/rest-apis/1785910086476-525003728.png)

*Understanding these principles together is exactly what makes it possible to work confidently with a REST-based LLM API even without an SDK.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A client application making an API request follows standard REST conventions for method and format. The server processes it using those same shared understood conventions producing predictable interoperable communication across any REST-based system.

![A client application making an API request following standard REST conventions server processing it using the same shared conventions predictable interoperable communication across any REST-based system](../images/rest-apis/1785910088034-904680600.png)

*This end-to-end view is exactly why REST has become the standard foundation nearly every modern web API including LLM APIs is built on.*

### 5.2 Component interaction

- The previous lesson SDKs showed the wrapper that builds these REST requests for you.
- The next lesson Streaming APIs shows how the same POST request can return the answer piece by piece instead of all at once.
- Module 12 API Request & Response goes deeper into HTTP methods and headers and request and response bodies and status codes.

### 5.3 Scalability considerations

Because each request is self contained any server behind the load balancer can handle it. That is what lets providers spread traffic across many machines as shown in the API Architecture lesson. The cost for you is that long conversations resend more data every turn.

### 5.4 Where it fits in production

Nearly every LLM provider exposes a REST style HTTP API. The OpenAI and Anthropic APIs use POST with JSON bodies. Gemini uses REST URLs with a custom method suffix such as models/gemini-2.5-flash:generateContent. Realtime voice APIs add WebSockets which are covered later in this module.

---

## 6. Examples

### 6.1 Beginner example

The quickest REST call is a GET with curl. This lists the models your key can use.

```bash
curl https://api.openai.com/v1/models \
  -H "Authorization: Bearer $OPENAI_API_KEY"
```

The response is a JSON object with a data list of model objects. Anthropic has the same style of endpoint at GET https://api.anthropic.com/v1/models with its x-api-key and anthropic-version headers.

### 6.2 Intermediate example

Here is a full POST to the Anthropic Messages API using the requests library and no SDK. It needs a real key so no output is shown.

```python
import os

import requests

response = requests.post(
    "https://api.anthropic.com/v1/messages",
    headers={
        "x-api-key": os.environ["ANTHROPIC_API_KEY"],
        "anthropic-version": "2023-06-01",
        "content-type": "application/json",
    },
    json={
        "model": "claude-sonnet-4-5",
        "max_tokens": 200,
        "messages": [{"role": "user", "content": "Explain REST in one line"}],
    },
    timeout=60,
)
response.raise_for_status()
data = response.json()
print(data["content"][0]["text"])
print("input tokens:", data["usage"]["input_tokens"], "output tokens:", data["usage"]["output_tokens"])
```

raise_for_status turns a 4xx or 5xx code into a Python exception. Without an SDK you also have to add retries and timeouts yourself which is why SDKs are the normal choice in application code.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team saw random 400 errors from their LLM integration. Turning on request logging showed that one code path sent max_tokens as a string instead of a number. Reading the raw JSON body and the error message pointed to the exact field. Knowing how REST requests are built made a confusing bug a five minute fix.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script starts a tiny fake LLM server on your machine and calls it with plain HTTP using requests. It shows a GET and a successful POST and the 401 and 404 status codes. It runs without a key or internet.

```python
import json
import threading
from http.server import BaseHTTPRequestHandler, HTTPServer

import requests


class FakeLLMServer(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/v1/models":
            self.reply(200, {"object": "list", "data": [{"id": "demo-small"}, {"id": "demo-large"}]})
        else:
            self.reply(404, {"error": {"message": "Unknown endpoint"}})

    def do_POST(self):
        if self.headers.get("Authorization") != "Bearer sk-demo":
            self.reply(401, {"error": {"message": "Invalid API key"}})
            return
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        question = body["messages"][-1]["content"]
        self.reply(200, {
            "model": body["model"],
            "choices": [{"message": {"role": "assistant", "content": f"You asked: {question}"}}],
            "usage": {"prompt_tokens": 9, "completion_tokens": 4, "total_tokens": 13},
        })

    def reply(self, status, payload):
        data = json.dumps(payload).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def log_message(self, *args):
        pass


server = HTTPServer(("127.0.0.1", 0), FakeLLMServer)
threading.Thread(target=server.serve_forever, daemon=True).start()
base = f"http://127.0.0.1:{server.server_port}/v1"

models = requests.get(f"{base}/models", timeout=10)
print("GET /models ->", models.status_code, [m["id"] for m in models.json()["data"]])

payload = {"model": "demo-small", "messages": [{"role": "user", "content": "What is REST?"}]}
good = requests.post(f"{base}/chat/completions", json=payload, headers={"Authorization": "Bearer sk-demo"}, timeout=10)
print("POST /chat/completions ->", good.status_code, good.json()["choices"][0]["message"]["content"])

bad = requests.post(f"{base}/chat/completions", json=payload, headers={"Authorization": "Bearer wrong"}, timeout=10)
print("POST with wrong key ->", bad.status_code, bad.json()["error"]["message"])

missing = requests.get(f"{base}/does-not-exist", timeout=10)
print("GET unknown path ->", missing.status_code)
server.shutdown()
```

Output:

```text
GET /models -> 200 ['demo-small', 'demo-large']
POST /chat/completions -> 200 You asked: What is REST?
POST with wrong key -> 401 Invalid API key
GET unknown path -> 404
```

### 7.2 Code explanation

- FakeLLMServer answers GET /v1/models with a list of models and POST requests with a chat completion style JSON body.
- requests.get reads a resource and requests.post with json= sends a JSON body and sets Content-Type for you.
- The wrong key returns 401 with a JSON error object which is how real LLM APIs report auth problems.
- An unknown path returns 404 which is what you get with a typo in an endpoint URL.
- Swap base for https://api.openai.com/v1 and a real key and the same client code works against the real API.

### 7.3 Best coding practices

- Always set a timeout on raw HTTP calls. LLM responses can take many seconds.
- Check the status code before reading the body and log the error JSON when it fails.
- Send keys in headers and never in the URL.
- Prefer the SDK in application code and use raw REST for debugging or unsupported endpoints.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- requests and httpx in Python for making REST calls. httpx also supports async.
- curl on the command line for quick tests.
- Postman and Bruno for exploring and saving API requests.

### 8.2 Frameworks

Web frameworks like FastAPI from the earlier FastAPI sub course and Express are used to build your own REST APIs. Many AI apps expose a REST endpoint of their own that calls an LLM API behind it.

### 8.3 Tools

OpenAPI specifications formally describe a REST API's endpoints and request and response shapes. OpenAI publishes an OpenAPI spec for its API and the official SDKs are generated from it.

### 8.4 When to use each

Understand REST fundamentals for debugging and deeper API knowledge but use an official SDK covered in the previous lesson for actual day-to-day development.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- REST's shared conventions make APIs predictable and interoperable across many different systems and languages.
- Its stateless design scales well since any request can be handled by any available server.

### 9.2 Drawbacks

- A plain request and response call waits for the whole answer before returning which feels slow for long generations. Streaming APIs in the next lesson solve this.
- REST is not built for two way realtime traffic such as live voice. WebSockets later in this module handle that.
- Building raw requests by hand is more error prone than using an SDK.

### 9.3 Trade-offs

REST trades some efficiency for real-time use cases in exchange for broad predictable interoperability across nearly every kind of client and server.

### 9.4 Common mistakes

- Using the wrong method such as GET for an endpoint that only accepts POST which returns 405 or 404.
- Forgetting Content-Type: application/json or sending a body that is not valid JSON.
- Expecting the API to remember earlier messages and sending only the latest question.
- Ignoring status codes and trying to read fields from an error response.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice builds and consumes APIs following standard REST conventions ensuring broad compatibility and predictability.

### 10.2 Optimization techniques

Use standard well-documented REST conventions consistently making an API easier for other developers to integrate with correctly.

### 10.3 Performance recommendations

For long answers use the streaming option of the same endpoint so users see text as it is generated. For realtime two way audio use WebSockets. Both are covered next in this module.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini Developer API is a REST API at generativelanguage.googleapis.com. Text generation is a POST to /v1beta/models/MODEL:generateContent where the colon marks a custom method on the model resource as in Google's API design guide.

### 11.2 OpenAI

OpenAI's API is a REST API at api.openai.com/v1 with endpoints such as POST /responses and POST /chat/completions and GET /models and POST /files. OpenAI publishes an OpenAPI description of it.

### 11.3 Meta

Hosts of open Llama models such as Groq and Together AI and self hosted vLLM servers usually expose an OpenAI compatible REST API with POST /v1/chat/completions so the same request shape works across them.

### 11.4 Anthropic

The Claude API is a REST API at api.anthropic.com. The main endpoint is POST /v1/messages and every request carries an anthropic-version header so the request and response format stays stable.

### 11.5 Amazon

Amazon Bedrock's runtime API is a REST API. The Converse operation is a POST to /model/MODEL_ID/converse and every request is signed with AWS Signature Version 4.

### 11.6 Microsoft

Azure OpenAI exposes REST endpoints on your own resource URL. Older versions use deployment paths with an api-version query parameter. The newer v1 API mirrors OpenAI's paths.

### 11.7 Production architecture

A typical production setup calls the provider's REST API through the official SDK. It logs method and endpoint and status code and request ID for every call. It drops down to raw HTTP only for debugging or endpoints the SDK does not support yet.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small command line tool that talks to an LLM API with plain HTTP and no SDK so you see every part of the REST exchange.

### 12.2 Step-by-step implementation

1. Use curl to call GET /v1/models with your key and read the JSON.
2. Write a Python function that POSTs a messages list to the chat endpoint with requests and a timeout.
3. Keep the conversation history in a list and send the full list on every turn.
4. Print the status code and handle 401 and 429 and 5xx with clear messages.
5. Compare your code with the same feature written using the SDK.

### 12.3 Production-ready approach

A production ready approach uses the SDK for the main path and keeps a raw HTTP client for debugging. It logs status codes and request IDs and treats each code class differently. 4xx means fix the request and 5xx means retry.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a 400 error caused by a body that does not match the API's schema such as a missing required field or a wrong type. The error JSON usually names the field. Another is a 404 caused by a typo in the URL or a missing /v1 prefix.

### 13.2 Debugging techniques

When debugging an API integration issue inspect the raw HTTP request and response directly checking method headers and body against the documented REST conventions.

### 13.3 Monitoring

Monitor HTTP status codes across requests since they follow standard REST conventions indicating success client error or server error.

### 13.4 Logging

Log the method and endpoint and status code and request ID and the error JSON for failed calls. Mask the auth header and be careful about logging full prompts that may hold personal data.

### 13.5 Security

Follow standard REST security conventions like sending credentials only in headers never in a URL where they could be logged or cached insecurely.

### 13.6 Cost optimization

Understanding REST fundamentals helps identify unnecessary or redundant requests that could be consolidated to reduce cost.

---

## 14. Summary

### 14.1 Key takeaways

- REST is the HTTP style almost every LLM API uses. It is built from resources at URLs plus standard methods and JSON bodies and status codes.
- Generating text is usually a POST to an endpoint such as /v1/chat/completions or /v1/messages.
- REST is stateless so chat apps resend the conversation history on each request.
- SDKs wrap these calls but knowing REST is what lets you debug them.

### 14.2 Important points to remember

- REST underlies nearly every LLM API and the SDKs built on top of them.
- Use standard HTTP methods and status codes correctly.
- The next lesson covers streaming APIs receiving a response incrementally as it generates.

### 14.3 Quick revision

REST is the standard architectural style most LLM APIs are built on using HTTP methods URLs and JSON to provide predictable interoperable communication. The next lesson covers streaming APIs receiving a response incrementally as it generates.

