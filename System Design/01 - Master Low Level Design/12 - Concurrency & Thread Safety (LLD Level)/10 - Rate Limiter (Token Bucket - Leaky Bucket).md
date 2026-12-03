# Rate Limiter (Token Bucket / Leaky Bucket)

*Master Low Level Design › Concurrency & Thread Safety (LLD Level)*

Source: https://algorithmxlr8.io/lld/rate-limiter

Almost every service that talks to the outside world eventually needs a way to say slow down. A public API, a login endpoint, a payment gateway, all of them are one aggressive script away from being overwhelmed by a single caller, whether that caller is malicious or just buggy.

Rate limiting is the discipline of capping how often something is allowed to happen in a given window of time, and it shows up everywhere in backend design, from protecting your own API from abuse to protecting a fragile downstream service that cannot handle a sudden flood of calls.

This lesson walks through the two classic algorithms behind almost every rate limiter you will ever build or interview about, the token bucket and the leaky bucket, and then digs into the thread safety questions that make rate limiters a genuinely interesting concurrency problem, not just a counter with a timer.

By the end you should be able to implement either algorithm from scratch, explain why a naive counter is not enough, and reason clearly about what happens when many threads try to consume the same tokens at the same instant.

> Rate limiting is the rule that decides how many times an action may happen in a window of time, and what happens to the requests that do not fit.

---

## 1. Why Rate Limiting Matters

Every API sits behind finite resources, CPU, database connections, memory, and third party quotas. Without a limit, a single client, whether a runaway retry loop or a deliberate attack, can consume all of it and starve every other user.

#### Protecting your own API from abuse

A public facing endpoint, a login form, a search box, can be hammered thousands of times a second by a script. Rate limiting each client to a sane number of requests per minute turns an unbounded threat into a bounded, tolerable cost.

#### Protecting downstream services from overload

Your service is often a client of something else, a payment processor, an email provider, a partner API with its own quota. If you do not throttle your own outgoing calls, one burst of internal traffic can blow through a third party limit and get your entire integration suspended.

#### Fairness between tenants

In a multi tenant system, one noisy customer should never be able to degrade service for everyone else. Per client rate limits keep one bad actor, or one bad deploy, from becoming everyone's outage.

- Prevents a single caller from exhausting shared CPU, memory, or connection pools
- Keeps third party API quotas from being blown through by internal bursts
- Gives every tenant a fair, predictable share of capacity
- Turns sudden traffic spikes into smooth, absorbable load
- Provides a clear, cheap first line of defense against scraping and credential stuffing

> **Rate limiting is not the same as autoscaling**
> 
> Autoscaling adds capacity to meet demand. Rate limiting caps demand to fit the capacity you already have. Most real systems need both, autoscaling for organic growth and rate limiting for abuse and bursts that no amount of scaling can absorb fast enough.

---

## 2. The Token Bucket Algorithm

The token bucket is the most widely used rate limiting algorithm, and for good reason, it is simple, it allows short bursts, and it maps directly onto a single number, tokens available right now.

#### The mental model

Picture a bucket that holds tokens, up to some maximum capacity. Tokens are added to the bucket at a fixed rate, say ten tokens per second. Every incoming request must take one token out of the bucket before it is allowed to proceed.

If the bucket has a token, the request is allowed and the token is removed. If the bucket is empty, the request is rejected, or made to wait until a token becomes available.

![Token bucket refilling at a fixed rate and being drained by requests, next to a leaky bucket draining a queue at a constant rate](../images/rate-limiter/1783495479941-807270030.png)

#### Why it allows bursts

If a client has been idle, tokens accumulate up to the bucket capacity. That means the client can suddenly send a burst of requests, up to the capacity, all at once, and still be allowed through, as long as it then slows back down to the refill rate.

This is the key behavioral difference from a plain fixed window counter, the token bucket naturally tolerates short bursts while still enforcing a long run average rate.

#### The two governing parameters

| Parameter | Meaning |
|---|---|
| Capacity | The maximum number of tokens the bucket can hold, and therefore the largest burst a client can send instantly |
| Refill rate | How many tokens are added per unit of time, and therefore the long run sustained rate a client is allowed |

#### Computing refill without a background timer

A naive implementation might use a background thread that wakes up every tick and adds tokens. A cleaner approach computes the refill lazily, on demand, every time a request checks the bucket, by looking at how much time has elapsed since the last check.

1. Record the last refill timestamp and the current token count
2. On each request, compute elapsed time since the last refill
3. Add elapsed time times refill rate tokens, capped at the bucket capacity
4. Update the last refill timestamp to now
5. Attempt to consume one token for the incoming request

