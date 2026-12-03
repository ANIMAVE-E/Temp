# Design Rate Limiter

*High Level Design Interview Practice › Distributed Infrastructure*

Difficulty: **Medium** · Asked: **High** · Companies: Stripe, Cloudflare, Amazon

Source: https://algorithmxlr8.io/hld-problems/design-rate-limiter

## 1. Problem Statement

Picture a single public API endpoint the moment it becomes popular. Most of the traffic hitting it is completely legitimate, real users doing real things, but somewhere in that traffic there is also a misconfigured retry loop hammering the same endpoint a thousand times a second, a scraper trying to pull an entire catalog in one afternoon, and occasionally something worse, a credential stuffing attack trying thousands of password guesses as fast as the server will accept them.A **rate limiter** is the piece of infrastructure that decides, for every single request, whether it gets to proceed or gets turned away, based on how many requests that same client has already made in some recent window of time. It sits close to the front door of the system, before expensive work happens, and it is one of the few pieces of infrastructure that is simultaneously a performance safeguard, a cost control, a fairness mechanism between tenants, and a security control against abuse.

So the job here is precise: build a service that can answer the question "has this client already used up its budget" in a few milliseconds, correctly, for every request flowing through a system that might be running on hundreds of stateless application servers at once. Everything else in this document, the four algorithms, the distributed coordination, the failure handling, exists to answer that one question reliably at scale.

---

## 2. Functional Requirements

Strip away the interesting distributed systems problems for a moment and ask what this thing actually needs to do for the people who configure it and the clients who bump into it.

### 2.1 The must-haves

- **Accept or reject a request:** given an identity for the caller and the limit that applies to them, decide within a few milliseconds whether this specific request should proceed.
- **Track usage accurately over a rolling time window:** a limit of 100 requests per minute needs to mean roughly 100 requests in any trailing 60 second window, not just within artificial clock aligned buckets.
- **Communicate the decision clearly:** an accepted request proceeds untouched, a rejected request gets an explicit, actionable response rather than silence.

### 2.2 The features that make it a real product

- **Multiple limiting dimensions:** per user, per IP address, per API key, per endpoint, and meaningful combinations of those, since a single global limit is almost never what a real API needs.
- **Configurable limits per plan or tier:** a free tier customer and an enterprise customer calling the exact same endpoint should be able to have very different budgets, without shipping new code.
- **Quota visibility:** a client should be able to see how much of its budget remains before it actually runs out, the same way GitHub or Stripe expose remaining call counts in response headers.
- **Graceful degradation instead of silent drops:** a rejected request gets a clear status code and, wherever possible, guidance on when to retry.

### 2.3 How limits vary by plan or tier

Real products almost never ship with one flat number. A reasonable shape: each client belongs to a plan, each plan maps to a policy, and each policy defines one or more rules, a limit value, a window size, and which algorithm backs it, scoped to a particular endpoint or endpoint group. Changing a limit should be a configuration change, never a code deploy, since a limit that needs a full release cycle to adjust is a limit that will not get adjusted fast enough when it actually matters.

---

## 3. Non-Functional Requirements

Functional requirements describe what this system does. The non-functional requirements below describe how well it has to do it, and for a rate limiter specifically, most of these constraints are unusually strict, because this component sits directly in the hot path of every single request the platform serves.

### 3.1 Scalability

This has to keep pace with the platform total request volume, not some fraction of it. Every request, whether it eventually succeeds or fails, needs a rate limit check first, which means this system scales one to one with overall API traffic, unlike a cache that might only see a fraction of reads.

### 3.2 Availability

A rate limiter that is itself unavailable is a strange kind of outage: it can either silently fail open and stop protecting anything, or fail closed and take the entire API down with it. Either way, this component needs to be highly available, because its own downtime has an outsized blast radius compared to its size.

### 3.3 Reliability

Counts need to be dependable enough that a client genuinely under its limit is essentially never wrongly rejected, and a client genuinely over its limit is essentially never let through indefinitely. Perfect precision is not the bar, see Section 19 for why, but the system has to be trustworthy enough that engineering teams actually rely on it instead of building their own workaround.

### 3.4 Performance

A rate limit check should add single digit milliseconds of latency at p99, ideally well under 5 milliseconds, since this check runs in front of every request and any latency here is a tax paid by literally everything the platform does.

### 3.5 Fault Tolerance and Consistency

When the underlying counter store is unhealthy, the system should bend rather than break, and Section 20 spends real time on exactly what that bending should look like. On the consistency side, this system deliberately favors availability and low latency over perfect precision, a theme Section 19 explores in depth.

### 3.6 Security

This component is itself a security control, it is one of the primary defenses against brute force login attempts, credential stuffing, scraping, and basic denial of service attempts. It also needs to defend itself: an attacker who can make the rate limiter slow or wrong has effectively disabled a security boundary for the entire platform.

### 3.7 Putting numbers on it

Vague words like fast and reliable do not mean much without numbers behind them. Here is what the rest of this document is actually targeting.

| Requirement | Target |
|---|---|
| Rate limit check latency (p99) | Under 5ms |
| Availability | 99.99 percent, about 52 minutes of downtime a year |
| Check throughput | ~23,000 requests per second at peak, see Section 6 |
| Accuracy tolerance | Within a small, bounded margin, never a hard requirement of exact precision |
| Correctness on rejection | Zero tolerance for a rejected client receiving a silent, unexplained failure |

That last row matters more than it looks. A client that gets throttled without any explanation will assume the API is broken and either give up or, worse, retry aggressively and make the overload worse, which is exactly why Section 9 spends so much time on the shape of a rejection response.

---

## 4. Clarifying Questions

Before drawing a single box, it is worth stopping to ask the interviewer a handful of pointed questions, since the answers genuinely change the shape of this design.

1. "What are we actually protecting, the backend from overload, a paid API from abuse, or both?" The answer changes whether accuracy or raw throughput matters more.
2. "Do different clients get different limits, or is this one global limit for everyone?" Per tier limits mean a real policy engine, a single global limit is a much smaller problem.
3. "What dimensions should limits apply to, per user, per IP, per API key, per endpoint, or combinations of those?" This decides how much work the key resolver in Section 8 has to do.
4. "How exact does this need to be? Is occasionally letting a few extra requests through acceptable?" This is the single biggest factor in choosing an algorithm in Section 8 and Section 24.
5. "Is this rate limiter deployed as middleware in a shared gateway, or as a library inside each service?" Section 7 and Section 24 both depend heavily on this answer.
6. "What should happen if the rate limiting store itself goes down, allow everything through or reject everything?" This is the fail open versus fail closed decision covered in Section 20.

### 4.1 Why bother asking at all

It is tempting to skip straight to Redis and Lua scripts, especially for a problem this well known. Resist that urge. An interviewer watching someone ask sharp clarifying questions before committing to an architecture is watching them behave the way they would on a real team, where a rate limiter for a public payments API and a rate limiter for an internal admin tool have almost nothing in common despite sharing a name.

---

## 5. Assumptions and Constraints

An interviewer will rarely hand over every number needed, and that is deliberate, the goal is to see reasonable assumptions made out loud and then used consistently. Here is what the rest of this document assumes.

- **Scale:** a platform serving 500 million API requests per day across every client and every endpoint combined.
- **Limiting dimensions:** per user for authenticated traffic, per IP for anonymous traffic, and per API key plus endpoint for programmatic integrations, sometimes combined for tighter, endpoint specific budgets.
- **Typical limit shape:** most policies land somewhere around 100 requests per minute per user for general endpoints, with individual endpoints allowed to define their own, stricter numbers.
- **Deployment shape:** tens to a few hundred stateless API gateway instances, none of which can be trusted to hold the authoritative count on its own.
- **Accuracy expectation:** approximate and eventually exact is fine, this is a protective mechanism, not a billing ledger, unless a specific policy is explicitly marked as billing critical.

None of these numbers are magic, they were picked to be plausible for a mid sized platform with a real, mixed client base, large enough that a single in process counter clearly cannot work, small enough that this does not have to solve problems at the scale of a hyperscale cloud provider fronting billions of requests a day.

### 5.1 Why per-user and per-IP together, not just one

It is tempting to pick a single dimension and move on, but each one alone has an obvious hole. Per user alone does nothing for anonymous, unauthenticated traffic, which is exactly where scraping and credential stuffing tend to live. Per IP alone breaks down the moment real users sit behind a shared corporate network address translation gateway or a mobile carrier network address translation pool, where thousands of legitimate users can appear to share one address. Layering both, plus a stricter per endpoint budget for anything expensive, covers the gaps each one leaves behind on its own.

---

## 6. Capacity Estimation

This is the part of an interview that separates people who have actually operated something at scale from people who have only read about it. The numbers do not need to be exact, they need to be roughly right, and they need to visibly shape the decisions that follow.

### 6.1 How many checks are we actually talking about

![Unlike a typical read heavy service, every single request needs a rate limit check, there is no fraction of traffic that gets to skip it](../images/design-rate-limiter/1785229161363-244711197.png)

Start with the headline number: 500 million requests a day works out to **500,000,000 divided by 86,400 seconds**, which lands right around **5,787 checks per second** on average. That alone is a very different shape of problem than something like a URL shortener, where writes are rare and only reads dominate. Here, there is no cheap path, every request needs exactly one check, so this number is effectively the entire system load, not a subset of it.

Averages hide bursts, and API traffic is bursty by nature, deploys, marketing campaigns, and retries all cluster together. A sane design plans for 3 to 4 times the average at peak, which puts peak load around **20,000 to 23,000 checks per second**. That peak number, not the average, is the one that actually sizes the Redis cluster in Section 7.

### 6.2 How much memory does the counter store need

Assume roughly 2 million distinct active rate limit keys during a busy hour, a mix of users, IP addresses, and API keys that have made at least one request recently. A fixed window counter is cheap: one small integer plus an expiry per key, call it about 60 bytes once Redis internal overhead is included. Two million keys times 60 bytes comes out to about **114 megabytes**, trivially small for a modern Redis cluster.

Now compare that to a sliding window log, which keeps one entry per request inside the window rather than a single integer. If the average active key has around 20 requests sitting in its window, and each sorted set member costs roughly 90 bytes of overhead in Redis, that is 2,000,000 times 20 times 90, which comes out to about **3.4 gigabytes**, nearly 30 times heavier than the fixed window approach for the exact same traffic. Push every key to the worst case, a full 100 entries each, and that climbs to roughly **16.8 gigabytes** for this one limiting dimension alone. That gap is the real, concrete cost behind the memory tradeoff explored in Section 8 and Section 24.

### 6.3 Bandwidth

Each check is a tiny round trip to Redis, a key, a couple of small arguments, and a single integer or boolean back, call it around 150 bytes each way. At peak, 23,000 checks a second times roughly 300 bytes round trip comes out to under **7 megabytes per second**, nowhere close to saturating even a single network interface, let alone a small Redis cluster.

### 6.4 A quick gut check: what if we are wrong by 10x

If actual peak load came in at ten times the estimate above, around 230,000 checks a second, does this design survive? Yes, and that is the entire point of building it around independently scalable gateway instances and a horizontally shardable Redis cluster from the start, described in full in Section 17 and Section 18. More gateway instances and more Redis shards are the same lever pulled harder, nothing about the shape of the architecture itself has to change.

