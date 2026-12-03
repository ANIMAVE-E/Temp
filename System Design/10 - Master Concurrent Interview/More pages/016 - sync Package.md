# sync Package

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/go-sync-package

*Picture a Go engineer who has fully internalized channels and the share memory by communicating philosophy covered in the memory model topic earlier in this section and then runs straight into a shared counter incremented from a dozen goroutines where wiring up a channel purely to serialize a single integer increment feels like using a sledgehammer to crack a nut. The sync package exists precisely for exactly this kind of situation. It gives Go a full traditional toolkit of mutexes wait groups and other primitives that sit comfortably alongside channels for the cases where direct shared memory protected by a lock is genuinely the simpler and more natural fit.*

---

## 1. Sync Dot Mutex

Sync dot Mutex provides the exact same mutual exclusion guarantee covered throughout this course in every other language. Calling Lock blocks until the mutex is available and Unlock releases it for the next waiting goroutine.

![One goroutine locking a mutex to enter a critical section while another goroutine waits for that same mutex before it can enter](../images/go-sync-package/1788716939410-680160220.png)

**go**

```go
var mu sync.Mutex
var balance int

func deposit(amount int) {
    mu.Lock()
    defer mu.Unlock()
    balance += amount
}
```

*A mutex protecting a compound read and write operation on a shared balance variable*

---

## 2. Why Defer Unlock Is The Idiomatic Pattern

Pairing Lock with a deferred Unlock guarantees the mutex releases no matter how the function actually exits including through an early return or a panic. This mirrors the exact same guaranteed release guarantee RAII provides in the C plus plus section of this course.

---

## 3. Sync Dot RWMutex

Sync dot RWMutex separately tracks read locks and write locks which lets many goroutines hold a read lock simultaneously while still guaranteeing exactly one goroutine can hold the write lock at any given moment.

![Two readers both holding a read lock on a read write mutex simultaneously while a writer must wait for every reader to release before it can obtain the exclusive write lock](../images/go-sync-package/1788716940376-580727639.png)

**go**

```go
var mu sync.RWMutex
var cache map[string]string

func read(key string) string {
    mu.RLock()
    defer mu.RUnlock()
    return cache[key]
}

func write(key, value string) {
    mu.Lock()
    defer mu.Unlock()
    cache[key] = value
}
```

*Multiple readers proceeding concurrently through RLock while a writer still gets fully exclusive access through Lock*

---

## 4. Sync Dot WaitGroup In Depth

WaitGroup coordinates waiting for a group of goroutines to finish through three methods. Add increments an internal counter. Done decrements it. Wait blocks until that counter reaches exactly zero.

![Add incrementing a shared counter before each goroutine launches, each goroutine calling Done when it finishes, and Wait returning once that counter reaches zero](../images/go-sync-package/1788716941176-272334992.png)

**go**

```go
var wg sync.WaitGroup
for i := 0; i < 5; i++ {
    wg.Add(1)
    go func(id int) {
        defer wg.Done()
        process(id)
    }(i)
}
wg.Wait()
```

*Launching five goroutines and waiting for every one of them to finish before continuing*

---

## 5. Calling Add Before Launching Not After

Add must be called before the goroutine it accounts for is actually launched. Calling it from inside the goroutine itself creates a race where Wait might return before that Add call has even happened yet.

> **Practical Note**
> 
> This exact ordering mistake is one of the single most common WaitGroup bugs and the race detector covered in the creating goroutines topic catches it reliably.

---

## 6. Sync Dot Once In Depth

Sync dot Once guarantees the function passed to its Do method runs exactly one single time across every goroutine that ever calls Do on that same Once value regardless of how many goroutines call it or in what order.

![One goroutine calling Do and actually running the function while a second goroutine calling Do on the same Once value simply waits and then returns without running the function a second time](../images/go-sync-package/1788716941862-53078039.png)

**go**

```go
var once sync.Once
var config *Config

func loadConfig() *Config {
    once.Do(func() {
        config = readConfigFromDisk()
    })
    return config
}
```

*Guaranteeing the configuration file is read from disk exactly once no matter how many goroutines call loadConfig concurrently*

---

## 7. Sync Dot Map For Concurrent Access

Sync dot Map provides a map implementation safe for concurrent use without an external mutex. It is internally optimized specifically for workloads where keys are mostly written once and read many times or where different goroutines mostly touch disjoint sets of keys.

![Many goroutines accessing a sync dot Map which is internally optimized specifically for read heavy or mostly disjoint key access patterns rather than being a universal replacement for every map use case](../images/go-sync-package/1788716942576-498967197.png)

**go**