> 🧪 **A quick numeric walkthrough**
> 
> Capacity 10, refill rate 2 tokens per second, bucket starts full at 10. A burst of 10 requests arrives at time zero, all 10 are allowed and the bucket is now empty. A single request arrives 400 milliseconds later, only 0.8 tokens have refilled, so it is rejected. At the one second mark, 2 tokens have refilled, so 2 more requests are allowed.

---

## 3. Implementing a Thread Safe Token Bucket

The logic above is simple in a single threaded script, but production rate limiters sit behind many concurrent request handling threads, all reading and updating the same bucket state at once.

![Thread safe token bucket critical section, acquire lock, refill, check and consume a token, then release the lock](../images/rate-limiter/1783499794798-232020062.png)

#### What needs to be atomic

Refilling the bucket and consuming a token from it must happen as a single atomic step. If two threads both read the current token count, both see one token available, and both decide to proceed, the bucket has effectively handed out two tokens for one.

**java**

```java
import java.util.concurrent.locks.ReentrantLock;

public class Main {
    public static void main(String[] args) {
        TokenBucket bucket = new TokenBucket(3, 1);
        for (int i = 1; i <= 5; i++) {
            boolean allowed = bucket.tryConsume();
            System.out.println("request " + i + ": " + (allowed ? "allowed" : "rejected"));
        }
    }
}

class TokenBucket {
    private final double capacity;
    private final double refillRatePerSecond;
    private double tokens;
    private long lastRefillNanos;
    private final ReentrantLock lock = new ReentrantLock();

    public TokenBucket(double capacity, double refillRatePerSecond) {
        this.capacity = capacity;
        this.refillRatePerSecond = refillRatePerSecond;
        this.tokens = capacity;
        this.lastRefillNanos = System.nanoTime();
    }

    public boolean tryConsume() {
        lock.lock();
        try {
            long now = System.nanoTime();
            double elapsedSeconds = (now - lastRefillNanos) / 1_000_000_000.0;
            double refreshed = Math.min(capacity, tokens + elapsedSeconds * refillRatePerSecond);
            lastRefillNanos = now;

            if (refreshed >= 1) {
                tokens = refreshed - 1;
                return true;
            }
            tokens = refreshed;
            return false;
        } finally {
            lock.unlock();
        }
    }
}
```

**python**

```python
import threading
import time

class TokenBucket:
    def __init__(self, capacity, refill_rate_per_second):
        self.capacity = capacity
        self.refill_rate = refill_rate_per_second
        self.tokens = float(capacity)
        self.last_refill = time.monotonic()
        self.lock = threading.Lock()

    def try_consume(self):
        with self.lock:
            now = time.monotonic()
            elapsed = now - self.last_refill
            refreshed = min(self.capacity, self.tokens + elapsed * self.refill_rate)
            self.last_refill = now

            if refreshed >= 1:
                self.tokens = refreshed - 1
                return True

            self.tokens = refreshed
            return False


def main():
    bucket = TokenBucket(3, 1)
    for i in range(1, 6):
        allowed = bucket.try_consume()
        print(f"request {i}: {'allowed' if allowed else 'rejected'}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <mutex>
#include <chrono>
#include <algorithm>
using namespace std;
using namespace std::chrono;

class TokenBucket {
public:
    TokenBucket(double capacity, double refillRatePerSecond)
        : capacity(capacity),
          refillRatePerSecond(refillRatePerSecond),
          tokens(capacity),
          lastRefill(steady_clock::now()) {}

    bool tryConsume() {
        lock_guard<mutex> guard(mtx);
        auto now = steady_clock::now();
        double elapsedSeconds = duration_cast<duration<double>>(now - lastRefill).count();
        double refreshed = min(capacity, tokens + elapsedSeconds * refillRatePerSecond);
        lastRefill = now;

        if (refreshed >= 1) {
            tokens = refreshed - 1;
            return true;
        }
        tokens = refreshed;
        return false;
    }

private:
    double capacity;
    double refillRatePerSecond;
    double tokens;
    steady_clock::time_point lastRefill;
    mutex mtx;
};

int main() {
    TokenBucket bucket(3, 1);
    for (int i = 1; i <= 5; i++) {
        bool allowed = bucket.tryConsume();
        cout << "request " << i << ": " << (allowed ? "allowed" : "rejected") << endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Diagnostics;

public class TokenBucket
{
    private readonly double capacity;
    private readonly double refillRatePerSecond;
    private double tokens;
    private long lastRefillTicks;
    private readonly object lockObj = new object();
    private static readonly Stopwatch clock = Stopwatch.StartNew();

    public TokenBucket(double capacity, double refillRatePerSecond)
    {
        this.capacity = capacity;
        this.refillRatePerSecond = refillRatePerSecond;
        this.tokens = capacity;
        this.lastRefillTicks = clock.ElapsedTicks;
    }

    public bool TryConsume()
    {
        lock (lockObj)
        {
            long now = clock.ElapsedTicks;
            double elapsedSeconds = (now - lastRefillTicks) / (double)Stopwatch.Frequency;
            double refreshed = Math.Min(capacity, tokens + elapsedSeconds * refillRatePerSecond);
            lastRefillTicks = now;

            if (refreshed >= 1)
            {
                tokens = refreshed - 1;
                return true;
            }
            tokens = refreshed;
            return false;
        }
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        TokenBucket bucket = new TokenBucket(3, 1);
        for (int i = 1; i <= 5; i++)
        {
            bool allowed = bucket.TryConsume();
            Console.WriteLine("request " + i + ": " + (allowed ? "allowed" : "rejected"));
        }
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"sync"
	"time"
)

type TokenBucket struct {
	capacity            float64
	refillRatePerSecond float64
	tokens              float64
	lastRefill          time.Time
	lock                sync.Mutex
}

func NewTokenBucket(capacity, refillRatePerSecond float64) *TokenBucket {
	return &TokenBucket{
		capacity:            capacity,
		refillRatePerSecond: refillRatePerSecond,
		tokens:              capacity,
		lastRefill:          time.Now(),
	}
}

func (b *TokenBucket) TryConsume() bool {
	b.lock.Lock()
	defer b.lock.Unlock()
	now := time.Now()
	elapsedSeconds := now.Sub(b.lastRefill).Seconds()
	refreshed := math.Min(b.capacity, b.tokens+elapsedSeconds*b.refillRatePerSecond)
	b.lastRefill = now

	if refreshed >= 1 {
		b.tokens = refreshed - 1
		return true
	}
	b.tokens = refreshed
	return false
}

func main() {
	bucket := NewTokenBucket(3, 1)
	for i := 1; i <= 5; i++ {
		allowed := bucket.TryConsume()
		result := "rejected"
		if allowed {
			result = "allowed"
		}
		fmt.Printf("request %d: %s\n", i, result)
	}
}
```

