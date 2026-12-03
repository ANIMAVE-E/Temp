# Concurrency Limits

*Master High Level Design › Rate Limiting and Traffic Management*

Source: https://algorithmxlr8.io/hld/concurrency-limits

A digital lending app in Akola gives small business loans to shop owners across Vidarbha. Every loan application calls an outside credit bureau API to fetch the applicant's score. On a normal day the bureau answers in about 200 ms.

The team had a rate limit of 100 bureau calls a second. One afternoon the bureau slowed down to about 8 seconds per call. The rate limit still held at 100 a second but each call now stayed open forty times longer. Requests waiting on the bureau climbed to about 800. The app server had only 200 worker threads so every thread was soon stuck waiting. Login and repayment screens that never touched the bureau also froze. For forty minutes nobody could even pay an EMI.

A rate limit counts how many requests **arrive**. It does not count how many are **still running**. The team added **concurrency limits**. Only 40 bureau calls may be in flight at once. When all 40 slots are busy new applications get a quick message to try again in a minute. Login and repayments run in their own pool so a slow bureau can never block them again.

![A chart shows that at a steady 100 requests a second the number of requests in flight grows from 20 at 0.2 seconds latency to 100 at 1 second and 800 at 8 seconds while a flat line marks the thread pool limit at 200](../images/concurrency-limits/littles.png)

*At a fixed arrival rate slower responses mean far more work in flight*

This topic explains **concurrency limits**. You will learn how they differ from rate limits and why Little's Law makes them necessary. You will also learn how to set static limits and bulkheads and adaptive limits that tune themselves. Finally you will see what to do when the limit is hit and where concurrency limits appear in real systems.

---

## 1. Arrivals and Work in Progress

Rate limits and concurrency limits protect different things.

| Aspect | Rate Limit | Concurrency Limit |
|---|---|---|
| Counts | Requests arriving per second | Requests running right now |
| Protects against | Too many callers | Slow responses piling up |
| Reacts to slow downstream | No | Yes |
| Typical value | 100 a second | 40 in flight |
| Resource it guards | Overall capacity | Threads and memory and connections |

Most systems need both. The rate limit stops floods from outside. The concurrency limit stops slow dependencies from eating every thread inside. The **Rate Limiting** topic covers the arrival side.

> 💡 **Think of a Hospital OPD**
> 
> A government hospital outpatient department lets 100 patients register every hour. That is a rate limit. On a normal day each doctor sees a patient in five minutes and the waiting hall stays calm.
> 
> One day a doctor is called to an emergency and each consultation takes thirty minutes. Registration still lets 100 people in every hour. The hall fills up and people stand in corridors and block the pharmacy queue too.
> 
> **A smart hospital also limits how many patients can wait for each doctor at once. That is a concurrency limit and it keeps one slow room from blocking the whole building.**

---

## 2. Little's Law

Little's Law is a simple rule from queueing theory. The average number of requests in a system equals the arrival rate multiplied by the average time each request spends there.

| Arrival Rate | Average Latency | Requests in Flight |
|---|---|---|
| 100 a second | 0.2 seconds | 20 |
| 100 a second | 1 second | 100 |
| 100 a second | 8 seconds | 800 |

The arrival rate did not change at all. Only latency changed and the work in flight grew forty times. That is why a rate limit alone cannot protect threads or memory. When a dependency slows down Little's Law turns the slowdown into a pile up.

### 2.1 The Knee of the Curve

Every service has a point where adding more parallel work stops helping. Below that point more requests in flight means more throughput. Past it the CPU or disk or database is saturated and extra requests only wait in line. Latency then climbs steeply while throughput stays flat. A good concurrency limit sits just below this knee.

---

## 3. What Happens Without a Limit

Unlimited concurrency fails in a predictable chain.

1. A dependency slows down.
2. Requests waiting on it pile up as Little's Law predicts.
3. Threads or connections or memory run out.
4. Unrelated requests now wait for a free thread.
5. Timeouts fire and clients retry which adds even more load.
6. The whole service stops responding even though only one dependency was slow.

This is a **cascading failure**. One slow part drags down everything that shares its resources. The **Circuit Breaker Pattern** and **Bulkhead Pattern** topics describe two common defences that work alongside concurrency limits.

