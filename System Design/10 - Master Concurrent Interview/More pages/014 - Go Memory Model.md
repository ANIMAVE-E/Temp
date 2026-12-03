# Go Memory Model

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/go-go-memory-model

*Picture a Go program where a main goroutine spawns a worker to fill in a shared slice and then reads that slice back a moment later expecting the worker's results to already be there. Sometimes it works. Sometimes the slice looks completely empty even though the worker goroutine clearly finished running before the read happened according to a simple wall clock. The Go memory model exists precisely to explain why timing alone is never a sufficient guarantee for visibility between goroutines and precisely which specific operations actually create that guarantee. This topic walks through every one of them with the same rigor applied to the Java C plus plus and C sharp memory models earlier in this course.*

---

## 1. What The Go Memory Model Is

The Go memory model specifies the conditions under which a read of a variable in one goroutine can be guaranteed to observe a write to that same variable performed by a different goroutine.

Just like every other memory model covered in this course this document exists precisely because the compiler and the processor are both free to reorder operations as long as no single goroutine notices the difference running alone.

> 💡 **Definition**
> 
> The Go memory model defines exactly which happens before relationships guarantee that a write made in one goroutine is visible to a read performed in a different goroutine.

---

## 2. Timing Alone Guarantees Nothing

Two goroutines touching the same variable with no explicit synchronization between them have no guaranteed ordering at all no matter how confident a wall clock timeline might make that ordering look.

![Two goroutines touching the same variable with no synchronization between them where the model provides no guarantee that a write performed by one is ever observed by the other](../images/go-go-memory-model/1788707823234-2969665.png)

---

## 3. A Concrete Unsynchronized Example

**go**

```go
var result []int

go func() {
    result = computeResults() // no synchronization guarding this write
}()

time.Sleep(time.Second) // waiting does not create a happens before relationship
fmt.Println(result) // technically not guaranteed to see the write above
```

*Sleeping before reading does not create any formal happens before relationship even though it usually works in casual testing*

---

## 4. Happens Before As The Core Idea

Exactly like the Java C plus plus and C sharp memory models covered earlier in this course Go expresses every one of its visibility guarantees through a single happens before relationship between two specific events.

---

## 5. Channels Establish Happens Before

A send on a channel happens before the corresponding receive on that same channel completes which guarantees every ordinary write made before the send is fully visible to the goroutine that receives it.

![A goroutine sending on a channel and that send completing before the corresponding receive completes in another goroutine which guarantees every write made before the send is visible after the receive](../images/go-go-memory-model/1788707824166-999760552.png)

**go**

```go
var data int
ch := make(chan bool)

go func() {
    data = 42
    ch <- true // the send happens before the receive below completes
}()

<-ch
fmt.Println(data) // guaranteed to print 42
```

*A channel send and receive establishing a formal happens before relationship that guarantees the receiver sees the fully written data*

---

## 6. The Go Statement Itself Establishes Happens Before

Everything that happens in the goroutine that executes a go statement before that statement runs is guaranteed visible to the newly launched goroutine from the very first instruction it executes.

![Everything that happened in the calling goroutine before a go statement being guaranteed visible inside the newly launched goroutine starting from its very first instruction](../images/go-go-memory-model/1788707824816-670350353.png)

**go**

```go
config := loadConfig()
go func() {
    use(config) // guaranteed to see the fully loaded config
}()
```

*The go statement itself guaranteeing the new goroutine sees every write made before it was launched*

---

## 7. WaitGroup Establishes Happens Before

A call to Done that brings a WaitGroup's counter to zero happens before the corresponding Wait call returns in whichever goroutine is waiting on it. This guarantees every write made before Done is visible after Wait returns.

![A goroutine calling Done which brings the shared counter to zero and happens before the corresponding Wait call returns in the waiting goroutine, guaranteeing full visibility of everything written before Done](../images/go-go-memory-model/1788707825484-71286353.png)

---

## 8. Mutex Establishes Happens Before

Unlocking a sync dot Mutex happens before a subsequent Lock call on that exact same mutex succeeds. This mirrors the exact same lock release and acquire guarantee covered for Java C plus plus and C sharp locks earlier in this course.

![A goroutine unlocking a mutex which happens before another goroutine successfully locks that same mutex, guaranteeing every write made before the unlock is visible after the lock succeeds](../images/go-go-memory-model/1788707826067-243091885.png)

**go**

```go
var mu sync.Mutex
var balance int

mu.Lock()
balance = 100
mu.Unlock()

// later, in another goroutine
mu.Lock()
fmt.Println(balance) // guaranteed to see 100
mu.Unlock()
```