Notice all three versions share the same shape, compute the refill, cap it at capacity, and only then decide whether to spend a token, all inside a single critical section guarded by a lock.

> **Locks per client, not one global lock**
> 
> A single lock protecting every client's bucket would serialize all traffic through one point of contention. Real systems keep one bucket, and one lock, per client key, so unrelated clients never block each other.

---

## 4. The Leaky Bucket Algorithm

The leaky bucket takes a different mental model, instead of a pool of tokens that fills up, imagine a bucket with a small hole in the bottom that leaks at a constant rate.

#### The mental model

Incoming requests are poured into the bucket, really a queue. The bucket drains, processing one request, at a fixed constant rate, regardless of how fast requests are arriving.

![Leaky bucket queue draining requests to the downstream service at a constant rate, rejecting new requests when the queue is full](../images/rate-limiter/1783499796639-36576768.png)

If the bucket is already full when a new request arrives, that request overflows and is rejected. If it has room, the request waits in line for its turn.

#### Why it smooths bursts instead of allowing them

This is the core behavioral difference from the token bucket. A leaky bucket never lets a burst of requests through all at once, it always processes at the same steady drain rate, so a sudden spike gets queued and smoothed out over time rather than passed straight through.

#### The two governing parameters

| Parameter | Meaning |
|---|---|
| Queue capacity | The maximum number of requests that can be waiting at once before new arrivals are rejected |
| Leak rate | The fixed rate at which queued requests are processed, this is the smoothed output rate seen by whatever is downstream |

1. New request arrives
2. If the queue is at capacity, reject the request immediately
3. Otherwise enqueue the request and let the caller wait, or return a queued acknowledgment
4. A worker dequeues and processes exactly one request every fixed interval
5. The output rate downstream is always constant, no matter how bursty the input was

> 🧪 **A quick numeric walkthrough**
> 
> Queue capacity 5, leak rate 1 request per 100 milliseconds. Ten requests arrive in the same instant, the first 5 are queued and the remaining 5 overflow and are rejected. The queued 5 are then processed one every 100 milliseconds, so the downstream service sees a smooth, predictable trickle instead of a spike of ten.

---

## 5. Implementing Leaky Bucket

A leaky bucket needs a bounded queue and something that drains it at a steady pace, either a background worker on a fixed interval, or a lazy computation of how many slots should have drained since the last check, mirroring the lazy refill trick used for the token bucket.

#### Lazy draining without a background thread

Rather than running a timer thread, the implementation below computes, on every incoming request, how much the queue would have drained since the last check, and applies that before deciding whether there is room for the new request.