---

## 4. Setting a Static Limit

A static limit is a fixed number of requests allowed in flight.

1. Measure normal throughput for the dependency such as 100 calls a second.
2. Measure normal latency such as 0.2 seconds.
3. Little's Law gives normal concurrency of 20.
4. Add headroom for small slowdowns such as twice the normal value.
5. Set the limit to 40.

With a limit of 40 the service handles normal traffic easily. If the bureau slows to 8 seconds only 40 calls wait and the other 160 threads stay free for other requests. Throughput to the bureau drops to 5 calls a second but the rest of the app keeps working.

### 4.1 Where to Put the Limit

| Place | Example |
|---|---|
| Per downstream dependency | 40 calls to the credit bureau |
| Per endpoint | 10 PDF statement exports at a time |
| Per tenant | No customer may use more than 20 percent of slots |
| Whole service | 500 requests in flight across all endpoints |

---

## 5. Bulkheads

A bulkhead gives each dependency or feature its own pool of slots so one cannot sink the others.

![Loan app requests check the bureau slots which allow 40 in flight and if a slot is free the call goes to the credit bureau API and if all 40 are busy the user is told to try again in a minute while login and repayments use their own pool of 120 and keep working normally](../images/concurrency-limits/bulkhead.png)

*Separate pools keep a slow dependency from blocking unrelated features*

- **Thread pool bulkhead:** each dependency has its own thread pool.
- **Semaphore bulkhead:** a counter limits in flight calls without separate threads.
- **Connection pool bulkhead:** separate database pools for reporting and for checkout.
- **Instance bulkhead:** separate servers for critical and batch traffic.

Semaphores are cheaper and work well with async code. Thread pools also allow timeouts on blocking calls. The **Bulkhead Pattern** topic covers the design in depth.

---

## 6. Adaptive Concurrency Limits

A static limit can be wrong. Set it too low and capacity is wasted. Set it too high and overload still happens. Adaptive limits find the right value on their own.

![A chart shows the allowed in flight limit rising steadily from 20 to 44 over the first 40 seconds then halving to 22 when latency rises then climbing again to 40 and halving to 20 at 90 seconds in a sawtooth pattern](../images/concurrency-limits/aimd.png)

*The limit grows slowly and halves quickly when latency rises*

| Algorithm | Idea |
|---|---|
| AIMD | Add one slot while things are fine and halve the limit when latency jumps or errors appear |
| Gradient | Compare current latency with the best recent latency and shrink the limit as the gap grows |
| Vegas | Borrowed from TCP Vegas and estimates queueing from latency changes |

### 6.1 Choosing the Signal

Most adaptive limiters watch latency because it rises before errors appear. They track the lowest recent latency as a baseline of a healthy system. When current latency drifts far above that baseline the limiter shrinks. Smooth the measurements over a few seconds so a single slow request does not cause a big drop.

These ideas come from TCP congestion control. TCP probes for more bandwidth slowly and backs off quickly when packets are lost. Netflix published an open source concurrency limits library built on the same idea. Envoy proxy has an adaptive concurrency filter that does this at the network edge.

---

## 7. When the Limit Is Hit

The limit is only useful if the response to it is quick and clear.

| Option | When to Use |
|---|---|
| Reject immediately with 503 or 429 | User facing requests that can retry later |
| Short queue with a timeout | Small bursts that will clear in a moment |
| Fallback answer | A cached score or a simpler result |
| Priority admission | Let paying users or critical actions through first |

A rejection should also tell the caller when to come back. A Retry-After header or a clear message stops clients from retrying instantly in a tight loop which would only keep the slots full.

Never let the waiting queue grow without bound. A long queue just hides the problem until timeouts fire and everything fails together. A short queue of a few hundred milliseconds smooths tiny bursts and nothing more. The **Admission Control** and **Fair Queuing and Priority Queues** topics explain how to choose who gets in.

---

## 8. Concurrency Limits Everywhere

You already use concurrency limits even if you never called them that.

- **Database connection pools:** a pool of 50 is a limit of 50 queries in flight.
- **HTTP/2 max concurrent streams:** caps parallel requests on one connection.
- **Worker counts:** 10 queue consumers means 10 messages in progress.
- **Nginx limit_conn:** limits open connections per client.
- **Kubernetes API Priority and Fairness:** limits in flight requests to the API server by priority.

