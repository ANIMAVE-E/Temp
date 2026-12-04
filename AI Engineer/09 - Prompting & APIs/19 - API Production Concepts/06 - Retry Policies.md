# Retry Policies

*AI Engineer › Prompting & APIs › API Production Concepts* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/retry-policies

The previous lesson covered load balancing distributing requests across multiple service instances to keep any single one from being overwhelmed. This lesson covers retry policies the rules that decide when a failed request deserves another try.

![A client request failing waiting through a backoff delay then retrying until it gets a response](../images/retry-policies/1785915106078-738450490.png)

*This is exactly what a retry policy is: automatically waiting and trying a failed call again instead of giving up immediately.*

---

## 1. Introduction

### 1.1 What is it?

A retry policy is a set of rules that decide when and how a failed request gets tried again automatically. It covers what counts as a retryable failure how many attempts to make and how long to wait between them.

### 1.2 Why does it exist?

Retry policies exist because networks and services fail temporarily all the time. A brief timeout a dropped connection or a momentary overload should not turn into a permanent failure if trying again a moment later would succeed.

### 1.3 Why should you learn it?

Every API-calling application eventually meets transient failures. LLM APIs add their own. Rate limit errors with status 429 are routine at peak hours and providers return 500 or 503 or overloaded errors when capacity is tight. Knowing how to build a retry policy that recovers gracefully without hammering an already struggling service is a core production skill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A delivery app's payment call times out for a split second during a network hiccup. Instead of showing the customer an error the app waits briefly and tries the same call again and it succeeds the second time without the customer noticing anything went wrong.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Treating every transient network blip as a hard failure means real customers see errors for problems that would have resolved themselves a second later. Retry policies solve this by giving a failed call a few more chances before reporting it as broken.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a retry policy a single dropped packet or momentary service restart can cascade into failed checkouts broken workflows and frustrated users. Automatically retrying transient failures keeps the system resilient without needing a human to intervene.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Retry policy | The rules that decide whether to retry a failed call and how many times and how long to wait |
| Backoff | The delay inserted between retry attempts often increasing after each failure |
| Jitter | Random variation added to a backoff delay so many clients do not retry at the exact same moment |
| Retry-After | A response header in which the server says how long the client should wait before trying again |
| Idempotency | A property of an operation where repeating it produces the same result as doing it once making retries safe |

### 3.2 Fundamental principles

A good retry policy only retries failures that are likely to succeed on a second attempt. These include timeouts and dropped connections and HTTP 408 and 429 and 500 and 502 and 503 and 504 responses. It skips failures that will not change such as 400 bad request or 401 unauthorised or 404 not found. Trying those again just wastes time and load. When the server sends a Retry-After header the policy should wait at least that long.

![No retry policy losing a request on first failure compared with a retry policy backing off and trying again until it succeeds](../images/retry-policies/1785915108505-444567318.png)

*This is exactly the difference a retry policy makes: turning a single transient failure into an eventual success instead of a lost request.*

### 3.3 Important components

- A retryable error classifier deciding which failures are worth retrying.
- A backoff strategy controlling the delay between attempts.
- A maximum attempt limit preventing retries from continuing forever.
- Jitter spreading out retries so clients do not all retry in sync.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Send the request to the downstream service.
> - Check whether the call succeeded or failed.
> - If it failed check whether the error is retryable.
> - If retryable and attempts remain wait using the backoff delay then retry.
> - If attempts are exhausted or the error is not retryable stop and report the failure.

### 4.2 Internal processing

Internally a retry policy tracks the attempt count for each call. Each failure raises the delay ceiling for the next attempt often by doubling it so repeated failures back off instead of hammering the service. With full jitter the actual wait is a random value between zero and that ceiling. This spreads out clients that failed at the same moment.

![A request checked for success classified as retryable or not checked against attempts left and waiting through backoff before retrying](../images/retry-policies/1785915110062-935199635.png)

*This decision sequence is exactly how a retry policy decides whether and how to try a failed call again.*

### 4.3 Data flow