**java**

```java
import java.util.concurrent.locks.ReentrantLock;

public class Main {
    public static void main(String[] args) {
        LeakyBucket bucket = new LeakyBucket(3, 1);
        for (int i = 1; i <= 5; i++) {
            boolean added = bucket.tryAdd();
            System.out.println("request " + i + ": " + (added ? "queued" : "rejected, bucket full"));
        }
    }
}

class LeakyBucket {
    private final double capacity;
    private final double leakRatePerSecond;
    private double queueSize;
    private long lastLeakNanos;
    private final ReentrantLock lock = new ReentrantLock();

    public LeakyBucket(double capacity, double leakRatePerSecond) {
        this.capacity = capacity;
        this.leakRatePerSecond = leakRatePerSecond;
        this.queueSize = 0;
        this.lastLeakNanos = System.nanoTime();
    }

    public boolean tryAdd() {
        lock.lock();
        try {
            long now = System.nanoTime();
            double elapsedSeconds = (now - lastLeakNanos) / 1_000_000_000.0;
            double leaked = elapsedSeconds * leakRatePerSecond;
            queueSize = Math.max(0, queueSize - leaked);
            lastLeakNanos = now;

            if (queueSize < capacity) {
                queueSize += 1;
                return true;
            }
            return false;
        } finally {
            lock.unlock();
        }
    }
}
```

**python**

```python
import threading
import time

class LeakyBucket:
    def __init__(self, capacity, leak_rate_per_second):
        self.capacity = capacity
        self.leak_rate = leak_rate_per_second
        self.queue_size = 0.0
        self.last_leak = time.monotonic()
        self.lock = threading.Lock()

    def try_add(self):
        with self.lock:
            now = time.monotonic()
            elapsed = now - self.last_leak
            leaked = elapsed * self.leak_rate
            self.queue_size = max(0.0, self.queue_size - leaked)
            self.last_leak = now

            if self.queue_size < self.capacity:
                self.queue_size += 1
                return True
            return False


def main():
    bucket = LeakyBucket(3, 1)
    for i in range(1, 6):
        added = bucket.try_add()
        print(f"request {i}: {'queued' if added else 'rejected, bucket full'}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <mutex>
#include <chrono>
#include <algorithm>
using namespace std;
using namespace std::chrono;

class LeakyBucket {
public:
    LeakyBucket(double capacity, double leakRatePerSecond)
        : capacity(capacity),
          leakRatePerSecond(leakRatePerSecond),
          queueSize(0),
          lastLeak(steady_clock::now()) {}

    bool tryAdd() {
        lock_guard<mutex> guard(mtx);
        auto now = steady_clock::now();
        double elapsedSeconds = duration_cast<duration<double>>(now - lastLeak).count();
        double leaked = elapsedSeconds * leakRatePerSecond;
        queueSize = max(0.0, queueSize - leaked);
        lastLeak = now;

        if (queueSize < capacity) {
            queueSize += 1;
            return true;
        }
        return false;
    }

private:
    double capacity;
    double leakRatePerSecond;
    double queueSize;
    steady_clock::time_point lastLeak;
    mutex mtx;
};

int main() {
    LeakyBucket bucket(3, 1);
    for (int i = 1; i <= 5; i++) {
        bool added = bucket.tryAdd();
        cout << "request " << i << ": " << (added ? "queued" : "rejected, bucket full") << endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Diagnostics;

public class LeakyBucket
{
    private readonly double capacity;
    private readonly double leakRatePerSecond;
    private double queueSize;
    private long lastLeakTicks;
    private readonly object lockObj = new object();
    private static readonly Stopwatch clock = Stopwatch.StartNew();

    public LeakyBucket(double capacity, double leakRatePerSecond)
    {
        this.capacity = capacity;
        this.leakRatePerSecond = leakRatePerSecond;
        this.queueSize = 0;
        this.lastLeakTicks = clock.ElapsedTicks;
    }

    public bool TryAdd()
    {
        lock (lockObj)
        {
            long now = clock.ElapsedTicks;
            double elapsedSeconds = (now - lastLeakTicks) / (double)Stopwatch.Frequency;
            double leaked = elapsedSeconds * leakRatePerSecond;
            queueSize = Math.Max(0, queueSize - leaked);
            lastLeakTicks = now;

            if (queueSize < capacity)
            {
                queueSize += 1;
                return true;
            }
            return false;
        }
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        LeakyBucket bucket = new LeakyBucket(3, 1);
        for (int i = 1; i <= 5; i++)
        {
            bool added = bucket.TryAdd();
            Console.WriteLine("request " + i + ": " + (added ? "queued" : "rejected, bucket full"));
        }
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"sync"
	"time"
)

type LeakyBucket struct {
	capacity          float64
	leakRatePerSecond float64
	queueSize         float64
	lastLeak          time.Time
	lock              sync.Mutex
}

func NewLeakyBucket(capacity, leakRatePerSecond float64) *LeakyBucket {
	return &LeakyBucket{
		capacity:          capacity,
		leakRatePerSecond: leakRatePerSecond,
		queueSize:         0,
		lastLeak:          time.Now(),
	}
}

func (b *LeakyBucket) TryAdd() bool {
	b.lock.Lock()
	defer b.lock.Unlock()
	now := time.Now()
	elapsedSeconds := now.Sub(b.lastLeak).Seconds()
	leaked := elapsedSeconds * b.leakRatePerSecond
	b.queueSize = math.Max(0, b.queueSize-leaked)
	b.lastLeak = now

	if b.queueSize < b.capacity {
		b.queueSize++
		return true
	}
	return false
}

func main() {
	bucket := NewLeakyBucket(3, 1)
	for i := 1; i <= 5; i++ {
		added := bucket.TryAdd()
		result := "rejected, bucket full"
		if added {
			result = "queued"
		}
		fmt.Printf("request %d: %s\n", i, result)
	}
}
```

