# Retry Strategies

*AI Engineer › Prompting & APIs › Function Calling & Tool Calling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/retry-strategies

The previous lesson covered tool routing: choosing which tool should handle a request. Once a tool is chosen its call can still fail. This lesson covers retry strategies: deciding when to try a failed tool call again how long to wait and when to stop. In tool calling there are two kinds of retry. Your code retries temporary failures in the services behind a tool. The model retries when its own arguments were wrong.

![A tool call that failed temporarily retried sensibly by a retry strategy resulting in eventual success without giving up too early](../images/retry-strategies/1785914195615-993360315.png)

*This is exactly what a retry strategy does: giving a temporarily failed tool call a sensible second chance.*

---

## 1. Introduction

### 1.1 What is it?

A retry strategy is a set of rules for a failed call. It answers four questions. Is this failure worth retrying at all? How long should we wait before the next attempt? How many attempts are allowed? Is it safe to repeat this action without doing it twice? For tool calling it also decides whether the retry happens in your code or whether the error goes back to the model so it can fix its arguments.

### 1.2 Why does it exist?

Many failures are temporary: a network timeout a 503 from an overloaded service or a 429 rate limit. A second attempt a moment later often works. Other failures are permanent: a 404 for an order that does not exist or arguments that break the schema. Retrying those in code only wastes time. But a model that sent bad arguments can usually fix them if you show it the exact error. A good strategy treats each case differently.

### 1.3 Why should you learn it?

You met retries for plain HTTP calls in the Retry Mechanisms lesson of the API Request and Response module. Tool calling adds new problems: actions like refunds that must not happen twice model mistakes that need a different kind of retry and loops that can multiply cost. Getting this right is what makes an assistant feel reliable instead of fragile.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Redialing a phone call that dropped rather than assuming the person is unreachable forever is a sensible retry. A retry strategy applies that same reasonable persistence to a failed tool call.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A travel assistant's refund tool called a payment gateway that sometimes timed out. The first version retried three times with no delay and no idempotency key. During one gateway slowdown some customers received the same refund twice. The fixed version retries only timeouts and 5xx errors with exponential backoff and sends the same idempotency key on every attempt so the gateway processes each refund once.
> 
> This is an illustrative scenario. Duplicate payments from naive retries are a well known risk that payment providers warn about.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tool execution turns every failure into a result instead of a crash. A retry strategy decides what happens next: try again in code send the error to the model or stop and tell the user.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Retry | Attempting a failed operation again |
| Transient error | A temporary failure such as a timeout connection reset 429 or 5xx that may succeed later |
| Permanent error | A failure that will not change on retry such as 400 401 403 or 404 |
| Exponential backoff | Doubling the wait after each failed attempt for example 0.5 then 1 then 2 seconds |
| Jitter | Adding randomness to each wait so many clients do not retry at the same instant |
| Max attempts | The limit on tries before giving up |
| Idempotency key | A unique id sent with an action so the server performs it only once even if the request is repeated |
| Model self-correction | Sending a validation error back to the model as a tool result so it can call the tool again with fixed arguments |

### 3.2 Fundamental principles

Giving up on the first failure turns every small glitch into an error for the user. Retrying everything blindly is just as bad. It hammers a struggling service repeats actions that should happen once and wastes time on errors that cannot succeed. A good strategy retries only what can succeed waits longer each time with some randomness stops after a few attempts and makes repeated actions safe.

![Giving up immediately having one failure end the whole attempt compared with a retry strategy giving a temporary failure a sensible second chance](../images/retry-strategies/1785914197444-229350943.png)

*This comparison shows exactly what a retry strategy adds: resilience against failures that are only temporary.*

### 3.3 Important components