*A mutex unlock and a later lock on the same mutex establishing the exact same happens before guarantee as a channel send and receive*

---

## 9. Sync Dot Once Establishes Happens Before

The single execution of the function passed to sync dot Once happens before any call to Do returns to any goroutine which guarantees every goroutine sees the fully completed result of that one time initialization regardless of which one triggered it.

---

## 10. Atomic Operations Establish Happens Before

Operations from the sync slash atomic package carry the exact same kind of ordering guarantee as the atomic classes covered in the Java C plus plus and C sharp sections of this course and provide both atomicity and a proper memory barrier together.

**go**

```go
var counter int64
atomic.AddInt64(&counter, 1)
value := atomic.LoadInt64(&counter)
```

*An atomic increment and load providing both atomicity and the necessary memory barrier without needing a separate mutex*

---

## 11. Share Memory By Communicating

Go's own documentation famously summarizes its preferred concurrency philosophy as do not communicate by sharing memory and instead share memory by communicating. In practice this means a channel handoff is generally preferred over direct shared variable access guarded by a lock.

![Multiple goroutines directly touching the same shared variable compared with a single goroutine owning the data while others only access it through channel messages](../images/go-go-memory-model/1788707826666-811843382.png)

---

## 12. Why This Philosophy Reduces Bugs

When exactly one goroutine owns a piece of data at any given moment and every other goroutine only ever interacts with it through a channel message an entire category of the classic race conditions covered earlier in this course becomes structurally much harder to introduce by accident.

---

## 13. This Does Not Mean Locks Are Forbidden

Go's standard library provides sync dot Mutex and the entire sync package precisely because channels are not always the most natural or most efficient tool for every single situation and idiomatic Go code chooses between both approaches based on the actual shape of the problem at hand.

> **Interview Tip**
> 
> If asked whether Go forbids using locks the correct answer explains that channels are the preferred idiom for many cases while locks remain a fully supported and sometimes more appropriate tool.

---

## 14. The Race Detector Enforces This In Practice

The dash race flag covered in the previous topic instruments every memory access at compile time and flags any pair of accesses that the memory model does not guarantee are properly ordered. This turns this entire topic's abstract rules into something a test suite can actually catch automatically.

---

## 15. Reading And Writing Without Synchronization Is Still A Data Race

Even setting aside visibility entirely two goroutines touching the same variable concurrently with at least one write and no synchronization is formally a data race that Go's specification leaves undefined. This mirrors the exact same classification covered for C plus plus earlier in this course.

**go**

```go
counter := 0
go func() { counter++ }()
go func() { counter++ }()
// a genuine data race with no synchronization guarding either increment
```

*Two goroutines racing on the same counter with no channel mutex or atomic operation involved at all*

---

## 16. Closed Channels And Happens Before

Closing a channel happens before a receive on that channel that returns because the channel was closed. This is exactly why a closed channel is such a common idiomatic way to broadcast a single shutdown signal to many waiting goroutines at once.

**go**

```go
done := make(chan struct{})

// several goroutines each waiting
go func() {
    <-done // unblocks once done is closed
    cleanup()
}()

close(done) // broadcasts to every goroutine waiting on done
```

*Closing a channel as a broadcast signal that every goroutine waiting to receive from it observes at once*

---

## 17. Buffered Channels Still Provide The Same Guarantee

The happens before relationship between a send and its corresponding receive holds regardless of whether the channel is buffered or unbuffered. Buffering only changes whether a send blocks and never weakens the underlying visibility guarantee itself.

---

## 18. The Kth Receive Happens Before Rule

For a channel with a buffer of size k the memory model additionally guarantees that the kth receive on that channel happens before the k plus first send completes. This matters specifically for code that relies on a bounded buffer to throttle a producer.

---

## 19. RWMutex And Happens Before

A sync dot RWMutex extends the same mutex happens before guarantee separately for its read lock and write lock. This lets many readers proceed concurrently while still guaranteeing a writer's changes are fully visible once any subsequent reader acquires the read lock.

**go**

```go
var mu sync.RWMutex
var config Config

mu.RLock()
use(config)
mu.RUnlock()

mu.Lock()
config = reload()
mu.Unlock()
```

*A read write mutex letting many readers proceed concurrently while still guaranteeing full visibility once a writer's update completes*

---

## 20. Why The Memory Model Document Exists Formally

Go's specification documents this memory model formally precisely so compiler authors and Go programmers alike share one single agreed upon contract. This exactly mirrors why the Java Language Specification and the C plus plus standard each formalize their own equivalent documents.

---