This lazy version tracks a fractional queue size rather than literally storing every request object, which is enough when all you need is an admission decision, allow or reject. A real request queue would additionally hold the actual pending requests and a separate worker to process them in order.

---

## 6. Comparing Token Bucket and Leaky Bucket

Both algorithms enforce the same long run average rate, the difference is entirely in how they treat bursts and how strictly they smooth output.

![Same bursty input traffic split into a token bucket path that allows bursts and a leaky bucket path that smooths output to a constant rate](../images/rate-limiter/1783499798221-528653825.png)

| Aspect | Token Bucket | Leaky Bucket |
|---|---|---|
| Handles bursts | Yes, up to bucket capacity, instantly | No, bursts are queued and smoothed, or dropped past queue capacity |
| Output shape | Bursty, matches input up to capacity | Smooth, constant rate regardless of input |
| State tracked | Token count | Queue size, or the actual queued requests |
| Good fit for | Public APIs that should tolerate occasional spikes | Protecting a downstream system that truly cannot handle any burst |
| Typical usage | Per client request throttling, API gateways | Traffic shaping before a fixed capacity resource, like a fixed rate worker pool |

**✅ Pros**

- Token bucket allows legitimate bursty clients through without penalty
- Token bucket is cheap to check, a single number and a timestamp
- Leaky bucket guarantees a hard ceiling on the rate seen downstream
- Leaky bucket naturally queues and reorders bursts instead of just rejecting them

**❌ Cons**

- Token bucket can let a burst overwhelm a fragile downstream dependency if capacity is set too high
- Leaky bucket adds latency to bursty legitimate traffic, since excess requests wait in the queue
- Leaky bucket needs actual queue storage if requests must be processed later rather than just admitted or rejected
- Neither algorithm alone tells you why a client is being throttled without additional logging

#### A rule of thumb

Reach for a token bucket when the goal is protecting your own API from abuse while still being generous to normal bursty usage. Reach for a leaky bucket when the goal is protecting a downstream dependency that genuinely cannot tolerate a burst at any cost.

---

## 7. Handling Concurrent Access Correctly

Rate limiters look deceptively simple until you consider that dozens of request handling threads may check the same client's bucket in the same microsecond window.

#### The classic race condition

Thread A reads the token count, sees one token available. Before A updates the count, thread B also reads it, and also sees one token available. Both threads now believe they are allowed to proceed, and both consume the same single token, letting two requests through when only one should have been allowed.

> **This is a check then act race**
> 
> Reading a value, deciding based on it, and then writing a new value is only safe when the whole sequence is atomic. Any rate limiter that separates the read from the write without a lock, or an atomic compare and swap, has this bug.

#### Three ways to make it safe

- A mutex or lock around the entire read, refill, and consume sequence, simplest and correct, at the cost of some contention
- A compare and swap loop on an atomic token count, avoids blocking threads but requires retry logic on conflict
- Pushing the whole check into a single atomic operation in a shared store, such as a Redis Lua script, so the read and write happen as one indivisible step even across multiple application servers

#### Per key locking, not one global lock

Locking the entire rate limiter with one mutex would force every client's requests to wait behind every other client's, destroying throughput. Production rate limiters key their lock, and their bucket state, by client identifier, so contention only happens between requests from the same client.

#### Distributed rate limiting across many servers

A single process lock is not enough once the API runs on multiple servers behind a load balancer, since each server would keep its own separate bucket and the true limit would be multiplied by the server count.

