# Design a Thread-Safe Rate Limiter

*Master Concurrent Interview › Concurrency Design Problems*

Source: https://algorithmxlr8.io/concurrency/design-a-thread-safe-rate-limiter

*A thread safe rate limiter needs to answer one deceptively simple question correctly under heavy concurrent load. Has this caller already used up its allowed quota of requests within the current time window. Getting the bookkeeping behind that single question wrong under concurrency either lets too many requests through or incorrectly rejects legitimate ones. This design problem asks you to build that bookkeeping correctly using the atomic operations and locking techniques covered across this course.*

---

## 1. The Token Bucket Algorithm

A token bucket holds up to some fixed maximum number of tokens and refills at a steady fixed rate over time. Every incoming request must take one token to proceed. A request arriving when the bucket is empty gets rejected or delayed until a new token becomes available.

![A bucket holding up to a fixed maximum number of tokens that refill at a steady rate with an arriving request taking a token and being allowed through if one is available or being rejected or delayed if the bucket is empty](../images/design-a-thread-safe-rate-limiter/1788727102622-59367681.png)

> 💡 **Definition**
> 
> This design problem asks for a rate limiter that can be safely used by multiple threads to restrict the number of requests processed within a time window. The token bucket algorithm is the most common approach for expressing that limit.

---

## 2. Why A Naive Implementation Races Under Concurrency

Reading the current token count checking whether it is above zero and then decrementing it as three separate steps is exactly the same non atomic increment problem covered in the atomic operations topic earlier in this course. Two threads reading the same token count before either one decrements it can both believe a token is available when only one genuinely was.

![Thread one reading the current token count and thread two reading that exact same count before either has decremented it. This causes both threads to deduct independently and allow more requests through than the bucket actually had capacity for](../images/design-a-thread-safe-rate-limiter/1788727103624-969197826.png)

---

## 3. Fixing This With Atomic Operations

Combining the refill calculation and the token deduction into a single compare and swap loop follows the exact same pattern covered in the compare and swap topic earlier in this course. This makes the entire check and deduct sequence atomic so no two threads can ever take the same token.

![A compare and swap loop atomically refilling and deducting tokens together as one indivisible operation. This guarantees no two threads can ever successfully take the exact same token](../images/design-a-thread-safe-rate-limiter/1788727104228-8296962.png)

**java**

```java
class TokenBucketLimiter {
    private final AtomicLong tokens;
    private final AtomicLong lastRefillTime = new AtomicLong(System.nanoTime());
    private final long capacity, refillPerNano;

    boolean tryAcquire() {
        refill();
        long current;
        do {
            current = tokens.get();
            if (current <= 0) return false;
        } while (!tokens.compareAndSet(current, current - 1));
        return true;
    }

    private void refill() {
        long now = System.nanoTime();
        long last = lastRefillTime.get();
        long elapsed = now - last;
        long newTokens = Math.min(capacity, tokens.get() + elapsed * refillPerNano);
        if (lastRefillTime.compareAndSet(last, now)) {
            tokens.set(newTokens);
        }
    }
}
```

*A compare and swap retry loop deducting a token only if the check and deduct happen atomically together which correctly prevents two threads from ever taking the exact same token*

---

## 4. An Alternative Using A Traditional Lock

A simpler but slightly less scalable alternative wraps the entire check refill and deduct sequence inside one synchronized block. This trades the higher throughput of the lock free version for much simpler code which is often the right tradeoff for a rate limiter that is not itself the primary bottleneck in the system.

---

## 5. The Sliding Window Alternative Algorithm

Rather than a token bucket some rate limiters track a precise sliding window of individual request timestamps and count how many fall within the trailing time window. This gives smoother rate enforcement than a fixed token bucket but requires more memory to track individual timestamps rather than a single counter.

| Aspect | Token Bucket | Sliding Window Log |
|---|---|---|
| Memory per client | One counter and one timestamp | One timestamp per recent request |
| Burst handling | Allows a burst up to bucket capacity | Smooths bursts more precisely |
| Implementation complexity | Simple | More complex bookkeeping |

---

## 6. Per Client Rate Limiting At Scale

A real rate limiter typically needs a separate bucket per client identifier such as a user id or an API key rather than one single global bucket. This maps naturally onto a ConcurrentHashMap keyed by client identifier with each individual bucket handling its own atomic token accounting independently.

**java**

```java
class PerClientLimiter {
    private final ConcurrentHashMap<String, TokenBucketLimiter> buckets = new ConcurrentHashMap<>();

    boolean tryAcquire(String clientId) {
        return buckets.computeIfAbsent(clientId, id -> new TokenBucketLimiter()).tryAcquire();
    }
}
```

*A separate token bucket instance per client identifier stored in a concurrent map letting each client's rate limit be enforced completely independently of every other client*

---

## 7. Common Mistakes Engineers Make On This Problem

- Reading the token count checking it and decrementing it as separate non atomic steps
- Using a single global bucket shared across every client instead of one bucket per client identifier
- Refilling tokens on a fixed timer thread instead of calculating elapsed time lazily on each request
- Choosing a heavy lock for every single request when a compare and swap loop would scale far better under contention

---

## 8. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can identify a subtle race condition in seemingly simple counter logic and apply the correct atomic fix rather than reaching for a heavy lock reflexively.

---

## 9. How To Explain Your Design Cleanly In An Interview

1. Describe the token bucket algorithm and what capacity and refill rate actually control
2. Explain precisely why a naive check then decrement sequence races under concurrency
3. Propose the compare and swap based fix and walk through why it closes that race
4. Mention per client bucketing using a concurrent map for a realistic multi tenant deployment

---

## 10. Common Misconceptions

- A rate limiter is not automatically thread safe just because it uses an AtomicLong for the token count alone
- Refilling on a fixed background timer is not required since lazy time based refill calculated per request works correctly
- A single global bucket does not correctly rate limit multiple distinct clients independently
- This problem is not solved by simply adding a synchronized keyword everywhere without considering the performance cost

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does a naive check then decrement sequence race under concurrent access
2. How does combining refill and deduction into one compare and swap loop fix that race
3. Why does a real rate limiter typically need one bucket per client rather than one global bucket
4. What is the core tradeoff between a token bucket and a sliding window log

> 💡 **Self Check**
> 
> If you can explain exactly why check then decrement is unsafe while a combined compare and swap is safe you have genuinely internalized this design problem.

---

## 12. Key Takeaway

1. A thread safe rate limiter requires atomic check and deduct logic rather than separate non atomic steps
2. The token bucket algorithm is the most common approach with capacity and refill rate as its two core parameters
3. A compare and swap loop scales far better under contention than a heavy lock around the entire operation
4. The next topic covers a deferred callback executor which applies similar atomic scheduling ideas to delayed execution
