# Handling Failures

Difficulty: **Medium** · Plan: algorithmxlr8+ · By Himanshu Singour

> Build resilient systems with retries, circuit breakers, timeouts, and graceful degradation.

Source: https://algorithmxlr8.io/system-design/interview-pattern/handling-failures

## 1. What Does "Handling Failures" Mean?

**Failures are not an edge case, they are a certainty at scale.** Networks drop packets, dependencies go down, disks fill up. Handling failures means building systems that degrade gracefully instead of collapsing entirely when one part breaks.

![Failure type routed to matching defense: retry, fallback, or graceful degradation, all containing the failure without cascading](images/handling-failures/1785238010400-368532696.png)

> **One line definition:** build resilience against inevitable failures using retries with backoff, circuit breakers, timeouts, fallbacks, and bulkheads, so one broken part does not take down everything else.

#### 1.1 Not all failures are the same shape

The right defense depends on what kind of failure actually occurred. A **transient** failure (a dropped packet, a momentary blip) usually resolves itself and calls for a retry. A **partial** failure (one downstream dependency is down while the rest of the system is fine) calls for a fallback that routes around just that piece. A **total** failure (the whole service or region is down) calls for graceful degradation at a much larger scale. Treating every failure the same way, usually by retrying, is how a partial outage turns into a total one.

The goal of every defense in this pattern is the same: keep one failure from becoming a bigger failure. A well-defended system does not prevent every failure, that is impossible, it prevents failures from cascading and compounding into an outage far larger than the original problem.

This pattern connects closely to Failure Detection: a circuit breaker is really just a local, per-dependency failure detector, applying the same speed-versus-false-positives tradeoff at the scale of a single downstream call instead of an entire node.

---

## 2. Retries: Handling Transient Failures

Most failures are brief blips: a packet drop, a momentary overload. **The simplest fix is to try again**, but naive retries can make things dramatically worse.

![Sequence diagram of a client retrying a failed call with exponential backoff and jitter until it succeeds](images/handling-failures/1785238013227-501866866.png)

- **The retry storm problem:** if every client retries immediately and simultaneously, the retries themselves overwhelm a system that was already struggling.
- **The fix:** exponential backoff (wait longer between each attempt) plus jitter (randomize the wait slightly so clients do not all retry in lockstep).

```python
import random, time

def call_with_retry(fn, max_attempts=4):
    for attempt in range(max_attempts):
        try:
            return fn()
        except TransientError:
            if attempt == max_attempts - 1:
                raise
            wait = (2 ** attempt) * 0.1          # exponential: 0.1, 0.2, 0.4, 0.8s
            wait += random.uniform(0, 0.1)        # jitter: avoid synchronized retries
            time.sleep(wait)
```

#### 2.1 The retry storm problem

A naive retry policy (every client waits exactly 1 second and retries) creates a dangerous synchronization effect. The moment a struggling service shows the first sign of recovery, every client that failed retries at the exact same instant, delivering a spike of traffic the barely-recovering service cannot absorb, crashing it again. This is called a **retry storm**, and it is one of the most common ways a brief blip turns into an extended outage.

```python
# exponential backoff with jitter
import random
def get_delay(attempt, base=0.5, cap=10):
    exp_delay = min(cap, base * (2 ** attempt))
    return random.uniform(0, exp_delay)  # jitter spreads clients out
```

#### 2.2 Not every failure should be retried

Retrying blindly can make things worse. A **5xx server error** or a connection timeout is generally safe to retry, since it suggests a transient problem on the server side. A **4xx client error** (bad request, unauthorized) means the request itself was wrong, retrying the exact same malformed request will just fail the same way again, wasting a retry attempt and adding needless load.

A retry budget (a cap on the total fraction of requests allowed to be retries, across the whole service) is another common safeguard, preventing a struggling dependency from having its incoming load effectively multiplied by every caller retrying at once.

---

## 3. Circuit Breakers: Stop Calling a Dead Dependency

**Retries help with brief blips, but if a dependency is genuinely down, retrying just wastes time and resources.** A circuit breaker detects sustained failure and stops trying entirely, for a while.

![Sequence diagram of a circuit breaker transitioning from closed to open to half-open and back to closed across a request timeline](images/handling-failures/1785238015111-584180629.png)

1. **Closed (normal):** requests flow through as usual, failures are counted.
2. **Open (tripped):** once failures cross a threshold, stop calling the dependency entirely, fail immediately without even trying.
3. **Half-open (testing):** after a cooldown period, let a small number of test requests through. Success closes the circuit again; failure reopens it.

#### 3.1 The three states, in detail

A circuit breaker is a small state machine sitting in front of every call to a dependency. In the **closed** state, calls pass through normally while failures are tracked. Once failures cross a threshold, it flips to **open**, failing every call immediately without even attempting the network request, giving the struggling dependency room to recover. After a cooldown window, it moves to **half-open**, allowing a small number of test requests through; if those succeed, the breaker closes again, if they fail, it reopens.

Failing fast is the key benefit here: without a circuit breaker, every caller still pays the full timeout duration waiting on a dependency that was never going to respond, multiplying wasted latency across every request in flight. An open circuit breaker turns that wasted wait into an instant, predictable failure.