A retry policy breaks down into three moving parts working together: how many attempts are allowed how the delay grows between attempts and which errors even qualify for a retry in the first place.

![A retry policy broken into max attempts backoff strategy and a retryable error classifier](../images/retry-policies/1785915111759-106829586.png)

*These three pieces working together are exactly what define a retry policy's behavior.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a full request path a client call passes through load balancing covered in the previous lesson before reaching the API gateway. The retry layer wraps the actual downstream call retrying with backoff on transient failures and handing off to a circuit breaker once retries are exhausted.

![A client call passing through load balancing and an API gateway into a retry layer that retries downstream service calls before handing off to a circuit breaker](../images/retry-policies/1785915113885-357945166.png)

*This is exactly where a retry policy sits in a production request path absorbing transient failures before they ever reach the circuit breaker or the end user.*

### 5.2 Component interaction

- Circuit breakers covered in the next lesson take over once a retry policy's attempts are exhausted stopping calls to a service that keeps failing.
- Load balancing covered in the previous lesson spreads retried requests across multiple healthy service instances.
- Monitoring and logging covered later in this module track retry counts and failure rates to reveal when a downstream service is degrading.

### 5.3 Scalability considerations

Retry policies must scale carefully. If every client retries aggressively at the same moment the retries themselves can overwhelm an already struggling service. That is exactly why jitter and backoff exist. Watch out for retries at several layers too. If the SDK retries 3 times and your code retries 3 times and a gateway retries 3 times then one user request can become 27 calls to the provider.

### 5.4 Where it fits in production

Retry policies fit into any production system that makes network calls sitting between the caller and the downstream service to absorb transient failures before they become visible to the end user.

---

## 6. Examples

### 6.1 Beginner example

Wrapping a single API call in a loop that retries up to three times if it fails. This is a start but without a delay it retries instantly and without classification it also retries errors that can never succeed.

### 6.2 Intermediate example

Adding exponential backoff with jitter and only retrying failures classified as transient such as timeouts and 429 and 503 responses. The code in section 7 does exactly this and also honours Retry-After.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Payment processors such as Stripe let clients send an idempotency key with each charge request. A client can then safely retry a charge after a timeout because the server returns the original result instead of charging the customer twice.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable retry policy. It classifies errors by type and status code and uses exponential backoff with full jitter and honours Retry-After. A seeded random generator makes the printed delays the same on every run.

```python
import random
import time

RETRYABLE_STATUS = {408, 429, 500, 502, 503, 504}


class APIError(Exception):
    def __init__(self, status, retry_after=None):
        super().__init__(f"HTTP {status}")
        self.status = status
        self.retry_after = retry_after


class RetryPolicy:
    def __init__(self, max_attempts=4, base_delay=0.05, max_delay=1.0, seed=None):
        self.max_attempts = max_attempts
        self.base_delay = base_delay
        self.max_delay = max_delay
        self.random = random.Random(seed)

    def is_retryable(self, error):
        if isinstance(error, (TimeoutError, ConnectionError)):
            return True
        return isinstance(error, APIError) and error.status in RETRYABLE_STATUS

    def backoff_delay(self, attempt, error):
        if isinstance(error, APIError) and error.retry_after is not None:
            return min(error.retry_after, self.max_delay)
        cap = min(self.base_delay * (2 ** attempt), self.max_delay)
        return self.random.uniform(0, cap)

    def call(self, func, *args, **kwargs):
        for attempt in range(self.max_attempts):
            try:
                return func(*args, **kwargs)
            except Exception as error:
                if not self.is_retryable(error) or attempt == self.max_attempts - 1:
                    raise
                delay = self.backoff_delay(attempt, error)
                print(f"attempt {attempt + 1} failed with {error!r}, waiting {delay:.3f}s")
                time.sleep(delay)


def make_flaky_service(failures):
    remaining = list(failures)

    def service():
        if remaining:
            raise remaining.pop(0)
        return "success"

    return service


if __name__ == "__main__":
    policy = RetryPolicy(seed=42)
    flaky = make_flaky_service([TimeoutError("read timed out"), APIError(429, retry_after=0.2)])
    print("result:", policy.call(flaky))

    bad_request = make_flaky_service([APIError(400)])
    try:
        policy.call(bad_request)
    except APIError as error:
        print("gave up at once on", error)

```

