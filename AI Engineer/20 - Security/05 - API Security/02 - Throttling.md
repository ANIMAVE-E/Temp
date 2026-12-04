# Throttling

*AI Engineer › Security › API Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/throttling

Rate Limiting in the previous lesson put a hard cap on requests and rejected anything over it. This lesson covers Throttling. Throttling controls the speed of traffic. It smooths bursts by delaying or queueing extra requests and only rejects when the wait would be too long. It also covers the other side that AI engineers meet every day which is slowing your own calls to stay under an LLM provider's limits.

![A client sending requests faster than the system can handle gracefully throttling slowing that client down smoothly instead of rejecting it outright a system that stays stable and responsive even under heavy bursty load](../images/throttling/1785976719169-544125335.png)

*This is exactly what throttling does: smoothly slowing down a fast client rather than rejecting its requests outright.*

---

## 1. Introduction

### 1.1 What is it?

Throttling is controlling how fast requests are processed. Instead of rejecting a request the moment a limit is crossed the system holds it briefly and processes it when capacity frees up. A short burst becomes a steady flow. Note that the words are used loosely in industry. Some services such as AWS API Gateway call their 429 rejections throttling too. In this lesson throttling means slowing down and rate limiting means rejecting.

### 1.2 Why does it exist?

Real traffic is bursty. A mobile app wakes up and sends five calls at once or a batch job fires a hundred requests in a second. A hard limit would reject many of these even though the average rate is fine. Throttling absorbs short bursts and protects the backend from spikes. The client sees a little delay instead of an error.

### 1.3 Why should you learn it?

Your LLM features are usually on the receiving end. Providers limit requests per minute and tokens per minute and return HTTP 429 when you go over. A batch embedding job or an agent that fans out tool calls will hit those limits quickly. Client side throttling plus retry with backoff is what keeps such jobs running.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A highway on-ramp meter that lets cars merge one at a time smoothly controlling the flow of traffic rather than blocking the ramp entirely keeps the whole highway moving. Throttling smooths request flow into a system the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's nightly job sent 20000 documents to an embedding API as fast as it could. Most calls failed with 429 and the retries made it worse. Adding a client side throttle at the provider's limit and retrying with Retry-After finished the job in less time with no errors.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Rate limiting protects a service by saying no. Throttling protects it by saying wait. Both are needed. Throttling gives a smooth experience to normal bursty clients and rate limiting is the backstop for clients that keep pushing.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Throttling | Delaying or queueing requests so they are processed at a controlled rate |
| Burst | A short spike of requests above the normal rate |
| Token bucket | Tokens refill at a fixed rate up to a capacity. Each request uses one. The capacity allows bursts |
| Leaky bucket | Requests leave a queue at a fixed rate so output is perfectly smooth |
| HTTP 429 and Retry-After | The status for too many requests and a header telling the client how long to wait |
| Backoff with jitter | Waiting longer after each failure plus a small random amount so clients do not retry in sync |

### 3.2 Fundamental principles

Rate Limiting rejects requests beyond a fixed limit. Throttling slows request flow and rejects only when the queue or delay grows too large. Most real systems combine them. A bucket that allows a burst and delays a little more and rejects with 429 beyond that.

![Rate Limiting covered earlier being a hard cap rejecting requests beyond a fixed limit compared with Throttling smoothly slowing request flow rather than rejecting it outright](../images/throttling/1785976721112-960689413.png)

*This comparison shows exactly how throttling offers a gentler alternative to the hard cap of rate limiting.*

### 3.3 Important components

- A target rate such as 5 requests per second or 10000 tokens per minute.
- A burst size or queue length that says how much extra can wait.
- A maximum delay after which the request is rejected with 429 and Retry-After.
- On the client side a throttle plus retry with exponential backoff and jitter.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A client sends a burst of requests faster than the target rate.
> - The throttle checks its bucket. Requests within the burst size are served at once.
> - Extra requests are delayed until tokens refill.
> - If the needed delay is longer than the allowed maximum the request is rejected with 429 and a Retry-After value.

### 4.2 Internal processing

A token bucket stores up to capacity tokens and adds rate tokens each second. A request takes one token. When the bucket is empty the time until the next token is the delay. This is how Nginx limit_req works. Requests within the burst are queued and released at the set rate and anything beyond is rejected.