## 21. Comparing Go's Memory Model To Java And C Plus Plus

| Aspect | Java | C++ | Go |
|---|---|---|---|
| Unsynchronized Race | Wrong but defined result | Undefined behavior entirely | No visibility guarantee at all |
| Primary Happens Before Source | Synchronized blocks and volatile | std::atomic with explicit memory order | Channels mutexes and sync package primitives |
| Cultural Default | Shared memory with explicit locking | Shared memory with explicit atomics | Prefers message passing through channels |

---

## 22. Real World Example A Worker Pool Result Collection

Several worker goroutines sending their individual results into a shared channel that a single collector goroutine reads from relies entirely on the channel send and receive happens before guarantee covered earlier in this topic to be correct.

---

## 23. Real World Example A Configuration Reload

A service that reloads its configuration in a background goroutine and swaps it into a variable protected by a mutex depends on the mutex unlock and lock happens before guarantee to ensure every request handling goroutine sees the fully loaded configuration.

---

## 24. Real World Example A Graceful Shutdown Signal

A server that needs to notify every active connection handling goroutine to stop accepting new work is a textbook closed channel use case since closing one channel broadcasts to every goroutine waiting on it simultaneously.

---

## 25. Real World Example A Read Heavy Cache

An in memory cache read constantly by many request handling goroutines but only occasionally invalidated by a background refresh goroutine is a natural RWMutex use case since it lets every read proceed concurrently.

---

## 26. Common Mistakes Engineers Make

- Assuming a sleep or a busy loop creates a happens before relationship the way an actual synchronization primitive does
- Sharing a variable directly across goroutines without a channel mutex or atomic operation establishing proper ordering
- Forgetting that the race detector only catches races that actually occur during the specific run it observes
- Treating channels and locks as mutually exclusive rather than as two tools suited to different situations
- Forgetting that buffering a channel changes blocking behavior but never weakens its happens before guarantee
- Reaching for a plain Mutex when an RWMutex would let many concurrent readers proceed without contention

---

## 27. A Short Checklist Before Shipping Concurrent Go Code

1. Confirm every shared variable is protected by a channel a mutex or an atomic operation rather than left bare
2. Confirm any shutdown signal broadcast to many goroutines uses a closed channel rather than a shared flag
3. Run the race detector at least occasionally in continuous integration rather than only relying on manual review
4. Consider RWMutex whenever a workload is dominated by reads with only occasional writes

---

## 28. Why Interviewers Test This

This topic checks whether a candidate understands Go's specific happens before rules rather than only reciting the phrase share memory by communicating without being able to explain the mechanism underneath it.

A strong candidate can name at least three distinct operations that establish happens before in Go and explain why an unsynchronized read or write provides no guarantee at all.

---

## 29. How To Explain This Cleanly In An Interview

1. Define the Go memory model as the rules for when a write in one goroutine is guaranteed visible to a read in another
2. Name channel send and receive as the most idiomatic source of a happens before relationship in Go
3. Mention mutex unlock and lock and sync dot Once as additional sources of the same guarantee
4. Explain share memory by communicating as Go's preferred philosophy rather than its only supported approach

---

## 30. Common Misconceptions

- A sleep call or a busy wait loop does not create any formal happens before relationship between goroutines
- Go does not forbid using mutexes and fully supports them alongside its preferred channel based idiom
- The race detector only flags races that actually occurred during a given run rather than every possible race
- Atomic operations in Go provide both atomicity and a proper memory barrier together exactly like in other languages

---

## 31. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does timing alone never guarantee visibility between two goroutines
2. Which specific operation on a channel establishes a happens before relationship
3. Why does share memory by communicating not mean that locks are forbidden in Go
4. Name three distinct operations in Go that establish a happens before relationship

> 💡 **Self Check**
> 
> If you can name at least three sources of happens before in Go without looking them up you have genuinely internalized this topic.

---

## 32. Key Terminology Recap

- The Go memory model defines the happens before relationships that guarantee cross goroutine visibility
- Channel send and receive establish the most idiomatic happens before relationship in Go
- Mutex unlock and lock and sync dot Once establish the exact same kind of guarantee
- Atomic operations provide both atomicity and a proper memory barrier together

---

## 33. Key Takeaway

1. Timing alone never guarantees visibility between goroutines without an explicit happens before relationship
2. Channels mutexes sync dot Once and atomic operations are the standard sources of that guarantee in Go
3. Share memory by communicating is Go's preferred philosophy but locks remain a fully valid supporting tool
4. The next topic explains exactly how the Go scheduler multiplexes goroutines onto real operating system threads
