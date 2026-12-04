# Status Codes

*AI Engineer › Prompting & APIs › API Request & Response* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/status-codes

The previous lesson covered the response body that carries the reply. This lesson covers status codes. A status code is the three-digit number at the top of every HTTP response. It tells you at once whether the request worked or failed because of your request or failed because of the server.

![An API request processed with a numeric status code returned alongside the response resulting in an immediate signal for success client error or server error](../images/status-codes/1785910678661-691145212.png)

*This is exactly what a status code provides: an immediate standardized signal for whether a request succeeded failed on the client side or failed on the server side.*

---

## 1. Introduction

### 1.1 What is it?

A status code is a three-digit number returned on the first line of every HTTP response such as HTTP/1.1 200 OK. The first digit gives the class. 2xx means success and 3xx means redirect. 4xx means a problem with your request and 5xx means a problem on the server side. The codes are defined in RFC 9110.

### 1.2 Why does it exist?

An application needs a fast and standard way to know if a call worked before it parses the body. The status code gives that in one number. It also tells retry logic whether trying again could help.

### 1.3 Why should you learn it?

Status codes drive almost every error decision in an LLM app. They tell you whether to show the reply or retry with backoff. They also tell you when to alert someone about a bad key or fix a bug in your request body. Getting this wrong causes silent failures or retry storms that burn quota.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A traffic light immediately signals whether to stop or go without needing to read a detailed explanation first. A status code gives that same immediate standardized signal about whether an API request succeeded or failed.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Noida startup's app parsed every response body without checking the status code. When their key expired every call returned 401 with an error body. The parser crashed with a confusing KeyError on choices. Users saw a blank screen for an hour. A single status check would have shown the real cause straight away.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The response body from the previous lesson carries the content. The status code tells you how to read that content. It may be a reply. It may also be an error object that explains what went wrong.

---

## 3. Core Concepts

### 3.1 Key terminology

| Code | Meaning in an LLM API | Retry? |
|---|---|---|
| 200 OK | The request worked and the body holds the reply | No need |
| 400 Bad Request | The body is invalid such as a missing field or an unsupported parameter | No. Fix the request |
| 401 Unauthorized | The API key is missing or wrong or revoked | No. Fix the key |
| 403 Forbidden | The key is valid but not allowed to use this model or region | No. Fix permissions |
| 404 Not Found | The URL or model name or resource id does not exist | No. Fix the request |
| 413 Payload Too Large | The body or uploaded file is bigger than the limit | No. Shrink it |
| 422 Unprocessable Entity | The JSON is valid but its values are not accepted | No. Fix the values |
| 429 Too Many Requests | Rate limit hit or quota used up | Yes with backoff unless the quota is exhausted |
| 500 Internal Server Error | Something broke on the provider side | Yes with backoff |
| 502 and 503 and 504 | Gateway error or service unavailable or gateway timeout | Yes with backoff |
| 529 Overloaded | Anthropic specific code when its API is overloaded | Yes with backoff |

### 3.2 Fundamental principles

Without a status code you would have to parse the body and guess whether it is a reply or an error. The status code answers that before you read a single byte of the body. The body then explains the details.

![The body alone requiring parsing to understand success or failure compared with a status code giving an instant standard signal before even reading the body](../images/status-codes/1785910680507-583389069.png)

*This comparison shows exactly why checking the status code first is essential providing an immediate signal before any body parsing happens.*

### 3.3 Important components

- 2xx success such as 200 OK.
- 4xx client errors such as 400 Bad Request and 401 Unauthorized and 429 Too Many Requests. Your request needs to change or you must slow down.
- 5xx server errors such as 500 Internal Server Error and 503 Service Unavailable. The provider had a problem and a later retry may work.
- The error body that comes with most 4xx and 5xx codes. It has a message and often a type or code field.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The server finishes processing the request.
> - The server selects the matching standard status code.
> - The status code is returned alongside the response body.
> - The client checks the status code first to decide how to proceed.

### 4.2 Internal processing

