# Retry Mechanisms

*AI Engineer › Prompting & APIs › API Request & Response* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/retry-mechanisms

The previous lesson on error handling taught you to read an error response and decide what it means. This lesson takes the next step. When a call to an LLM API fails you must decide whether to try again and how long to wait before you do. That decision is what a retry mechanism makes.

![A request failing checking if transient either retrying with backoff or surfacing the error](../images/retry-mechanisms/1785829965118-134200727.png)

*This is exactly the decision every client-side retry mechanism needs to make: whether a failure is worth retrying at all.*

---

## 1. Introduction

### 1.1 What is it?

A retry mechanism is client side logic that wraps an API call. When the call fails it looks at the failure. If the failure is likely to go away on its own the mechanism waits for a short time and sends the same request again. If the failure will never go away it stops at once and hands the error to your code.

### 1.2 Why does it exist?

Retries exist because many failures are transient. A Wi-Fi drop resets the connection. A provider is briefly overloaded and returns 503. You cross your rate limit for a few seconds and get 429. In each case the same request usually succeeds a moment later. LLM APIs see these failures far more often than a typical web API because every request is long and expensive for the provider to serve.

### 1.3 Why should you learn it?

Every serious LLM application has retry logic somewhere. The official OpenAI and Anthropic SDKs already retry for you so you need to know what they do by default. You also need to know when to add your own layer and when adding one makes things worse.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Your UPI payment shows **Server busy please try again** on a festival evening. You wait a few seconds and tap again and it works. If the screen instead says **Incorrect UPI PIN** then tapping again with the same PIN will never work. A retry mechanism makes the same judgement for an API call. Try again for a busy server. Stop at once for a wrong input.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Pune startup runs a resume screening tool on an LLM API. During a hiring drive their traffic spikes and about 2 percent of calls fail with 429 or 503. Without retries each failure shows a recruiter an error and the resume must be uploaded again. With three retries and backoff almost all of those calls succeed within a few seconds and nobody notices the hiccup.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Retrying the wrong failure is as harmful as not retrying at all. A 400 Bad Request retried five times wastes five round trips and still fails. A 401 retried in a tight loop can get your key flagged. A request that creates something such as a batch job can be created twice if the first attempt actually succeeded and only the response was lost. Good retry logic needs rules for all three cases.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Transient failure | A temporary problem that is likely to succeed on a later attempt such as a timeout or a 503 |
| Permanent failure | A problem that the same request will hit every time such as 400 401 403 or 404 |
| Exponential backoff | Waiting longer after each failed attempt for example 0.5 then 1 then 2 then 4 seconds |
| Jitter | A random part added to each wait so that many clients do not retry at the same instant |
| Retry-After | A response header in which the server says how many seconds to wait before trying again |
| Max attempts | The hard limit on tries after which the error is handed to the caller |
| Idempotency | Whether sending the same request twice has the same effect as sending it once (covered in two lessons) |

### 3.2 Fundamental principles

The first decision is always classification. Network errors such as a reset connection or a read timeout are transient. So are 408 Request Timeout and 429 Too Many Requests and the 5xx family (500 502 503 504). The other 4xx codes are permanent. A 400 means your JSON or parameters are wrong. A 401 means the key is wrong. A 404 means the model name or path is wrong. Sending them again changes nothing.

![A network timeout as transient worth retrying compared with invalid arguments as permanent not worth retrying](../images/retry-mechanisms/1785829966951-393313429.png)

*This distinction is exactly the first most important decision a retry mechanism needs to make correctly.*

### 3.3 Important components

- A classifier that maps each exception or status code to retry or give up.
- A delay rule that uses exponential backoff with jitter and honours Retry-After when the server sends it.
- A stop rule made of a maximum number of attempts and ideally an overall time budget.
- A safety check for requests with side effects so that a retry cannot create a duplicate.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Send the request with a sensible timeout.
> - If it succeeds return the result.
> - If it fails classify the failure. A permanent failure is raised to the caller at once.
> - For a transient failure work out the wait. Use Retry-After if present. Otherwise use exponential backoff with jitter.
> - Sleep then send the same request again.
> - Stop when it succeeds or when the attempt limit is reached and then raise the last error.

### 4.2 Internal processing

The delay grows exponentially because a struggling server needs more breathing room the longer it struggles. A common formula is base times 2 to the power of the attempt number capped at a ceiling. With a base of 0.5 seconds and a cap of 8 seconds the waits are about 0.5 then 1 then 2 then 4 then 8. Jitter then picks a random value inside that window. The AWS Architecture Blog post Exponential Backoff And Jitter showed that this full jitter approach finishes the total work with far fewer calls when many clients compete.