### 7.2 Code explanation

- is_retryable treats timeouts and connection errors and the status codes in RETRYABLE_STATUS as transient. A 400 is raised straight away.
- backoff_delay uses the server's Retry-After when present. Otherwise it picks a random delay between zero and an exponentially growing cap which is called full jitter.
- call actually sleeps for the delay before the next attempt and re-raises the last error once attempts run out.
- make_flaky_service builds a fake service that raises the given errors in order and then succeeds.

```text
attempt 1 failed with TimeoutError('read timed out'), waiting 0.032s
attempt 2 failed with APIError('HTTP 429'), waiting 0.200s
result: success
gave up at once on HTTP 400
```

### 7.3 Retries with the OpenAI SDK

The OpenAI and Anthropic Python SDKs already retry connection errors and 408 and 409 and 429 and 5xx responses twice by default with backoff. You can change that with max_retries on the client or per request with with_options. If you add your own policy with tenacity then turn off the SDK retries so the two layers do not multiply. This needs an API key so it is shown without output.

```python
import openai
from openai import OpenAI
from tenacity import (
    retry,
    retry_if_exception_type,
    stop_after_attempt,
    wait_random_exponential,
)

client = OpenAI(max_retries=0, timeout=30)


@retry(
    retry=retry_if_exception_type(
        (openai.RateLimitError, openai.APITimeoutError, openai.APIConnectionError, openai.InternalServerError)
    ),
    wait=wait_random_exponential(multiplier=1, max=30),
    stop=stop_after_attempt(5),
    reraise=True,
)
def summarise(text):
    response = client.chat.completions.create(
        model="gpt-5-mini",
        messages=[{"role": "user", "content": f"Summarise in one line: {text}"}],
    )
    return response.choices[0].message.content


default_client = OpenAI()
patient_client = default_client.with_options(max_retries=5, timeout=60)

```

### 7.4 Best coding practices

- Only retry errors known to be transient and never retry validation or authorisation failures.
- Always cap the maximum delay and the maximum number of attempts.
- Add jitter so retries from many clients do not all land on the service at the same instant.
- Honour Retry-After headers and retry in only one layer of your stack.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- tenacity a popular Python library for configurable retry decorators.
- resilience4j a Java library providing retry backoff and circuit breaker patterns together.
- Polly a dot NET library for retry and resilience policies.

### 8.2 Frameworks

Many SDKs ship with built-in retry policies. The AWS SDK and Google Cloud client libraries do this for their APIs. The OpenAI and Anthropic Python SDKs retry twice by default and expose a max_retries setting.

### 8.3 Tools

API gateways and service mesh tools like Envoy and Istio can apply retry policies at the infrastructure level without changing application code.

### 8.4 When to use each

Use a dedicated retry library once the logic grows beyond a simple loop especially when you need backoff jitter and per-error classification handled consistently across many call sites.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Absorbs transient failures automatically without needing a human or the caller to intervene.
- Improves perceived reliability for end users since brief failures often go unnoticed.

### 9.2 Drawbacks

- Can increase latency for calls that end up failing anyway since each attempt adds delay.
- Naive retries without backoff can make an overloaded service even worse.

### 9.3 Trade-offs

Retry policies trade a small amount of added latency on failing calls for a large improvement in overall reliability as long as backoff and jitter keep retries from overwhelming the downstream service.

### 9.4 Common mistakes

- Retrying non-idempotent operations like a payment charge without protection against duplicate side effects.
- Retrying immediately without any backoff adding load to a service that is already struggling.
- Setting the maximum attempt count too high delaying failure reporting far longer than necessary.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice combines exponential backoff with jitter caps the maximum number of attempts and only retries errors explicitly classified as transient.

