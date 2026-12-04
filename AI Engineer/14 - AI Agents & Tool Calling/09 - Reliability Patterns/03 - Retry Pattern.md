# Retry Pattern

*AI Engineer › AI Agents & Tool Calling › Reliability Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/retry-pattern

The previous lesson covered the validation pattern checking an agent's output against rules before it is trusted. This lesson covers the retry pattern deciding when and how an agent should try again after a call fails rather than giving up or crashing on the first error.

![A failed agent call waiting with backoff before trying again and succeeding on the second attempt](../images/retry-pattern/1785915452277-774216678.png)

*This is the retry pattern: a failed call waits then tries again instead of failing the whole request outright.*

---

## 1. Introduction

### 1.1 What is it?

The retry pattern is a strategy for automatically re-attempting a failed operation a model call a tool call or an API request instead of treating the first failure as final. A good retry implementation does not simply hammer the same call over and over. It checks whether the error is worth retrying waits an increasing amount of time between attempts and gives up after a defined limit rather than retrying forever.

### 1.2 Why does it exist?

Calls to external systems fail for reasons that have nothing to do with whether the request itself was valid. A network blip a momentary rate limit a service restarting these are transient conditions that usually resolve within seconds. The retry pattern exists because treating every failure as permanent wastes a huge share of otherwise-successful requests on conditions that would have cleared up on their own.

### 1.3 Why should you learn it?

Any agent that calls an LLM API or an external tool will hit transient failures eventually rate limits timeouts brief outages. Learning to retry correctly with the right backoff and the right limits is the difference between an agent that quietly recovers from a blip and one that either fails constantly or floods a struggling service with more requests.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **An agent that gave up on a five percent rate limit spike**
> 
> A team running a research agent that called a search API noticed their success rate dropped whenever traffic was high. Investigating they found the search API was returning a rate limit error on about five percent of calls during peak hours and their agent code treated any non-200 response as a hard failure. Adding a retry with backoff for rate limit errors specifically fixed almost the entire drop since nearly every rate-limited call succeeded on a second attempt a second or two later.

### 2.2 Business problem

> 💡 **Transient failures are the cheapest failures to fix**
> 
> A request that fails due to a two-second network blip and a request that fails because the input was invalid look identical from the outside: both return an error. But the first one usually succeeds if you just try again while the second one never will no matter how many times you retry. Businesses lose real revenue and user trust when they treat the first kind of failure the same as the second.

### 2.3 Why this concept is needed

> 💡 **Distributed systems fail in small temporary ways constantly**
> 
> Any system built from multiple services calling each other over a network experiences small failures routinely: a connection reset a momentary timeout a rate limit. This is normal expected behavior for distributed systems not a sign of something broken. The retry pattern is how software absorbs this normal noise without surfacing it as a user-facing failure.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Transient error | A failure likely to succeed if retried such as a timeout or rate limit |
| Permanent error | A failure that will not resolve on retry such as invalid input or bad authentication |
| Backoff | Increasing the delay between successive retry attempts |
| Jitter | Randomizing the delay slightly so many retries do not all land at once |
| Retry budget | A cap on retries. Per call it is the maximum number of attempts. Across a whole service it is often a ratio too (the Google SRE book suggests retries be at most about 10 percent of requests) |
| Idempotency | A property where retrying the same operation safely does not cause a duplicate effect |
| Retry-After | An HTTP header on 429 and 503 responses that tells the client how many seconds to wait before trying again |
| Feedback retry | Retrying a model call after a validation failure with the specific error added to the prompt so the next answer can fix it |

### 3.2 Fundamental principles

The retry pattern rests on distinguishing errors that are worth retrying from errors that are not. Retrying a permanent error like a malformed request wastes time and can even make things worse by adding load to an already struggling service. The second principle is that retries should be spaced out and bounded: unlimited immediate retries can turn a small hiccup into a much larger problem sometimes called a retry storm.

![Without retry any failure surfaces immediately to the user; with retry transient errors are checked waited on and retried while permanent ones fail fast](../images/retry-pattern/1785915454940-288558445.png)

*Without the retry pattern a two-second blip becomes a user-facing failure. With it the same blip resolves quietly on a second attempt.*

### 3.3 Important components

- An error classifier that decides whether a given failure is retryable
- A backoff strategy that spaces out successive attempts
- Jitter added to backoff to avoid synchronized retry spikes
- A retry budget that caps the number of attempts
- A fallback path for when the retry budget is exhausted

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **How a retry sequence runs**
> 
> - A call to the model or a tool fails.
> - The system checks whether the error is one worth retrying such as a timeout versus one that never will such as invalid input.
> - If not retryable the failure is raised immediately without wasting an attempt.
> - If retryable the system checks whether attempts remain in the retry budget.
> - If the budget is exhausted control passes to a fallback path instead.
> - If attempts remain the system waits using a backoff delay then tries the call again.

