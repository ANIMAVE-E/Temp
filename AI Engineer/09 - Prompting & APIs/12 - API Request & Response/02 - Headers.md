# Headers

*AI Engineer › Prompting & APIs › API Request & Response* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/headers

The previous lesson covered HTTP methods that signal the type of action. This lesson covers headers. They are the metadata sent with every HTTP request and response. They tell the server who you are and what format the body is in before it reads the body itself. On the way back they tell you the request id and how much of your rate limit is left.

![A request body with the actual prompt with headers carrying metadata about the request itself resulting in the server understanding context before even reading the body](../images/headers/1785910380455-657586260.png)

*This is exactly what headers provide: metadata about a request like authentication and format that the server understands before even processing the actual content.*

---

## 1. Introduction

### 1.1 What is it?

A header is a name and value pair such as Content-Type: application/json. Requests carry headers from the client and responses carry headers from the server. Header names are case-insensitive so Content-Type and content-type mean the same thing.

### 1.2 Why does it exist?

A server needs some context before it parses the body. It must know who is calling and what format the body is in. It may also need the API version you expect. Putting this in headers keeps it separate from the content. A gateway can then reject a bad key without even reading a large prompt.

### 1.3 Why should you learn it?

Every LLM API call depends on headers. The API key travels in one. The JSON body is declared in another. Rate limit counters and the request id you quote to support come back in response headers. Providers also differ. OpenAI uses Authorization: Bearer while Anthropic uses x-api-key with an anthropic-version header.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A shipping label carries information like the sender destination and handling instructions separately from the actual package contents inside. Headers carry that same kind of separate important metadata for an HTTP request distinct from the body.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A developer in Pune wrote a raw HTTP call to Anthropic's API by copying an OpenAI example. Every call failed with 401 because Anthropic expects the key in an x-api-key header and also needs an anthropic-version header. Later their bot slowed down at peak hours. They had ignored the rate limit headers that would have warned them before the 429 errors began.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The API Keys and Authentication lessons in the previous module showed that a key proves who you are. This lesson covers the general mechanism that carries the key. It also carries the body format and API version. On the way back it brings tracing ids and rate limit information.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Header | A name and value pair that carries metadata about a request or response. Names are case-insensitive |
| Authorization | The standard header for credentials. Most LLM APIs use Authorization: Bearer followed by the key |
| Content-Type | Declares the format of the body. LLM APIs expect application/json for normal calls |
| Accept | Tells the server which response formats the client can handle such as text/event-stream for streaming |
| Request id | A unique id the server returns such as x-request-id. Quote it when you contact support |
| Rate limit headers | Response headers such as x-ratelimit-remaining-requests that show how much quota is left |
| Retry-After | A response header on 429 or 503 errors that says how long to wait before retrying |

### 3.2 Fundamental principles

The body carries the content such as the prompt and generation settings. Headers carry metadata about the request such as credentials and format and version. The server reads headers first. They decide whether and how the body gets processed.

![The request body carrying the actual content being sent like the prompt compared with headers carrying metadata about the request like authentication and format](../images/headers/1785910382705-98324808.png)

*This comparison shows exactly why headers and the body serve different complementary purposes in any HTTP request.*

### 3.3 Important components

- Authentication headers. Authorization: Bearer for OpenAI and many others. x-api-key for Anthropic. x-goog-api-key for the Gemini API.
- Content-Type that declares the body format. It is usually application/json and multipart/form-data for file uploads.
- Version headers such as anthropic-version that pin the API behaviour you expect.
- Response headers such as x-request-id and rate limit counters and Retry-After.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify what metadata the request needs.
> - Set the appropriate header for each.
> - Send headers alongside the request body.
> - The server processes the request correctly using that metadata.

### 4.2 Internal processing

On the wire headers sit between the request line and the body. Each one is a single Name: value line and a blank line marks where the body starts. HTTP/2 and HTTP/3 send the same headers in a compressed binary form. So repeating the same headers on every call costs very little.

![Identifying what metadata the request needs setting the appropriate header for each sending headers alongside the request body server processing correctly using that metadata](../images/headers/1785910384308-168881250.png)