![Attempt 1 waiting 1 second attempt 2 waiting 2 seconds and attempt 3](../images/retry-mechanisms/1785829968520-686306585.png)

*Each wait doubles so a struggling server gets more breathing room. In practice add jitter and cap the longest wait.*

### 4.3 Data flow

Retrying a read such as listing models or fetching a file is always safe. A chat generation request has no lasting side effect either so retrying it only costs tokens. A request that creates something is different. If you create a fine tuning job and the connection drops after the server accepted it then a blind retry creates a second job. The idempotency lesson at the end of this module shows how to make such retries safe.

![Retrying a read as safe with no side effect compared with retrying a non idempotent write as risky potentially duplicating the effect](../images/retry-mechanisms/1785829970015-409641581.png)

*This idempotency consideration is exactly what determines whether retrying a specific operation is genuinely safe to do automatically.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Think of the retry layer as a thin wrapper between your application code and the HTTP client. The application calls one function. The wrapper owns timeouts and classification and backoff and the attempt limit. Only when it gives up does an exception reach the application which then shows a friendly message or falls back to another model.

![A client with retry logic connecting to a server bounded by max attempts](../images/retry-mechanisms/1785829971569-615037006.png)

*This end-to-end view is exactly how retry mechanisms fit within a client's overall request handling always bounded rather than open-ended.*

### 5.2 Component interaction

- It uses the status codes and error handling covered in the previous two lessons as its input.
- It works together with rate limiting from the LLM APIs Fundamentals module because 429 is the most common retryable error you will meet.
- The next lesson covers pagination where each page request is a read and so is always safe to retry.
- The idempotency lesson that closes this module explains how to retry requests that create resources without duplicating them.
- Later modules build on this. Retry strategies in Function Calling and Tool Calling apply it to tool calls and retry policies and circuit breakers in API Production Concepts apply it to whole services.

### 5.3 Scalability considerations

Retries multiply load. If your web handler retries 3 times and calls a helper that also retries 3 times through an SDK that retries 3 more times then one user action can turn into 27 calls during an outage. Keep exactly one retry layer per call path. The Google SRE book also recommends a retry budget. For example allow retries only while they are under about 10 percent of all requests so that an outage does not double your traffic.

### 5.4 Where it fits in production

In production the retry layer is usually the SDK's built in retries tuned with max_retries and timeout. Teams add their own layer only for things the SDK cannot see such as a model returning invalid JSON or a fallback to a second provider.

---

## 6. Examples

### 6.1 Beginner example

The OpenAI Python SDK already retries. By default it makes up to 2 retries on connection errors and on 408 409 429 and 5xx responses with a short exponential backoff. The script below proves it without any network or API key. It plugs a fake server into the SDK through httpx.MockTransport. The fake returns 503 twice and then 200. A second call gets a 400 which the SDK does not retry.

```python
import httpx
import openai
from openai import OpenAI

statuses = [503, 503, 200, 400]
seen = []

def fake_api(request):
    status = statuses[len(seen)]
    seen.append(status)
    if status == 200:
        return httpx.Response(200, json={"object": "list", "data": []})
    return httpx.Response(status, json={"error": {"message": f"demo {status}"}})

client = OpenAI(
    api_key="test-key",
    base_url="http://fake.local/v1",
    max_retries=2,
    http_client=httpx.Client(transport=httpx.MockTransport(fake_api)),
)

client.models.list()
print("first call statuses:", seen)

seen.clear()
statuses = [400, 200]
try:
    client.models.list()
except openai.BadRequestError as error:
    print("second call statuses:", seen, "->", type(error).__name__, error.status_code)
```

Output (the first call takes about two seconds because the SDK really sleeps between attempts):

```text
first call statuses: [503, 503, 200]
second call statuses: [400] -> BadRequestError 400
```

You can change the behaviour for the whole client with OpenAI(max_retries=5, timeout=30.0) or for one call with client.with_options(max_retries=0). The Anthropic Python SDK uses the same max_retries option with the same default of 2.

### 6.2 Intermediate example

Sometimes you want your own retry layer. A common case is a batch script that must survive long rate limit periods. The tenacity library is the usual choice in Python and the OpenAI Cookbook uses it in its rate limit guide. Notice that the SDK's own retries are switched off with max_retries=0 so that the two layers do not multiply. Only rate limit and server and connection errors are retried.