The common fix is to move the bucket state into a shared store like Redis, and perform the entire refill and consume logic inside a single Lua script executed atomically by Redis itself, so no two servers can ever race on the same client's tokens.

> 🧪 **Why an in memory counter without a lock fails under load**
> 
> Picture 100 threads all serving requests for the same client, all reading a plain integer counter with no lock. Even though each thread checks if the counter is below the limit before incrementing it, multiple threads can read the same pre increment value, so the final count of allowed requests can end up higher than the configured limit, sometimes by a wide margin under heavy concurrency.

---

## 8. A Worked Example: Rate Limiting API Calls Per Client

Bringing it together, here is a small but complete example of a per client API rate limiter built on the thread safe token bucket, keyed by an API key or client identifier, with buckets created lazily on first use.

![Eight concurrent requests against a per client bucket of capacity five, five allowed and three rejected with a 429](../images/rate-limiter/1783499799891-349496465.png)

**java**

```java
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.locks.ReentrantLock;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        ApiRateLimiter limiter = new ApiRateLimiter(5, 1);
        boolean[] results = new boolean[8];
        Thread[] threads = new Thread[8];
        for (int i = 0; i < 8; i++) {
            final int requestId = i;
            threads[i] = new Thread(() -> results[requestId] = limiter.allow("client-42"));
        }
        for (Thread t : threads) t.start();
        for (Thread t : threads) t.join();

        int processed = 0;
        for (boolean allowed : results) {
            if (allowed) processed++;
        }
        System.out.println("client-42: " + processed + " processed, " + (8 - processed) + " rejected, too many requests");
        boolean other = limiter.allow("client-99");
        System.out.println("request 0 for client-99: " + (other ? "processed" : "rejected, too many requests"));
    }
}

class ApiRateLimiter {
    private static class Bucket {
        double tokens;
        long lastRefillNanos;
        final ReentrantLock lock = new ReentrantLock();
    }

    private final double capacity;
    private final double refillRatePerSecond;
    private final Map<String, Bucket> buckets = new ConcurrentHashMap<>();

    public ApiRateLimiter(double capacity, double refillRatePerSecond) {
        this.capacity = capacity;
        this.refillRatePerSecond = refillRatePerSecond;
    }

    private Bucket getOrCreateBucket(String clientId) {
        return buckets.computeIfAbsent(clientId, key -> {
            Bucket b = new Bucket();
            b.tokens = capacity;
            b.lastRefillNanos = System.nanoTime();
            return b;
        });
    }

    public boolean allow(String clientId) {
        Bucket bucket = getOrCreateBucket(clientId);
        bucket.lock.lock();
        try {
            long now = System.nanoTime();
            double elapsedSeconds = (now - bucket.lastRefillNanos) / 1_000_000_000.0;
            double refreshed = Math.min(capacity, bucket.tokens + elapsedSeconds * refillRatePerSecond);
            bucket.lastRefillNanos = now;

            if (refreshed >= 1) {
                bucket.tokens = refreshed - 1;
                return true;
            }
            bucket.tokens = refreshed;
            return false;
        } finally {
            bucket.lock.unlock();
        }
    }
}
```

**python**