### 4.2 Internal processing

Internally a retry wrapper sits around the underlying call and tracks a small amount of state: how many attempts have been made and what the current backoff delay is. Each failure increments the attempt counter and for exponential backoff roughly doubles the delay before the next attempt up to a capped maximum so the wait never grows unreasonably long.

![A failed call checked for retryability checked against a retry budget waiting with backoff then attempted again](../images/retry-pattern/1785915457694-291623327.png)

*Every retry passes through the same two checks is this error retryable and is there budget left before it ever waits and tries again.*

### 4.3 Data flow

Three pieces of data flow through a retry decision: the error itself that determines retryability the attempt count so far that determines whether budget remains and the computed delay that determines how long to wait. Keeping these three separate makes it easy to reason about and test each part of the retry logic on its own.

![Fixed delay exponential backoff and backoff with jitter as three retry strategies feeding into a chosen strategy per case](../images/retry-pattern/1785915459641-635816888.png)

*Different situations call for different backoff strategies and production systems usually default to exponential backoff with jitter.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a production agent the retry layer wraps both model calls and tool calls and sits next to the validation layer from the previous lesson. There are two kinds of retry. A transient error (a timeout or a 429 or a 503) is retried with the same request after a backoff delay. A validation failure is retried at once with a different request: the specific error is added to the prompt so the model can correct itself. Waiting does not help a validation failure and resending the same prompt usually gives the same mistake. Both kinds share one retry budget and once it runs out control passes to a fallback.

![A request flowing through orchestrator validation a retry layer with backoff and on to a fallback pattern once the budget is exceeded](../images/retry-pattern/1785915461771-468579843.png)

*Retry sits right after validation catching both invalid output and transient tool errors and hands off to a fallback once its budget is spent.*

### 5.2 Component interaction

- Next Lesson: Fallback Pattern covering what happens once the retry budget is exhausted and the agent needs another way forward.
- Cross-reference: the tool retry lesson in the Tool Usage Patterns module which applies this pattern to individual tool calls inside the agent loop.
- Cross-reference: Validation Pattern the previous lesson whose rejections are one of the common triggers for a retry.

### 5.3 Scalability considerations

Naive retries can make an outage worse: if a service goes down and every client retries immediately and repeatedly the resulting flood of requests a retry storm can delay recovery even after the original problem clears. Jitter spreads retries out over time so they do not all land in the same instant and a bounded retry budget prevents any single failure from generating unlimited load.

### 5.4 Where it fits in production

In production retry logic is almost always paired with circuit breaking: if a downstream service is failing consistently rather than occasionally the system stops retrying against it for a cooldown period rather than continuing to hammer a service that is clearly down.

---

## 6. Examples

### 6.1 Beginner example

A beginner example: an agent calls a weather API and the call times out. A simple retry waits one second and tries again. If the second attempt succeeds the user never notices anything went wrong the first time.

```python
import time

attempts = {"n": 0}


def get_weather(city):
    attempts["n"] += 1
    if attempts["n"] == 1:
        raise TimeoutError("weather API timed out")
    return f"{city}: 31 C, clear sky"


def get_weather_with_one_retry(city):
    try:
        return get_weather(city)
    except TimeoutError as exc:
        print(f"First try failed ({exc}), retrying in 1 second")
        time.sleep(1)
        return get_weather(city)


print(get_weather_with_one_retry("Chennai"))
```

Output:

```text
First try failed (weather API timed out), retrying in 1 second
Chennai: 31 C, clear sky
```

### 6.2 Intermediate example

An intermediate example: an agent calls an LLM provider that returns a 429 rate limit error with a Retry-After value. The retry logic reads that value and waits exactly that long (capped at a maximum) before the next attempt rather than guessing at a fixed delay. The provider is simulated so the code runs offline.

```python
import time


class RateLimitError(Exception):
    def __init__(self, retry_after):
        super().__init__(f"429 Too Many Requests, retry after {retry_after}s")
        self.retry_after = retry_after


responses = [RateLimitError(retry_after=0.4), "Summary: three key points from the article."]


def call_llm(prompt):
    result = responses.pop(0)
    if isinstance(result, Exception):
        raise result
    return result


def call_with_retry_after(prompt, max_attempts=3, default_wait=1.0, max_wait=10.0):
    for attempt in range(1, max_attempts + 1):
        try:
            return call_llm(prompt)
        except RateLimitError as exc:
            if attempt == max_attempts:
                raise
            wait = min(exc.retry_after if exc.retry_after is not None else default_wait, max_wait)
            print(f"Attempt {attempt}: {exc}. Waiting {wait}s as the server asked")
            time.sleep(wait)


print(call_with_retry_after("Summarise this article"))
```

