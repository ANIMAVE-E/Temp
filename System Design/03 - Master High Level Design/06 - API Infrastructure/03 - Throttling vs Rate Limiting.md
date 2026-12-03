# Throttling vs Rate Limiting

*Master High Level Design › API Infrastructure*

Source: https://algorithmxlr8.io/hld/throttling-vs-rate-limiting

The story starts with two phone calls to the same customer service number.

The first call: you've called a bank's support line 50 times in the last minute trying to brute-force their automated system. The bank's system says: *"You've exceeded our call limit. Please try again in an hour."* They cut you off completely. You get nothing.

The second call: it's Black Friday and the customer service line is overwhelmed. Instead of letting you wait forever or cutting you off, the system says: *"All agents are busy. We'll call you back in 15 minutes."* You're still in the system. You'll still be served. Just slower.

The first scenario is **rate limiting**. The second is **throttling**.

Both control how much traffic a system accepts. But their intent, mechanism, response, and use cases are completely different. Rate limiting is a bouncer at the door. Throttling is a traffic management system on the highway. One decides who gets in. The other decides how fast everyone moves.

---

## 1. The core distinction

Rate limiting and throttling are two common techniques used to protect systems from overload, but they handle excess traffic in different ways.

### Rate Limiting

![Rate limiting example where 10 requests arrive, only 5 within the limit are processed, and the remaining 5 are rejected with 429](../images/throttling-vs-rate-limiting/1785396520723-150627049.png)

Rate limiting decides **whether a request should be allowed or rejected**.

In the diagram, 10 requests arrive, but the limit allows only 5 requests. The first 5 requests are processed, while the remaining 5 requests are rejected with a **429 Too Many Requests** response.

Think of rate limiting as a **hard wall**. Once the limit is reached, extra requests are dropped and the client must retry later.

---

### Throttling

Throttling decides **how fast requests should be processed**.

![Throttling example where all 10 requests are accepted but served gradually at a controlled rate instead of being rejected](../images/throttling-vs-rate-limiting/1785396520723-538293985.png)

In the diagram, all 10 requests are accepted, but they are not processed immediately. Instead, they are served gradually at a controlled rate.

Think of throttling as a **valve on a water pipe**. Requests are slowed down rather than rejected. The client waits longer but eventually receives a response.

---

## 2. Rate limiting

Rate limiting enforces a strict ceiling on how many requests a client can make within a given time window. Once the limit is reached, every additional request is rejected. The server returns a **429 Too Many Requests** response, and the client must wait before retrying.

### What Rate Limiting Is Designed For

**External API Exposure: **When you expose an API to third-party developers, you need hard limits. If a buggy script suddenly sends 100,000 requests, the system should only allow the configured quota and reject the rest. This prevents one client from overwhelming the platform.

**Security and Abuse Prevention: **Rate limiting is commonly used on login, signup, password reset, and OTP endpoints. It helps protect against brute-force attacks, credential stuffing, scraping, and account enumeration by limiting how many attempts can be made in a short period.

**Quota Enforcement: **Many products use rate limits as part of their pricing model. For example, a free plan may allow 100 requests per minute, while a premium plan allows 10,000 requests per minute. Once the quota is exhausted, requests are rejected until the limit resets or the user upgrades.

**Protecting Shared Infrastructure: **In multi-tenant systems, one customer should not consume all available resources. Rate limiting ensures every client gets a fair share of system capacity and prevents noisy neighbors from affecting other users.

---

### What the Client Experiences

Suppose the limit is **100 requests per minute**.

- Requests 1–100 → **200 OK**
- Request 101 → **429 Too Many Requests**

The response usually includes headers such as:

- **X-RateLimit-Limit** → Maximum allowed requests.
- **X-RateLimit-Remaining** → Requests still available.
- **X-RateLimit-Reset** → Time when the limit resets.
- **Retry-After** → How long the client should wait before retrying.

These headers help clients slow down and avoid continuously hitting the limit.

> The client must handle the 429 explicitly. A well-behaved client reads`Retry-After`, waits, and retries. A poorly-behaved client immediately retries in a loop, generating more 429s which is why rate limiting alone without backoff guidance creates retry storms.

---

## 3. Throttling

Throttling does not reject requests. Instead, it controls **how fast requests are processed**. When traffic becomes too high, requests are slowed down, queued, or served with reduced quality, but they are still handled by the system.

Think of throttling like water flowing through a pipe. If too much water arrives at once, the pipe does not block it completely. Instead, the flow is controlled so the pipe is not overwhelmed. The requests eventually get through, just at a slower pace.

---

### 1. Queue-Based Throttling

![Queue based throttling where excess requests are placed into a queue and workers process them gradually at a controlled rate](../images/throttling-vs-rate-limiting/1785396520724-384935832.png)

In queue-based throttling, excess requests are placed into a queue instead of being processed immediately. Workers then process requests from the queue at a safe and controlled rate.

**For exampl**e, if 10,000 users request a report at the same time, the system can place all requests into a queue and process them gradually. No requests are lost, but some users may need to wait longer.

This approach is commonly used in background jobs, email systems, exports, Kafka, RabbitMQ, and other asynchronous processing systems.