It is also worth noticing what this system is not constrained by: unlike almost every other HLD problem, storage is a non issue here. The relational policy table might hold a few thousand rows total. The entire challenge of this system is concurrency and coordination on a small, extremely hot dataset, not the volume of data at rest.

---

## 7. High-Level Architecture

### 7.1 The full picture

![Every moving part in one picture: a load balancer spreads traffic across many gateway instances, each of which checks a shared Redis cluster atomically before forwarding to a backend service, while policy configuration and violation monitoring flow around the edges](../images/design-rate-limiter/1785229162840-97994682.png)

This is the whole system. Everything from here to the end of this section is a closer look at one piece of what is already shown above. The idea that shapes everything else in this design is deceptively simple: many stateless gateway instances all need to agree, instantly, on how many requests a given client has made, without ever talking to each other directly. They coordinate entirely through one shared, fast, atomic store.

### 7.2 Why a single in-process counter breaks

![Three gateway instances each keeping their own local counter of 40 requests add up to a real total of 120, blowing past a limit of 100 without any single instance ever knowing it](../images/design-rate-limiter/1785229164416-98270374.png)

The most natural first instinct, keep a counter in memory inside each gateway process, works perfectly on a single server and falls apart the moment there is more than one. With three gateway instances behind a load balancer, a client sending 120 requests might get spread roughly evenly, 40 requests to each instance. Every single instance sees only 40 requests and cheerfully reports "well under the limit of 100," while the client has, in reality, made 120. This is not a rare edge case, it is the default outcome of horizontal scaling, and it is the entire reason this document exists.

### 7.3 The distributed rate limiting picture

![Three different gateway instances all issue the same atomic check-and-increment call against the same Redis key, and Redis single threaded execution model guarantees they get serialized correctly](../images/design-rate-limiter/1785229165882-610441519.png)

The fix is to stop trying to make each instance smart, and instead make them all agree by asking the same question of the same shared store. Every gateway instance, no matter which one a given request happens to land on, resolves the same key for the same client and issues the same atomic check-and-increment call against the same Redis cluster. Redis becomes the one place where truth about "how many requests has this client made" actually lives.

### 7.4 Zooming into the Redis cluster topology

![A three shard Redis cluster, each shard holding a primary and a replica, with rate limit keys distributed across shards by a consistent hash of the key itself](../images/design-rate-limiter/1785229167392-939374621.png)

One box labeled Redis hides a real, sharded structure once zoomed in. Keys are distributed across shards by hashing, described in depth in Section 11, so that no single shard has to hold every active counter in the system, and each shard is backed by at least one replica so a single node failure does not wipe out live counts for whatever slice of clients happened to be homed there.

### 7.5 Middleware or library

![Two different deployment shapes for the exact same logic: rate limiting enforced once in a shared gateway in front of every backend service, versus rate limiting embedded as a library inside each individual service](../images/design-rate-limiter/1785396866291-71301871.png)

There are genuinely two valid places to put this logic. As **middleware** inside a shared API gateway, every backend service gets protected for free, uniformly, with one place to change policy. As a **library** embedded directly inside each service, a service can enforce limits that depend on its own internal state or business logic, and it keeps working even for traffic that bypasses the gateway entirely, like internal service to service calls. Most real platforms end up doing both: coarse, cheap protection at the gateway for every request, and finer grained, business aware limits inside specific services that genuinely need them. This design assumes the gateway is the primary enforcement point, with Section 24 revisiting the tradeoff in more depth.

### 7.6 Zooming into the API gateway itself

![Inside one gateway instance: authentication happens first, then the rate limit key gets resolved, then the atomic check against Redis, then routing to the backend](../images/design-rate-limiter/1785229170413-240890633.png)

Inside that one box called API gateway sits a small, strict pipeline: authenticate the caller, resolve which key or keys apply to this specific request, check those keys atomically against Redis, and only then route the request onward. Keeping the rate limit check after authentication matters, since it means the key resolver in Section 8 can safely use a verified user identity rather than a spoofable header.

### 7.7 Reading that diagram left to right

Follow one request through the full picture in Section 7.1 and the whole design falls into place. A request arrives at the load balancer, lands on whichever gateway instance happens to be available, gets its rate limit key resolved, and is checked atomically against the shared Redis cluster. An allowed request proceeds to the backend service exactly as if no rate limiter existed at all. A rejected request never reaches the backend, instead getting an explicit 429 response with guidance on when to retry. Off to the side, every rejection also emits a small violation event onto a queue, feeding an asynchronous abuse detection pipeline that is completely decoupled from the request path itself, so a slow analytics job can never add latency to a live request.

---

## 8. Core Components

Let us walk through each piece and be honest about why it exists as its own thing rather than a function buried inside a bigger service. This section is the longest in the document on purpose, the rate limiting algorithm and the distributed coordination around it are the entire reason this problem is interesting.

### 8.1 API Gateway

**What it does:** terminates every inbound request, authenticates the caller, and hosts the rate limiter as middleware, described in Section 7.6.

**Why it is separate:** centralizing enforcement here means every backend service is protected uniformly without each one having to reimplement the same logic, and it means policy changes take effect everywhere at once, discussed further in Section 7.5 and Section 24.

### 8.2 The rate limiting algorithm is the heart of this system

Everything else in this document, the distributed store, the key resolver, the failure handling, exists in service of one small decision made on every single request: is this client still within budget. There are four well established ways to make that decision, and each one makes a genuinely different tradeoff between memory cost, accuracy, and how it treats bursts of traffic. Getting comfortable with all four, not just picking a favorite, is what separates a shallow answer from a strong one in an interview.

### 8.3 Fixed Window Counter

![Two adjacent one minute windows, each individually satisfying a limit of 100, but a burst landing right at the boundary between them lets 200 requests through in about two real seconds](../images/design-rate-limiter/1785229171863-664145863.png)

The simplest possible approach: divide time into fixed, non overlapping windows, say one minute each, aligned to the clock, and keep a single counter per key per window. Every request increments the counter for whichever window contains the current time, and gets rejected once that counter exceeds the limit. When the clock rolls into a new window, the counter simply resets to zero.

The problem is entirely at the edges. Suppose the limit is 100 requests per minute, and a client sends 100 requests in the last second of window one, at 10:00:59, all allowed since the window one counter reaches exactly 100. The clock rolls over to 10:01:00, window two opens with a fresh counter at zero, and the same client immediately sends another 100 requests in the first second of window two, all allowed again, since window two independently has not touched its own limit yet. The result: **200 requests accepted within roughly two real seconds**, double the intended rate, simply because the two bursts happened to straddle a window boundary. Both individual windows technically respected the rule, and the client still got twice its budget.

### 8.4 Sliding Window Log

![A rolling 60 second window keeps every timestamp that falls inside it and discards anything older, giving an exact count with no boundary artifact at all](../images/design-rate-limiter/1785229173505-149727427.png)

This fixes the boundary problem directly by refusing to use fixed, clock aligned windows at all. Instead, every request timestamp gets recorded, and on each new request, anything older than the window size gets discarded, and whatever remains is the exact count of requests in the trailing window, right now, no matter where the clock happens to sit. In Redis terms this is naturally a sorted set, one member per request, scored by its timestamp.

The accuracy is genuinely perfect, there is no boundary artifact of any kind, because there is no boundary. The cost is memory: a fixed window needs one integer per key, while a sliding log needs one entry per request inside the window. Section 6.2 already worked the arithmetic, at a limit of 100 requests per minute with 2 million active keys, this can run anywhere from about 3.4 gigabytes in the typical case to nearly 17 gigabytes in the worst case, versus about 114 megabytes for a fixed window covering the identical traffic. That gap is the whole tradeoff in one number.

### 8.5 Sliding Window Counter

![The previous window contributes a weighted fraction of its count based on how much of it still overlaps the trailing window, and the current window contributes its count directly, giving a close approximation for the cost of two integers](../images/design-rate-limiter/1785229175000-870742121.png)

This is the practical middle ground almost every production system actually reaches for. Keep two fixed window counters per key, the current window and the one immediately before it, and estimate the true sliding count as a weighted blend of the two: the current window counted fully, plus the previous window counted in proportion to however much of it still falls inside the trailing window.

Work through the same boundary case from Section 8.3 with this approach. The previous window closed with 100 requests. It is now 10:01:15, fifteen seconds, or 25 percent, into the new window, so the previous window still contributes 75 percent of its weight. The current window has already logged 10 new requests. The estimate becomes **10 plus 100 times 0.75, which is 85**, comfortably communicating that this client is still close to its limit rather than pretending, the way a naive fixed window would, that a fresh 100 request budget just opened up. This estimate is not perfectly exact, it assumes requests were spread evenly across the previous window, but the error is small and bounded, and the memory cost is just two integers per key, essentially the same as a plain fixed window.

### 8.6 Token Bucket

![Tokens refill into a bucket at a steady rate up to its capacity, each request consumes one token, and a request only gets rejected once the bucket is empty](../images/design-rate-limiter/1785229176871-160717943.png)

Picture a bucket that holds up to a fixed number of tokens, say 100, and refills at a steady rate, say 1.67 tokens per second, which works out to 100 per minute over time. Every request consumes exactly one token if one is available, and gets rejected if the bucket is empty. Crucially, unused capacity accumulates: a client idle for ten minutes walks back in with a completely full bucket of 100 tokens, and can legitimately burst all 100 requests in a single instant, something a real client genuinely does, for example a dashboard loading fifteen widgets in parallel the moment a page opens.

After that burst, the bucket is empty, and the client is limited to the steady refill rate, roughly one request every 0.6 seconds, until it earns headroom back. This is precisely why token bucket is the industry favorite for general purpose public APIs: it is simple to reason about, cheap to implement with just two numbers per key, a token count and a last refill timestamp, and it explicitly tolerates the bursty way real clients actually behave, rather than fighting it.

### 8.7 Leaky Bucket

![Bursty arrivals get held in a fixed size queue and drained to the backend at a strict constant rate, so the backend itself never sees anything faster than that steady leak rate](../images/design-rate-limiter/1785229178613-519971901.png)

Leaky bucket looks similar on paper but solves a different problem. Requests arrive into a fixed size queue, and get processed, or leaked, out the other end at a strict, constant rate, regardless of how bursty the arrivals were. Take 150 requests arriving in a single burst against a queue capacity of 100 and a leak rate of 1.67 per second: the first 100 get queued, the remaining 50 are dropped immediately because the queue is already full, and the accepted 100 then trickle out to the backend one by one at that fixed 1.67 per second rate.

The distinction that actually matters when choosing between token bucket and leaky bucket: token bucket controls how many requests are allowed over time but lets an allowed burst hit the backend all at once, while leaky bucket controls the actual output rate itself, smoothing every burst into a constant stream no matter how it arrived. Token bucket protects against sustained overuse while tolerating legitimate spikes. Leaky bucket protects a fragile downstream system, say a legacy payment processor with a strict pacing requirement, that genuinely cannot handle a burst no matter how short lived.

### 8.8 The Distributed Counter Store and the atomic Lua script

None of the four algorithms above matter if the counter they update is not shared correctly across every gateway instance. Section 7.3 already showed why a local, in-process counter cannot work. The fix is a shared, fast, atomic store, in practice this is Redis, and the atomicity has to be real, not assumed.