```python
import httpx
import openai
from openai import OpenAI
from tenacity import (
    retry,
    retry_if_exception_type,
    stop_after_attempt,
    wait_random_exponential,
)

replies = [429, 429, 500, 200]
attempts = []

def fake_api(request):
    status = replies[len(attempts)]
    attempts.append(status)
    if status == 200:
        return httpx.Response(200, json={"object": "list", "data": []})
    return httpx.Response(status, json={"error": {"message": "busy"}})

client = OpenAI(
    api_key="test-key",
    base_url="http://fake.local/v1",
    max_retries=0,
    http_client=httpx.Client(transport=httpx.MockTransport(fake_api)),
)

RETRYABLE = (
    openai.RateLimitError,
    openai.InternalServerError,
    openai.APIConnectionError,
)

@retry(
    retry=retry_if_exception_type(RETRYABLE),
    wait=wait_random_exponential(multiplier=0.1, max=2),
    stop=stop_after_attempt(5),
    before_sleep=lambda state: print(
        f"attempt {state.attempt_number} failed:",
        type(state.outcome.exception()).__name__,
    ),
    reraise=True,
)
def list_models():
    return client.models.list()

list_models()
print("statuses seen:", attempts)
```

Output (the sleep times are random because of jitter so they are not printed):

```text
attempt 1 failed: RateLimitError
attempt 2 failed: RateLimitError
attempt 3 failed: InternalServerError
statuses seen: [429, 429, 500, 200]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An insurance company in Bengaluru summarises claim documents overnight with an LLM API. The job keeps the SDK at max_retries=2 for quick blips. It wraps each document in a tenacity retry with up to 6 attempts and waits of up to 60 seconds for 429 and 5xx. A 400 such as a document that is too long is never retried. It is written to a failed list for a human to look at. When a 429 says insufficient_quota (the account is out of credit) the job stops completely because waiting will not add money to the account.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete retry mechanism written from scratch so that you can see every decision. It classifies errors and honours Retry-After and uses full jitter backoff and stops after a fixed number of attempts. The sleep function is injectable so the demo runs instantly and random is seeded so the output below is exactly what you will see.

```python
import random
import time


class HTTPError(Exception):
    def __init__(self, status, retry_after=None):
        super().__init__(f"HTTP {status}")
        self.status = status
        self.retry_after = retry_after


RETRYABLE_STATUS = {408, 409, 429, 500, 502, 503, 504}


def is_retryable(error):
    if isinstance(error, (TimeoutError, ConnectionError)):
        return True
    if isinstance(error, HTTPError):
        return error.status in RETRYABLE_STATUS
    return False


def backoff_delay(attempt, base=0.5, cap=8.0):
    return random.uniform(0, min(cap, base * 2 ** attempt))


def call_with_retry(operation, max_attempts=4, sleep=time.sleep):
    for attempt in range(max_attempts):
        try:
            return operation()
        except Exception as error:
            if not is_retryable(error) or attempt == max_attempts - 1:
                print(f"attempt {attempt + 1}: {error} -> give up")
                raise
            if getattr(error, "retry_after", None) is not None:
                delay = error.retry_after
            else:
                delay = backoff_delay(attempt)
            print(f"attempt {attempt + 1}: {error} -> retry in {delay:.2f}s")
            sleep(delay)


def fake_server(results):
    queue = list(results)

    def operation():
        result = queue.pop(0)
        if isinstance(result, Exception):
            raise result
        return result

    return operation


if __name__ == "__main__":
    random.seed(7)
    no_wait = lambda seconds: None

    flaky = fake_server([
        ConnectionError("connection reset"),
        HTTPError(503),
        HTTPError(429, retry_after=2),
        "200 OK",
    ])
    print("result:", call_with_retry(flaky, sleep=no_wait))

    bad_request = fake_server([HTTPError(400), "never reached"])
    try:
        call_with_retry(bad_request, sleep=no_wait)
    except HTTPError as error:
        print("surfaced to caller:", error)

    always_down = fake_server([HTTPError(503)] * 4)
    try:
        call_with_retry(always_down, sleep=no_wait)
    except HTTPError as error:
        print("surfaced to caller:", error)