- An error classifier that separates transient errors permanent errors and bad arguments from the model.
- A delay rule usually exponential backoff with jitter and a maximum delay. If the server sends a Retry-After header wait at least that long.
- A maximum attempt limit and an overall time budget for user facing requests.
- Idempotency keys for any tool that changes data or moves money.
- A self-correction path that returns validation errors to the model with a small limit on model retries.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A tool call fails.
> - Classify the failure as transient permanent or bad arguments.
> - Transient: wait with backoff and jitter then retry in code up to the limit.
> - Bad arguments: return the exact validation error to the model as the tool result so it can call again.
> - Permanent or out of attempts: return a clear error so the model can explain it to the user.

### 4.2 Internal processing

Backoff with full jitter picks a random wait between zero and a ceiling that doubles after each attempt up to a cap. Doubling gives a struggling service room to recover. The randomness spreads out retries from many clients so they do not all arrive together. The official OpenAI and Anthropic Python SDKs already do this for their own API calls. By default they retry twice on connection errors 408 409 429 and 5xx responses and you can change it with max_retries when creating the client. Your own tools need the same care.

![A tool call failing deciding whether the failure is likely temporary waiting a reasonable amount of time before trying again retrying the call and stopping after a reasonable number of attempts](../images/retry-strategies/1785914199115-938341881.png)

*This flow is exactly the practical process behind sensibly retrying a temporarily failed tool call.*

### 4.3 Data flow

Common strategies are fixed delay which waits the same time on every retry exponential backoff which waits longer after each failure and exponential backoff with jitter which adds randomness. All of them need a maximum number of attempts. For tool calling add a second loop around the model: when arguments are invalid the error travels back to the model as a tool result and the model sends a corrected call.

![Common retry strategies including fixed delay waiting the same amount of time each retry exponential backoff waiting longer after each failed attempt and max attempts stopping after a set number of retries](../images/retry-strategies/1785914200795-439930645.png)

*Recognizing these strategies together is exactly what a developer needs to implement a sensible retry approach.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing to handle temporary tool failures evaluates a failed call for whether retrying makes sense. The retry is attempted with an appropriate delay strategy and the call eventually succeeds or fails permanently after reasonable attempts.

![An application needing to handle temporary tool failures failed tool call evaluated for whether retrying makes sense retry attempted with an appropriate delay strategy call eventually succeeding or failing permanently after reasonable attempts](../images/retry-strategies/1785914202460-356274349.png)

*This end-to-end view is exactly how a retry strategy fits into a real application handling temporary tool failures.*

### 5.2 Component interaction

- The next lesson covers dynamic tool selection: choosing which tools to offer based on context.
- This builds on tool execution from this module and the Retry Mechanisms and Idempotency lessons from the API Request and Response module.
- Retry Policies in the API Production Concepts module and the Retry Pattern lesson in the AI Agents and Tool Calling part of the course take this further.

### 5.3 Scalability considerations

At scale retries multiply load. If 1,000 clients each retry 3 times without delay a short outage becomes 4,000 requests. Backoff with jitter and a low attempt limit prevent this retry storm. Some teams also add a circuit breaker that stops calling a failing service for a short time after many errors.

### 5.4 Where it fits in production

Production applications apply a retry strategy to every tool call that depends on an external system prone to occasional temporary failure.

---

## 6. Examples

### 6.1 Beginner example

Classify errors and compute backoff delays with full jitter. This code runs as is and uses a seeded random generator so the output is repeatable.

```python
import random

RETRYABLE_STATUS = {408, 429, 500, 502, 503, 504}


def is_retryable(status_code):
    return status_code in RETRYABLE_STATUS


def backoff_delay(attempt, base=0.5, cap=8.0, rng=random):
    exponential = min(cap, base * 2 ** (attempt - 1))
    return rng.uniform(0, exponential)


for status in (400, 404, 429, 503):
    print(status, "retry" if is_retryable(status) else "do not retry")

rng = random.Random(1)
for attempt in range(1, 6):
    ceiling = min(8.0, 0.5 * 2 ** (attempt - 1))
    print(f"attempt {attempt}: wait up to {ceiling:.1f} s, chosen {backoff_delay(attempt, rng=rng):.2f} s")

```