Here is the trap most first attempts fall into: read the current count, compare it to the limit in application code, and if it passes, write the incremented value back. That sequence, get then compare then set, has a race condition the moment more than one gateway instance can run it concurrently against the same key.

![Two gateway instances both read a count of 99, both independently decide 99 is under the limit of 100, and both write back, letting one request through that should have been rejected](../images/design-rate-limiter/1785229180231-387681342.png)

Walk through the exact failure. The limit is 100. Two different gateway instances, A and B, each receive one request for the same user at almost the same instant. Both call GET on the same Redis key and both see the current count as 99. Both, independently, compute 99 plus 1 is 100, which is not over the limit of 100, so both decide to allow. Both then write the counter to 100. The end result: **two requests were allowed on top of an already-at-99 count, when only one should have been**, and the stored value of 100 does not even reveal that anything went wrong, since 100 is exactly at the limit. This is a textbook check then act race condition, and it gets worse, not better, as concurrency increases.

![The same two gateways issuing the identical check-and-increment operation, but now Redis executes the entire read, compare, and increment sequence as one indivisible step per call, so the second one correctly sees the first one has already happened](../images/design-rate-limiter/1785229181844-655413897.png)

The fix is to never let application code see an intermediate state at all. A small **Lua script**, loaded once into Redis and invoked with EVALSHA, performs the read, the comparison, and the increment as one indivisible unit. Redis executes Lua scripts on a single thread, which means for the duration of that script, nothing else touches the key. The second gateway instance in the same scenario now genuinely sees the count that the first instance already wrote, because there is no gap in time where it could observe stale data, and it correctly gets rejected.

**java**

```java
-- KEYS[1] is the rate limit key, ARGV[1] is the limit, ARGV[2] is the window in seconds
local current = tonumber(redis.call('GET', KEYS[1]) or '0')
if current + 1 > tonumber(ARGV[1]) then
  -- over the limit, reject without ever incrementing the counter
  return 0
else
  redis.call('INCR', KEYS[1])
  if current == 0 then
    -- first request of a fresh window, start the TTL so the key
    -- disappears on its own once the window naturally ends
    redis.call('EXPIRE', KEYS[1], ARGV[2])
  end
  return 1
end
```

> **Why this actually solves the race condition**
> 
> Redis is effectively single threaded for command execution, and a Lua script runs to completion as one atomic command from the perspective of every other client. There is no window of time between the read and the write where a second script invocation can sneak in and observe a stale value, which is exactly the gap that broke the naive get then set approach.

### 8.9 Rate Limit Key Resolver

![The same incoming request can be checked against several different keys at once, per user, per IP, per API key, per endpoint, or a tighter combination of several of those](../images/design-rate-limiter/1785229183346-750185492.png)

**What it does:** turns a request into the exact string, or strings, used to look up counters in Redis, based on whichever dimensions the applicable policy cares about.

Real policies rarely use just one dimension. A general purpose limit might apply per user across the whole API, while a specific, expensive endpoint like a full text search might layer on a much tighter per user, per endpoint budget on top of that broader one. Both checks run on the same request, against two different keys, and the request only proceeds if it passes every applicable check.

| Key strategy | Example key | What it protects against |
|---|---|---|
| Per user | rl:user:42 | One authenticated account overusing its own budget |
| Per IP address | rl:ip:203.0.113.7 | Anonymous or unauthenticated abuse where there is no user identity yet |
| Per API key | rl:apikey:abcd1234 | A programmatic integration exceeding its contracted quota |
| Per endpoint | rl:endpoint:/search | One expensive operation being overused regardless of who is calling it |
| Combined, user and endpoint | rl:user:42:endpoint:/search | A tighter, targeted budget on top of a broader one, for the endpoints that need it |

### 8.10 Policy Configuration Service

**What it does:** owns the mapping from a client plan and an endpoint to the actual limit, window, and algorithm that should apply, and pushes that configuration out to every gateway instance.

**Why it is separate:** a limit that needs a code deploy to change is a limit nobody will change fast enough during an actual incident. Keeping policy data driven, and cheaply cached at each gateway instance with a short refresh interval, means an on call engineer can loosen or tighten a limit in seconds, not hours.

### 8.11 Rejection and Response Handling

**What it does:** turns a rejected check into a proper HTTP response, a 429 status code and a Retry-After header telling the client precisely how many seconds to wait, rather than a generic error or, worse, a connection that is simply dropped.

**Why it matters:** silently dropping a request is strictly worse than an explicit rejection. A dropped connection looks indistinguishable from a network failure or an outage, and a client that cannot tell the difference will often retry immediately and aggressively, which is exactly the behavior a rate limiter exists to prevent. A clear 429 with a Retry-After value gives a well behaved client everything it needs to back off correctly, covered in full in Section 9.

### 8.12 How these pieces actually talk to each other

None of these components exist in isolation, and the boundaries between them are deliberate. The key resolver never talks to Redis directly, it only produces keys, the algorithm implementation is the only thing that issues the atomic check against the store. The policy configuration service never sits in the request path at all, gateway instances read from a local, periodically refreshed cache of policy data rather than calling out to it on every single request, since adding a network hop to a config service on the hot path would defeat the entire point of keeping checks fast. Keeping these boundaries strict means each piece can be tested, scaled, and reasoned about independently.

---

## 9. API Design

Most clients never call this system directly, they experience it indirectly, through headers on every response and an occasional 429. There is also a small, genuinely direct surface for internal callers and for the teams who manage policy.

### 9.1 Checking a request against its limit

Internally, every request the gateway handles triggers a call shaped roughly like this against the rate limiting layer, whether that layer is an embedded library call or a network call to a shared service.

**java**

```java
POST /internal/rate-limit/check
Body: {
  "keys": ["rl:user:42", "rl:user:42:endpoint:/search"],
  "cost": 1
}

Response 200:
{
  "allowed": true,
  "remaining": 84,
  "resetAtEpochSeconds": 1783190400
}
```

The "cost" field is worth noticing, not every request should count the same. A cheap read might cost 1 unit while an expensive bulk export might cost 20, letting a single limit fairly reflect genuinely different amounts of backend work.

### 9.2 What a client sees when it is throttled

![A request that passes its check gets a normal 200 response with remaining quota headers attached, while one that fails gets an explicit 429 with a Retry-After value](../images/design-rate-limiter/1785229184913-525011406.png)

**java**

```java
429 Too Many Requests
Headers:
  Retry-After: 12
  X-RateLimit-Limit: 100
  X-RateLimit-Remaining: 0
  X-RateLimit-Reset: 1783190400
Body: {
  "error": "rate_limit_exceeded",
  "message": "Too many requests. Retry after 12 seconds."
}
```

> **Why an explicit rejection beats a silent drop**
> 
> A dropped connection is indistinguishable from a genuine outage, and a client that cannot tell the difference tends to retry immediately and aggressively, worsening the exact overload the limiter exists to prevent. A 429 with a concrete Retry-After value gives a well behaved client precisely what it needs to back off correctly and try again once the window has meaningfully moved.

### 9.3 Managing rate limit policies

**java**

```java
PUT /api/v1/policies/{policyId}/rules
Headers: Idempotency-Key: <client-generated-uuid>
Body: {
  "scope": "endpoint",
  "endpoint": "/api/v1/search",
  "limit": 20,
  "windowSeconds": 60,
  "algorithm": "token_bucket"
}

Response 200:
{
  "ruleId": "rule_88f2",
  "effectiveAtEpochSeconds": 1783190460
}
```

The idempotency key here matters for the same reason it matters on any write endpoint: a network blip and a client retry should never silently create two conflicting rules for the same policy, it should simply return the same result the original request already produced.

### 9.4 Checking your own quota

**java**

```java
GET /api/v1/quota
Headers: Authorization: Bearer <token>

Response 200:
{
  "limit": 100,
  "remaining": 84,
  "windowSeconds": 60,
  "resetAtEpochSeconds": 1783190400
}
```

This endpoint exists so a well built client integration can proactively slow itself down before ever hitting a 429 at all, which is strictly better for everyone than reacting to rejections after the fact.

### 9.5 What a client sees when things go wrong more generally

An API is only as good as its error responses. A malformed policy update, or a request for a policy that does not exist, should say exactly that, not surface as a generic server error.

**java**

```java
404 Not Found
{
  "error": "policy_not_found",
  "message": "No policy exists with this id."
}

409 Conflict
{
  "error": "rule_conflict",
  "message": "A rule already exists for this scope and endpoint."
}
```

---

## 10. Database Design

It is worth being upfront about something unusual for this problem: the hot, high volume data, the counters themselves, deliberately do not live in this relational schema at all, they live in Redis, described in Section 14. What follows here is the much smaller, much colder configuration side of the system.

### 10.1 The policy schema

![A client owns one or more API keys and is assigned a policy, a policy defines one or more rules scoped to a particular endpoint or dimension, and violations get logged against the rule and key that triggered them](../images/design-rate-limiter/1785396013927-495457344.png)

A **client** represents a tenant, an account, or an application, and owns one or more API keys used to authenticate its requests. A **policy** is a named bundle of behavior, roughly corresponding to a pricing tier, free, pro, or enterprise. Each policy contains one or more **rules**, and a rule is where the actual numbers live: a scope, a limit, a window size, and which of the four algorithms from Section 8 backs it. A **violation log** entry gets written, asynchronously, every time a rule actually rejects a request, feeding both Section 15 and Section 22.

### 10.2 Why the counters themselves are not in this diagram

A relational row per counter would mean a write on every single request, at the 23,000 checks per second peak worked out in Section 6, which no relational database comfortably sustains as a sole source of truth for such short lived, extremely hot data. Counters belong in an in-memory, purpose built store instead, with the relational side reserved for the much lower volume, much longer lived configuration that governs them. Indexing on this schema is correspondingly light: a lookup by client id on API keys, and by policy id on rules, both simple, well supported indexes.

---

## 11. Data Modeling Decisions

### 11.1 SQL for policy, Redis for counters

This system deliberately splits across two very different storage technologies rather than forcing everything into one. Policy data is small, relational in shape, changes rarely, and benefits from real transactions when an admin edits several rules together, which is exactly what a conventional SQL database is good at. Counters are the opposite in every dimension: enormous in request volume, trivial in size per record, short lived, and need atomic, sub-millisecond operations, which is exactly what an in-memory key-value store like Redis is built for. Using one database for both would mean compromising badly on at least one side.

### 11.2 Partitioning the counter store

![A rate limit key gets hashed to a slot number, and that slot number deterministically maps to one specific Redis shard, so the same key always lands on the same shard](../images/design-rate-limiter/1785229187959-116719466.png)

Redis Cluster partitions keys across shards using a hashing scheme, 16,384 hash slots distributed across however many shards exist, described further in Section 7.4 and Section 18. Every rate limit key hashes deterministically to the same slot every time, which means the same client always talks to the same shard for a given key, and the total counter load spreads roughly evenly across the cluster as long as no single key becomes wildly hotter than the rest, a scenario addressed directly in Section 14 and Section 23.

---

## 12. High-Level Data Flow

### 12.1 Policy write flow