```python
import threading
import time

class ApiRateLimiter:
    def __init__(self, capacity, refill_rate_per_second):
        self.capacity = capacity
        self.refill_rate = refill_rate_per_second
        self.buckets = {}
        self.registry_lock = threading.Lock()

    def get_or_create_bucket(self, client_id):
        with self.registry_lock:
            if client_id not in self.buckets:
                self.buckets[client_id] = {
                    "tokens": float(self.capacity),
                    "last_refill": time.monotonic(),
                    "lock": threading.Lock(),
                }
            return self.buckets[client_id]

    def allow(self, client_id):
        bucket = self.get_or_create_bucket(client_id)
        with bucket["lock"]:
            now = time.monotonic()
            elapsed = now - bucket["last_refill"]
            refreshed = min(self.capacity, bucket["tokens"] + elapsed * self.refill_rate)
            bucket["last_refill"] = now

            if refreshed >= 1:
                bucket["tokens"] = refreshed - 1
                return True

            bucket["tokens"] = refreshed
            return False


def handle_request(limiter, client_id, request_id, results):
    results[request_id] = limiter.allow(client_id)


def main():
    limiter = ApiRateLimiter(capacity=5, refill_rate_per_second=1)
    results = [False] * 8
    threads = [
        threading.Thread(target=handle_request, args=(limiter, "client-42", i, results))
        for i in range(8)
    ]
    for t in threads:
        t.start()
    for t in threads:
        t.join()

    processed = sum(1 for allowed in results if allowed)
    print(f"client-42: {processed} processed, {8 - processed} rejected, too many requests")
    other = limiter.allow("client-99")
    print(f"request 0 for client-99: {'processed' if other else 'rejected, too many requests'}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
#include <memory>
#include <mutex>
#include <chrono>
#include <thread>
#include <vector>
#include <algorithm>
using namespace std;
using namespace std::chrono;

class ApiRateLimiter {
public:
    ApiRateLimiter(double capacity, double refillRatePerSecond)
        : capacity(capacity), refillRatePerSecond(refillRatePerSecond) {}

    bool allow(const string& clientId) {
        Bucket* bucket = getOrCreateBucket(clientId);
        lock_guard<mutex> guard(bucket->lock);
        auto now = steady_clock::now();
        double elapsedSeconds = duration_cast<duration<double>>(now - bucket->lastRefill).count();
        double refreshed = min(capacity, bucket->tokens + elapsedSeconds * refillRatePerSecond);
        bucket->lastRefill = now;

        if (refreshed >= 1) {
            bucket->tokens = refreshed - 1;
            return true;
        }
        bucket->tokens = refreshed;
        return false;
    }

private:
    struct Bucket {
        double tokens;
        steady_clock::time_point lastRefill;
        mutex lock;
    };

    double capacity;
    double refillRatePerSecond;
    unordered_map<string, unique_ptr<Bucket>> buckets;
    mutex registryLock;

    Bucket* getOrCreateBucket(const string& clientId) {
        lock_guard<mutex> guard(registryLock);
        auto it = buckets.find(clientId);
        if (it == buckets.end()) {
            auto bucket = make_unique<Bucket>();
            bucket->tokens = capacity;
            bucket->lastRefill = steady_clock::now();
            Bucket* ptr = bucket.get();
            buckets[clientId] = move(bucket);
            return ptr;
        }
        return it->second.get();
    }
};

int main() {
    ApiRateLimiter limiter(5, 1);
    vector<char> results(8, 0);
    vector<thread> threads;
    for (int i = 0; i < 8; i++) {
        threads.emplace_back([&limiter, &results, i]() {
            results[i] = limiter.allow("client-42") ? 1 : 0;
        });
    }
    for (auto& t : threads) t.join();

    int processed = 0;
    for (char allowed : results) {
        if (allowed) processed++;
    }
    cout << "client-42: " << processed << " processed, " << (8 - processed) << " rejected, too many requests" << endl;
    bool other = limiter.allow("client-99");
    cout << "request 0 for client-99: " << (other ? "processed" : "rejected, too many requests") << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Diagnostics;
using System.Threading;

public class ApiRateLimiter
{
    private class Bucket
    {
        public double Tokens;
        public long LastRefillTicks;
        public readonly object Lock = new object();
    }

    private static readonly Stopwatch clock = Stopwatch.StartNew();
    private readonly double capacity;
    private readonly double refillRatePerSecond;
    private readonly ConcurrentDictionary<string, Bucket> buckets = new ConcurrentDictionary<string, Bucket>();

    public ApiRateLimiter(double capacity, double refillRatePerSecond)
    {
        this.capacity = capacity;
        this.refillRatePerSecond = refillRatePerSecond;
    }

    private Bucket GetOrCreateBucket(string clientId)
    {
        return buckets.GetOrAdd(clientId, key =>
        {
            Bucket b = new Bucket();
            b.Tokens = capacity;
            b.LastRefillTicks = clock.ElapsedTicks;
            return b;
        });
    }

    public bool Allow(string clientId)
    {
        Bucket bucket = GetOrCreateBucket(clientId);
        lock (bucket.Lock)
        {
            long now = clock.ElapsedTicks;
            double elapsedSeconds = (now - bucket.LastRefillTicks) / (double)Stopwatch.Frequency;
            double refreshed = Math.Min(capacity, bucket.Tokens + elapsedSeconds * refillRatePerSecond);
            bucket.LastRefillTicks = now;

            if (refreshed >= 1)
            {
                bucket.Tokens = refreshed - 1;
                return true;
            }
            bucket.Tokens = refreshed;
            return false;
        }
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        ApiRateLimiter limiter = new ApiRateLimiter(5, 1);
        bool[] results = new bool[8];
        List<Thread> threads = new List<Thread>();
        for (int i = 0; i < 8; i++)
        {
            int requestId = i;
            threads.Add(new Thread(() => { results[requestId] = limiter.Allow("client-42"); }));
        }
        foreach (Thread t in threads) t.Start();
        foreach (Thread t in threads) t.Join();

        int processed = 0;
        foreach (bool allowed in results)
        {
            if (allowed) processed++;
        }
        Console.WriteLine("client-42: " + processed + " processed, " + (8 - processed) + " rejected, too many requests");
        bool other = limiter.Allow("client-99");
        Console.WriteLine("request 0 for client-99: " + (other ? "processed" : "rejected, too many requests"));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"sync"
	"time"
)

type Bucket struct {
	tokens     float64
	lastRefill time.Time
	lock       sync.Mutex
}

type ApiRateLimiter struct {
	capacity            float64
	refillRatePerSecond float64
	buckets             map[string]*Bucket
	registryLock        sync.Mutex
}

func NewApiRateLimiter(capacity, refillRatePerSecond float64) *ApiRateLimiter {
	return &ApiRateLimiter{
		capacity:            capacity,
		refillRatePerSecond: refillRatePerSecond,
		buckets:             make(map[string]*Bucket),
	}
}

func (l *ApiRateLimiter) getOrCreateBucket(clientId string) *Bucket {
	l.registryLock.Lock()
	defer l.registryLock.Unlock()
	b, ok := l.buckets[clientId]
	if !ok {
		b = &Bucket{tokens: l.capacity, lastRefill: time.Now()}
		l.buckets[clientId] = b
	}
	return b
}

func (l *ApiRateLimiter) Allow(clientId string) bool {
	bucket := l.getOrCreateBucket(clientId)
	bucket.lock.Lock()
	defer bucket.lock.Unlock()
	now := time.Now()
	elapsedSeconds := now.Sub(bucket.lastRefill).Seconds()
	refreshed := math.Min(l.capacity, bucket.tokens+elapsedSeconds*l.refillRatePerSecond)
	bucket.lastRefill = now

	if refreshed >= 1 {
		bucket.tokens = refreshed - 1
		return true
	}
	bucket.tokens = refreshed
	return false
}

func main() {
	limiter := NewApiRateLimiter(5, 1)
	results := make([]bool, 8)
	var wg sync.WaitGroup
	for i := 0; i < 8; i++ {
		wg.Add(1)
		go func(requestId int) {
			defer wg.Done()
			results[requestId] = limiter.Allow("client-42")
		}(i)
	}
	wg.Wait()

	processed := 0
	for _, allowed := range results {
		if allowed {
			processed++
		}
	}
	fmt.Printf("client-42: %d processed, %d rejected, too many requests\n", processed, 8-processed)
	other := limiter.Allow("client-99")
	result := "rejected, too many requests"
	if other {
		result = "processed"
	}
	fmt.Printf("request 0 for client-99: %s\n", result)
}
```