![A client sends a burst of requests faster than normal sustainable usage throttling detecting the burst and beginning deliberately slowing response delivery checking if the client's request rate settles back to a sustainable normal level requests continuing processing smoothly at a controlled sustainable pace if yes throttling continuing protecting the system from overload if no still excessive](../images/throttling/1785976722747-14829456.png)

*This flow is exactly the practical process behind smoothly managing a burst of requests without outright rejection.*

### 4.3 Data flow

Delays hold connections and memory on the server. A throttle must cap the queue length or the delay or a long burst will exhaust the server. That cap is where throttling hands over to rate limiting.

![Why throttling matters as a gentler complement to rate limiting including smoothing a burst keeping a system stable without fully rejecting a legitimate user protecting shared system resources from any single client overwhelming them and complementing Rate Limiting covered earlier with a gentler gradual response instead](../images/throttling/1785976724517-505554851.png)

*Recognizing these benefits together is exactly why throttling complements rate limiting rather than replacing it.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Requests arrive from many clients at uneven rates. A throttling layer at the gateway queues extra requests and releases them at the sustainable rate. The backend gets a steady stream and every client is served with a short delay unless it pushes far beyond the limit.

![Requests arriving at varying sometimes bursty rates from many different clients a throttling layer smoothing request flow delaying excess requests rather than rejecting them the underlying system receiving a steady manageable stream of requests every client eventually getting served just at a controlled sustainable pace](../images/throttling/1785976726179-55085009.png)

*This end-to-end view is exactly how throttling protects system stability while keeping every client eventually served.*

### 5.2 Component interaction

- The next lesson covers API Authentication which verifies who is calling. Per client limits depend on knowing that.
- It complements Rate Limiting from the previous lesson which rejects instead of delaying.
- Autoscaling from the Deployment and LLMOps course handles longer load rises while throttling handles short bursts.

### 5.3 Scalability considerations

Throttling spreads load over time so the backend can be sized for the average plus a burst and not for the worst spike. In a cluster the bucket state must be shared such as in Redis or limits must be split per instance.

### 5.4 Where it fits in production

Server side throttling usually sits in the API gateway or reverse proxy. Client side throttling sits in the code that calls outside APIs such as LLM providers and payment gateways.

---

## 6. Examples

### 6.1 Beginner example

The simplest throttle gives each request a fixed slot. Requests that arrive too close together wait for the next slot. This is a leaky bucket with a 0.25 second interval which means 4 requests per second.

```python
def schedule(arrivals, interval):
    next_free = 0.0
    plan = []
    for t in arrivals:
        start = max(t, next_free)
        plan.append((t, start, round(start - t, 2)))
        next_free = start + interval
    return plan


arrivals = [0.0, 0.05, 0.1, 0.15, 0.2, 1.0]
for arrived, starts, delay in schedule(arrivals, interval=0.25):
    print(f"arrived {arrived:.2f}s  processed {starts:.2f}s  delayed {delay:.2f}s")
```

```text
arrived 0.00s  processed 0.00s  delayed 0.00s
arrived 0.05s  processed 0.25s  delayed 0.20s
arrived 0.10s  processed 0.50s  delayed 0.40s
arrived 0.15s  processed 0.75s  delayed 0.60s
arrived 0.20s  processed 1.00s  delayed 0.80s
arrived 1.00s  processed 1.25s  delayed 0.25s
```

Five requests arrive within 0.2 seconds. None is rejected. They are spread out one every 0.25 seconds. The request at 1.00 still waits because the queue has not cleared yet. Output is perfectly smooth but even a small burst is delayed.

### 6.2 Intermediate example

A token bucket that allows a burst of 3 then delays more requests at 2 per second and rejects once the delay would exceed 1.5 seconds. Here eight requests arrive at the same instant.

```python
class DelayingTokenBucket:
    def __init__(self, rate, burst, max_delay):
        self.rate = rate
        self.capacity = burst
        self.max_delay = max_delay
        self.tokens = float(burst)
        self.last = 0.0

    def acquire(self, now):
        self.tokens = min(self.capacity, self.tokens + (now - self.last) * self.rate)
        self.last = now
        delay = 0.0 if self.tokens >= 1 else (1 - self.tokens) / self.rate
        if delay > self.max_delay:
            return "reject", round(delay, 2)
        self.tokens -= 1
        return "serve", round(delay, 2)


bucket = DelayingTokenBucket(rate=2, burst=3, max_delay=1.5)
for i in range(8):
    action, delay = bucket.acquire(now=0.0)
    if action == "serve":
        print(f"request {i}: served after {delay:.2f}s")
    else:
        print(f"request {i}: 429 Too Many Requests, Retry-After {delay:.2f}s")
```

```text
request 0: served after 0.00s
request 1: served after 0.00s
request 2: served after 0.00s
request 3: served after 0.50s
request 4: served after 1.00s
request 5: served after 1.50s
request 6: 429 Too Many Requests, Retry-After 2.00s
request 7: 429 Too Many Requests, Retry-After 2.00s
```

The first three use the stored tokens and go through at once. The next three are delayed by 0.5 and 1.0 and 1.5 seconds as tokens refill. Requests 6 and 7 would need 2 seconds so they get 429 with a Retry-After hint. Tokens can go below zero here because each delayed request reserves a future token.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Nginx's limit_req directive is a widely used real throttle. With a rate and a burst setting it queues extra requests and releases them at the set rate. Adding nodelay serves burst requests at once and only rejects beyond the burst which turns it into pure rate limiting. Requests over the burst get 503 by default and limit_req_status can change that to 429.

---

## 7. Code Implementation

### 7.1 Complete implementation

This implementation throttles your own calls to an LLM provider. Five summarization calls run concurrently but an AsyncThrottle spaces them at 5 per second. A fake provider returns one 429 so you can see retry with Retry-After and backoff with jitter.

```python
import asyncio
import random
import time


class AsyncThrottle:
    def __init__(self, per_second: float):
        self.interval = 1 / per_second
        self.next_slot = 0.0
        self.lock = asyncio.Lock()

    async def wait(self):
        async with self.lock:
            now = time.monotonic()
            slot = max(now, self.next_slot)
            self.next_slot = slot + self.interval
        await asyncio.sleep(slot - now)


class RateLimitError(Exception):
    def __init__(self, retry_after):
        self.retry_after = retry_after


class FakeLLMProvider:
    def __init__(self):
        self.calls = 0

    async def complete(self, prompt):
        self.calls += 1
        if self.calls == 3:
            raise RateLimitError(retry_after=0.3)
        await asyncio.sleep(0.01)
        return f"summary of {prompt}"


async def call_with_retry(provider, throttle, prompt, start, max_attempts=4):
    for attempt in range(max_attempts):
        await throttle.wait()
        try:
            result = await provider.complete(prompt)
            return f"{time.monotonic() - start:4.1f}s {result}"
        except RateLimitError as e:
            backoff = max(e.retry_after, 0.1 * 2 ** attempt) + random.uniform(0, 0.05)
            print(f"{time.monotonic() - start:4.1f}s 429 for {prompt}, retrying in {backoff:.1f}s")
            await asyncio.sleep(backoff)
    raise RuntimeError(f"gave up on {prompt}")


async def main():
    provider = FakeLLMProvider()
    throttle = AsyncThrottle(per_second=5)
    start = time.monotonic()
    tasks = [call_with_retry(provider, throttle, f"doc{i}", start) for i in range(5)]
    for line in await asyncio.gather(*tasks):
        print(line)


random.seed(7)
asyncio.run(main())
```

```text
 0.4s 429 for doc2, retrying in 0.3s
 0.0s summary of doc0
 0.2s summary of doc1
 1.0s summary of doc2
 0.6s summary of doc3
 0.8s summary of doc4
```

### 7.2 Code explanation

- AsyncThrottle hands out time slots 0.2 seconds apart. The lock only guards the slot calculation so tasks sleep in parallel.
- The 429 line prints first because it happens at 0.4s while gather prints results in task order at the end.
- On 429 the code waits for the larger of Retry-After and an exponential backoff plus random jitter. Jitter stops many clients retrying at the same instant.
- doc2 retries and goes through the throttle again so the retry also respects the rate. It finishes at 1.0s after doc3 and doc4.
- The official OpenAI and Anthropic Python SDKs already retry 429 errors a few times with backoff. A throttle in front of them avoids hitting the limit in the first place.

### 7.3 Best coding practices

- Combine throttling with a hard cap on delay or queue length.
- Send 429 with a Retry-After header when you reject so clients know how long to wait.
- On the client side throttle below the provider's limit and retry with backoff and jitter.
- Throttle by tokens as well as requests for LLM APIs because limits are often per token.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- asyncio.Semaphore limits how many calls run at once and pairs well with a rate throttle.
- aiolimiter provides an async leaky bucket limiter and tenacity provides retry with exponential backoff and jitter.
- limits and slowapi add token bucket style limits to Python web apps with Redis as shared storage.

### 8.2 Frameworks

API gateways such as AWS API Gateway and Kong and Envoy have built in rate and burst settings. Kubernetes uses API Priority and Fairness to queue requests to its own API server fairly instead of rejecting them at once.

### 8.3 Tools

Performance Monitoring from the AI Safety and Evaluation course shows when throttling kicks in. Load testing tools such as Locust and k6 let you send bursts and check the delays and 429s you get.

### 8.4 When to use each

Use server side throttling at the gateway for your own APIs. Use rate limiting as the backstop for abusive clients. Use client side throttling and retries for every outside API you call.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Normal bursty clients get a short delay instead of an error.
- The backend sees a steady load and can be sized for it.
- Client side throttling keeps batch jobs under provider limits so they finish reliably.

### 9.2 Drawbacks

- Throttling alone does not stop a determined abuser. A hard limit is still needed.
- Queued requests hold memory and connections on the server.
- Delays add latency which can push slow requests past client timeouts.

### 9.3 Trade-offs

Throttling trades a little latency for fewer errors and steadier load. Keep the maximum delay well below your clients' timeouts so a delayed request is not wasted.

### 9.4 Common mistakes

- Delaying without any cap so a long burst fills memory.
- Retrying 429 errors immediately in a loop which makes the overload worse.
- Throttling per server instance when the limit is meant to be global.
- Ignoring token per minute limits for LLM APIs and only counting requests.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is a token bucket with a rate and a burst at the gateway plus 429 with Retry-After beyond that. Clients use exponential backoff with jitter as described in the AWS Architecture Blog post on backoff and jitter.

### 10.2 Optimization techniques

Tune rate and burst from real traffic. Set the burst a little above the normal peak and the rate a little above the normal average.

### 10.3 Performance recommendations

Keep the throttle check cheap. An in memory bucket is enough for one instance. A Redis based bucket with an atomic Lua script works across many instances.

---

## 11. Real Company Usage

### 11.1 Nginx

Nginx's limit_req module implements a leaky bucket. With burst set it queues extra requests and releases them at the configured rate which is classic throttling.

### 11.2 AWS API Gateway

AWS API Gateway uses a token bucket with a steady state rate and a burst limit for each account and stage. Requests over the limit get 429 Too Many Requests.

### 11.3 Stripe

Stripe's engineering blog post on rate limiters describes several layers it uses. A request rate limiter and a concurrent request limiter and load shedders that drop less important traffic when the system is under stress.

### 11.4 OpenAI and Anthropic APIs

LLM providers set limits on requests and tokens per minute that depend on your usage tier. They return 429 when you exceed them and send headers about your remaining limit so clients can throttle themselves.

### 11.5 GitHub API

GitHub's REST API has primary and secondary rate limits. Its documentation tells clients to wait for the Retry-After time or until the reset time before trying again.

### 11.6 Kubernetes

The Kubernetes API server uses API Priority and Fairness. Requests are grouped by priority and queued fairly and only rejected with 429 when the queues are full.

### 11.7 Production architecture

A typical production setup throttles at the gateway with a token bucket and rejects beyond a maximum delay with 429. Background jobs and agents throttle their own outbound calls to LLM providers and retry with backoff.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an embedding pipeline that sends 200 short documents to a fake embedding API with a limit of 10 requests per second.

### 12.2 Step-by-step implementation

1. Write a fake async API that returns 429 with a Retry-After value when called more than 10 times in a second.
2. Run all 200 calls with no throttle and count the 429 errors.
3. Add the AsyncThrottle from section 7 at 9 per second and compare total time and errors.
4. Add retry with exponential backoff and jitter for any remaining 429s.
5. Add an asyncio.Semaphore to cap concurrent calls and measure the effect.

### 12.3 Production-ready approach

A production ready approach throttles at the gateway with a capped delay and returns 429 with Retry-After beyond it. Clients and jobs throttle their outbound calls and retry with backoff and jitter. Shared state in Redis keeps limits correct across instances.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an unbounded queue that grows until the server runs out of memory. Another is a retry loop with no backoff that floods a provider after the first 429. A third is a delay longer than the client's timeout so the client gives up after the server has done the work.

### 13.2 Debugging techniques

When users report slowness check throttle delay metrics first. If normal traffic is being delayed the burst is too small or the rate too low.

### 13.3 Monitoring

Track how many requests are delayed and how long they wait and how many are rejected per client. For outbound calls track 429 responses from each provider.

### 13.4 Logging

Log throttle and reject events with the client ID and current rate. Log provider 429s with the Retry-After value so you can tune your client side limits.

### 13.5 Security

Throttling connects to Rate Limiting in the previous lesson and to API Authentication next because per client limits need to know who the client is.

### 13.6 Cost optimization

Smoothing bursts lets you run fewer servers than the worst spike would need. Throttling outbound LLM calls avoids wasted failed requests and retries.

---

## 14. Summary

### 14.1 Key takeaways

- Throttling slows requests down instead of rejecting them at once.
- A token bucket allows a burst then delays and rejects beyond a maximum delay.
- Reject with 429 and Retry-After when the wait would be too long.
- Throttle your own calls to LLM providers and retry with backoff and jitter.

### 14.2 Important points to remember

- Always cap the queue or delay.
- Never retry 429 in a tight loop.
- The next lesson covers API Authentication which verifies who is calling an API.

### 14.3 Quick revision

Throttling smooths bursts by delaying requests and only rejects when the wait would be too long. Use it on your gateway and on your own outbound LLM calls. The next lesson covers API Authentication which verifies who is calling an API.