![A product or platform team updates a policy through the config API, it lands in the policy store, and gets pushed out to every gateway instance](../images/design-rate-limiter/1785229189377-148531612.png)

An administrator or an automated process updates a rule through the policy API from Section 9.3. That write lands in the relational policy store, and from there gets pushed, or pulled on a short interval, out to every gateway instance so the new limit takes effect everywhere at roughly the same time. This path is intentionally rare and can tolerate a little latency, a policy change taking a few seconds to fully propagate is a completely acceptable trade for keeping it simple.

### 12.2 Rate limit check flow

![A client request reaches a gateway instance, which issues an atomic check against Redis, and either forwards the request on an allow or returns a 429 on a reject](../images/design-rate-limiter/1785229190986-921704151.png)

A client sends a request. The gateway resolves the relevant key or keys, described in Section 8.9, and issues the atomic Lua script check from Section 8.8 against Redis. An allow forwards the request untouched to the backend service. A reject short circuits immediately with the 429 response shape from Section 9.2, never reaching the backend at all.

Notice how differently these two flows treat urgency. The policy write flow, Section 12.1, can tolerate a few seconds of propagation delay without anyone noticing. The check flow, Section 12.2, has to complete in single digit milliseconds on every single request, since it sits directly between every client and everything the platform does.

---

## 13. Detailed Workflows

### 13.1 The happy path

The two flows in Section 12 already describe the happy path directly: a valid request, a healthy Redis cluster, an allow or a reject decided in a couple of milliseconds. This is what the overwhelming majority of traffic looks like, every second of every day.

### 13.2 When things go wrong

![When a Redis call times out, the gateway falls back to a policy decision, allowing traffic through by default, or rejecting it outright on endpoints explicitly marked as sensitive](../images/design-rate-limiter/1785229192529-30668234.png)

- **Redis is unreachable:** the gateway falls back to the fail open or fail closed policy from Section 20, it never simply hangs waiting for a store that is not responding.
- **Clock drift between gateway instances:** window boundaries are computed from Redis own clock, never a local one, exactly as described in Section 19.2, so drift between gateway machines cannot desynchronize the count.
- **A policy update has not propagated yet:** a gateway instance briefly enforces the old limit until its local policy cache refreshes, a small, deliberate staleness window that Section 12.1 already accepts as fine.
- **A retried request:** the idempotency key from Section 9.3 protects policy writes specifically, ordinary rate limit checks are naturally idempotent since a retried request is, correctly, just one more request against the same budget.

### 13.3 A concrete walkthrough

![Alice, well within her budget, sails through with a 200 response, then hits her limit on a later request and receives an explicit 429 with a twelve second Retry-After](../images/design-rate-limiter/1785229194043-888238914.png)

Numbers and diagrams help, but it is worth grounding all of it in one concrete story. Alice is using a search feature inside a product, and her plan allows 100 search requests per minute. Ninety five requests into the current minute, she fires off a search, the gateway resolves her key, checks it atomically against Redis, sees a count of 95, allows it, and forwards it straight through to the search service. Alice never notices anything, the whole check added less than a couple of milliseconds.

A few seconds later, Alice, or more likely a script she is running, fires off request number 101 for the same minute. The same atomic check runs, sees that incrementing would push the count to 101, past her limit of 100, and rejects it. Alice gets back a 429 with a Retry-After of 12 seconds, the time remaining until her window meaningfully resets, rather than a confusing error or, worse, no response at all. That twelve second number is not arbitrary, it comes directly from the sliding window math in Section 8.5, telling her precisely when she has enough headroom to try again.

---

## 14. Caching Strategy

This section carries unusual weight for a caching strategy section, because for this particular system, Redis is not sitting in front of a database as an optimization, it is the actual system of record for every live counter. There is no slower fallback store behind it holding the real numbers, Redis simply is the real numbers.

### 14.1 Redis is not a cache here, it is the system of record

![Every counter read and write happens directly and atomically against Redis, there is no relational database sitting behind it holding a more authoritative copy of the count](../images/design-rate-limiter/1785229195576-886281493.png)

This is a genuinely different relationship than the classic cache aside pattern used in most systems, where a cache miss quietly falls back to a database and repopulates. Here, a Redis miss on a counter key simply means the client has made zero requests so far in this window, which is a perfectly valid, correct answer, not a fallback to something slower. The absence of a key is meaningful data, not a gap that needs filling.

### 14.2 Picking the right data structure per algorithm

![Each of the four algorithms maps naturally onto a different Redis data structure: a plain string for fixed window, a sorted set for sliding log, and a hash for token bucket](../images/design-rate-limiter/1785229197123-274566207.png)

A fixed window counter is a single Redis STRING holding an integer, with EXPIRE set on the very first request of a window so the key vanishes on its own once the window naturally ends. A sliding window log is a ZSET, one member per request, scored by timestamp, trimmed on every read by removing anything older than the window. A token bucket is a HASH holding two fields, the current token count and the timestamp of the last refill, recomputed on every check. Choosing the right structure per algorithm is not a style preference, it directly determines the memory arithmetic worked out in Section 6.2.

### 14.3 Eviction and expiry of counter keys

There is no LRU eviction policy at play here the way there would be for a traditional cache, since every counter key is given an explicit TTL matching its own window size the moment it is created. A key for a one minute window disappears from Redis roughly one minute after its last write, with no manual cleanup job required at all, which keeps the total memory footprint bounded by how many distinct clients were active recently, not by how many have ever existed.

> **A word on hot keys**
> 
> A single misbehaving client, or a viral endpoint suddenly getting hammered, can concentrate an enormous number of checks onto one Redis key, and by extension one shard. Section 23 covers this failure mode directly, the short version is that a small, local, best effort counter inside each gateway instance can absorb the worst of a single hot key spike before it ever reaches Redis at all, trading a little precision for a lot of protection.

---

## 15. Message Queues and Async Processing

![Every 429 rejection emits a small event onto a queue, which an asynchronous abuse detection service consumes to build a dynamic blocklist, entirely outside the live request path](../images/design-rate-limiter/1785229198643-459715464.png)

Every time a request gets rejected, the gateway also fires off a small violation event, the resolved key, the endpoint, a timestamp, onto a queue, Kafka or SQS both work fine here. Crucially, the gateway never waits for that event to be processed, it publishes and moves on, so a slow or even temporarily broken downstream consumer can never add so much as a millisecond to an actual rejected, or accepted, request.

### 15.1 What actually flows through the queue

A separate abuse detection service consumes this stream at its own pace, looking for patterns a single rejection cannot reveal on its own, the same client hitting many different endpoints, the same IP address rotating across many different accounts, a sudden spike in violation rate from one API key. When it finds a real pattern, it can escalate to a temporary, harsher block, feeding back into Section 21 security.

### 15.2 Kafka or SQS

**Kafka** earns its complexity if there is ever a need to replay violation events, say, to retrain an abuse detection model after a bug is found, since it retains a full ordered log rather than deleting a message once consumed. **SQS** is the simpler, fully managed choice if reliable, at least once delivery with no replay requirement is all that is needed, and for a first version of this system, that simplicity is a perfectly reasonable place to start.

---

## 16. Load Balancing Strategy

![An ordinary L7 load balancer spreads requests across gateway instances with no session stickiness at all, since every instance reaches the same shared Redis for state](../images/design-rate-limiter/1785229200160-213209036.png)

An **L7, application aware load balancer** sits in front of the gateway fleet, since it needs to understand enough about each HTTP request to route it correctly and to know which backend instances are actually healthy. Because every gateway instance is fully stateless, all shared state lives in Redis, there is no session to keep pinned to a particular server, which leaves the load balancer free to use a simple, effective algorithm like round robin or least connections.

### 16.1 Why no session stickiness is needed

This is worth calling out explicitly because it is easy to assume otherwise. A request from a given client can land on any gateway instance, in any order, and get the exact same, correct answer every time, because the answer never lives on the instance itself, it lives in Redis. That statelessness is what makes horizontal scaling of the gateway layer, covered next in Section 17, essentially free from a correctness standpoint.

### 16.2 Where the rate limiter sits relative to the load balancer

The rate limiter sits behind the load balancer, inside each gateway instance, rather than in front of it. Putting it in front would mean the load balancer itself needs to understand rate limiting policy, coupling two concerns that are much easier to reason about, and to scale, separately.

---

## 17. Scaling Strategy

![Traffic growth pulls two independent levers: more gateway instances to handle more concurrent connections, and more Redis shards to handle more concurrent counter operations](../images/design-rate-limiter/1785229201744-444004917.png)

### 17.1 Scaling the gateway layer

Because gateway instances are stateless, scaling this layer is close to the easiest kind of scaling that exists: add more instances behind the load balancer, and each one immediately starts handling its fair share of traffic with zero coordination required between instances. Auto scaling on request rate or CPU utilization works cleanly here precisely because there is no per instance state to warm up or migrate.

### 17.2 Scaling the counter store independently

Redis scaling is a genuinely separate concern from gateway scaling, and that separation is deliberate. Adding more gateway instances increases the number of clients issuing checks, but the counter store itself scales by adding more shards, described in Section 7.4 and Section 18, spreading the actual atomic operations across more machines. The two layers can, and usually do, scale at different rates, since a single Redis shard can typically absorb far more throughput than a single gateway instance needs to send it.

---

## 18. Database Scaling

Database scaling here is really Redis scaling, since that is where essentially all of the throughput actually lands. The relational policy store barely needs to scale at all given how small and low volume it is.

### 18.1 Replication

![Each Redis shard has a primary handling writes and one or more replicas that can be promoted automatically if the primary fails](../images/design-rate-limiter/1785229203213-515152904.png)

Every shard runs with at least one replica. Writes go to the primary, and the replica stays close to real time behind it. If a primary fails, an automated failover promotes a replica within seconds, and the small, brief window of state that might be lost during that handover is exactly the kind of acceptable imprecision Section 19.3 discusses in detail.

### 18.2 Partitioning and sharding

Already covered in depth in Section 7.4 and Section 11.2: keys are distributed across shards by a consistent hash, so the total load spreads roughly evenly, and adding a new shard means only a fraction of keys need to move, not the entire dataset.

### 18.3 Multi-region

![Each region runs its own independent Redis cluster serving its own local gateway instances, replicating asynchronously to other regions purely for visibility rather than as a strict consistency requirement](../images/design-rate-limiter/1785229204698-364376507.png)

For a platform with users spread across continents, a single global Redis cluster would mean every check pays cross region network latency, which defeats the single digit millisecond target from Section 3.4. Instead, each region runs its own independent Redis cluster, serving requests from clients closest to it. This means a client could, in theory, get a slightly more generous effective limit by spreading requests across regions, a real, known tradeoff of regional rate limiting that most platforms accept in exchange for keeping every check local and fast, occasionally syncing aggregate counts across regions asynchronously for visibility rather than strict enforcement.

---

## 19. Consistency and Availability

This is genuinely one of the more interesting sections for this particular problem, because the honest answer to "how consistent does this need to be" is: much less than most engineers instinctively assume.

### 19.1 Why this system chooses availability over strict consistency

![Faced with a network partition, this system deliberately keeps allowing traffic rather than rejecting everything until every node agrees, favoring availability over strict consistency](../images/design-rate-limiter/1785229206283-997424618.png)