Output:

```text
Attempt 1: 429 Too Many Requests, retry after 0.4s. Waiting 0.4s as the server asked
Summary: three key points from the article.
```

### 6.3 Real-world production example

> 💡 **Payment processing agent with strict bounded retries**
> 
> A production agent that submits payment requests through a third-party processor retries network timeouts up to three times with exponential backoff but never retries a declined card since that error is permanent and retrying would only delay a decision the user is waiting on. Every retry also carries the same idempotency key so even if a retried request reaches the processor after an earlier attempt actually succeeded the processor recognizes the duplicate and does not charge the customer twice.

---

## 7. Code Implementation

### 7.1 Complete implementation

The example below implements a retry decorator with exponential backoff and jitter distinguishing retryable from permanent errors.

```python
import random
import time
from functools import wraps


class TransientError(Exception):
    """Raised for errors worth retrying: timeouts, rate limits, brief outages."""
    pass


class PermanentError(Exception):
    """Raised for errors that will not resolve on retry: bad input, bad auth."""
    pass


def retry_with_backoff(max_attempts=4, base_delay=0.5, max_delay=8.0):
    """Decorator that retries a function on TransientError, using exponential
    backoff with jitter, and gives up immediately on PermanentError."""
    def decorator(func):
        @wraps(func)
        def wrapper(*args, **kwargs):
            attempt = 0
            while True:
                attempt += 1
                try:
                    return func(*args, **kwargs)
                except PermanentError:
                    # Not retryable: fail immediately, no point trying again.
                    raise
                except TransientError as exc:
                    if attempt >= max_attempts:
                        # Retry budget exhausted, let the caller handle fallback.
                        raise
                    delay = min(base_delay * (2 ** (attempt - 1)), max_delay)
                    jitter = random.uniform(0, delay * 0.3)
                    wait_time = delay + jitter
                    print(f"Attempt {attempt} failed ({exc}), waiting {wait_time:.2f}s")
                    time.sleep(wait_time)
        return wrapper
    return decorator


# Simulated call: fails twice with a transient error, then succeeds.
_call_count = {"n": 0}


@retry_with_backoff(max_attempts=4, base_delay=0.2)
def call_flaky_api():
    _call_count["n"] += 1
    if _call_count["n"] < 3:
        raise TransientError("service temporarily unavailable")
    return {"status": "ok", "attempts": _call_count["n"]}


if __name__ == "__main__":
    result = call_flaky_api()
    print(f"Success: {result}")

    # Show a permanent error failing immediately, with no retries.
    @retry_with_backoff(max_attempts=4)
    def call_with_bad_input():
        raise PermanentError("invalid request: missing required field")

    try:
        call_with_bad_input()
    except PermanentError as exc:
        print(f"Failed immediately, no retry: {exc}")

```

Running the file prints the lines below. The wait times change slightly on every run because of the random jitter.

```text
Attempt 1 failed (service temporarily unavailable), waiting 0.22s
Attempt 2 failed (service temporarily unavailable), waiting 0.46s
Success: {'status': 'ok', 'attempts': 3}
Failed immediately, no retry: invalid request: missing required field
```

The decorator above handles transient errors. A validation failure needs a feedback retry instead. The next example sends the model's bad JSON and the exact validation error back as new messages. It stops when the output validates or the budget runs out. call_model is a stand-in that returns a bad answer first so the code runs offline.

```python
from pydantic import BaseModel, Field, ValidationError


class Refund(BaseModel):
    order_id: str
    amount: float = Field(gt=0)


fake_model_outputs = [
    '{"order_id": "ORD-7", "amount": "full"}',
    '{"order_id": "ORD-7", "amount": 499.0}',
]


def call_model(messages):
    return fake_model_outputs.pop(0)


def generate_validated(prompt, max_attempts=3):
    messages = [{"role": "user", "content": prompt}]
    for attempt in range(1, max_attempts + 1):
        raw = call_model(messages)
        try:
            return Refund.model_validate_json(raw)
        except ValidationError as exc:
            error = exc.errors()[0]
            feedback = f"Your JSON was invalid: {error['loc'][0]}: {error['msg']}. Return corrected JSON only."
            print(f"Attempt {attempt} rejected -> {feedback}")
            messages += [{"role": "assistant", "content": raw}, {"role": "user", "content": feedback}]
    raise RuntimeError("no valid output after retries")


print(generate_validated("Create a refund for order ORD-7 worth Rs 499"))
```