The failure threshold is usually expressed as a rate over a rolling window (say, more than 50 percent of the last 20 calls failed) rather than a raw count, so the breaker reacts to the dependency actual health regardless of how much traffic it happens to be receiving at that moment.

---

## 4. Timeouts: Never Wait Forever

**Every network call needs a maximum time it is allowed to take.** Without one, a hung dependency holds your thread, connection, or resource indefinitely.

![A 500ms request budget carved into per-service timeouts across a call chain, failing fast if either call exceeds its slice](images/handling-failures/1785238020424-707491950.png)

- A request that would have failed anyway should fail **fast**, not slowly. Fast failure lets retries, circuit breakers, and fallbacks kick in sooner.
- Pick timeouts based on real observed latency (like p99), not guesses, too short causes false failures, too long delays recovery.

#### 4.1 Budgeting timeouts across a call chain

In a request that fans out to multiple downstream services, timeouts need to be budgeted, not set independently. If the overall request has a 500ms budget and it calls two downstream services sequentially, each of those calls needs its own timeout carved out of that 500ms envelope (leaving buffer for local processing), otherwise a single slow downstream call can exceed the entire budget on its own.

- **Too short:** healthy but momentarily slow calls get cut off and treated as failures unnecessarily.
- **Too long:** resources stay tied up waiting on a call that was never going to succeed, delaying detection and recovery.
- **Right-sized:** based on real observed latency percentiles (p99) for that specific dependency, not a guess.

Timeouts should be set per dependency rather than one global value for every outgoing call, since a fast in-memory cache lookup and a cross-region API call have very different normal latencies, and a single shared timeout is guaranteed to be wrong for at least one of them.

---

## 5. Fallbacks: Degrade, Do Not Collapse

**When a dependency fails, sometimes the right answer is not an error, it is a degraded but still useful response.**

![Tiered fallback flow: serve the live personalized result, else a stale cached version, else a static default](images/handling-failures/1785238022135-740168287.png)

- **Example:** the personalized recommendation service is down, so show generic popular items instead of a blank error page.
- **Example:** a search filter service is slow, so return unfiltered results rather than making the user wait or fail entirely.
- This is the same idea as load shedding from the traffic spikes pattern: keep the critical path working, degrade the non-critical parts gracefully.

#### 5.1 Tiered fallbacks

Good fallback design is rarely a single jump from "fully working" to "nothing." Instead, it degrades through tiers: try the live, personalized result first; if that dependency is unavailable, fall back to a cached but slightly stale version; if even the cache is unavailable, fall back to a generic static default. Each tier is worse than the one before it, but still meaningfully better than an error page.

> **Example**
> 
> A product recommendation widget might fall back from a live personalized model, to a cached "recommended for you" list from an hour ago, to a simple "best sellers" list that never changes, rather than showing nothing at all.

A fallback should never itself be able to fail expensively. Serving a static default has to be the cheapest, most reliable code path in the entire system, since it is precisely the path that runs when everything else is already on fire.

---

## 6. Bulkheads: Contain the Blast Radius

**Named after ship compartments that stop one flooded section from sinking the whole vessel.** Isolate resources per dependency so one slow dependency cannot starve everything else.

![Without bulkheads a shared thread pool lets a slow dependency starve healthy ones; with bulkheads each dependency gets its own isolated pool](images/handling-failures/1785238023824-864125947.png)

- Without bulkheads, one slow dependency exhausts a shared thread or connection pool, starving calls to completely unrelated, healthy dependencies.
- With separate pools per dependency, a slow or dead dependency only exhausts its own pool. Every other call keeps working normally.

#### 6.1 Why a shared thread pool is dangerous

The name comes from ship design: a bulkhead is a wall that keeps water from one damaged compartment flooding the entire ship. The software equivalent gives each downstream dependency its own dedicated resource pool (threads, connections) rather than sharing one pool across all of them. Without this isolation, a single slow dependency can occupy every thread in a shared pool waiting on it, starving calls to completely unrelated, healthy dependencies.

Bulkheads apply at multiple levels: dedicated thread or connection pools per dependency within a single service, dedicated worker fleets per tenant in a multi-tenant system, or entirely separate deployments per region. The principle is identical at every level: isolate blast radius so one failure cannot spend a shared resource that unrelated work also depends on.

Sizing a bulkhead pool is itself a tradeoff: too small and legitimate concurrent load to a healthy dependency gets throttled unnecessarily, too large and it stops containing anything, defeating the purpose of isolating that dependency in the first place.

---

## 7. Idempotency: Making Retries Safe

Retries are only safe to perform if the operation being retried **can be repeated without unwanted side effects.**

![Idempotency key flow: a repeated request with a seen key returns the stored result instead of repeating the action](images/handling-failures/1785238028676-201989690.png)

This connects directly to the Deduplicating Data pattern: every retry-able operation, especially anything that spends money or creates a record, needs an idempotency key so a retry returns the original result instead of doing the work twice.

#### 7.1 An idempotency key in action