The status line is the very first thing the server sends. HTTP clients expose it as response.status_code. Official SDKs check it for you. Any 4xx or 5xx becomes a typed exception such as openai.RateLimitError for 429. The OpenAI Python SDK also retries 408 and 409 and 429 and 5xx responses twice by default before raising.

![Server finishing processing the request selecting the matching standard status code returning it alongside the response body client checking status code first to decide how to proceed](../images/status-codes/1785910682442-760212171.png)

*This flow is exactly the practical process behind reliably detecting and handling both successful and failed API requests.*

### 4.3 Data flow

Status codes fall into classes. 2xx is success such as 200 OK. 4xx is a client error such as 401 Unauthorized. 5xx is a server error such as 500 Internal Server Error. Your code branches on the class first and on the exact code second.

![Status code categories including 2xx success like 200 OK 4xx client error like 401 Unauthorized and 5xx server error like 500 Internal Error](../images/status-codes/1785910686007-345657237.png)

*Recognizing these categories is exactly what a developer needs to correctly branch and handle different kinds of API request outcomes.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Every response passes through one handler in your app. 2xx goes to the response parser. Retryable codes such as 429 and 5xx go to the retry logic. Other 4xx codes are logged and surfaced as bugs or configuration problems.

![An application making many API requests each response carrying a status code application checking the status code to decide how to handle it success and errors handled appropriately by type](../images/status-codes/1785910687624-1890254.png)

*This end-to-end view is exactly how status code checking fits as an essential first step in reliably processing any API response.*

### 5.2 Component interaction

- The next lesson covers JSON payloads. JSON is the data format of almost every request and response body.
- The response body from the previous lesson is read differently depending on the status code.
- Error handling and retry mechanisms later in this module build directly on knowing which codes are retryable.

### 5.3 Scalability considerations

Telling a 429 rate limit apart from a 500 server error lets each get the right retry strategy. Retrying 400 errors only wastes quota. Retrying 429 without backoff makes the rate limit worse for everyone sharing the key.

### 5.4 Where it fits in production

Production apps check the status of every response. They retry only the retryable codes with backoff and alert on spikes of 401 or 403 or 5xx.

---

## 6. Examples

### 6.1 Beginner example

Use httpx with a fake API that returns 429. Check the status before touching the body. This runs offline.

```python
import httpx


def fake_api(request: httpx.Request) -> httpx.Response:
    return httpx.Response(429, json={"error": {"message": "Rate limit reached"}}, headers={"retry-after": "2"})


with httpx.Client(transport=httpx.MockTransport(fake_api)) as client:
    resp = client.post("https://llm.example.com/v1/chat", json={"prompt": "Hi"})

print("Status:", resp.status_code, resp.reason_phrase)
print("Success?", resp.is_success)
if resp.is_success:
    print("Reply:", resp.json())
else:
    print("Error:", resp.json()["error"]["message"], "| retry after", resp.headers["retry-after"], "s")
```

Output: Status: 429 Too Many Requests then Success? False then Error: Rate limit reached | retry after 2 s.

### 6.2 Intermediate example

A small classifier that decides what to do for each code. Note that 429 and 5xx are retried while other 4xx codes are not.

```python
def classify(status):
    if 200 <= status < 300:
        return "success"
    if status in (408, 429) or status >= 500:
        return "retry with backoff"
    if status in (401, 403):
        return "fix credentials or permissions"
    if 400 <= status < 500:
        return "fix the request and do not retry"
    return "unexpected"


for code in [200, 400, 401, 404, 413, 422, 429, 500, 503, 529]:
    print(code, "->", classify(code))
```

Output: 200 is success. 400 and 404 and 413 and 422 print fix the request and do not retry. 401 prints fix credentials or permissions. 429 and 500 and 503 and 529 print retry with backoff.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production app routes every response through one handler. 429 and 5xx are retried with exponential backoff and the Retry-After header is respected. 400 and 422 are logged with the error message for developers. A burst of 401 errors pages the on-call engineer because the key was probably rotated or revoked.

---

## 7. Code Implementation

### 7.1 Complete implementation