Output:

```text
Attempt 1 rejected -> Your JSON was invalid: amount: Input should be a valid number, unable to parse string as a number. Return corrected JSON only.
order_id='ORD-7' amount=499.0
```

### 7.2 Code explanation

- TransientError and PermanentError separate the two classes of failure explicitly driving the retry decision.
- retry_with_backoff wraps any function computing an exponential delay capped at max_delay on each retry.
- Jitter adds up to thirty percent extra random delay so concurrent retries do not synchronize.
- A PermanentError re-raises immediately without consuming a retry attempt.
- The main block shows both a call that succeeds after two transient failures and one that fails immediately.
- generate_validated is a feedback retry: it appends the failed output and the validation error to the conversation so the next attempt can fix the exact field that was wrong.

### 7.3 Best coding practices

- Always classify errors as retryable or not; never retry everything blindly.
- Use exponential backoff with jitter not a fixed delay for anything calling a shared service.
- Cap the retry budget and always define what happens once it is exhausted.
- Make retried operations idempotent wherever possible using an idempotency key for anything with side effects.
- Log every retry attempt with the error and delay so retry storms are visible in monitoring.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Tenacity the most widely used general-purpose retry library in Python.
- backoff a lighter decorator-based library focused specifically on backoff strategies.
- urllib3 and httpx that include built-in retry support for HTTP-level transient errors.
- AWS SDK retry configuration providing backoff and jitter out of the box for AWS service calls.

### 8.2 Frameworks

The official OpenAI and Anthropic Python SDKs already retry connection errors and 408 and 409 and 429 and 5xx responses twice by default with exponential backoff (set max_retries on the client to change this). If you wrap such a client in your own retry loop the attempts multiply so set one of them to zero or keep both small. LangChain chat models expose max_retries and any runnable can use .with_retry(). LangGraph lets you attach a RetryPolicy to a node. Workflow orchestration tools like Temporal build retry policies into the execution engine itself and track attempt state durably even across process restarts.

### 8.3 Tools

Circuit breaker libraries like pybreaker pair naturally with retry logic and stop retries against a service that is failing consistently rather than occasionally. Observability tools track retry counts and backoff delays as metrics making retry storms visible before they become outages.

### 8.4 When to use each

Use a general-purpose library like Tenacity for straightforward retry needs in application code. Use a durable workflow engine when retries need to survive a process crash or restart common in long-running agent workflows. Roll your own lightweight decorator as shown above when you need precise control over error classification specific to your domain.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Recovers automatically from transient failures without any user-visible impact.
- Reduces the number of failures that need human intervention or a support ticket.
- Makes agents noticeably more reliable in the face of normal network and service noise.
- With proper backoff absorbs load spikes gracefully rather than amplifying them.

### 9.2 Drawbacks

- Adds latency to any request that hits a transient failure sometimes several seconds.
- Poorly implemented retries can turn a small outage into a much larger one.
- Retrying non-idempotent operations can cause duplicate side effects like a double charge.
- Masking every failure with a retry can hide a real persistent problem from monitoring.

### 9.3 Trade-offs

More retry attempts and longer backoff windows recover from more transient failures but at the cost of higher latency on the requests that hit them. Fewer attempts and shorter windows keep latency predictable but give up on failures that might have resolved with one more try. Most teams tune retry counts per operation type low for anything user-facing and latency-sensitive higher for background jobs where latency matters less.

### 9.4 Common mistakes

- Retrying permanent errors like bad authentication wasting attempts that will never succeed.
- Using a fixed short delay instead of backoff that can worsen a service that is already struggling.
- Retrying a non-idempotent operation without an idempotency key risking duplicated effects.
- Setting no retry budget at all letting a single failure retry indefinitely.

---

## 10. Best Practices

### 10.1 Industry standards

Production systems classify errors explicitly retryable versus permanent rather than treating every non-success response the same way. Exponential backoff with jitter is the accepted default strategy across nearly every major cloud provider's own SDKs.

### 10.2 Optimization techniques

Respect rate limit headers when a service provides them like a Retry-After header rather than guessing at a delay. Cap maximum backoff so a chain of retries never waits an unreasonably long time on a single request the user is still waiting on.

### 10.3 Performance recommendations