### 10.2 Optimization techniques

Use idempotency keys for operations like payments so a retried request cannot accidentally be applied twice.

### 10.3 Performance recommendations

Keep retry budgets low for latency-sensitive user-facing calls and reserve longer retry sequences for background or asynchronous jobs.

---

## 11. Real Company Usage

### 11.1 AWS

AWS SDKs implement exponential backoff with jitter by default for nearly every API call they make.

### 11.2 Google Cloud

Google Cloud client libraries retry transient errors automatically using configurable backoff settings.

### 11.3 Stripe

Stripe itself retries failed webhook deliveries with exponential backoff for up to three days. It supports idempotency keys on API requests so clients can retry a charge without creating a duplicate.

### 11.4 OpenAI

The OpenAI Python SDK retries connection errors and 408 and 409 and 429 and 5xx responses automatically with exponential backoff. The default is two retries and it can be changed with max_retries.

### 11.5 Microsoft Azure

Microsoft's Azure Architecture Center documents a Retry pattern with guidance on transient faults and backoff for cloud services.

### 11.6 Netflix

Netflix's Hystrix library which is now in maintenance mode combined timeouts and fallbacks with circuit breakers. It inspired today's resilience libraries such as resilience4j.

### 11.7 Production architecture

A typical production system wraps every outbound network call in a retry policy configured with backoff jitter and a sensible attempt cap feeding failure counts into monitoring so persistent problems get noticed quickly.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small client for an unreliable API endpoint adding a configurable retry policy with exponential backoff and jitter.

### 12.2 Step-by-step implementation

1. Write a function that calls an API endpoint that fails intermittently.
2. Wrap the call in a retry policy that classifies errors as retryable or not.
3. Add exponential backoff with jitter between attempts.
4. Log every attempt including the delay used and cap the maximum number of retries.
5. Test the client against a simulated endpoint that fails a fixed number of times before succeeding.

### 12.3 Production-ready approach

A production-ready version adds metrics for retry counts and final failure rates uses idempotency keys for unsafe operations and hands off to a circuit breaker once retries are consistently exhausted.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is retrying an error that is not actually transient like a malformed request that just delays an inevitable failure.

### 13.2 Debugging techniques

When retries seem excessive log the error type and attempt number for every retry then check whether the classifier is treating too many error types as retryable.

### 13.3 Monitoring

Track retry rate and final failure rate per endpoint since a rising retry rate is often the earliest sign that a downstream service is degrading.

### 13.4 Logging

Log each retry attempt with the error the attempt number and the backoff delay used so failure patterns are traceable after the fact.

### 13.5 Security

Avoid retrying authentication failures blindly since repeated failed attempts against an auth endpoint can look like or contribute to a brute-force pattern.

### 13.6 Cost optimization

Cap retry attempts carefully since retries against paid LLM APIs can quietly multiply usage costs. A request that timed out may still have been processed and billed by the provider so a retry can cost twice.

---

## 14. Summary

### 14.1 Key takeaways

- A retry policy automatically retries failed calls that are likely to succeed on a later attempt.
- Exponential backoff with jitter prevents retries from overwhelming a struggling service.
- Honour Retry-After and treat 429 and 5xx and timeouts as retryable but not 4xx client errors.
- Operations with side effects need idempotency keys before they can be retried safely.

### 14.2 Important points to remember

- Always cap both the maximum attempts and the maximum backoff delay.
- Use idempotency keys for any operation that must not be applied twice.
- The next lesson covers circuit breakers that take over once retries are consistently exhausted.

### 14.3 Quick revision

A retry policy automatically retries failed calls using backoff and jitter but only for errors that are actually likely to succeed the second time. The next lesson covers circuit breakers exploring how a system stops calling a service entirely once it keeps failing instead of retrying forever.

![This lesson on retry policies leading to the next lesson on circuit breakers](../images/retry-policies/1785915115383-976373043.png)

*Retry policies handle transient failures. The next lesson covers what happens once a service keeps failing anyway.*

