# Concurrency Design Exercises

*Master Concurrent Interview › Concurrency Design Problems*

Source: https://algorithmxlr8.io/concurrency/concurrency-design-exercises

*A senior engineer walking into a design interview does not treat every new system as a blank page. They recognize a bounded resource here a read heavy access pattern there and a dependency ordering constraint elsewhere then reach for the exact toolkit built through direct experience. This final topic in the concurrency design problems section hands you new variations and asks you to recognize which toolkit entry from across this entire section actually applies.*

---

## 1. The Toolkit Built Across This Section

Every design problem in this section drew from a small set of recurring techniques. Atomic check and update operations for preventing races on shared counters. Bounded worker pools for controlled parallelism. Copy on write collections for read heavy structures. Temporary holds with a timeout release for realistic reservation flows. Dependency graphs with atomic readiness counters for ordering constraints.

![The design toolkit built across this section including atomic check and update operations bounded worker pools copy on write for read heavy structures temporary holds with timeout release and dependency graphs with atomic readiness counters](../images/concurrency-design-exercises/1788728127789-265493656.png)

---

## 2. Exercise One A Variation On The Rate Limiter

Consider a rate limiter that must enforce a limit shared across multiple application instances rather than a single process. The token bucket logic itself stays the same but the atomic compare and swap must move from an in memory AtomicLong to an atomic operation against a shared external store such as Redis mirroring the same database level atomic update discussed for the ticket booking system.

---

## 3. Exercise Two A Variation On The Thread Safe Cache

Consider a cache that must also support an explicit invalidate call in addition to time based expiration. This adds a third way an entry can become unavailable alongside a normal read and a TTL expiry but the same atomic map operations already handle it correctly since invalidation is simply another atomic removal from the same underlying concurrent map.

---

## 4. Exercise Three A Variation On The Web Crawler

Consider a crawler that must also respect a maximum crawl depth from the starting page. This requires each frontier entry to carry its own depth alongside its URL and a worker checks that depth before enqueueing further links. The core atomic duplicate detection from the original problem remains completely unchanged.

---

## 5. Exercise Four A Variation On The Task Scheduler

Consider a task scheduler where a task can be dynamically added even after scheduling has already begun with its own dependencies pointing at tasks that may have already finished. The new task's atomic readiness counter simply needs to check each dependency's completion status at registration time rather than assuming every dependency is still pending.

---

## 6. A General Process For Recognizing The Right Technique

![Clarifying the exact correctness requirement first then identifying the core race condition genuinely at risk then matching it to a specific technique from this section and finally extending the design with realistic production concerns such as failure handling or scaling](../images/concurrency-design-exercises/1788728128720-860725334.png)

- Identify exactly what shared state is being read and written concurrently
- Determine whether the core risk is a lost update an unsafe iteration a resource exhaustion or an ordering violation
- Match that risk to the specific technique from this section built to prevent it
- Extend the base solution with realistic production concerns such as failure handling cancellation or multi instance scaling

---

## 7. Why This Recognition Skill Matters More Than Memorization

Real system design interviews rarely present the exact textbook version of any of these problems. They present a business scenario and expect the candidate to derive the underlying concurrency shape independently. This is exactly why recognizing the toolkit matters far more than memorizing any single solution verbatim.

---

## 8. Common Mistakes When Working Through These Exercises

- Redesigning an entire solution from scratch for a variation that only changes one small parameter or adds one new field
- Forgetting that a technique proven correct at one scale such as a single process may need adaptation for a distributed variation
- Overlooking a new edge case a variation introduces such as a dynamically added task with already finished dependencies
- Failing to state explicitly which underlying race condition a chosen technique is actually preventing

---

## 9. How To Present Your Recognition Cleanly In An Interview

1. Name the original design problem from this section the variation most closely resembles
2. State exactly which technique from that original design still applies unchanged
3. Point out precisely what changed and how the same technique adapts to handle it
4. Mention any new edge case the variation specifically introduces that the original did not have

---

## 10. Quick Practice Questions

Try identifying the technique that fits each of these before checking your reasoning against the exercises above.