Under the CAP theorem, a rate limiter is a textbook **AP** system. Is it acceptable to occasionally undercount, letting a handful of extra requests through right around a Redis failover? Yes, without much hesitation, since the entire purpose of this component is coarse, protective throttling, not a precise, auditable ledger. Is it acceptable to occasionally overcount, rejecting a request that technically should have been allowed? Also yes, a single unnecessary 429 that resolves itself a few seconds later is a minor inconvenience, not an incident. The one case where this stance genuinely changes is a policy explicitly marked as billing critical, where overcounting could mean charging a customer for usage that never happened, and that narrow case deserves the exact, expensive sliding window log from Section 8.4 specifically because precision actually matters there.

### 19.2 Clock skew across nodes

![Every gateway instance defers to Redis own clock for window boundary math rather than trusting its own local system clock, which could easily be a few hundred milliseconds off from its neighbors](../images/design-rate-limiter/1785229207845-311556092.png)

Multiple gateway instances, potentially spread across many physical machines, cannot be trusted to agree on the exact time down to the millisecond, ordinary clock drift between servers is completely normal and usually harmless, except here, where a fixed window boundary depends on exact timing. The fix is simple: window boundary math is computed using Redis own server time, retrieved with the TIME command inside the same Lua script from Section 8.8, rather than each gateway instance trusting its own local clock. Since every check for a given key already funnels through that one Redis shard, using its clock as the single source of truth for time removes clock skew from the equation entirely.

### 19.3 What happens during a Redis failover

When a primary shard fails and a replica gets promoted, there is a brief window, typically well under a second, where the new primary might be missing the very latest writes that had not yet replicated. In practice this means a small number of counters could appear to reset slightly low right after a failover, allowing a modest burst of extra requests through for a few seconds until fresh writes catch the count back up. Given the AP stance from Section 19.1, this is treated as an acceptable, bounded cost of high availability, not a bug that needs an expensive synchronous replication fix.

---

## 20. Reliability and Fault Tolerance

### 20.1 Redundancy

Every layer here has redundancy built in by default: multiple gateway instances behind a load balancer, multiple Redis shards each with a replica, and a policy configuration service that gateway instances can keep serving stale, cached data from even if it becomes briefly unreachable. No single machine failing should be visible to a client at all.

### 20.2 Fail open or fail closed

![When the Redis cluster becomes unreachable, the system defaults to failing open, allowing traffic through, except on a short list of endpoints explicitly marked sensitive enough to fail closed instead](../images/design-rate-limiter/1785229209324-373052947.png)

This is the single most consequential reliability decision in the whole design, and it deserves to be stated plainly: what should happen to every single request if the counter store itself is unreachable? There are exactly two honest answers. **Fail open** means letting requests through with no rate limiting at all until the store recovers, protecting overall availability at the cost of temporarily losing the protection the limiter exists to provide. **Fail closed** means rejecting every request until the store recovers, protecting the backend at the cost of taking down the entire API over what might just be a rate limiter blip.

> **Why most teams default to fail open**
> 
> A rate limiter is a protective layer, not the primary service. Failing closed turns a localized Redis problem into a full platform outage, which is almost always a worse outcome than a brief window of reduced protection. The default in this design is fail open, with an explicit, narrow exception: endpoints doing something genuinely dangerous without any limit at all, like a login attempt counter guarding against brute force attacks, are configured to fail closed instead, since briefly having zero protection there is a real security risk, not just an inconvenience.

---

## 21. Security Considerations

### 21.1 Rate limiting as a security mechanism

![A malicious or runaway client gets progressively throttled and, on sustained abuse, temporarily blocked, before it can meaningfully impact the protected backend](../images/design-rate-limiter/1785229211408-790987355.png)

It is worth stating outright: this entire system is, itself, a security control, not just a performance safeguard. It is one of the primary defenses against credential stuffing, where an attacker tries thousands of password guesses per second, against scraping, where a bot tries to pull an entire catalog faster than any real user could, and against basic denial of service attempts from a single source. Section 15 already covers how sustained abuse escalates into a temporary block, layering a second, harsher line of defense on top of ordinary per request throttling.

### 21.2 Protecting the rate limiter itself

A security control that can itself be attacked is not much of a control. The internal check endpoint from Section 9.1 is never exposed publicly, only reachable from trusted gateway instances on an internal network. The policy management API from Section 9.3 requires its own strong authentication and authorization, since a client who could rewrite its own rate limits would have effectively defeated the entire system. Redis itself sits on a private network with no public exposure at all, reachable only from the gateway fleet.

---

## 22. Monitoring and Observability

![Every gateway instance emits metrics into a shared pipeline feeding both dashboards for humans and automated alerting for anomalies](../images/design-rate-limiter/1785229212982-657522826.png)

### 22.1 What to log

Every check, whether allowed or rejected, feeds a metrics pipeline: which key, which algorithm, latency, and the decision. Full request bodies are not logged here, only enough to reconstruct which client, which endpoint, and which policy applied, since this data can get extremely high in volume given that Section 6.1 already established every request touches this system.

### 22.2 What to alert on

The metrics worth paging someone over are specific: check latency creeping past the single digit millisecond target from Section 3.4, a sudden spike in the overall rejection rate, which often signals either an attack or a misconfigured policy, and Redis shard level metrics like memory usage and command latency, which give the earliest possible warning before Section 23 bottlenecks turn into a real outage.

---

## 23. Bottlenecks and Single Points of Failure

![A single hot shard under a suddenly viral key, and a policy config service that gateway instances quietly fall back on stale data from if it disappears, are the two bottlenecks worth watching most closely](../images/design-rate-limiter/1785229214542-377863170.png)

### 23.1 The obvious one

Redis itself is the shared dependency every single request runs through, described in Section 7.3, which makes it the most consequential piece in the entire architecture. Sharding and replication, Section 18, mitigate this at the cluster level, but a single extremely hot key, one user or IP generating a disproportionate share of traffic, can still overload the one specific shard that key happens to hash to, even while the rest of the cluster sits comfortably idle.

### 23.2 The quiet one

The policy configuration service is a much smaller, easier to miss single point of failure. It rarely gets much load, so it is tempting to under invest in its own availability, but if it becomes unreachable for an extended period, gateway instances keep enforcing whatever policy they last cached, which is usually fine for a few minutes and increasingly wrong the longer an incident, or an urgent limit change, goes unpropagated.

---

## 24. Trade-Offs

Every design choice in this document was a tradeoff, and it is worth pulling the most important ones together in one place, starting with the decision that matters most: which of the four algorithms to actually use.

### 24.1 Choosing among the four algorithms

![Whether burst tolerance, downstream protection, exact accuracy, or cheap approximation matters most for a given limit points toward a different one of the four algorithms](../images/design-rate-limiter/1785229216045-832853331.png)

| Algorithm | Memory per key | Accuracy | Burst behavior | Best fit |
|---|---|---|---|---|
| Fixed Window Counter | O(1), about 40 to 60 bytes, one counter plus a TTL | Low, allows up to double the limit right at a window boundary | Uncontrolled bursts at the edges | Low stakes, internal, or coarse limits where simplicity wins |
| Sliding Window Log | O(n), roughly n times 90 bytes, can reach several kilobytes for a hot key | Exact, mathematically precise, no boundary artifact | Zero tolerance beyond the configured limit | Billing critical or security critical limits where precision genuinely matters |
| Sliding Window Counter | O(1), about 60 to 80 bytes, two counters plus timing | Approximate, small bounded error from assuming even distribution | Mostly prevents boundary bursts, tiny residual slack | The default, practical choice for most production API limits |
| Token Bucket | O(1), about 30 to 40 bytes, a token count and a last refill time | Exact for the allow or reject decision itself | Explicitly allows a burst up to bucket capacity, then throttles | The industry favorite, general purpose public APIs |
| Leaky Bucket | O(1) to O(queue size), depending on whether a queue is kept | Exact, enforces a hard ceiling on outflow rate | Actively smooths every burst into a constant output rate | Protecting a fragile downstream system that cannot handle bursts at all |

If there is one number to remember from this whole document, it is this: a sliding window log can cost roughly thirty times more memory than a fixed window counter for the identical traffic, worked out concretely in Section 6.2. That gap alone is why most production systems reach for token bucket or sliding window counter by default, and reserve the sliding window log for the small minority of limits where getting it exactly right is worth paying for.

### 24.2 Middleware or library, revisited

Section 7.5 already laid out the two shapes. The tradeoff in one sentence: middleware gives uniform, centralized protection with a single place to change policy, at the cost of every request paying for a hop through the gateway even when a service could have made a faster, more informed decision on its own. A library embedded in each service can be smarter and faster for that one service, at the cost of every team needing to correctly integrate and keep it updated. This design leans on middleware as the default, safety net layer, with libraries reserved for services that have a genuine, specific reason to need business aware limits the gateway cannot see.

### 24.3 Redis or an in-memory alternative

An in-memory store local to each gateway instance would be dramatically faster, no network hop at all, but reintroduces exactly the distributed counting problem Section 7.2 already showed breaks down the moment there is more than one instance. Redis was chosen specifically because it offers atomic operations, Lua scripting for compound atomic logic, and sub-millisecond latency over the network, which is the smallest sacrifice that still solves the actual, hard problem correctly.

---

## 25. Cost Optimization

![Choosing O(1) algorithms by default and setting an aggressive TTL on every counter key are the two levers that keep the Redis memory footprint, and therefore the bill, small](../images/design-rate-limiter/1785229217932-146267005.png)

### 25.1 Making the common case cheap

The single biggest cost lever is algorithm choice, described at length in Section 24.1: defaulting to token bucket or sliding window counter for the vast majority of limits, and reserving the far more memory hungry sliding window log for the small number of policies that genuinely need exact precision, keeps the Redis footprint close to the 114 megabyte figure from Section 6.2 rather than the multi gigabyte one. Beyond algorithm choice, every counter key already carries a tight TTL matching its own window, so memory usage tracks active clients, not total clients ever seen, and a burst of dormant, expired keys never silently accumulates and inflates the bill over time.

---

## 26. Edge Cases

### 26.1 Traffic spikes and thundering herds

![When every active key happens to reset at exactly the same clock aligned second, the resulting thundering herd of simultaneously freed up requests gets smoothed by jittering each key own window start slightly](../images/design-rate-limiter/1785229219512-743033922.png)

If a huge number of clients all reset at precisely the same clock aligned boundary, say the top of every minute, a thundering herd of freshly allowed requests can land on the backend all at once, right after that boundary. Jittering each key own window start by a few hundred milliseconds, derived deterministically from the key itself so it stays stable, spreads that reset moment out across the second instead of concentrating it, without meaningfully affecting any individual client fairness.

### 26.2 Partial failures and network partitions

A single Redis shard becoming unreachable while the rest of the cluster stays healthy only affects the slice of keys that hash to that shard, described in Section 18.2, the rest of the platform keeps operating normally. A full network partition between gateway instances and the entire Redis cluster triggers the fail open or fail closed decision from Section 20.2 for every request, uniformly.

### 26.3 Data inconsistencies

The clearest example already worked through in Section 19.3: a brief undercounted window right after a failover, allowing a small burst of extra requests through for a few seconds. The system treats this as an accepted, bounded cost rather than something requiring a synchronous, latency destroying fix, exactly consistent with the availability first stance from Section 19.1.