```

Output:

```text
attempt 1: connection reset -> retry in 0.16s
attempt 2: HTTP 503 -> retry in 0.15s
attempt 3: HTTP 429 -> retry in 2.00s
result: 200 OK
attempt 1: HTTP 400 -> give up
surfaced to caller: HTTP 400
attempt 1: HTTP 503 -> retry in 0.33s
attempt 2: HTTP 503 -> retry in 0.07s
attempt 3: HTTP 503 -> retry in 1.07s
attempt 4: HTTP 503 -> give up
surfaced to caller: HTTP 503
```

### 7.2 Code explanation

- RETRYABLE_STATUS holds the transient status codes. Everything else in the 4xx range is treated as permanent.
- is_retryable also treats Python's TimeoutError and ConnectionError as transient because they come from the network and not from your request.
- backoff_delay implements full jitter. It picks a random wait between 0 and the exponential ceiling which is capped at 8 seconds.
- When the server sends Retry-After the client waits exactly that long. This is why the 429 attempt waits 2.00 seconds.
- The 400 is raised after one attempt and the endless 503 is raised after four attempts. In both cases the caller gets the real error and not a vague one.

### 7.3 Best coding practices

- Retry only errors you have listed as transient. Never wrap a call in a bare except that retries everything.
- Always set a timeout on the request itself. A retry loop cannot help a call that hangs forever.
- Keep one retry layer per call path. If you add tenacity set the SDK's max_retries to 0.
- Log each retry with the attempt number and the status code so that you can see retry storms later.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Built in SDK retries in the OpenAI and Anthropic Python SDKs controlled by max_retries and timeout.
- tenacity for Python with decorators such as stop_after_attempt and wait_random_exponential and retry_if_exception_type.
- urllib3 Retry used with requests. Its default allowed_methods leaves out POST so plain POST calls are not retried unless you opt in.
- backoff for Python and p-retry for Node.js as lighter alternatives.

### 8.2 Frameworks

Agent and LLM frameworks also expose retry settings. LangChain chat models accept max_retries and every LangChain runnable has a with_retry method. LiteLLM has num_retries and can fall back to another model. Remember that these sit on top of the provider SDK so check that you are not stacking retries.

### 8.3 Tools

To test retry logic without a real outage use httpx.MockTransport as in the example above or a tool such as Toxiproxy that injects latency and dropped connections. Your metrics dashboard should show the retry count per endpoint.

### 8.4 When to use each

Use the SDK defaults for interactive chat where the user is waiting. Use tenacity or your own loop with longer waits for offline batch jobs. Use urllib3 Retry when you call a plain HTTP API without an SDK.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Short network blips and brief overloads are handled without the user ever seeing an error.
- Correct classification means permanent errors fail fast with a clear message instead of after a long wait.
- Backoff with jitter gives an overloaded provider room to recover instead of hammering it.

### 9.2 Drawbacks

- Every retry adds latency. Four attempts with backoff can add several seconds before the user sees a failure.
- Retries cost money when the failed attempt still used tokens such as a stream that broke halfway.
- Retrying a request with side effects can duplicate it unless the request is idempotent.
- Stacked retry layers can multiply traffic during an outage and make it worse.

### 9.3 Trade-offs

You trade a little extra latency on failure for far fewer failed user requests. For a chatbot keep the total retry time short because a user will not wait 60 seconds. For a nightly batch job a long patient retry is the right choice.

### 9.4 Common mistakes

- Retrying every exception including 400 and 401 that will never succeed.
- Using a fixed delay with no jitter so that all clients retry in lockstep.
- Ignoring Retry-After and retrying sooner than the server asked.
- Treating every 429 the same. A 429 with insufficient_quota means the account has no credit and needs a human and not a retry.
- Retrying with no attempt limit which turns an outage into an infinite loop.

---

## 10. Best Practices

### 10.1 Industry standards

The widely followed pattern is the same across providers. Retry connection errors and 408 and 429 and 5xx. Use capped exponential backoff with jitter. Honour Retry-After. Limit attempts to a small number such as 3 to 5. The OpenAI and Anthropic SDKs and the AWS SDKs all follow this pattern.

### 10.2 Optimization techniques

Make retries cheaper and safer. Keep prompts within limits so you do not hit 400 errors in the first place. Spread batch traffic over time to stay under rate limits. Use idempotency keys for create requests where the API supports them.

### 10.3 Performance recommendations

Cap both the single delay (for example 8 to 60 seconds) and the total time spent retrying. Set a per request timeout that matches the expected generation time. A short answer needs a much shorter timeout than a long report.

---

## 11. Real Company Usage

### 11.1 OpenAI

The official OpenAI Python SDK retries connection errors and 408 409 429 and 5xx responses twice by default with short exponential backoff and jitter. It honours the Retry-After header. You can see this in the example in section 6.1 and change it with max_retries.

### 11.2 Anthropic

The Anthropic Python and TypeScript SDKs use the same approach. They retry connection errors and 408 409 429 and 5xx responses twice by default. The 529 overloaded error is part of that 5xx group. You can tune this with max_retries.

### 11.3 Google

The Google SRE book describes retries with randomised exponential backoff and limits retries per request and per client with a retry budget so that retries cannot overload a backend. Google Cloud client libraries expose these settings through a Retry object with initial delay and multiplier and maximum delay.

### 11.4 Amazon Web Services

The AWS SDKs have built in retry modes named legacy and standard and adaptive. Standard mode uses exponential backoff with jitter and a default of 3 total attempts. The AWS Architecture Blog post Exponential Backoff And Jitter is the most cited explanation of why jitter matters.

### 11.5 Stripe

Stripe's client libraries can retry failed network requests automatically through a max network retries setting. They attach an idempotency key to such requests so that a retried payment is never charged twice. This is the pattern the idempotency lesson teaches.

### 11.6 Microsoft

Azure SDKs include a configurable retry policy with exponential backoff that also applies to Azure OpenAI calls. In .NET the open source Polly library is the standard way to add retry and timeout and circuit breaker policies.

### 11.7 Production architecture

A typical production setup has a per request timeout and one retry layer with jittered exponential backoff and a small attempt limit. It also has a retry budget or circuit breaker at the service level and metrics on retry counts. Permanent errors skip all of this and go straight to error handling.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a resilient LLM client wrapper that you can reuse in later projects. It should retry only transient errors and respect Retry-After and log every attempt.

### 12.2 Step-by-step implementation

1. Start from the call_with_retry function in section 7 and add a total time budget such as 20 seconds after which it stops even if attempts remain.
2. Plug it into the OpenAI SDK with max_retries=0 and map RateLimitError and InternalServerError and APIConnectionError to retryable.
3. Use httpx.MockTransport to simulate 503 and 429 with a Retry-After header and 400 and check each path.
4. Add a check for a 429 whose error code is insufficient_quota and make it stop immediately.
5. Print a summary at the end with total calls and retries and the final outcome.

### 12.3 Production-ready approach

A production ready version also records a metric for every retry and enforces a retry budget across the process. It is covered by unit tests that use a fake transport so that the behaviour is checked on every deploy.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is double retrying. A developer adds tenacity around an SDK call that already retries so one failure becomes 3 times 3 calls. The second most common bug is a bare except that retries a 400 caused by a prompt that is too long.

### 13.2 Debugging techniques

Turn on SDK debug logging to see each retry. For the OpenAI SDK set the environment variable OPENAI_LOG=debug. Check the x-stainless-retry-count header in your proxy logs or the attempt numbers in your own logs to find out which layer is retrying.

### 13.3 Monitoring

Track the retry rate and the final failure rate per endpoint and per status code. A rising 429 rate means you need more quota or smoother traffic. A rising 5xx rate points to the provider and is a good moment to check its status page.

### 13.4 Logging

Log the attempt number and status code and wait time and the provider's request id for every retry. The request id is what provider support will ask for.

### 13.5 Security

Never log the API key or the full Authorization header while logging retries. Keep the same authentication on every attempt and do not fall back to a different key with broader access just because a call failed.

### 13.6 Cost optimization

A failed attempt can still cost tokens. A streamed response that breaks halfway was already billed for the tokens it produced. Keep max attempts small for expensive calls and never retry permanent errors.

---

## 14. Summary

### 14.1 Key takeaways

- A retry mechanism classifies each failure. It retries connection errors and 408 and 429 and 5xx and gives up at once on other 4xx errors.
- Waits use capped exponential backoff with jitter and Retry-After overrides the computed wait.
- The OpenAI and Anthropic SDKs already retry twice by default so add your own layer only with care.

### 14.2 Important points to remember

- Always set a timeout and a maximum number of attempts.
- Keep exactly one retry layer per call path.
- Retrying a create request can duplicate it. The idempotency lesson shows how to stay safe.
- The next lesson covers pagination which is how you read long lists such as files or batch jobs page by page.

### 14.3 Quick revision

Retry mechanisms turn short transient failures into successful calls. Classify the error first. Retry only transient ones with capped exponential backoff and jitter and honour Retry-After. Stop after a few attempts and keep one retry layer. The next lesson covers pagination.