1. A rate limiter needs to enforce its limit across multiple servers rather than one process. What changes
2. A cache needs an explicit manual invalidate call in addition to its existing TTL expiration. What changes
3. A task scheduler needs to support adding a new task after scheduling has already started. What changes
4. A pub sub system needs to guarantee delivery order per topic rather than allowing any order. What technique applies

> 💡 **Self Check**
> 
> If you can map each of the four practice questions above to a specific design problem covered earlier in this section you have genuinely internalized this entire section.

---

## 11. Exercise Five A Push Notification Fan Out Service

A service that must deliver a push notification to millions of subscribed devices needs to fan that single event out across a bounded worker pool rather than spawning one thread per device. This exactly reuses the thread pool pattern covered earlier in this course.

Failed deliveries to a specific device should retry after a backoff delay rather than blocking the rest of the batch. This is a direct application of the deferred callback executor design covered earlier in this section.

![A notification service splitting work into batches processed by a bounded worker pool with a failed batch retried through a deferred callback rather than blocking the rest of the fan out](../images/concurrency-design-exercises/1788757636017-389084689.png)

---

## 12. Exercise Six A Warehouse Inventory Service

A warehouse tracking system reserving stock for an order needs the exact same atomic check and decrement guarantee covered in the ticket booking system design since two orders racing for the last unit of an item must never both succeed.

Since stock levels are read far more often than they are actually decremented fronting the reservation logic with a short lived cache following the thread safe cache with TTL design reduces load on the underlying atomic counter for read heavy traffic.

![A warehouse inventory service reserving stock using the exact same atomic decrement pattern as the ticket booking system while a TTL cache fronts frequently read stock levels to reduce load](../images/concurrency-design-exercises/1788757636886-966553043.png)

---

## 13. Exercise Seven A Distributed Lock Service

Coordinating exclusive access to a resource across multiple separate application instances rather than threads within one process requires an external distributed lock typically backed by a database row or a dedicated coordination service. The underlying correctness requirement still mirrors the mutual exclusion concept covered at the very start of this course.

- A lock must be acquired atomically even when multiple application instances race for it simultaneously
- A lease based expiration prevents a crashed instance from holding a lock forever
- Releasing a lock must be safe even if the original holder has already timed out and lost ownership

---

## 14. Exercise Eight Combining Rate Limiting With A Circuit Breaker

A service calling an unreliable downstream dependency often combines the rate limiter design covered earlier in this section with a circuit breaker that temporarily stops sending requests entirely once failures exceed a threshold. This protects both the caller and the struggling downstream service.

| Component | Purpose | Related Topic |
|---|---|---|
| Rate limiter | Caps outbound request volume | Thread safe rate limiter design |
| Circuit breaker | Stops calls entirely during an outage | State machine coordinated with atomic counters |
| Retry with backoff | Recovers gracefully from transient failures | Deferred callback executor design |

---

## 15. Why Combining Multiple Designs Is The Norm In Real Systems

A production system rarely uses exactly one design pattern from this section in isolation. Recognizing which two or three patterns combine to solve a realistic business requirement is a stronger signal of readiness than being able to recite any single pattern perfectly on its own.

---

## 16. A Final Checklist Before Presenting Any Concurrency Design

1. State the exact correctness requirement and the specific race condition being prevented
2. Name every pattern being combined and justify why each one is actually needed
3. Address failure handling explicitly rather than only describing the happy path
4. Mention how the design would need to change under significantly higher scale or across multiple instances

---

## 17. Exercise Nine A Group Chat Message Ordering Service

A group chat application delivering messages to every participant reuses the exact fan out structure from the pub sub system design covered earlier in this section with each conversation acting as its own topic.

Guaranteeing that every participant sees messages in the exact same order within one conversation requires funneling writes for that specific conversation through a single owning thread or a per conversation lock. Two messages arriving concurrently must still be assigned a consistent global order.

![A group chat application reusing the pub sub design for message fan out while per conversation ordering requires funneling writes for a single conversation through one owning writer](../images/concurrency-design-exercises/1788757752719-854402076.png)

> **Interview Tip**
> 
> Highlighting that ordering is a separate concern from fan out delivery and that both need to be addressed together shows a more complete understanding of this exact design problem.

---

## 18. Exercise Ten A Real Time Game Leaderboard