```go
var cache sync.Map
cache.Store("key", "value")
value, ok := cache.Load("key")
```

*Storing and loading a value safely from a sync dot Map without needing any external mutex at all*

---

## 8. When A Plain Map With A Mutex Is Still Better

For workloads with frequent updates to the same small set of keys an ordinary map protected by a plain sync dot Mutex or RWMutex often performs better than sync dot Map since its internal optimizations specifically target the read heavy pattern described above.

---

## 9. Sync Dot Pool For Reusable Objects

Sync dot Pool holds a cache of temporarily unused objects that can be reused instead of freshly allocated. This reduces garbage collector pressure in code that repeatedly allocates and discards the same kind of short lived object.

![A goroutine calling Get on a sync dot Pool which either hands back a reused existing object or allocates a brand new one whenever the pool happens to be empty](../images/go-sync-package/1788716943244-473157649.png)

**go**

```go
var bufferPool = sync.Pool{
    New: func() any { return new(bytes.Buffer) },
}

buf := bufferPool.Get().(*bytes.Buffer)
buf.Reset()
defer bufferPool.Put(buf)
```

*Reusing a byte buffer across many calls instead of allocating a brand new one every single time*

---

## 10. Sync Pool Objects Can Be Garbage Collected

Objects sitting in a sync dot Pool are not guaranteed to survive garbage collection which means a pool should only ever be used as a performance optimization for reusable scratch objects and never as a way to store anything that genuinely must persist.

---

## 11. Sync Dot Cond For Condition Variables

Sync dot Cond provides a condition variable tied to a lock and lets a goroutine wait efficiently until another goroutine signals that some awaited condition finally holds. This mirrors the condition variable patterns covered for other languages throughout this course.

**go**

```go
var mu sync.Mutex
cond := sync.NewCond(&mu)
ready := false

// waiting goroutine
mu.Lock()
for !ready {
    cond.Wait()
}
mu.Unlock()

// signaling goroutine
mu.Lock()
ready = true
mu.Unlock()
cond.Signal()
```

*A condition variable letting a goroutine wait efficiently rather than busy polling a shared flag in a loop*

---

## 12. Why Channels Usually Replace Sync Dot Cond In Go

Idiomatic Go code reaches for sync dot Cond far less often than other languages reach for their own condition variables since a simple channel typically expresses the exact same wait and signal relationship more naturally in this specific language.

---

## 13. Embedding A Mutex Inside A Struct

A common Go pattern embeds a sync dot Mutex directly as a field inside a struct that needs internal protection which keeps the lock tightly scoped to that specific piece of state rather than declared as a loose separate package level variable.

**go**

```go
type SafeCounter struct {
    mu    sync.Mutex
    value int
}

func (c *SafeCounter) Increment() {
    c.mu.Lock()
    defer c.mu.Unlock()
    c.value++
}
```

*A mutex embedded directly inside the struct it protects rather than declared as a separate loose package level variable*

---

## 14. Copying A Struct Containing A Mutex

A sync dot Mutex must never be copied after first use since copying duplicates its internal state. This is exactly why Go vet flags a struct containing a mutex being passed or assigned by value instead of by pointer.

> **Practical Note**
> 
> Running go vet regularly catches this exact mistake automatically before it ever reaches production.

---

## 15. WaitGroup Reuse

A WaitGroup can be reused for a second round of goroutines once its counter has genuinely returned to zero from a previous round. Care is still needed to ensure every goroutine from the first round has actually finished before starting a second round with the same WaitGroup.

---

## 16. TryLock On A Mutex

Newer Go versions added TryLock to both Mutex and RWMutex. It attempts to acquire the lock immediately and reports whether it actually succeeded rather than blocking indefinitely.

**go**

```go
if mu.TryLock() {
    defer mu.Unlock()
    doWork()
} else {
    handleLockUnavailable()
}
```

*Attempting to acquire the lock without blocking and falling back to an alternative path if it is not immediately available*

---

## 17. Comparing Sync Dot Once To Lazy Initialization Elsewhere

Sync dot Once solves precisely the same lazy singleton initialization problem covered through double checked locking in the Java C plus plus and C sharp memory model topics of this course but does so far more simply since Go's standard library builds the correct behavior in directly.

---

## 18. Sync Slash Atomic Alongside Sync

The sync slash atomic package covered in the memory model topic of this section complements the sync package directly for the simplest case of a single numeric value that needs both atomicity and a proper memory barrier without a full mutex.

**go**

```go
var counter int64
atomic.AddInt64(&counter, 1)
```

*An atomic increment that avoids the overhead of a full mutex for this simple single variable case*

---

## 19. Choosing Between Channels And The Sync Package