Output:

```text
400 do not retry
404 do not retry
429 retry
503 retry
attempt 1: wait up to 0.5 s, chosen 0.07 s
attempt 2: wait up to 1.0 s, chosen 0.85 s
attempt 3: wait up to 2.0 s, chosen 1.53 s
attempt 4: wait up to 4.0 s, chosen 1.02 s
attempt 5: wait up to 8.0 s, chosen 3.96 s

```

400 and 404 are not retried because the same request will fail the same way. The ceiling doubles each attempt up to the 8 second cap and the actual wait is a random value below it.

### 6.2 Intermediate example

Use the tenacity library instead of writing loops by hand. Retry only on specific exception types so a bad input fails immediately. The waits here are tiny so the example runs fast. This code runs as is.

```python
from tenacity import (
    retry,
    retry_if_exception_type,
    stop_after_attempt,
    wait_random_exponential,
)

attempts = {"count": 0}


class TransientError(Exception):
    pass


@retry(
    retry=retry_if_exception_type((TransientError, TimeoutError)),
    wait=wait_random_exponential(multiplier=0.01, max=0.1),
    stop=stop_after_attempt(4),
    reraise=True,
)
def fetch_train_status(train_no):
    attempts["count"] += 1
    print(f"attempt {attempts['count']} for train {train_no}")
    if attempts["count"] < 3:
        raise TransientError("railway API returned 503")
    return {"train_no": train_no, "status": "running 15 min late"}


@retry(
    retry=retry_if_exception_type((TransientError, TimeoutError)),
    stop=stop_after_attempt(4),
    reraise=True,
)
def fetch_pnr(pnr):
    print(f"checking PNR {pnr}")
    raise ValueError("PNR must have 10 digits")


print(fetch_train_status("12951"))
try:
    fetch_pnr("12345")
except ValueError as err:
    print("not retried:", err)

```

Output:

```text
attempt 1 for train 12951
attempt 2 for train 12951
attempt 3 for train 12951
{'train_no': '12951', 'status': 'running 15 min late'}
checking PNR 12345
not retried: PNR must have 10 digits

```

The train status call fails twice and succeeds on the third attempt. The PNR call raises ValueError which is not in the retry list so it fails at once. reraise=True makes tenacity raise the original error instead of its own RetryError.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> AWS documents exponential backoff with jitter in its Architecture Blog and builds it into the AWS SDKs. Stripe's API supports idempotency keys so a request retried after a network error does not create a second charge. The OpenAI and Anthropic Python SDKs retry rate limit and server errors automatically with backoff.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete refund tool with both retry layers. Bad arguments go back to the model which corrects them. A transient gateway error is retried in code with backoff. The idempotency key makes a repeated call return the same refund instead of paying twice. fake_model stands in for the LLM so the code runs without an API.