Limits on the client side help too. A client that never sends more than 20 requests at once to a server protects that server even before the server's own limit kicks in. Many HTTP client libraries expose a maximum connections per host setting for exactly this purpose.

Treat these numbers as deliberate design choices rather than defaults. A database pool of 500 on a database that can handle 100 queries at once just moves the pile up into the database.

---

## 9. A Worked Example

Here is the Akola lending app after the change.

> 💡 **Dry Run**
> 
> - **Normal bureau traffic:** about 100 calls a second at 200 ms so about 20 in flight.
> - **Before:** no concurrency limit. A slowdown to 8 seconds put about 800 calls in flight and froze all 200 threads for forty minutes.
> - **Bureau bulkhead:** a semaphore of 40 slots.
> - **Other features:** login and repayments use their own pool of 120 slots.
> - **When full:** applications get a friendly retry message in about 5 ms instead of hanging.
> - **Adaptive limit:** a gradient limiter moves between 20 and 60 based on bureau latency.
> - **Fallback:** repeat applicants within 30 days use the cached score.
> - **Next slowdown:** the bureau slowed to 6 seconds for twenty minutes. New applications slowed but repayments and login worked normally.
> - **Result:** zero failed EMI payments during the incident compared with about 3,800 the first time.

| Measure | Rate Limit Only | With Concurrency Limits |
|---|---|---|
| Calls in flight during slowdown | About 800 | At most 40 |
| Login and repayments | Frozen | Normal |
| Time to answer when full | Hang until timeout | About 5 ms |
| Failed EMI payments | About 3,800 | None |

---

## 10. Real World Examples

Concurrency limits are built into many popular tools.

| Tool | Support |
|---|---|
| Netflix concurrency limits library | Adaptive limits using AIMD and gradient algorithms |
| Envoy proxy | Adaptive concurrency filter and circuit breaker limits on pending requests |
| Resilience4j | Semaphore and thread pool bulkheads for Java services |
| Kubernetes API server | API Priority and Fairness limits in flight requests |
| Nginx | limit_conn caps connections per key |

---

## 11. Common Mistakes

These mistakes leave services exposed to slow dependencies.

- **Rate limits only:** slow responses still pile up.
- **One shared pool for everything:** one slow dependency blocks all features.
- **Unbounded queues:** the backlog grows until memory runs out.
- **Limits set once and forgotten:** traffic and latency change over time.
- **Huge connection pools:** overload simply moves into the database.
- **Slow rejections:** a rejection that takes seconds helps nobody.
- **No metrics:** nobody notices when the limit is hit all day.

---

## 12. Questions Interviewers Ask

Concurrency limits come up in resilience and overload questions.

- **How is a concurrency limit different from a rate limit?** It caps work in progress rather than arrivals per second.
- **What is Little's Law?** Requests in flight equal arrival rate times latency.
- **Why do slow dependencies cause outages?** Work piles up and uses every thread.
- **How do you pick a static limit?** Normal throughput times normal latency plus headroom.
- **What is a bulkhead?** A separate pool of slots per dependency or feature.
- **What is an adaptive limit?** A limit that grows slowly and shrinks fast based on latency.
- **What happens when the limit is hit?** Reject fast or queue briefly or fall back.
- **Where else do concurrency limits appear?** Connection pools and worker counts and HTTP/2 streams.

> **Golden Rule**
> 
> Count what is running and not only what is arriving. Give every slow dependency its own small pool so its trouble can never take down the rest of the service.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Rate limit | Counts arrivals |
| Concurrency limit | Counts work in flight |
| Little's Law | In flight equals rate times latency |
| Danger | Slow dependency fills every thread |
| Static limit | Normal concurrency plus headroom |
| Bulkhead | Separate pool per dependency |
| Adaptive | Grow slowly and halve quickly |
| When full | Reject fast or brief queue or fallback |
| Queues | Short and bounded |
| Hidden limits | Connection pools and workers |
| Tools | Netflix library and Envoy and Resilience4j |
| Watch | How often the limit is hit |