---

## 27. Production Considerations

### 27.1 Deploying a new limit safely

![A new policy first rolls out to a small slice of gateway instances, and only reaches every instance once it has been observed causing no regression](../images/design-rate-limiter/1785229220964-92840737.png)

A limit that is set too tight can lock out real, paying customers, and a limit set too loose defeats the entire point of having one. New or changed policies roll out the same way a code deploy would, to a small canary slice of gateway instances first, watched closely against the metrics from Section 22, before reaching the full fleet, rather than flipping a global switch and hoping for the best.

### 27.2 Backward compatibility

The response headers from Section 9.2, Retry-After and the X-RateLimit family, are treated as a stable public contract once shipped. Adding a new algorithm internally, or reshaping how a limit is computed, should never change what a client visibly sees in those headers, since well behaved client integrations are actively parsing and reacting to them.

---

## 28. Future Improvements

- Adaptive limits that automatically loosen for a client with a long, clean history and tighten for one showing early signs of abuse.
- A dedicated, low latency gRPC path for the check call, for services that find even an internal HTTP round trip too slow.
- Cost weighted requests as a first class concept everywhere, rather than the flat per request cost assumed through most of this document.
- A self service dashboard letting API consumers see their own usage trends over time, not just their remaining quota right now.
- True global rate limiting for clients that specifically need one worldwide budget rather than the per region budgets described in Section 18.3.

### 28.1 A little more on each

**Adaptive limits** matter most for platforms with a wide mix of client behavior, a static number picked once at signup rarely stays right forever, while a system that learns from actual usage patterns can be both more generous to trustworthy clients and faster to react to new abuse.

**True global rate limiting** is the hardest item on this list by a wide margin, it directly reopens the cross region latency tradeoff that Section 18.3 deliberately avoided, and would likely need a fundamentally different approach, something closer to periodic, approximate global aggregation rather than a single, strongly consistent global counter.

---

## 29. Follow-Up Questions

1. "How would you rate limit a request that itself contains a batch of a hundred smaller operations?" Treat it as a cost weighted request, described in Section 9.1, charging the batch its true cost rather than counting it as one.
2. "What happens if two data centers both think they are the primary for the same shard at once?" That is a split brain scenario, resolved through quorum based leader election, never by letting both sides keep accepting writes independently.
3. "How would you rate limit WebSocket connections instead of discrete HTTP requests?" Shift from counting requests to counting messages per second or bytes per second over the life of the connection, same underlying token bucket mechanics.
4. "How would you detect a distributed attack coming from thousands of different IP addresses at once?" Point to the asynchronous abuse detection pipeline in Section 15, which looks for patterns across keys, not just violations on any single one.
5. "How would you migrate every client from one algorithm to another with zero downtime?" Run both algorithms side by side behind a feature flag, comparing their decisions in shadow mode before cutting traffic over gradually.

- "Why not just use a fixed window counter everywhere and call it good enough?" Section 8.3 and Section 24.1 both walk through exactly how much slack that leaves at the boundary, up to double the intended rate.
- "How would you version the internal check API without breaking every gateway instance at once?" The same URL based versioning approach from Section 9, with old and new versions running side by side during a rollout.

---

## 30. Final Architecture Diagram

![The complete system: clients reach gateway instances through a global load balancer, every gateway resolves a key and checks it atomically against a sharded, replicated Redis cluster, policy flows in from a config service, violations flow out to an abuse detection pipeline, and everything reports into monitoring](../images/design-rate-limiter/1785229222458-938429517.png)

Pull back far enough and every earlier section is really an elaboration on this one small picture: many stateless gateway instances agree through one shared, atomic store rather than trying to coordinate with each other directly, Section 7 and Section 8. That store is sharded and replicated to survive real scale and real failures, Section 18. Policy flows in on a slow, tolerant path, Section 12.1, while violations flow out on a fast, asynchronous one, Section 15. Every number in Section 6 exists to justify exactly this shape, and every tradeoff in Section 24 exists to explain why it looks like this instead of something simpler.

---

## Complete Code Implementation

Everything so far has described the shape of the system. This section makes it concrete with real, working code, the pieces that actually carry the decisions described in Section 8 through Section 13. This is not pseudocode, it is a genuine implementation that could be dropped into a real service with minimal changes.

### FixedWindowRateLimiter

The simplest of the four algorithms from Section 8.3, useful here to see the boundary flaw expressed directly in code: the counter resets completely the instant the window rolls over, with no memory of what the previous window looked like.

**java**

```java
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicInteger;

class FixedWindowRateLimiter {

    private final int limit;
    private final long windowSizeMillis;
    private final ConcurrentHashMap<String, WindowCounter> counters = new ConcurrentHashMap<>();

    FixedWindowRateLimiter(int limit, long windowSizeMillis) {
        this.limit = limit;
        this.windowSizeMillis = windowSizeMillis;
    }

    boolean allow(String key) {
        long now = System.currentTimeMillis();
        long windowStart = (now / windowSizeMillis) * windowSizeMillis; // floor to the window boundary

        WindowCounter counter = counters.compute(key, (k, existing) -> {
            if (existing == null || existing.windowStart != windowStart) {
                // either the first request for this key, or the clock has rolled into a
                // new window, either way the count restarts at zero from here
                return new WindowCounter(windowStart);
            }
            return existing;
        });

        return counter.count.incrementAndGet() <= limit;
    }

    private static class WindowCounter {
        final long windowStart;
        final AtomicInteger count = new AtomicInteger(0);

        WindowCounter(long windowStart) {
            this.windowStart = windowStart;
        }
    }
}

public class Main {
    public static void main(String[] args) {
        FixedWindowRateLimiter limiter = new FixedWindowRateLimiter(5, 1000);
        for (int i = 0; i < 7; i++) {
            System.out.println("request " + i + " allowed=" + limiter.allow("user:42"));
        }
    }
}
```

**python**

```python
import time
import threading


class FixedWindowRateLimiter:
    def __init__(self, limit, window_size_seconds):
        self.limit = limit
        self.window_size_seconds = window_size_seconds
        self._counters = {}
        self._lock = threading.Lock()

    def allow(self, key):
        now = time.time()
        window_start = (now // self.window_size_seconds) * self.window_size_seconds

        with self._lock:
            entry = self._counters.get(key)
            if entry is None or entry["window_start"] != window_start:
                # a fresh window means a fresh count, the previous window is forgotten entirely
                entry = {"window_start": window_start, "count": 0}
                self._counters[key] = entry
            entry["count"] += 1
            return entry["count"] <= self.limit


if __name__ == "__main__":
    limiter = FixedWindowRateLimiter(5, 1)
    for i in range(7):
        print(f"request {i} allowed={limiter.allow('user:42')}")
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class FixedWindowRateLimiter {
    int limit;
    long long windowSizeMillis;
    struct WindowCounter { long long windowStart; int count; };
    unordered_map<string, WindowCounter> counters;
    mutex mtx;

public:
    FixedWindowRateLimiter(int limit, long long windowSizeMillis)
        : limit(limit), windowSizeMillis(windowSizeMillis) {}

    bool allow(const string& key) {
        long long now = chrono::duration_cast<chrono::milliseconds>(
            chrono::system_clock::now().time_since_epoch()).count();
        long long windowStart = (now / windowSizeMillis) * windowSizeMillis;

        lock_guard<mutex> guard(mtx);
        auto it = counters.find(key);
        if (it == counters.end() || it->second.windowStart != windowStart) {
            // rolled into a new window: the old count is simply discarded
            counters[key] = { windowStart, 0 };
        }
        counters[key].count++;
        return counters[key].count <= limit;
    }
};

int main() {
    FixedWindowRateLimiter limiter(5, 1000);
    for (int i = 0; i < 7; i++) {
        cout << "request " << i << " allowed=" << limiter.allow("user:42") << endl;
    }
    return 0;
}
```

### TokenBucketRateLimiter

The industry favorite from Section 8.6. Tokens refill continuously based on elapsed time rather than on a fixed tick, which keeps the implementation simple while still allowing the burst tolerant behavior worked through in the numeric example.

**java**

```java
import java.util.concurrent.ConcurrentHashMap;

class TokenBucketRateLimiter {

    private final double capacity;
    private final double refillTokensPerMs;
    private final ConcurrentHashMap<String, Bucket> buckets = new ConcurrentHashMap<>();

    TokenBucketRateLimiter(double capacity, double refillTokensPerSecond) {
        this.capacity = capacity;
        this.refillTokensPerMs = refillTokensPerSecond / 1000.0;
    }

    synchronized boolean allow(String key) {
        long now = System.currentTimeMillis();
        Bucket bucket = buckets.computeIfAbsent(key, k -> new Bucket(capacity, now));

        // top up tokens for however much time passed since the last check, capped at
        // capacity so idle time cannot bank an unlimited amount of future credit
        double elapsedMs = now - bucket.lastRefillTimestamp;
        bucket.tokens = Math.min(capacity, bucket.tokens + elapsedMs * refillTokensPerMs);
        bucket.lastRefillTimestamp = now;

        if (bucket.tokens >= 1.0) {
            bucket.tokens -= 1.0;
            return true;
        }
        return false;
    }

    private static class Bucket {
        double tokens;
        long lastRefillTimestamp;

        Bucket(double initialTokens, long now) {
            this.tokens = initialTokens;
            this.lastRefillTimestamp = now;
        }
    }
}

public class Main {
    public static void main(String[] args) {
        // capacity 5, refill 1 token per second: allows an initial burst of 5, then throttles
        TokenBucketRateLimiter limiter = new TokenBucketRateLimiter(5, 1.0);
        for (int i = 0; i < 7; i++) {
            System.out.println("burst request " + i + " allowed=" + limiter.allow("user:42"));
        }
    }
}
```

**python**

```python
import time
import threading


class TokenBucketRateLimiter:
    def __init__(self, capacity, refill_tokens_per_second):
        self.capacity = capacity
        self.refill_tokens_per_second = refill_tokens_per_second
        self._buckets = {}
        self._lock = threading.Lock()

    def allow(self, key):
        now = time.time()
        with self._lock:
            bucket = self._buckets.get(key)
            if bucket is None:
                bucket = {"tokens": self.capacity, "last_refill": now}
                self._buckets[key] = bucket

            elapsed = now - bucket["last_refill"]
            # refill is proportional to elapsed time, capped at capacity
            bucket["tokens"] = min(self.capacity, bucket["tokens"] + elapsed * self.refill_tokens_per_second)
            bucket["last_refill"] = now

            if bucket["tokens"] >= 1.0:
                bucket["tokens"] -= 1.0
                return True
            return False


if __name__ == "__main__":
    limiter = TokenBucketRateLimiter(5, 1.0)
    for i in range(7):
        print(f"burst request {i} allowed={limiter.allow('user:42')}")
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class TokenBucketRateLimiter {
    double capacity;
    double refillPerSecond;
    struct Bucket { double tokens; double lastRefill; };
    unordered_map<string, Bucket> buckets;
    mutex mtx;

public:
    TokenBucketRateLimiter(double capacity, double refillPerSecond)
        : capacity(capacity), refillPerSecond(refillPerSecond) {}

    bool allow(const string& key) {
        double now = chrono::duration<double>(chrono::system_clock::now().time_since_epoch()).count();
        lock_guard<mutex> guard(mtx);

        if (buckets.find(key) == buckets.end()) {
            buckets[key] = { capacity, now };
        }
        Bucket& bucket = buckets[key];

        double elapsed = now - bucket.lastRefill;
        bucket.tokens = min(capacity, bucket.tokens + elapsed * refillPerSecond);
        bucket.lastRefill = now;

        if (bucket.tokens >= 1.0) {
            bucket.tokens -= 1.0;
            return true;
        }
        return false;
    }
};

int main() {
    TokenBucketRateLimiter limiter(5, 1.0);
    for (int i = 0; i < 7; i++) {
        cout << "burst request " << i << " allowed=" << limiter.allow("user:42") << endl;
    }
    return 0;
}
```

