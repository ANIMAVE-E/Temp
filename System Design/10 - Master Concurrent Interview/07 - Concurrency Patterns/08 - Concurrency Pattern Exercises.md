# Concurrency Pattern Exercises

*Master Concurrent Interview › Concurrency Patterns*

Source: https://algorithmxlr8.io/concurrency/concurrency-pattern-exercises

*An architect does not design every building from raw materials up. They reach for known load bearing patterns known plumbing layouts and known structural shapes that have already proven themselves and then combine several of them into one coherent building. This final topic in the concurrency patterns section works the same way. Rather than introducing a new pattern it hands you realistic system design style scenarios and asks you to recognize which patterns from this entire section actually fit often more than one at once.*

---

## 1. A Map From Scenario Shape To Pattern

Four questions cover most of the patterns in this section. Does one side need to wait for an event from another. Do producers and consumers run at meaningfully different speeds. Are reads far more frequent than writes. Can the work be recursively split and combined.

![A decision map asking whether one side needs to wait for an event to point toward the signaling pattern. It also asks whether producers and consumers run at different speeds to point toward the producer consumer pattern whether reads vastly outnumber writes to point toward the reader writer pattern and whether work can be split and combined recursively to point toward the fork join pattern](../images/concurrency-pattern-exercises/1788725049003-673264861.png)

---

## 2. Exercise One An Image Upload And Resize Pipeline

Users upload images that need to be resized into several formats before becoming available. Uploads arrive at an unpredictable rate while resizing is computationally expensive and the user interface should not block waiting for that resizing to finish.

![A user uploading an image into a producer consumer buffer with a thread pool of resize workers pulling from that buffer and the signaling pattern notifying the user once resizing actually finishes](../images/concurrency-pattern-exercises/1788725050144-497668944.png)

This scenario combines three patterns together. The producer consumer pattern absorbs the mismatch between unpredictable upload speed and steady resize throughput. The thread pool pattern provides the actual resize workers. The signaling pattern notifies the waiting user interface once a given image finishes rather than forcing it to poll.

---

## 3. Exercise Two An API Aggregator Endpoint

A single incoming request needs data from three independent downstream services before it can respond. Calling each service one at a time sequentially would multiply their combined latency unnecessarily.

![One incoming request triggering three separate futures against three independent downstream services then combining all three results together only once every future has actually completed](../images/concurrency-pattern-exercises/1788725050816-7579544.png)

**java**

```java
CompletableFuture<A> fa = CompletableFuture.supplyAsync(() -> callServiceA());
CompletableFuture<B> fb = CompletableFuture.supplyAsync(() -> callServiceB());
CompletableFuture<C> fc = CompletableFuture.supplyAsync(() -> callServiceC());
CompletableFuture.allOf(fa, fb, fc).join();
Response response = combine(fa.join(), fb.join(), fc.join());
```

*Three independent downstream calls issued concurrently as futures and combined together only once every one of them has actually completed. This avoids sequential latency stacking entirely*

This scenario is a textbook fit for the future promise pattern since the three downstream calls are entirely independent of each other and their combined latency should equal the slowest single call rather than the sum of all three.

---

## 4. Exercise Three A Frequently Read Rarely Updated Cache

An application maintains an in memory cache read constantly by request handling threads while a background job refreshes it only once every few minutes. The cache instance itself also needs to be created lazily the first time it is actually needed.

![A lazily initialized cache instance guarded by double checked locking on its very first creation and then guarded by a read write lock for its ongoing frequent reads and its rare periodic refreshes afterward](../images/concurrency-pattern-exercises/1788725051526-256725341.png)

This scenario combines double checked locking for the lazy one time creation of the cache instance itself with the reader writer pattern for the ongoing frequent reads and the rare refresh writes against that already created cache.

---

## 5. Exercise Four A Large Matrix Multiplication

Multiplying two large matrices splits naturally into independent submatrix multiplications that can run in parallel and then get summed back together into the final result matrix. This is exactly the divide and combine shape the fork join pattern handles well.

**java**

```java
class MatrixMultiplyTask extends RecursiveTask<Matrix> {
    protected Matrix compute() {
        if (isSmallEnough()) {
            return multiplyDirectly();
        }
        // fork submatrix tasks, then join and combine their results
        return forkJoinSubmatrices();
    }
}
```

*A large matrix multiplication naturally expressed as a fork join task recursively splitting into smaller submatrix multiplications until each piece is small enough to compute directly*

---

## 6. Exercise Five A Multi Stage Video Encoding Pipeline

A video encoding system decodes frames in one stage applies effects in a second stage and encodes output in a third stage. Each stage runs on its own pool of worker threads connected to the next stage through a bounded buffer.

- Each pair of adjacent stages forms its own producer consumer relationship through a shared bounded buffer
- Each stage internally uses the thread pool pattern to process its own queued work with multiple workers
- A completion signal notifies the caller once the final stage finishes encoding a given video

This scenario chains the producer consumer pattern across each pair of adjacent stages while each individual stage internally applies the thread pool pattern to its own portion of the work.

---

## 7. A General Process For Working Through Any New Scenario

- Identify every distinct piece of work and every distinct thread or stage involved in the scenario
- Ask whether any piece needs to wait for another piece to signal an event
- Ask whether any two pieces run at meaningfully different speeds that a buffer would smooth over
- Ask whether the scenario is dominated by reads or by writes or by genuinely independent parallel subtasks
- Combine more than one pattern when the scenario genuinely calls for it rather than forcing a single pattern to cover everything

---

## 8. Why Real Interviews Use Exactly This Format

Presenting a realistic system scenario and asking a candidate to identify which patterns actually apply is a common way senior level concurrency design skill gets tested in real interviews. Practicing this recognition across varied scenarios matters far more than memorizing each pattern's textbook definition alone.

---

## 9. Common Mistakes When Working Through These Exercises

- Forcing a single pattern to cover an entire scenario when it actually calls for two or three combined together
- Missing that a lazily created shared resource still needs its own initialization safety separate from its ongoing access pattern
- Overlooking backpressure entirely when chaining several producer consumer stages together
- Reaching for fork join on work that is not actually independent enough to safely parallelize

---

## 10. How To Present Your Design Cleanly In An Interview

1. Walk through the scenario's distinct pieces of work and their relationships to each other first
2. Name each pattern you are applying and to which specific part of the scenario it applies
3. Explain explicitly why more than one pattern is combined when that is genuinely the case
4. Mention what would break if a chosen pattern were left out entirely

---

## 11. Quick Practice Questions

Try identifying the fitting patterns for each of these before checking the answer against the exercises above.

1. A chat application where a background thread waits for new messages and notifies the display layer. What pattern fits best
2. A logging system where many request threads write log entries into a queue for slower disk writing threads. What pattern fits best
3. A search index where thousands of queries read the index for every rare rebuild. What pattern fits best
4. A recursive computation of a large Fibonacci style sequence split across many independent subtasks. What pattern fits best

> 💡 **Self Check**
> 
> If you can identify two or three patterns combined together within a single realistic scenario you have genuinely internalized this entire section.

---

## 12. Key Takeaway

1. Real world concurrency designs almost always combine several patterns from this section rather than relying on just one
2. Recognizing the underlying shape of a scenario such as waiting buffering reading versus writing or splitting points directly toward the fitting patterns
3. Lazy initialization safety and ongoing access safety are often two genuinely separate concerns within the same shared resource
4. The next section moves into classic interview problems that apply these exact same patterns to specific well known challenges