Each client identifier gets its own bucket, created on first request, and each bucket has its own lock, so client-42 being throttled never blocks or slows down client-99 sharing the same limiter instance.

Running this with a capacity of 5 and 8 concurrent requests for the same client should allow the first 5 through and reject the remaining 3, since no time has passed for any meaningful refill between them.

> **Where the response goes next**
> 
> A rejected request typically gets an HTTP 429 Too Many Requests status, often with a Retry After header computed from how long until the next token is available, so well behaved clients know exactly when to try again.

---

## 9. Picking the Right Algorithm for Your Traffic Pattern

Neither algorithm is universally better, the right choice comes down to how the traffic actually behaves and what sits behind the limiter.

![Decision flow for choosing token bucket, leaky bucket, or a layered combination of both based on the traffic pattern](../images/rate-limiter/1783499801715-666067297.png)

#### When bursts are normal and even desirable

A mobile app that syncs a batch of changes the moment connectivity returns, or a dashboard that fires several requests on page load, produces legitimate bursts. A token bucket sized to cover a normal burst, with a sensible sustained refill rate, serves these clients well without punishing them for reasonable behavior.

#### When the downstream truly cannot absorb a spike

A fixed size worker pool, a legacy system with a hard concurrency ceiling, or a third party API with a strict burst limit of its own, all need traffic arriving at a steady, predictable pace. A leaky bucket in front of that dependency converts any bursty input into the smooth trickle the downstream actually needs.

#### A layered approach

Many real systems use both, a token bucket at the edge, per client, to be generous and fair to normal usage, and a leaky bucket, or an equivalent fixed concurrency queue, in front of the most fragile internal dependency, to guarantee that dependency never sees more than it can handle.

The underlying lesson is the same one that runs through all of concurrent system design, decide what invariant must never be violated, here, never hand out more than the allowed rate, and then choose the simplest data structure and locking strategy that makes violating that invariant impossible, not just unlikely.

Start with the simplest option that fits, a single token bucket per client is usually enough before reaching for anything more elaborate.

Measure actual traffic before tuning refill rates or bucket sizes, guessing at these numbers upfront rarely matches how real clients behave.

Whichever algorithm you pick, always give a rejected caller a clear signal, a retry after hint is far more useful than a bare rejection.