### SlidingWindowCounterRateLimiter

The practical hybrid from Section 8.5, blending the previous window count, weighted down as time moves through the current one, with the current window count, all for the cost of two integers per key.

**java**

```java
import java.util.concurrent.ConcurrentHashMap;

class SlidingWindowCounterRateLimiter {

    private final int limit;
    private final long windowSizeMillis;
    private final ConcurrentHashMap<String, TwoWindowState> state = new ConcurrentHashMap<>();

    SlidingWindowCounterRateLimiter(int limit, long windowSizeMillis) {
        this.limit = limit;
        this.windowSizeMillis = windowSizeMillis;
    }

    synchronized boolean allow(String key) {
        long now = System.currentTimeMillis();
        long currentWindowStart = (now / windowSizeMillis) * windowSizeMillis;

        TwoWindowState s = state.computeIfAbsent(key, k -> new TwoWindowState(currentWindowStart));

        if (s.currentWindowStart != currentWindowStart) {
            // the window rolled over: what used to be "current" becomes "previous",
            // and only if it was the very last window, otherwise it is too old to count at all
            long windowsElapsed = (currentWindowStart - s.currentWindowStart) / windowSizeMillis;
            s.previousCount = windowsElapsed == 1 ? s.currentCount : 0;
            s.currentCount = 0;
            s.currentWindowStart = currentWindowStart;
        }

        double elapsedFraction = (now - currentWindowStart) / (double) windowSizeMillis;
        double weightOfPrevious = 1.0 - elapsedFraction;

        // the weighted average estimate: most of the previous window still counts
        // right after a rollover, and less of it counts the further in we get
        double estimatedCount = s.currentCount + s.previousCount * weightOfPrevious;

        if (estimatedCount + 1 > limit) {
            return false;
        }
        s.currentCount++;
        return true;
    }

    private static class TwoWindowState {
        long currentWindowStart;
        int currentCount = 0;
        int previousCount = 0;

        TwoWindowState(long currentWindowStart) {
            this.currentWindowStart = currentWindowStart;
        }
    }
}

public class Main {
    public static void main(String[] args) {
        SlidingWindowCounterRateLimiter limiter = new SlidingWindowCounterRateLimiter(5, 1000);
        for (int i = 0; i < 7; i++) {
            System.out.println("request " + i + " allowed=" + limiter.allow("user:42"));
        }
    }
}
```

**python**

```python
import time
import threading


class SlidingWindowCounterRateLimiter:
    def __init__(self, limit, window_size_seconds):
        self.limit = limit
        self.window_size_seconds = window_size_seconds
        self._state = {}
        self._lock = threading.Lock()

    def allow(self, key):
        now = time.time()
        current_window_start = (now // self.window_size_seconds) * self.window_size_seconds

        with self._lock:
            s = self._state.get(key)
            if s is None:
                s = {"window_start": current_window_start, "current": 0, "previous": 0}
                self._state[key] = s

            if s["window_start"] != current_window_start:
                windows_elapsed = (current_window_start - s["window_start"]) / self.window_size_seconds
                # only the immediately preceding window still counts for anything
                s["previous"] = s["current"] if windows_elapsed == 1 else 0
                s["current"] = 0
                s["window_start"] = current_window_start

            elapsed_fraction = (now - current_window_start) / self.window_size_seconds
            weight_of_previous = 1.0 - elapsed_fraction
            estimated_count = s["current"] + s["previous"] * weight_of_previous

            if estimated_count + 1 > self.limit:
                return False
            s["current"] += 1
            return True


if __name__ == "__main__":
    limiter = SlidingWindowCounterRateLimiter(5, 1)
    for i in range(7):
        print(f"request {i} allowed={limiter.allow('user:42')}")
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class SlidingWindowCounterRateLimiter {
    int limit;
    long long windowSizeMillis;
    struct TwoWindowState { long long windowStart; int current; int previous; };
    unordered_map<string, TwoWindowState> state;
    mutex mtx;

public:
    SlidingWindowCounterRateLimiter(int limit, long long windowSizeMillis)
        : limit(limit), windowSizeMillis(windowSizeMillis) {}

    bool allow(const string& key) {
        long long now = chrono::duration_cast<chrono::milliseconds>(
            chrono::system_clock::now().time_since_epoch()).count();
        long long currentWindowStart = (now / windowSizeMillis) * windowSizeMillis;

        lock_guard<mutex> guard(mtx);
        if (state.find(key) == state.end()) {
            state[key] = { currentWindowStart, 0, 0 };
        }
        TwoWindowState& s = state[key];

        if (s.windowStart != currentWindowStart) {
            long long windowsElapsed = (currentWindowStart - s.windowStart) / windowSizeMillis;
            s.previous = (windowsElapsed == 1) ? s.current : 0;
            s.current = 0;
            s.windowStart = currentWindowStart;
        }

        double elapsedFraction = (now - currentWindowStart) / (double) windowSizeMillis;
        double weightOfPrevious = 1.0 - elapsedFraction;
        double estimatedCount = s.current + s.previous * weightOfPrevious;

        if (estimatedCount + 1 > limit) {
            return false;
        }
        s.current++;
        return true;
    }
};

int main() {
    SlidingWindowCounterRateLimiter limiter(5, 1000);
    for (int i = 0; i < 7; i++) {
        cout << "request " << i << " allowed=" << limiter.allow("user:42") << endl;
    }
    return 0;
}
```

### RedisAtomicRateLimiter

The distributed piece from Section 8.8. This includes the real Lua script that would be loaded into Redis with a SCRIPT LOAD call and invoked with EVALSHA in production. The synchronized block standing in for the network call is what represents the atomicity Redis itself guarantees for a single script invocation, so this class stays runnable without an actual Redis server.

**java**

```java
import java.util.concurrent.ConcurrentHashMap;

class RedisAtomicRateLimiter {

    // The actual Lua script a production system loads into Redis and invokes with
    // EVALSHA. Redis executes every script on a single thread, which is what makes
    // the read, compare, and increment below atomic across every calling instance.
    static final String CHECK_AND_INCREMENT_SCRIPT =
        "local current = tonumber(redis.call('GET', KEYS[1]) or '0')\n" +
        "if current + 1 > tonumber(ARGV[1]) then\n" +
        "  return 0\n" +
        "else\n" +
        "  redis.call('INCR', KEYS[1])\n" +
        "  if current == 0 then\n" +
        "    redis.call('EXPIRE', KEYS[1], ARGV[2])\n" +
        "  end\n" +
        "  return 1\n" +
        "end";

    // A tiny in-process stand-in for a real Redis client. The synchronized method
    // below mirrors the atomicity a real EVALSHA call gets from Redis itself.
    private final ConcurrentHashMap<String, Integer> simulatedStore = new ConcurrentHashMap<>();
    private final int limit;

    RedisAtomicRateLimiter(int limit) {
        this.limit = limit;
    }

    synchronized boolean checkAndIncrement(String key) {
        int current = simulatedStore.getOrDefault(key, 0);
        if (current + 1 > limit) {
            return false; // mirrors the Lua script's "return 0" branch
        }
        simulatedStore.put(key, current + 1); // mirrors the INCR call
        return true;
    }
}

public class Main {
    public static void main(String[] args) {
        RedisAtomicRateLimiter limiter = new RedisAtomicRateLimiter(3);
        for (int i = 0; i < 5; i++) {
            System.out.println("gateway node request " + i + " allowed=" + limiter.checkAndIncrement("user:42"));
        }
    }
}
```

**python**

```python
import threading

# The actual Lua script a production system loads into Redis and invokes with
# EVALSHA. Redis executes every script on a single thread, which is what makes
# the read, compare, and increment atomic across every calling instance.
CHECK_AND_INCREMENT_SCRIPT = """
local current = tonumber(redis.call('GET', KEYS[1]) or '0')
if current + 1 > tonumber(ARGV[1]) then
  return 0
else
  redis.call('INCR', KEYS[1])
  if current == 0 then
    redis.call('EXPIRE', KEYS[1], ARGV[2])
  end
  return 1
end
"""


class RedisAtomicRateLimiter:
    def __init__(self, limit):
        self.limit = limit
        # a tiny in-process stand-in for a real Redis client
        self._simulated_store = {}
        self._lock = threading.Lock()

    def check_and_increment(self, key):
        # the lock below mirrors the atomicity a real EVALSHA call gets from Redis itself
        with self._lock:
            current = self._simulated_store.get(key, 0)
            if current + 1 > self.limit:
                return False
            self._simulated_store[key] = current + 1
            return True


if __name__ == "__main__":
    limiter = RedisAtomicRateLimiter(3)
    for i in range(5):
        print(f"gateway node request {i} allowed={limiter.check_and_increment('user:42')}")
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

// The actual Lua script a production system loads into Redis and invokes with
// EVALSHA. Redis executes every script on a single thread, which is what makes
// the read, compare, and increment atomic across every calling instance.
const string CHECK_AND_INCREMENT_SCRIPT =
    "local current = tonumber(redis.call('GET', KEYS[1]) or '0')\n"
    "if current + 1 > tonumber(ARGV[1]) then\n"
    "  return 0\n"
    "else\n"
    "  redis.call('INCR', KEYS[1])\n"
    "  if current == 0 then\n"
    "    redis.call('EXPIRE', KEYS[1], ARGV[2])\n"
    "  end\n"
    "  return 1\n"
    "end";

class RedisAtomicRateLimiter {
    int limit;
    unordered_map<string, int> simulatedStore;
    mutex mtx;

public:
    RedisAtomicRateLimiter(int limit) : limit(limit) {}

    // the lock below mirrors the atomicity a real EVALSHA call gets from Redis itself
    bool checkAndIncrement(const string& key) {
        lock_guard<mutex> guard(mtx);
        int current = simulatedStore.count(key) ? simulatedStore[key] : 0;
        if (current + 1 > limit) {
            return false;
        }
        simulatedStore[key] = current + 1;
        return true;
    }
};

int main() {
    RedisAtomicRateLimiter limiter(3);
    for (int i = 0; i < 5; i++) {
        cout << "gateway node request " << i << " allowed=" << limiter.checkAndIncrement("user:42") << endl;
    }
    return 0;
}
```

### RateLimitKeyResolver

The keying logic from Section 8.9, turning a request context into the exact key or keys it should be checked against.

**java**