*This flow is exactly the practical process behind correctly constructing headers for any real LLM API request.*

### 4.3 Data flow

A typical LLM request carries an authentication header and Content-Type: application/json. It may also carry a version header and your own trace id. The response carries Content-Type and a request id. It often carries rate limit headers too and a Retry-After header when you are being throttled.

![Common headers in an LLM API request including Authorization carrying the API key or token Content-Type specifying the body format and custom headers like a request ID for tracing](../images/headers/1785910385871-929530606.png)

*Recognizing these common headers is exactly what a developer needs to correctly construct any real LLM API call.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A client sends a request with authentication and format headers. The API gateway checks the key header first and rejects bad keys with 401. The service then reads Content-Type to parse the body. The response comes back with headers that the client logs and uses for rate limiting and retries.

![A client sending an API request headers carrying authentication and format metadata server reading headers first to validate and understand request body processed correctly based on header context](../images/headers/1785910387368-931617637.png)

*This end-to-end view is exactly how headers and the request body work together with headers providing the context that shapes how the body actually gets processed.*

### 5.2 Component interaction

- The next lesson covers the request body. It is the actual content sent with a request.
- HTTP methods from the previous lesson and headers together describe everything about a request except its content.
- API keys from the previous module travel in a header. Rate limits from the same module are reported back through response headers.

### 5.3 Scalability considerations

Headers are small and HTTP/2 compresses repeated ones. So they add little overhead even at high request volumes. They also let gateways route or reject requests without parsing the body. That saves CPU at scale.

### 5.4 Where it fits in production

Production apps set headers in one shared client configuration. They read rate limit and request id headers from every response. A missing or wrong authentication header is one of the most common causes of 401 errors in a new integration.

---

## 6. Examples

### 6.1 Beginner example

Build an OpenAI style request offline and print the headers httpx will send. The key comes from an environment variable and is masked before printing. httpx adds Content-Type: application/json by itself because the body is passed with json=.

```python
import os

import httpx

api_key = os.environ.get("OPENAI_API_KEY", "sk-demo-1234567890")

request = httpx.Request(
    "POST",
    "https://api.openai.com/v1/chat/completions",
    headers={"Authorization": f"Bearer {api_key}"},
    json={"model": "gpt-5-mini", "messages": [{"role": "user", "content": "Hi"}]},
)

for name, value in request.headers.items():
    if name == "authorization":
        value = value[:10] + "..."
    print(f"{name}: {value}")
```

Output: four headers are printed in this order. host: api.openai.com then authorization: Bearer sk-... then content-length: 66 then content-type: application/json.

### 6.2 Intermediate example

Different providers expect different authentication headers. This example builds the headers for three APIs and prints what each needs besides Content-Type.

```python
def openai_headers(api_key):
    return {"Authorization": f"Bearer {api_key}", "Content-Type": "application/json"}


def anthropic_headers(api_key):
    return {
        "x-api-key": api_key,
        "anthropic-version": "2023-06-01",
        "content-type": "application/json",
    }


def gemini_headers(api_key):
    return {"x-goog-api-key": api_key, "Content-Type": "application/json"}


for name, build in [("OpenAI", openai_headers), ("Anthropic", anthropic_headers), ("Gemini", gemini_headers)]:
    extra = [h for h in build("KEY") if h.lower() != "content-type"]
    print(f"{name:<10} needs: {extra}")
```

Output: OpenAI needs ['Authorization']. Anthropic needs ['x-api-key', 'anthropic-version']. Gemini needs ['x-goog-api-key']. Official SDKs set these for you. Raw HTTP calls must set them by hand.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production chatbot sends its own trace id header on every call and logs the x-request-id that comes back. When a user complains about a bad answer the team finds the trace id in their logs. They then share the provider's request id with support. They also watch the remaining tokens header and slow down before hitting 429 errors.

---

## 7. Code Implementation

### 7.1 Complete implementation

This example uses httpx with a MockTransport that plays the role of an LLM API. It runs offline. The fake server checks the Authorization and Content-Type headers. It answers with request id and rate limit headers that the client reads.