```python
import json
import random
import time

from pydantic import BaseModel, Field, ValidationError


class TransientError(Exception):
    pass


class RefundArgs(BaseModel):
    order_id: str = Field(pattern=r"^OD\d{4}$")
    amount_inr: int = Field(gt=0)


failures_left = {"refund_api": 1}
processed = {}


def issue_refund(order_id, amount_inr, idempotency_key):
    if idempotency_key in processed:
        return processed[idempotency_key]
    if failures_left["refund_api"] > 0:
        failures_left["refund_api"] -= 1
        raise TransientError("payment gateway timeout")
    processed[idempotency_key] = {"refund_id": "RF901", "order_id": order_id, "amount_inr": amount_inr}
    return processed[idempotency_key]


def call_with_backoff(func, max_attempts=3, base=0.05, **kwargs):
    for attempt in range(1, max_attempts + 1):
        try:
            return func(**kwargs)
        except TransientError as err:
            if attempt == max_attempts:
                raise
            delay = random.uniform(0, base * 2 ** (attempt - 1))
            print(f"  transient error ({err}), retry {attempt} after {delay:.2f} s")
            time.sleep(delay)


def execute(arguments_json, call_id):
    try:
        args = RefundArgs.model_validate_json(arguments_json)
    except ValidationError as err:
        problems = "; ".join(f"{e['loc'][0]}: {e['msg']}" for e in err.errors())
        return {"ok": False, "retry_by_model": True, "error": f"invalid arguments: {problems}"}
    try:
        result = call_with_backoff(issue_refund, idempotency_key=call_id, **args.model_dump())
        return {"ok": True, "result": result}
    except TransientError as err:
        return {"ok": False, "retry_by_model": False, "error": f"refund service unavailable: {err}"}


def fake_model(history):
    if not history:
        return '{"order_id": "1234", "amount_inr": "five hundred"}'
    return '{"order_id": "OD1234", "amount_inr": 500}'


def refund_with_self_correction(max_model_retries=2):
    history = []
    for model_try in range(1, max_model_retries + 2):
        arguments = fake_model(history)
        print(f"model try {model_try}: {arguments}")
        outcome = execute(arguments, call_id="call_abc")
        if outcome["ok"] or not outcome["retry_by_model"]:
            return outcome
        print(f"  sent back to model: {outcome['error']}")
        history.append(outcome)
    return {"ok": False, "error": "model could not produce valid arguments"}


random.seed(3)
print(json.dumps(refund_with_self_correction()))
print("second call with same id:", json.dumps(issue_refund("OD1234", 500, "call_abc")))

```

Output:

```text
model try 1: {"order_id": "1234", "amount_inr": "five hundred"}
  sent back to model: invalid arguments: order_id: String should match pattern '^OD\d{4}$'; amount_inr: Input should be a valid integer, unable to parse string as an integer
model try 2: {"order_id": "OD1234", "amount_inr": 500}
  transient error (payment gateway timeout), retry 1 after 0.01 s
{"ok": true, "result": {"refund_id": "RF901", "order_id": "OD1234", "amount_inr": 500}}
second call with same id: {"refund_id": "RF901", "order_id": "OD1234", "amount_inr": 500}

```

### 7.2 Code explanation

- RefundArgs validates the model's arguments. The first try fails on both fields and the exact messages go back to the model.
- The model's second try is valid so execution continues and the gateway's single timeout is retried in code after a short random delay.
- call_with_backoff retries only TransientError. Any other exception stops at once.
- issue_refund stores results by idempotency key so the final line returns the same refund RF901 without paying again. Use a key that identifies the action such as one per order and conversation.
- max_model_retries limits self-correction so a confused model cannot loop forever.

### 7.3 Best coding practices

- Retry only transient errors and never 400 401 403 or 404.
- Use exponential backoff with jitter a delay cap and a small attempt limit.
- Respect Retry-After headers on 429 and 503 responses.
- Send an idempotency key with every call that changes data.
- Return validation errors to the model with clear messages and limit model retries to one or two.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- tenacity a widely used Python library for retry decorators with backoff jitter and stop conditions.
- backoff a smaller Python library with similar decorators.
- urllib3 Retry and httpx transports for retrying at the HTTP level.
- The openai and anthropic SDKs with their built-in max_retries setting.

### 8.2 Frameworks

LangGraph supports a retry policy on nodes so a failing tool node is retried with backoff. LangChain runnables have with_retry. These are covered later in the LangGraph and Orchestration Frameworks parts of the course.

### 8.3 Tools

Monitoring tools should track retry counts per tool. A rising retry rate is often the first warning that a dependency is degrading before users see errors.

### 8.4 When to use each

Use the SDK's built-in retries for model API calls. Use tenacity or similar for your own tools that call networks. Use model self-correction for invalid arguments. Use idempotency keys whenever a retried action could happen twice.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A retry strategy recovers automatically from many temporary failures without user-visible disruption.
- Exponential backoff avoids overwhelming an already struggling system with rapid repeated attempts.

### 9.2 Drawbacks