| Aspect | Channels | Sync Package |
|---|---|---|
| Best Fit | Passing ownership of data between goroutines | Protecting shared state accessed directly by many goroutines |
| Idiomatic Feel | Share memory by communicating | Traditional shared memory with explicit locking |
| Typical Example | A pipeline stage or a done signal | A shared counter or a protected map |

Idiomatic Go code freely mixes both approaches and reaches for whichever one expresses a given piece of coordination more naturally rather than treating either one as universally correct.

---

## 20. Real World Example A Thread Safe Configuration Cache

A configuration object read constantly by many request handling goroutines but only occasionally reloaded by a background goroutine is a natural RWMutex use case exactly like the pattern shown earlier in this topic.

---

## 21. Real World Example A Connection Pool

A pool of reusable network connections is a natural sync dot Pool use case since it avoids the cost of establishing a brand new connection for every single request that needs one.

---

## 22. Real World Example A Producer Waiting On A Buffer

A consumer goroutine that must wait until a shared buffer has at least one item is a classic sync dot Cond use case though many idiomatic Go codebases would reach for a channel instead for this exact same scenario.

---

## 23. Real World Example One Time Resource Setup

A service that needs to establish a single shared database connection pool exactly once regardless of how many goroutines request it concurrently is exactly the kind of situation sync dot Once was built to solve.

---

## 24. Common Mistakes Engineers Make

- Calling WaitGroup Add from inside the goroutine it accounts for instead of before launching that goroutine
- Forgetting the deferred Unlock and leaking a mutex if the protected code panics or returns early
- Reaching for sync dot Map by default when a plain map with a mutex would actually perform better
- Storing something in sync dot Pool that must genuinely persist rather than a purely reusable scratch object
- Copying a struct containing a mutex by value instead of passing it by pointer
- Reaching for sync dot Cond out of habit when a simple channel would express the same wait and signal relationship more naturally

---

## 25. A Short Checklist Before Shipping Sync Package Code

1. Confirm every Lock is paired with a deferred Unlock so the mutex releases through any exit path
2. Confirm WaitGroup Add always happens before the goroutine it accounts for is actually launched
3. Run go vet to catch any struct containing a mutex being copied by value
4. Confirm sync dot Map or sync dot Pool are chosen deliberately rather than reached for automatically

---

## 26. Why Interviewers Test This

This topic checks whether a candidate can choose correctly between channels and the sync package rather than treating one as always superior to the other regardless of the actual problem.

A strong candidate can explain precisely when sync dot Map genuinely outperforms a plain map with a mutex and when it does not.

---

## 27. How To Explain This Cleanly In An Interview

1. Name Mutex RWMutex WaitGroup and Once as the core everyday primitives in the sync package
2. Explain that WaitGroup Add must happen before launching the goroutine it accounts for
3. Explain that sync dot Map is optimized for read heavy or disjoint key access rather than being a universal replacement
4. Recommend channels for passing ownership of data and sync primitives for protecting shared state directly

---

## 28. Common Misconceptions

- Sync dot Map is not automatically faster than a plain map with a mutex for every workload shape
- Sync dot Pool does not guarantee an object survives until reused and may be garbage collected in the meantime
- WaitGroup Add called from inside the goroutine it accounts for can race with Wait returning too early
- Channels and the sync package are not mutually exclusive and idiomatic Go code regularly uses both together

---

## 29. Quick Practice Questions

Try answering each of these before moving on to the next section of this course.

1. Why must WaitGroup Add be called before launching the goroutine it accounts for
2. When does sync dot Map actually outperform a plain map protected by a mutex
3. Why should sync dot Pool never be used to store something that must genuinely persist
4. When would you reach for a channel instead of a mutex for a given coordination problem

> 💡 **Self Check**
> 
> If you can correctly route a described coordination problem to either a channel or a specific sync package primitive without hesitation you have genuinely internalized this topic.

---

## 30. Key Terminology Recap

- Sync dot Mutex and RWMutex provide traditional mutual exclusion with RWMutex allowing concurrent readers
- WaitGroup coordinates waiting for a group of goroutines to finish through Add Done and Wait
- Sync dot Once guarantees a function runs exactly one time across however many goroutines call it
- Sync dot Map and sync dot Pool provide specialized concurrent safe map access and object reuse

---

## 31. Key Takeaway

1. The sync package gives Go a traditional shared memory toolkit alongside its channel based idiom
2. Mutex RWMutex WaitGroup and Once cover the vast majority of everyday coordination needs in Go
3. Sync dot Map and sync dot Pool solve specific specialized problems rather than replacing their simpler alternatives universally
4. Choosing between channels and the sync package comes down to which one expresses a given problem more naturally