Keep retry budgets low typically three to five attempts for latency-sensitive user-facing calls and reserve larger budgets for background or batch work where latency matters far less than eventual success.

---

## 11. Real Company Usage

### 11.1 AWS

AWS SDKs implement exponential backoff with jitter as the default retry behavior across every service client a pattern AWS itself popularized in its architecture guidance.

### 11.2 Stripe

Stripe's API strongly recommends idempotency keys specifically so that clients can safely retry payment requests without risking a duplicate charge.

### 11.3 Google Cloud

Google Cloud client libraries apply configurable retry policies with backoff to transient errors across their APIs by default.

### 11.4 Netflix

Netflix popularised circuit breakers alongside retries through its Hystrix library which stopped retries from overwhelming a struggling downstream service. Hystrix is now in maintenance mode and Netflix points new projects to Resilience4j which offers the same retry and circuit breaker ideas.

### 11.5 LangGraph

LangGraph lets you attach a RetryPolicy to any node with max_attempts and backoff_factor and jitter and a retry_on filter. By default it does not retry common programming errors such as ValueError and TypeError so only likely transient failures are retried.

### 11.6 OpenAI

OpenAI's official client libraries retry connection errors and rate limit and server errors twice by default with a short exponential backoff before surfacing a failure to the caller. The max_retries option on the client changes this.

### 11.7 Production architecture

A typical production setup wraps every external call model or tool in a retry layer configured per operation type with metrics tracking attempt counts and backoff delays feeding directly into alerting.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small document summarization agent that calls an LLM API and a document storage API both of which occasionally fail and wrap both calls in retry logic.

### 12.2 Step-by-step implementation

1. Write a client function for the LLM call and one for the document fetch call.
2. Define which exceptions from each client count as transient versus permanent.
3. Wrap both calls with a retry decorator using exponential backoff and jitter.
4. Set a retry budget of three attempts for the user-facing summarization request.
5. Add an idempotency key to any call that writes a result back to storage.
6. Log every retry attempt including the error and the computed delay.
7. Add a fallback path that returns a clear error message once retries are exhausted.
8. Write a test that simulates two transient failures followed by a success.

### 12.3 Production-ready approach

In production separate retry configuration from business logic entirely ideally in a config file or environment variable so operators can tune retry counts and backoff without a code change during an incident.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is retrying a permanent error because the error classifier is too broad treating every exception the same way. Another common bug is retrying a non-idempotent write operation without an idempotency key causing a duplicated effect when a retry succeeds after an earlier attempt actually went through.

### 13.2 Debugging techniques

When retries seem to be happening too often check the error classification logic first since an overly broad retryable category is the usual cause. When retries seem to be making an incident worse check whether jitter is actually applied and whether the retry budget is bounded across all callers not just one.

### 13.3 Monitoring

Track retry attempt counts backoff delays and eventual success or failure rates as metrics broken down by operation type. A sustained rise in retry counts for one operation even if requests still eventually succeed is often the earliest signal of a developing problem with a downstream service.

### 13.4 Logging

Log every retry attempt with the attempt number the error and the computed delay so a full retry sequence can be reconstructed from logs after the fact without needing to reproduce the failure live.

### 13.5 Security

Be careful that retry logic does not become a vector for abuse: an attacker triggering repeated failures on purpose should not be able to cause a retry storm that amplifies load far beyond the original request rate.

### 13.6 Cost optimization

Bound retry budgets tightly on calls to metered APIs since every retried model call is a call you pay for again. Respect provider rate limit headers rather than retrying blindly since ignoring them often just wastes further attempts on a call that will fail again immediately.

---

## 14. Summary

### 14.1 Key takeaways

- The retry pattern automatically re-attempts failed calls that are likely transient rather than failing immediately.
- Classifying errors as retryable or permanent is what makes retries useful instead of wasteful.
- Exponential backoff with jitter and a bounded retry budget prevent retries from worsening an outage.

### 14.2 Important points to remember

- Make retried operations idempotent wherever they have a real-world side effect.
- Always define what happens once the retry budget is exhausted.
- The next lesson covers the fallback pattern what an agent does after retries run out.

### 14.3 Quick revision

The retry pattern automatically re-attempts a failed call when the error looks transient using backoff and jitter to space attempts out and a bounded budget to avoid retrying forever. The next lesson covers the fallback pattern exploring what an agent does once that retry budget is exhausted and the original path still is not working.

![This lesson retry pattern leading into the next lesson fallback pattern](../images/retry-pattern/1785915463962-877623106.png)

*Once retries are exhausted the next lesson covers what the agent falls back to instead.*