- Retrying a permanently broken call wastes time and resources before eventually failing anyway.
- Poorly configured retries can add noticeable delay to a user-facing response.

### 9.3 Trade-offs

Retry strategies trade some added latency on failure for meaningfully better resilience against temporary issues.

### 9.4 Common mistakes

- Retrying an error that is clearly permanent like invalid input wasting time before failing anyway.
- Not setting a maximum attempt limit risking an endless retry loop.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses exponential backoff with a reasonable maximum attempt limit retrying only failures that are genuinely likely to be temporary.

### 10.2 Optimization techniques

Distinguish clearly between temporary and permanent failures avoiding wasted retries on errors that will never succeed.

### 10.3 Performance recommendations

Keep the maximum retry delay reasonable for user-facing features balancing resilience against acceptable response time.

---

## 11. Real Company Usage

### 11.1 AWS

AWS documents exponential backoff with jitter and its SDKs apply retries with backoff for throttling and transient errors.

### 11.2 Google

Google Cloud client libraries include configurable retry settings with exponential backoff for transient errors.

### 11.3 Stripe

Stripe supports idempotency keys so clients can safely retry requests that create charges or refunds.

### 11.4 OpenAI

The OpenAI Python SDK retries connection errors 408 409 429 and 5xx responses twice by default with exponential backoff and exposes max_retries.

### 11.5 Anthropic

The Anthropic Python SDK has the same default of two retries with backoff and returns overloaded and rate limit errors that clients should retry.

### 11.6 LangGraph

LangGraph lets you attach a RetryPolicy to a node with settings for maximum attempts backoff and which exceptions to retry.

### 11.7 Production architecture

A typical production architecture applies exponential backoff with a maximum attempt limit to every tool call dependent on an external system.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a retry layer for two tools: a read only train status lookup and a refund tool that must never pay twice.

### 12.2 Step-by-step implementation

1. Write an error classifier that labels errors as transient permanent or bad arguments.
2. Add backoff with jitter and a 3 attempt limit for transient errors using tenacity or your own loop.
3. Add an idempotency key to the refund tool and prove a repeated call does not create a second refund.
4. Return validation errors to a fake model and let it correct its arguments once.
5. Log every attempt with the error type and delay.

### 12.3 Production-ready approach

A production-ready approach uses exponential backoff a sensible maximum attempt limit and only retries failures genuinely likely to be temporary.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are retrying 400 errors that can never succeed retrying with no delay retrying non idempotent actions and creating double payments and nesting retries where the SDK retries twice your wrapper retries three times and the agent retries again for nine or more real attempts.

### 13.2 Debugging techniques

When a call is slow or fails count how many real attempts were made at each layer. Check which errors were classed as transient and whether a Retry-After header was ignored.

### 13.3 Monitoring

Monitor retry counts and eventual success rates especially for tools depending on external systems prone to instability.

### 13.4 Logging

Log every retry attempt and its outcome supporting debugging of persistent or unexpected failures.

### 13.5 Security

Retries can multiply traffic to a sensitive system. Respect rate limits and never retry authentication failures which can lock accounts or look like an attack.

### 13.6 Cost optimization

Every model self-correction is another paid model call and every retry adds latency. Keep model retries to one or two and give up early on permanent errors.

---

## 14. Summary

### 14.1 Key takeaways

- A retry strategy decides whether when and how many times to try a failed call again.
- Retry transient errors in code with exponential backoff jitter and a limit.
- Send bad argument errors back to the model so it can correct its call.
- Use idempotency keys so retried actions happen once.

### 14.2 Important points to remember

- Never retry permanent errors such as 400 or 404.
- Watch out for nested retries across SDK wrapper and agent layers.
- The next lesson covers dynamic tool selection choosing which tools are available based on context.

### 14.3 Quick revision

A retry strategy retries transient failures with backoff and jitter returns bad arguments to the model for self-correction stops after a few attempts and uses idempotency keys so actions are not repeated. The next lesson covers dynamic tool selection choosing which tools are available based on context.