The standard mechanism is an **idempotency key**: the client generates a unique key for each logical operation and includes it with the request. The server checks whether it has already processed that key; if so, it returns the stored result from the first attempt without repeating the underlying action (like charging a card again). This is what makes it safe to blindly retry an operation whose first attempt might have actually succeeded before the response was lost.

Without idempotency, retries and safety are in direct tension: retrying protects against transient failures, but if the original request actually succeeded and only the response was lost, a blind retry can cause a duplicate charge, a duplicate email, or a duplicate order. Idempotency keys resolve this tension entirely.

---

## 8. Layering the Defenses Together

Production systems do not pick just one of these, **they layer all of them, each catching what the previous one misses.**

![Layered defenses around a dependency call: fallback outermost, then bulkhead, retry, circuit breaker, and timeout closest to the call](images/handling-failures/1785238031126-678921373.png)

1. **Timeout** bounds how long any single call is allowed to take.
2. **Retry with backoff** handles the common case: a brief, transient failure.
3. **Circuit breaker** stops retrying a dependency that is actually down, not just blipping.
4. **Fallback** provides a degraded response so the user still gets something useful.
5. **Bulkhead** ensures this one failing dependency cannot take down calls to unrelated, healthy dependencies.

#### 8.1 The order these defenses typically stack

In a mature system, a single outgoing call is usually wrapped by several of these mechanisms at once, each addressing a different failure mode: a timeout bounds how long any single attempt can take, a circuit breaker stops attempts entirely once a dependency looks unhealthy, retries with backoff absorb short blips within a bounded time, a bulkhead prevents this dependency's trouble from starving unrelated calls, and a fallback provides a degraded response when every other layer has given up.

> **Ordering matters**
> 
> Timeouts and circuit breakers should sit closest to the actual network call, with retries wrapping around them, so a circuit breaker can short-circuit a retry loop instead of the retry loop repeatedly tripping a fresh timeout on every attempt.

---

## 9. Choosing Your Defenses

- **Brief network blip:** retry with exponential backoff and jitter.
- **Dependency is genuinely down:** circuit breaker, so you stop wasting time and resources on it.
- **A call that might hang indefinitely:** a timeout, always, on every network call, no exceptions.
- **A non-critical feature fails:** a fallback, so the user experience degrades instead of breaking entirely.
- **One dependency slow and threatening to spread:** bulkheads, to contain the blast radius.

#### 9.1 There is a real cost to over-protecting

It is tempting to wrap every single call with every defense described here, but each layer adds latency and code complexity. A rarely-called, non-critical internal endpoint may not be worth a full circuit breaker and bulkhead; a payment call almost certainly is. Matching the weight of the defense to the actual blast radius of the dependency failing is the judgment call that separates a well-designed resilience layer from unnecessary overhead.

A useful heuristic: rank each dependency by how many other things break if it fails and how often it actually fails in practice, then spend defense budget on the dependencies that score high on both, rather than spreading effort evenly across everything.

---

## 10. How to Answer This in an Interview

1. Open with the mindset shift: failures are certain at scale, so design for graceful degradation, not prevention alone.
2. Present retries with backoff and jitter for transient failures, and explicitly name the retry storm risk of naive retries.
3. Introduce the circuit breaker with its three states, for dependencies that are truly down, not just blipping.
4. Mention timeouts as non-negotiable on every call, plus fallbacks for graceful degradation of non-critical features.
5. Close with bulkheads for blast radius containment, and idempotency to make the retries themselves safe.

#### 10.1 What production systems actually use

Grounding the answer in real examples helps. **Netflix** built and open-sourced Hystrix, one of the first widely adopted circuit breaker libraries, born directly from their experience with cascading failures across microservices. **AWS SDKs** bake exponential backoff with jitter into every client by default. **Stripe's API** requires an idempotency key on every request that creates a charge, making retry-safety a first-class part of their API contract rather than an afterthought.

Interviewers are often listening for whether you treat these as a toolbox rather than a checklist, naming the specific failure mode a mechanism addresses (retry storms, cascading timeouts, duplicate side effects) shows deeper understanding than listing the five mechanisms without connecting each to the problem it solves.

## 11. Key Takeaways

- Failures are inevitable at scale; the goal is graceful degradation, not prevention.
- Retries with exponential backoff and jitter handle brief, transient failures without causing retry storms.
- Circuit breakers (closed, open, half-open) stop wasting resources calling a dependency that is genuinely down.
- Every network call needs a timeout so it fails fast instead of hanging and holding resources forever.
- Fallbacks provide a degraded but useful response instead of an outright error.
- Bulkheads isolate resources per dependency so one slow dependency cannot starve calls to healthy ones.
- Idempotency keys make retries themselves safe, avoiding duplicate side effects.
- Production resilience is always layered: timeouts, retries, circuit breakers, fallbacks, and bulkheads together.

None of these mechanisms replace good monitoring. Circuit breakers, retries, and fallbacks all mask failures from the end user by design, which means a team that only watches user-facing error rates can miss a dependency that has been silently broken and running on fallback data for hours. Alert on breaker state and fallback usage directly, not just on visible errors.