```python
import uuid

import httpx


def fake_llm_api(request: httpx.Request) -> httpx.Response:
    if request.headers.get("authorization") != "Bearer sk-demo":
        return httpx.Response(401, json={"error": "invalid api key"})
    if request.headers.get("content-type") != "application/json":
        return httpx.Response(415, json={"error": "send JSON"})
    return httpx.Response(
        200,
        json={"reply": "Namaste"},
        headers={
            "x-request-id": "req_server_789",
            "x-ratelimit-remaining-requests": "499",
            "x-ratelimit-remaining-tokens": "149500",
        },
    )


def make_client(api_key):
    return httpx.Client(
        base_url="https://llm.example.com",
        headers={"Authorization": f"Bearer {api_key}"},
        transport=httpx.MockTransport(fake_llm_api),
    )


with make_client("sk-demo") as client:
    trace_id = str(uuid.uuid4())
    resp = client.post("/v1/chat", json={"prompt": "Hi"}, headers={"X-Client-Request-Id": trace_id})
    print("Status:", resp.status_code, resp.json())
    print("Server request id:", resp.headers["X-Request-ID"])
    print("Requests left:", resp.headers["x-ratelimit-remaining-requests"])
    print("Tokens left:", resp.headers["x-ratelimit-remaining-tokens"])
    print("Trace id sent:", resp.request.headers["x-client-request-id"] == trace_id)

with make_client("sk-wrong") as client:
    resp = client.post("/v1/chat", json={"prompt": "Hi"})
    print("Wrong key status:", resp.status_code, resp.json())

with make_client("sk-demo") as client:
    resp = client.post("/v1/chat", content="prompt=Hi", headers={"Content-Type": "text/plain"})
    print("Wrong content type status:", resp.status_code, resp.json())
```

Output: Status: 200 {'reply': 'Namaste'} then Server request id: req_server_789 then Requests left: 499 then Tokens left: 149500 then Trace id sent: True. After that come Wrong key status: 401 {'error': 'invalid api key'} and Wrong content type status: 415 {'error': 'send JSON'}.

### 7.2 Code explanation

- httpx.Client(headers=...) sets the Authorization header once for every request made by that client.
- Per-request headers such as the trace id are merged with the client headers.
- The code reads X-Request-ID while the server sent x-request-id. It still works because header names are case-insensitive.
- A wrong key gives 401 Unauthorized. A body that is not JSON gives 415 Unsupported Media Type.

### 7.3 Best coding practices

- Load the API key from an environment variable or a secret manager. Never hard-code it in source.
- Set default headers once on a shared client instead of building them in every function.
- Read rate limit and Retry-After headers from responses instead of guessing how long to wait.
- Mask the Authorization or x-api-key value before logging headers.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Provider SDKs such as openai and anthropic set the authentication and version headers for you. Both accept extra headers through a default_headers option.
- HTTP clients such as httpx and requests take a headers dictionary for raw API calls.

### 8.2 Frameworks

FastAPI lets a server read a header with the Header() parameter. That is how you would check an API key on your own LLM gateway. Middleware in FastAPI or Express can add a request id header to every response.

### 8.3 Tools

curl -v prints every request and response header. Postman and Bruno show headers in their own tab. Browser developer tools list them under the Network panel.

### 8.4 When to use each

Let the official SDK set the standard headers. Add custom headers only for provider-specific features such as beta flags or for your own tracing.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Headers keep metadata separate from content so requests stay well organised.
- Servers and gateways can authenticate and route a request before reading a large body.
- Response headers give useful signals such as request ids and remaining quota for free.

### 9.2 Drawbacks

- A missing or misspelled header is a common and sometimes hard to diagnose cause of 401 or 415 errors.
- Each provider has its own header names so code copied from one API often fails on another.

### 9.3 Trade-offs

Headers add a small amount of setup for each provider. In return metadata stays cleanly separated from content and errors fail fast at the gateway.

### 9.4 Common mistakes