A leaderboard tracking the top players in a live multiplayer game reuses the concurrent priority queue design covered earlier in this section since ranking players by score is exactly the ordered extraction problem that structure solves.

Since leaderboard reads vastly outnumber the actual rank changing writes serving reads from a periodically refreshed snapshot rather than locking the live structure on every single read dramatically reduces contention under heavy read traffic.

![A real time game leaderboard reusing the concurrent priority queue design for ranking updates while frequent reads are served from a periodically refreshed snapshot rather than the live structure directly](../images/concurrency-design-exercises/1788757753542-735470152.png)

---

## 19. Exercise Eleven A Distributed Job Queue With Idempotent Retries

A job queue distributing work across multiple worker instances needs the exact same atomic claim guarantee as the web crawler's duplicate URL detection. This ensures no two workers ever process the exact same job simultaneously.

- Each job must be atomically claimed by exactly one worker before processing begins
- A worker that crashes mid job must have its claim eventually released so another worker can retry it
- Job processing logic must be idempotent since a retry could occur after a partial completion

---

## 20. Why Idempotency Matters Alongside Concurrency Control

Even a perfectly correct atomic claim mechanism cannot prevent a job from running twice if a worker crashes after partially completing it but before marking it done. This is why the actual job logic itself must tolerate being run more than once without producing an incorrect final result.

---

## 21. Exercise Twelve A Distributed Configuration Watcher

A service watching for configuration changes and notifying interested components reuses the exact observer style fan out from the pub sub design with the added requirement that a newly registered watcher immediately receives the current configuration state rather than waiting for the next change.

---

## 22. A Broader Lesson From All Twelve Exercises

Across every exercise in this section the same handful of underlying techniques kept reappearing in different combinations. Atomic check and update operations bounded worker pools temporary holds with timeouts and fan out through a shared topic cover the overwhelming majority of realistic concurrency design interview questions.

---

## 23. How To Build This Recognition Skill Further

1. Read a new system design prompt and immediately ask what shared state multiple actors are contending over
2. Name the specific race condition that shared state creates before proposing any fix at all
3. Search this course's earlier topics for the closest matching pattern rather than inventing something new
4. Practice explaining your reasoning out loud since articulating the tradeoff clearly matters as much as choosing correctly

---

## 24. Exercise Thirteen A Collaborative Document Editor

A collaborative editor where multiple users type into the same document at once needs a conflict resolution strategy such as operational transformation or a conflict free replicated data type layered on top of the same fan out and ordering concerns covered in the group chat exercise earlier.

Unlike a simple chat message the actual content being merged here is far richer. The underlying requirement of establishing a consistent order for concurrent edits from different users is still structurally the same problem covered throughout this section.

---

## 25. Exercise Fourteen A Rate Limited API Gateway

An API gateway sitting in front of many backend services needs a rate limiter per client combined with per service circuit breakers. This directly combines two designs covered earlier in this section into one layered defense against both abusive clients and struggling downstream services.

- Apply the per client token bucket at the very edge before a request reaches any backend service
- Apply a separate circuit breaker per backend service independent of which client is calling it
- Log and surface both rejection reasons separately so operators can distinguish abuse from an outage

---

## 26. Why Layering Defenses Like This Matters

Neither a rate limiter nor a circuit breaker alone protects a system from both failure modes they are each meant to guard against. Combining them with each one addressing a distinct concern is a common realistic pattern in production API gateways.

> **Interview Tip**
> 
> Explicitly stating which specific failure mode each layered defense addresses rather than describing them as one generic protection mechanism demonstrates precise understanding rather than a surface level answer.

---

## 27. Closing Thoughts On This Entire Design Section

Every exercise across this section pointed back to the same small set of foundational techniques covered earlier in this course. Genuine mastery here means being able to recognize those techniques quickly in an unfamiliar prompt rather than needing to rediscover them from scratch every time.

---

## 28. Key Takeaway

1. Every concurrency design problem in this section draws from a small recurring toolkit of proven techniques
2. Recognizing which underlying race condition a new variation actually introduces matters more than memorizing solutions
3. Most real world variations extend an existing technique rather than requiring an entirely new one
4. The next section moves into concurrent data structures which apply these same techniques to classic structures like maps and queues