The official openai SDK turns each error status into a typed exception. This example points the SDK at a fake server built with httpx MockTransport. It runs offline and max_retries=0 turns off the SDK's own retries so each status shows up at once.

```python
import httpx
import openai
from openai import OpenAI

SCENARIOS = {
    "ok": (200, {
        "id": "chatcmpl-1", "object": "chat.completion", "created": 1764480000, "model": "gpt-5-mini",
        "choices": [{"index": 0, "message": {"role": "assistant", "content": "Namaste"}, "finish_reason": "stop"}],
        "usage": {"prompt_tokens": 5, "completion_tokens": 2, "total_tokens": 7},
    }),
    "bad-key": (401, {"error": {"message": "Incorrect API key provided", "type": "invalid_request_error"}}),
    "bad-body": (400, {"error": {"message": "Unsupported parameter: 'max_tokens'", "type": "invalid_request_error"}}),
    "rate-limit": (429, {"error": {"message": "Rate limit reached", "type": "requests"}}),
    "server": (503, {"error": {"message": "The server is overloaded", "type": "server_error"}}),
}


def make_client(scenario):
    status, body = SCENARIOS[scenario]
    transport = httpx.MockTransport(lambda request: httpx.Response(status, json=body))
    return OpenAI(
        api_key="sk-test",
        base_url="https://llm.example.com/v1",
        http_client=httpx.Client(transport=transport),
        max_retries=0,
    )


def ask(scenario):
    client = make_client(scenario)
    try:
        reply = client.chat.completions.create(
            model="gpt-5-mini", messages=[{"role": "user", "content": "Hi"}]
        )
        return f"200 OK -> {reply.choices[0].message.content}"
    except openai.AuthenticationError as e:
        return f"{e.status_code} AuthenticationError -> check the API key"
    except openai.BadRequestError as e:
        return f"{e.status_code} BadRequestError -> fix the body: {e.body['message']}"
    except openai.RateLimitError as e:
        return f"{e.status_code} RateLimitError -> wait and retry"
    except openai.InternalServerError as e:
        return f"{e.status_code} InternalServerError -> retry later"


for name in SCENARIOS:
    print(f"{name:<10}", ask(name))
```

Output: ok prints 200 OK -> Namaste. bad-key prints 401 AuthenticationError -> check the API key. bad-body prints 400 BadRequestError -> fix the body: Unsupported parameter: 'max_tokens'. rate-limit prints 429 RateLimitError -> wait and retry. server prints 503 InternalServerError -> retry later.

### 7.2 Code explanation

- Each scenario returns a different status code and error body from the fake server.
- The SDK maps 401 to AuthenticationError and 400 to BadRequestError. It maps 429 to RateLimitError and any 5xx to InternalServerError.
- Every exception carries status_code and the parsed error body so you can log the exact reason.
- Catch the specific exceptions you handle differently. All of them inherit from openai.APIStatusError.

### 7.3 Best coding practices

- Check the status before parsing the body or let the SDK raise typed exceptions.
- Retry only 408 and 429 and 5xx with backoff. Never retry 400 or 401 or 403 or 404.
- Read the error body for the real reason. A 429 for an exhausted quota will not clear by retrying.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Provider SDKs such as openai and anthropic raise typed exceptions for each error status and retry some of them automatically.
- HTTP clients such as httpx expose response.status_code and is_success and raise_for_status().

### 8.2 Frameworks

Retry libraries such as tenacity decide whether to retry by looking at the status code or exception type. The retry mechanisms lesson later in this module uses them.

### 8.3 Tools

curl -i prints the status line with the headers. Postman and Bruno show the status code at the top of every response.

### 8.4 When to use each

In app code rely on the SDK's typed exceptions. With raw HTTP check status_code yourself or call raise_for_status().

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Status codes give an instant and standard signal of the outcome before any body parsing.
- They allow different handling for each kind of failure such as retrying 429 but not 400.

### 9.2 Drawbacks

- A code alone does not explain the exact cause. You still need the error body.
- Some codes are overloaded. 429 can mean a short rate limit or a quota that is fully used up.

### 9.3 Trade-offs

Status codes give a fast signal but little detail. Use the code to decide the action and the body to explain the cause.