- Forgetting Content-Type: application/json when sending a raw JSON string so the server cannot parse it.
- Using Authorization: Bearer with Anthropic's API instead of x-api-key.
- Hard-coding an API key in source code instead of loading it from configuration.
- Ignoring rate limit and Retry-After headers and retrying too fast.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice sets authentication and Content-Type headers through one configured client. It logs request ids and respects Retry-After.

### 10.2 Optimization techniques

Send your own trace id header on every request and log the provider's request id from every response. Together they make one bad request easy to find.

### 10.3 Performance recommendations

Reuse one HTTP client so default headers and connections are shared. Read the remaining tokens header to slow down early instead of waiting for 429 errors.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini API accepts the API key in an x-goog-api-key header and expects Content-Type: application/json for generateContent calls.

### 11.2 OpenAI

OpenAI's API uses Authorization: Bearer with the API key. Optional OpenAI-Organization and OpenAI-Project headers select an organisation or project. Responses include x-request-id and x-ratelimit headers.

### 11.3 Anthropic

Anthropic's API expects the key in an x-api-key header and an anthropic-version header such as 2023-06-01. Beta features are enabled with an anthropic-beta header. Responses carry a request-id header and anthropic-ratelimit headers.

### 11.4 Cloudflare

Cloudflare AI Gateway sits between your app and LLM providers. It reads extra cf-aig headers on each request to control features such as caching for that call.

### 11.5 Amazon

Amazon Bedrock uses AWS Signature Version 4. The SDK signs each request and puts the signature in the Authorization header along with an X-Amz-Date header.

### 11.6 Microsoft

Azure OpenAI accepts either an api-key header or an Authorization: Bearer token from Microsoft Entra ID. Entra tokens are the recommended choice for enterprise apps.

### 11.7 Production architecture

A typical production setup builds headers in one central client. It loads keys from a secret store and adds a trace id to every call. It logs the response request id and feeds rate limit headers into its throttling logic.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small client that sets authentication headers for two providers and logs the request id and rate limit headers from every response.

### 12.2 Step-by-step implementation

1. Write a function that returns the correct authentication headers for OpenAI or Anthropic.
2. Create an httpx.Client with those headers and a MockTransport that returns fake rate limit headers.
3. Add a trace id header to every request with uuid.
4. Log the status and request id and the remaining requests while masking the key.
5. Make the client wait for the Retry-After value when the mock returns 429.

### 12.3 Production-ready approach

A production-ready approach centralises header building and loads keys from secure configuration. It adds trace ids and reads rate limit and Retry-After headers. It never logs credential values.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a missing Content-Type on a raw JSON string and a key sent in the wrong header for that provider. Another is an extra space or newline at the end of a key copied from a .env file.

### 13.2 Debugging techniques

When a call fails print the exact headers sent with curl -v or the client's event hooks. Check the authentication header name and value first. Then check Content-Type and the version header.

### 13.3 Monitoring

Track 401 and 403 errors separately because they usually mean an expired or wrong key. Chart the remaining requests and tokens headers to see how close you are to your limits.

### 13.4 Logging

Log request ids and rate limit headers for each call. Leave out or mask the Authorization and x-api-key values.

### 13.5 Security

Never log the full Authorization or x-api-key value. Always send keys over HTTPS so headers are encrypted in transit. Never put keys in URL query strings where they end up in logs.

### 13.6 Cost optimization

Correct headers avoid failed calls that waste time and retries. Rate limit headers let you slow down before throttling so you do not burn tokens on requests that will be rejected.

---

## 14. Summary

### 14.1 Key takeaways

- Headers carry metadata such as credentials and content format separate from the body.
- Authentication and Content-Type are the most important request headers. The authentication header name differs by provider.
- Response headers carry request ids and rate limit information and Retry-After.

### 14.2 Important points to remember

- Never hard-code or log API keys.
- Set Content-Type to match the body format.
- Header names are case-insensitive.
- The next lesson covers the request body. It is the actual content sent with a request.

### 14.3 Quick revision

Headers carry metadata about a request or response such as credentials and content format and the API version. LLM APIs need an authentication header that differs by provider plus Content-Type: application/json. Responses return request ids and rate limit headers worth logging. The next lesson covers the request body.