The key idea is simple: **all requests are served, but some wait in line.**

---

### 2. Delay Injection

![Delay injection sequence where the server detects heavy load, injects a wait before processing, then returns a delayed but successful response](../images/throttling-vs-rate-limiting/1785276862791-735177703.png)

In delay injection, the system intentionally adds waiting time before processing a request. Instead of immediately rejecting the request, the system slows the client down.

For example, if an API is under heavy load, the client may need to wait a few seconds before the request is processed. The request still succeeds, but it takes longer to complete.

Cloud providers often use this approach. Rather than instantly returning an error, they gradually increase the waiting time and retry automatically.

The key idea is simple: **requests are delayed instead of rejected.**

****

---

### 3. Degraded Response

![Degraded response throttling where a full response is returned under normal load and a simpler lower quality response is returned under high load](../images/throttling-vs-rate-limiting/1785276864506-300417929.png)

In degraded response throttling, the system returns a simpler or lower-quality response to reduce processing cost.

For example:

- A search engine may return 5 results instead of 10.
- A map service may return lower-resolution map tiles.
- A video platform may reduce video quality from 1080p to 480p.

The user still receives a response, but it is not the full version.

---

## 4. The request lifecycle

The request lifecycle shows what happens from the moment a request reaches the server until it is either processed, delayed, or rejected.

### 1. Rate Limiting Lifecycle

![Rate limiting lifecycle where a request is checked against the counter and limit, processed if within limit, or rejected with 429 if the limit is reached](../images/throttling-vs-rate-limiting/1785396520724-140490149.png)

When a request arrives, the system first checks the client's request counter against the configured rate limit.

If the client is still within the limit, the request is processed normally.

If the limit has already been reached, the request is immediately rejected with a **429 Too Many Requests** response. The server does not process the request, and the client must wait and retry later.

The key idea is simple: **extra requests are dropped, so the client is responsible for retrying.**

---

### 2. Throttling Lifecycle

![Throttling lifecycle where a request is checked against system load, processed immediately if capacity allows, or queued delayed or degraded and eventually processed under heavy load](../images/throttling-vs-rate-limiting/1785396520724-571442702.png)

When a request arrives, the system first checks its current load, such as CPU usage, queue length, or response latency.

If the system has enough capacity, the request is processed immediately.

If the system is under heavy load, the request is not rejected. Instead, it is queued, delayed, or served with a degraded response.

Eventually, the request is processed once the system has enough capacity.

****

---

### 3. Operational Difference

- With rate limiting**, excess requests are permanently lost unless the client retries.
- With throttling**, excess requests are preserved. They may take longer to complete, but they are eventually processed.

For non-critical operations, such as loading a webpage, rejecting a request is often acceptable. However, for critical operations like payment processing or order creation, delaying the request is usually better than losing it.

---

## 5. How throttling signals the client

When a system is throttling, it needs to communicate this meaningfully. Unlike rate limiting's definitive 429, throttling communicates *congestion* the system is stressed but hasn't given up on the request.

- HTTP 503 Service Unavailable with Retry-After:** the most common signal. "I'm overwhelmed right now. Try me again in N seconds." Unlike 429 (you sent too many), 503 means the server is the bottleneck, not the client's behaviour.
- HTTP 429 with longer Retry-After:** sometimes throttling is exposed as a 429 with a longer backoff. The client can't tell the difference between a hard rate limit and throttling from the status code alone. The `Retry-After` duration is the signal a 1-minute retry suggests quota, a 5-second retry suggests congestion.
- Slow responses without explicit signalling:** the most common form of implicit throttling. The system just takes longer to respond. CPU is high. The database is slow. Connection pools are exhausted. The response eventually arrives but takes 3 seconds instead of 50ms. From the client's perspective it's just latency. The system didn't reject anything it just got slow.
- `X-Throttle-Reason` headers:** a custom pattern some APIs use. "Your request is being throttled because server CPU is at 95%. Expected additional latency: 2s." Informative but rare.

---

## 6. Adaptive throttling

Static throttling applies fixed limits. Adaptive throttling watches real-time system signals and adjusts the flow dynamically. When the system is healthy, it runs at full speed. When signals degrade, it tightens the valve.

![Adaptive throttling monitoring real time system signals and adjusting flow between full speed when healthy and a tightened rate when signals degrade](../images/throttling-vs-rate-limiting/1785276869747-795739717.png)

This is how AWS SDK handles DynamoDB throughput limits.

When your requests start failing due to table throttling, the SDK doesn't immediately surface errors to your code it applies exponential backoff with jitter and retries transparently. The throttling is invisible to the application developer. The library handles it.

**Google's gRPC client libraries do the same thing. **

When a server returns a resource-exhausted status, the client library backs off automatically and retries. The application code sees either a successful response (eventually) or an error after the retry budget is exhausted.

---

## 7. Circuit breaker (throttling's close cousin)

Throttling and circuit breakers are often confused because they both slow or stop traffic to a downstream service. The distinction matters:

- Throttling:** "this system is stressed, slow down the rate you're sending requests."
- Circuit breaker:** "this system has failed, stop sending requests entirely until it recovers."

![State progression from a healthy system through throttling as load rises to the circuit breaker opening once errors and timeouts appear](../images/throttling-vs-rate-limiting/1785396520725-29063668.png)

The system starts in a **healthy state**, where CPU usage and latency are low, so all requests are processed normally.

As traffic increases, CPU usage and response time also increase. Instead of rejecting requests immediately, the system enables **throttling**, which slows down or queues requests to reduce the load and keep the system stable.

If the load continues to grow and the system starts experiencing many **errors or timeouts**, throttling is no longer enough.

At this point, the **Circuit Breaker** opens and temporarily stops sending requests to the unhealthy service, preventing further failures.

Once the dependent service recovers, the **Circuit Breaker** closes, traffic is gradually resumed, and the system returns to its **healthy state**.

> **Flow:** **Healthy → Throttling → Circuit Breaker → Recovery → Healthy**

---

## 8. Where each is implemented in the architecture

![Request path from external clients through CDN edge and API gateway rate limiting, then service mesh, message queue, and DB connection pool throttling](../images/throttling-vs-rate-limiting/1785396520725-494492045.png)

- External Clients:** Users, mobile apps, or third-party applications that send requests to your system.
- CDN / Edge (Cloudflare):** The first layer that blocks abuse, DDoS attacks, and excessive requests using rate limiting.
- API Gateway:** Applies rate limits for each user, API key, or endpoint before forwarding requests.
- Service Mesh (Envoy / Istio):** Monitors internal service health and slows requests when services are overloaded.
- Message Queues (Kafka):** Stores incoming requests and processes them gradually so no requests are lost.
- DB Connection Pool:** Limits the number of database connections and queues extra requests until a connection becomes available.
- Rate Limiting:** Rejects requests that exceed the configured limit with a 429 Too Many Requests** response.
- Throttling:** Slows down or queues requests instead of rejecting them, protecting the system during high load.

---

## 9. Real-world examples

****

- Stripe:** Stripe sets a fixed request limit for every API key. If you exceed the limit, it returns 429 Too Many Requests** and asks you to retry after some time.
- AWS DynamoDB:** When DynamoDB is under heavy load, it asks clients to slow down instead of rejecting them permanently. The AWS SDK automatically waits and retries the request.
- YouTube:** During heavy traffic, YouTube lowers the video quality (for example, 360p instead of 1080p) instead of rejecting the request. The user still gets the video.
- GitHub:** GitHub limits the total number of API requests. It also slows or restricts expensive search queries to protect the system from heavy workloads.
- Netflix:** When one microservice becomes slow or unhealthy, Netflix temporarily slows or blocks requests using a Circuit Breaker. Once the service recovers, traffic is allowed again gradually.

---

## 10. The complete comparison

![Complete comparison of rate limiting rejecting excess requests with 429 versus throttling delaying or queuing excess requests until they eventually succeed](../images/throttling-vs-rate-limiting/1785396520725-921535798.png)

---

## 11. When to use which

**Use rate limiting when:**

- You're exposing a public or partner API and need to enforce quotas
- You need to prevent abuse or brute force attacks
- You're monetising through API tiers with hard ceilings
- You need fairness in a shared multi-tenant system
- The client is external and must own retry responsibility

**Use throttling when:**

- You're protecting an internal service from overload
- The work is valuable and must not be lost (payments, writes)
- You're handling bursty traffic that spikes occasionally but isn't abuse
- You want the system to self-regulate based on real load signals
- You're building an async pipeline where queuing is natural

**Use both together when:**

- External clients hit your API gateway (rate limit them per key)
- Those requests flow to internal services (throttle the service-to-service calls)
- The internal services talk to databases (throttle via connection pools)
- Rate limiting at the edge protects fairness; throttling inside protects stability

---

## 12. HLD interview

When the interviewer says "how do you prevent your service from being overwhelmed?" the answer isn't just "rate limiting." The strongest answer distinguishes the two and applies each correctly.

****

- Explain the difference: **Rate limiting sets a fixed limit on requests. If a client exceeds the limit, the request is rejected with 429 Too Many Requests**. Throttling does not reject requests. It slows them down or queues them until the system has capacity.
- Where to use each: **At the API Gateway, I'd use rate limiting** to prevent abuse and enforce client quotas. Between internal services, I'd use throttling** to slow requests when downstream services become busy.
- For critical operations: **For operations like payments, I wouldn't reject requests. I'd place them in a queue (such as Kafka) and process them at a safe speed. Requests may be delayed, but they are not lost.
- Tools I'd use: **For rate limiting, I'd use Kong**, NGINX**, or AWS API Gateway** with Redis**. For throttling, I'd use Envoy**, Kafka**, or the AWS SDK's automatic retry mechanism.
- Production considerations: **To avoid retry storms, I'd add random delays (jitter) before clients retry. For throttling, I'd monitor queue size and set a maximum queue limit to prevent the queue from growing forever.

That answer layered, precise, with specific tools and failure modes is what distinguishes a system design answer that sounds like production engineering from one that sounds like a textbook.