### 9.4 Common mistakes

- Parsing the body without checking the status first.
- Treating every error the same and retrying 400 or 401 forever.
- Retrying 429 instantly without backoff or ignoring Retry-After.
- Wrapping the SDK in your own retries on top of its built-in retries and multiplying the attempts.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice checks the status of every response. It treats 429 and 5xx as retryable and other 4xx as bugs or configuration issues.

### 10.2 Optimization techniques

Combine status checks with the error handling and retry mechanisms lessons later in this module for a robust integration.

### 10.3 Performance recommendations

Log the status code of every request and chart the error rate by code. It is the quickest view of integration health.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini API documents its error codes. Examples are 400 INVALID_ARGUMENT and 403 PERMISSION_DENIED and 429 RESOURCE_EXHAUSTED and 500 INTERNAL and 503 UNAVAILABLE.

### 11.2 OpenAI

OpenAI's API documents 401 for bad keys and 429 for rate limits or exhausted quota and 500 and 503 for server problems. Its Python SDK maps each to a typed exception.

### 11.3 Anthropic

Anthropic's API uses standard codes and adds 529 overloaded_error for times when its API is under heavy load. Its SDKs treat 529 as retryable.

### 11.4 Cloudflare

Cloudflare returns its own 52x codes such as 522 and 524 when it cannot reach or wait for an origin server. You may see them when an LLM backend sits behind Cloudflare.

### 11.5 Amazon

Amazon Bedrock returns 400 ValidationException and 429 ThrottlingException and 500 InternalServerException among others. The AWS SDKs retry throttling errors automatically.

### 11.6 Microsoft

Azure OpenAI uses the same codes as OpenAI. It also returns 400 with a content_filter error code when a prompt is blocked by its content filters.

### 11.7 Production architecture

A typical production setup sends every response through one handler. It retries retryable codes with backoff and logs the rest. Dashboards break down errors by code and provider.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a status code handler that tells success and permanent client errors and retryable errors apart. Test it against a fake API.

### 12.2 Step-by-step implementation

1. Write a function that classifies a status code as success or permanent error or retryable.
2. Build a fake API with httpx MockTransport that returns 200 and 400 and 401 and 429 and 503.
3. Call it through your handler and print what action each code triggers.
4. Read Retry-After on 429 and wait that long before the retry.
5. Repeat the test with the openai SDK and its typed exceptions.

### 12.3 Production-ready approach

A production-ready approach checks every status and retries only retryable codes with backoff. It reads the error body for details and logs codes for monitoring.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is code that assumes every response succeeded and crashes later while parsing an error body. Another is retrying 400 errors in a loop.

### 13.2 Debugging techniques

When something breaks check the status code first and then the error message in the body. The code tells you where to look and the message tells you what to fix.

### 13.3 Monitoring

Watch the share of 4xx and 5xx responses over time. A spike in 401 points to a key problem. A spike in 429 points to traffic or quota. A spike in 5xx points to the provider and their status page.

### 13.4 Logging

Log the status code and the error type and the provider's request id for every failed call.

### 13.5 Security

Treat 401 and 403 as security signals. They may mean a leaked key was revoked or a permission was changed. Do not retry them blindly.

### 13.6 Cost optimization

Retrying only retryable codes saves money and quota. Retrying a 400 just pays for another failure.

---

## 14. Summary

### 14.1 Key takeaways

- A status code is a three-digit number that gives the outcome of a request.
- 2xx means success and 4xx means a client error and 5xx means a server error.
- 429 and 5xx are usually retryable with backoff. Other 4xx codes need a fix.

### 14.2 Important points to remember

- Check the status before parsing the body.
- Read the error body for the exact cause.
- The SDKs raise typed exceptions and retry some codes for you.
- The next lesson covers JSON payloads. JSON is the data format of most API bodies.

### 14.3 Quick revision

Status codes are three-digit numbers that say whether a request succeeded or failed on the client side or on the server side. Retry 429 and 5xx with backoff and fix the request for other 4xx codes. The next lesson covers JSON payloads.