```java
class RateLimitKeyResolver {

    enum KeyStrategy { PER_USER, PER_IP, PER_API_KEY, PER_ENDPOINT, USER_AND_ENDPOINT }

    static class RequestContext {
        final String userId;
        final String clientIp;
        final String apiKey;
        final String endpointPath;

        RequestContext(String userId, String clientIp, String apiKey, String endpointPath) {
            this.userId = userId;
            this.clientIp = clientIp;
            this.apiKey = apiKey;
            this.endpointPath = endpointPath;
        }
    }

    // combines whichever dimensions a given policy cares about into one stable key,
    // the same logical request always hashes to the same Redis key
    String resolve(RequestContext ctx, KeyStrategy strategy) {
        switch (strategy) {
            case PER_USER:
                return "rl:user:" + ctx.userId;
            case PER_IP:
                return "rl:ip:" + ctx.clientIp;
            case PER_API_KEY:
                return "rl:apikey:" + ctx.apiKey;
            case PER_ENDPOINT:
                return "rl:endpoint:" + ctx.endpointPath;
            case USER_AND_ENDPOINT:
                // a tighter, endpoint specific budget layered on top of a broader one
                return "rl:user:" + ctx.userId + ":endpoint:" + ctx.endpointPath;
            default:
                throw new IllegalArgumentException("Unknown key strategy: " + strategy);
        }
    }
}

public class Main {
    public static void main(String[] args) {
        RateLimitKeyResolver resolver = new RateLimitKeyResolver();
        RateLimitKeyResolver.RequestContext ctx =
            new RateLimitKeyResolver.RequestContext("42", "203.0.113.7", "abcd1234", "/api/v1/search");
        System.out.println(resolver.resolve(ctx, RateLimitKeyResolver.KeyStrategy.PER_USER));
        System.out.println(resolver.resolve(ctx, RateLimitKeyResolver.KeyStrategy.USER_AND_ENDPOINT));
    }
}
```

**python**

```python
from enum import Enum


class KeyStrategy(Enum):
    PER_USER = 1
    PER_IP = 2
    PER_API_KEY = 3
    PER_ENDPOINT = 4
    USER_AND_ENDPOINT = 5


class RequestContext:
    def __init__(self, user_id, client_ip, api_key, endpoint_path):
        self.user_id = user_id
        self.client_ip = client_ip
        self.api_key = api_key
        self.endpoint_path = endpoint_path


class RateLimitKeyResolver:
    # combines whichever dimensions a given policy cares about into one stable key,
    # the same logical request always hashes to the same Redis key
    def resolve(self, ctx, strategy):
        if strategy == KeyStrategy.PER_USER:
            return f"rl:user:{ctx.user_id}"
        if strategy == KeyStrategy.PER_IP:
            return f"rl:ip:{ctx.client_ip}"
        if strategy == KeyStrategy.PER_API_KEY:
            return f"rl:apikey:{ctx.api_key}"
        if strategy == KeyStrategy.PER_ENDPOINT:
            return f"rl:endpoint:{ctx.endpoint_path}"
        if strategy == KeyStrategy.USER_AND_ENDPOINT:
            # a tighter, endpoint specific budget layered on top of a broader one
            return f"rl:user:{ctx.user_id}:endpoint:{ctx.endpoint_path}"
        raise ValueError(f"Unknown key strategy: {strategy}")


if __name__ == "__main__":
    resolver = RateLimitKeyResolver()
    ctx = RequestContext("42", "203.0.113.7", "abcd1234", "/api/v1/search")
    print(resolver.resolve(ctx, KeyStrategy.PER_USER))
    print(resolver.resolve(ctx, KeyStrategy.USER_AND_ENDPOINT))
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

enum class KeyStrategy { PER_USER, PER_IP, PER_API_KEY, PER_ENDPOINT, USER_AND_ENDPOINT };

struct RequestContext {
    string userId, clientIp, apiKey, endpointPath;
};

class RateLimitKeyResolver {
public:
    // combines whichever dimensions a given policy cares about into one stable key,
    // the same logical request always hashes to the same Redis key
    string resolve(const RequestContext& ctx, KeyStrategy strategy) {
        switch (strategy) {
            case KeyStrategy::PER_USER: return "rl:user:" + ctx.userId;
            case KeyStrategy::PER_IP: return "rl:ip:" + ctx.clientIp;
            case KeyStrategy::PER_API_KEY: return "rl:apikey:" + ctx.apiKey;
            case KeyStrategy::PER_ENDPOINT: return "rl:endpoint:" + ctx.endpointPath;
            case KeyStrategy::USER_AND_ENDPOINT:
                // a tighter, endpoint specific budget layered on top of a broader one
                return "rl:user:" + ctx.userId + ":endpoint:" + ctx.endpointPath;
        }
        throw invalid_argument("Unknown key strategy");
    }
};

int main() {
    RateLimitKeyResolver resolver;
    RequestContext ctx { "42", "203.0.113.7", "abcd1234", "/api/v1/search" };
    cout << resolver.resolve(ctx, KeyStrategy::PER_USER) << endl;
    cout << resolver.resolve(ctx, KeyStrategy::USER_AND_ENDPOINT) << endl;
    return 0;
}
```

### RateLimiterGatewayFilter

The piece that ties everything together, matching Section 7.6 gateway pipeline: resolve a key, check it, and translate the result into either a forwarded request or the explicit 429 plus Retry-After response from Section 9.2, including the fail open behavior from Section 20.2 if the store itself is unreachable.

**java**

```java
import java.util.concurrent.ConcurrentHashMap;

class RateLimiterGatewayFilter {

    // a compact, self-contained stand-in for the RedisAtomicRateLimiter shown earlier,
    // bundled here so this file stays runnable on its own
    static class SimpleLimiter {
        private final ConcurrentHashMap<String, Integer> store = new ConcurrentHashMap<>();
        private final int limit;

        SimpleLimiter(int limit) { this.limit = limit; }

        synchronized boolean checkAndIncrement(String key) {
            int current = store.getOrDefault(key, 0);
            if (current + 1 > limit) return false;
            store.put(key, current + 1);
            return true;
        }
    }

    static class GatewayResponse {
        final int statusCode;
        final Integer retryAfterSeconds;

        private GatewayResponse(int statusCode, Integer retryAfterSeconds) {
            this.statusCode = statusCode;
            this.retryAfterSeconds = retryAfterSeconds;
        }

        static GatewayResponse forward() { return new GatewayResponse(200, null); }
        static GatewayResponse rejected(int retryAfterSeconds) { return new GatewayResponse(429, retryAfterSeconds); }
    }

    private final SimpleLimiter limiter;
    private final int windowSeconds;

    RateLimiterGatewayFilter(SimpleLimiter limiter, int windowSeconds) {
        this.limiter = limiter;
        this.windowSeconds = windowSeconds;
    }

    GatewayResponse handle(String userId) {
        String key = "rl:user:" + userId;
        boolean allowed;
        try {
            allowed = limiter.checkAndIncrement(key);
        } catch (Exception storeUnavailable) {
            // the store itself is down: this is the fail-open decision from Section 20.2,
            // a rate limiter outage should degrade availability, not amplify it
            return GatewayResponse.forward();
        }

        if (allowed) {
            return GatewayResponse.forward();
        }
        // an explicit rejection beats a silent drop: the client learns exactly why,
        // and exactly how long to wait, from Section 9.2
        return GatewayResponse.rejected(windowSeconds);
    }
}

public class Main {
    public static void main(String[] args) {
        RateLimiterGatewayFilter.SimpleLimiter limiter = new RateLimiterGatewayFilter.SimpleLimiter(2);
        RateLimiterGatewayFilter filter = new RateLimiterGatewayFilter(limiter, 60);

        for (int i = 0; i < 3; i++) {
            RateLimiterGatewayFilter.GatewayResponse response = filter.handle("42");
            System.out.println("request " + i + " status=" + response.statusCode + " retryAfter=" + response.retryAfterSeconds);
        }
    }
}
```

**python**

```python
import threading


class SimpleLimiter:
    # a compact, self-contained stand-in for the RedisAtomicRateLimiter shown earlier,
    # bundled here so this file stays runnable on its own
    def __init__(self, limit):
        self.limit = limit
        self._store = {}
        self._lock = threading.Lock()

    def check_and_increment(self, key):
        with self._lock:
            current = self._store.get(key, 0)
            if current + 1 > self.limit:
                return False
            self._store[key] = current + 1
            return True


class GatewayResponse:
    def __init__(self, status_code, retry_after_seconds):
        self.status_code = status_code
        self.retry_after_seconds = retry_after_seconds

    @staticmethod
    def forward():
        return GatewayResponse(200, None)

    @staticmethod
    def rejected(retry_after_seconds):
        return GatewayResponse(429, retry_after_seconds)


class RateLimiterGatewayFilter:
    def __init__(self, limiter, window_seconds):
        self.limiter = limiter
        self.window_seconds = window_seconds

    def handle(self, user_id):
        key = f"rl:user:{user_id}"
        try:
            allowed = self.limiter.check_and_increment(key)
        except Exception:
            # the store itself is down: fail open, from Section 20.2, a rate limiter
            # outage should degrade availability, not amplify it
            return GatewayResponse.forward()

        if allowed:
            return GatewayResponse.forward()
        # an explicit rejection beats a silent drop, from Section 9.2
        return GatewayResponse.rejected(self.window_seconds)


if __name__ == "__main__":
    limiter = SimpleLimiter(2)
    filter_ = RateLimiterGatewayFilter(limiter, 60)
    for i in range(3):
        response = filter_.handle("42")
        print(f"request {i} status={response.status_code} retryAfter={response.retry_after_seconds}")
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

// a compact, self-contained stand-in for the RedisAtomicRateLimiter shown earlier,
// bundled here so this file stays runnable on its own
class SimpleLimiter {
    int limit;
    unordered_map<string, int> store;
    mutex mtx;

public:
    SimpleLimiter(int limit) : limit(limit) {}

    bool checkAndIncrement(const string& key) {
        lock_guard<mutex> guard(mtx);
        int current = store.count(key) ? store[key] : 0;
        if (current + 1 > limit) return false;
        store[key] = current + 1;
        return true;
    }
};

struct GatewayResponse {
    int statusCode;
    int retryAfterSeconds; // -1 means "not applicable"
};

class RateLimiterGatewayFilter {
    SimpleLimiter& limiter;
    int windowSeconds;

public:
    RateLimiterGatewayFilter(SimpleLimiter& limiter, int windowSeconds)
        : limiter(limiter), windowSeconds(windowSeconds) {}

    GatewayResponse handle(const string& userId) {
        string key = "rl:user:" + userId;
        bool allowed;
        try {
            allowed = limiter.checkAndIncrement(key);
        } catch (...) {
            // the store itself is down: fail open, from Section 20.2
            return { 200, -1 };
        }
        if (allowed) {
            return { 200, -1 };
        }
        // an explicit rejection beats a silent drop, from Section 9.2
        return { 429, windowSeconds };
    }
};

int main() {
    SimpleLimiter limiter(2);
    RateLimiterGatewayFilter filter(limiter, 60);

    for (int i = 0; i < 3; i++) {
        GatewayResponse response = filter.handle("42");
        cout << "request " << i << " status=" << response.statusCode << " retryAfter=" << response.retryAfterSeconds << endl;
    }
    return 0;
}
```
