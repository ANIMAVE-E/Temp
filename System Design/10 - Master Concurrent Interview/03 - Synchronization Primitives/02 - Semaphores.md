# Semaphores

*Master Concurrent Interview › Synchronization Primitives*

Source: https://algorithmxlr8.io/concurrency/semaphores

*Picture a parking lot with exactly five available spaces and a barrier arm at the entrance. As long as spaces remain the barrier lets a car straight in. The moment all five spaces fill up the barrier stays down and the next car waits outside until someone leaves and frees up a space. Nobody needs to count spaces manually since the barrier system already tracks exactly how many are free. A semaphore does exactly this inside a running program letting up to a fixed number of threads through at once rather than the strict single occupant rule a mutex enforces. This topic covers precisely how that counting mechanism works and where it fits alongside the mutex covered in the previous topic.*

---

## 1. What A Semaphore Is

A semaphore maintains an internal count and offers two operations. Acquire decrements that count and blocks if it would drop below zero. Release increments the count and wakes up a waiting thread if any are currently blocked.

![A parking lot with five spaces letting cars in freely while spaces remain but making the next car wait outside once every space fills up](../images/semaphores/1788717848246-831723136.png)

> 💡 **Definition**
> 
> A semaphore is a counting synchronization primitive that lets up to a fixed number of threads proceed at once and blocks any additional thread until a permit is released back.

---

## 2. Counting Semaphores

A counting semaphore initialized with a value of N allows up to N threads to hold a permit simultaneously. The N plus first thread attempting to acquire one blocks until an existing holder calls release.

![A semaphore starting with a count of N letting a thread proceed immediately whenever the count is above zero and making it wait once the count reaches zero until a release brings it back up](../images/semaphores/1788717849335-529821794.png)

**java**

```java
Semaphore semaphore = new Semaphore(5);
semaphore.acquire();
try {
    accessLimitedResource();
} finally {
    semaphore.release();
}
```

*A counting semaphore limiting access to a resource to at most five concurrent threads at once*

---

## 3. Binary Semaphores

A semaphore initialized with a count of exactly one behaves very similarly to a mutex since only a single thread can hold its one permit at a time. A real mutex still typically differs in a few important details covered shortly.

![A binary semaphore with a count of exactly one behaving similarly to a simple mutual exclusion lock since only a single permit exists to be held at any given time](../images/semaphores/1788717850087-782901836.png)

---

## 4. Semaphore Versus Mutex The Key Difference

A mutex has the notion of ownership where only the thread that locked it is allowed to unlock it. A semaphore has no such ownership concept at all and any thread may call release on it regardless of which thread called acquire.

![A mutex requiring the exact same thread that locked it to be the one that unlocks it compared with a semaphore where any thread at all is free to release a permit regardless of which thread originally acquired it](../images/semaphores/1788717851973-210283269.png)

> **Interview Tip**
> 
> If asked the core difference between a binary semaphore and a mutex the ownership rule is the single most precise and commonly expected answer.

---

## 5. Why The Lack Of Ownership Matters

This missing ownership rule is exactly what makes a semaphore usable for signaling between two completely different threads. A mutex cannot do this cleanly at all since a mutex fundamentally expects the same thread to both lock and unlock it.

---

## 6. Semaphores As A Signaling Mechanism

A semaphore initialized at zero can be used purely to signal an event from one thread to another. A worker thread calls acquire and blocks immediately since the count starts at zero while a completely different signaling thread later calls release to wake it.

![A worker thread blocking on acquire against a semaphore that starts at zero and a completely different signaling thread later calling release which wakes the worker thread up and lets it proceed](../images/semaphores/1788717851352-307504427.png)

**java**

```java
Semaphore signal = new Semaphore(0);

// worker thread
signal.acquire(); // blocks until signaled
proceedWithWork();

// signaling thread
signal.release(); // wakes the worker thread
```

*A semaphore starting at zero used purely as a cross thread signal rather than for mutual exclusion at all*

---

## 7. The Classic Producer Consumer Use Of Two Semaphores

A bounded buffer implementation classically pairs two semaphores. One named empty starts at the buffer's full capacity and tracks free slots. One named full starts at zero and tracks filled slots.

![An empty semaphore tracking free slots that a producer acquires before adding an item and a full semaphore tracking filled slots that a consumer acquires before removing an item](../images/semaphores/1788717850689-566980227.png)

**java**

```java
Semaphore empty = new Semaphore(capacity);
Semaphore full = new Semaphore(0);

// producer
empty.acquire();
buffer.add(item);
full.release();

// consumer
full.acquire();
Item item = buffer.remove();
empty.release();
```

*The classic two semaphore pattern coordinating a producer and a consumer around a bounded buffer's available and filled slots*

---

## 8. Why This Pattern Prevents Both Overfilling And Underflowing

The producer can never add past capacity since empty would already be at zero and block it. The consumer can never remove from an empty buffer since full would already be at zero and block it too and neither side needs a separate mutex for this specific coordination.

---

## 9. Combining A Semaphore With A Mutex

The two semaphore pattern above coordinates counts correctly but a real bounded buffer implementation also needs a plain mutex protecting the buffer's internal data structure itself whenever more than one producer or more than one consumer might run concurrently.

**java**

```java
Semaphore empty = new Semaphore(capacity);
Semaphore full = new Semaphore(0);
Mutex mutex = new Mutex();

empty.acquire();
mutex.lock();
buffer.add(item);
mutex.unlock();
full.release();
```

*Adding a mutex alongside the counting semaphores to protect the buffer's own internal state from multiple concurrent producers*

---

## 10. Fairness And Semaphore Implementations

Just like the ReentrantLock covered in the Java section of this course many semaphore implementations offer an optional fair mode that grants permits strictly in arrival order rather than allowing a newly arriving thread to grab a freed permit ahead of threads already waiting.

---

## 11. Semaphores Across The Languages Covered In This Course

| Language | Semaphore Tool | Notable Detail |
|---|---|---|
| Java | java.util.concurrent.Semaphore | Supports an optional fair constructor argument |
| C# | SemaphoreSlim | Provides an async friendly WaitAsync method |
| C++ | std::counting_semaphore | Added directly to the standard library in C plus plus twenty |
| Python | threading.Semaphore | Also offers a BoundedSemaphore variant that catches extra releases |

---

## 12. Semaphores And The Dining Philosophers

The classic dining philosophers problem covered in full detail in the interview problems section of this course is frequently solved by introducing a semaphore that limits how many philosophers may attempt to pick up forks at once. This alone is enough to prevent the deadlock at the heart of that problem.

---

## 13. Semaphores For Barrier Style Coordination

A semaphore can implement a simple one time barrier where every participant releases a shared semaphore upon arrival and a coordinator acquires it exactly that many times before releasing everyone. The dedicated Barrier and CountDownLatch primitives covered in the next topic of this section handle this specific pattern more cleanly.

---

## 14. Weighted Semaphores

Some semaphore implementations allow acquiring or releasing more than one permit at once in a single call. This is useful whenever a single logical unit of work genuinely consumes more than one unit of the limited resource the semaphore is guarding.

**java**

```java
Semaphore semaphore = new Semaphore(10);
semaphore.acquire(3); // consumes three permits at once for a heavier task
doHeavyWork();
semaphore.release(3);
```

*Acquiring and releasing three permits at once for a task that genuinely consumes three units of the limited resource*

---

## 15. Timed Acquire Attempts

Just like the timed locking capability covered for ReentrantLock in the Java section of this course most semaphore implementations also support a timed acquire that gives up after a bounded duration rather than waiting indefinitely for a permit.

**java**

```java
if (semaphore.tryAcquire(2, TimeUnit.SECONDS)) {
    try {
        doWork();
    } finally {
        semaphore.release();
    }
} else {
    handlePermitUnavailable();
}
```

*Giving up after two seconds instead of waiting indefinitely for a permit to become available*

---

## 16. Semaphores In Operating System Kernels

Semaphores originated as an operating system level primitive proposed by Edsger Dijkstra decades before they became a common everyday application level tool. Modern kernels still use them internally for coordinating access to limited system resources.

---

## 17. The Original P And V Notation

Dijkstra's original notation named acquire P for the Dutch word for try and named release V for the Dutch word for increment. This historical P and V naming still occasionally appears in academic material and older textbooks covering this exact topic.

---

## 18. Semaphores Versus Condition Variables

A semaphore remembers how many signals have been sent even if nobody was waiting yet since a release simply increments the count regardless. A condition variable covered in the very next topic of this section does not remember a signal sent before anyone was actually waiting on it.

> **Interview Tip**
> 
> This exact remembered signal versus lost signal distinction is one of the sharpest ways to distinguish a semaphore from a condition variable in an interview setting.

---

## 19. Deadlock Risk With Multiple Semaphores

Acquiring more than one semaphore at once carries the exact same ordering related deadlock risk covered for multiple mutexes in the previous topic. The same fix of establishing one consistent acquisition order across every thread applies equally here.

---

## 20. Bounded Semaphores Catching Programming Errors

A bounded semaphore raises an error if release is called more times than acquire ever was. This catches an accidental extra release that would otherwise silently let more threads through than the semaphore was ever meant to allow.

---

## 21. Real World Example A Database Connection Pool

A connection pool limiting concurrent database access to exactly the number of available connections is a textbook counting semaphore application where each connection borrow calls acquire and each return calls release.

---

## 22. Real World Example Rate Limiting Outbound API Calls

A client that must never send more than a fixed number of concurrent requests to a partner API wraps every outbound call between an acquire and a release on a semaphore sized to that exact limit.

---

## 23. Real World Example Bounding A Thread Pool's Task Queue

A semaphore sized to a thread pool's maximum queue length can reject new work gracefully once the pool is genuinely saturated rather than letting an unbounded queue grow without limit under sustained heavy load.

---

## 24. Common Mistakes Engineers Make

- Confusing a binary semaphore with a mutex and assuming the same thread must release what it acquired
- Forgetting to release a permit inside a finally block and leaking it if the protected code throws
- Sizing a semaphore based on a rough guess rather than the actual number of available underlying resources
- Calling release more times than acquire without using a bounded semaphore to catch the resulting error
- Acquiring multiple semaphores in inconsistent order across different threads and risking a deadlock
- Assuming a semaphore behaves like a condition variable and forgets a signal sent before anyone was waiting

---

## 25. A Short Checklist Before Shipping Semaphore Based Code

1. Confirm every acquire is paired with a release inside a finally block so permits never leak
2. Confirm the semaphore's initial count matches the actual number of available underlying resources
3. Confirm multiple semaphores acquired together always follow one consistent acquisition order
4. Consider a bounded semaphore whenever catching an accidental extra release would genuinely help

---

## 26. Why Interviewers Test This

This topic checks whether a candidate understands the precise ownership difference between a semaphore and a mutex rather than treating the two as interchangeable synonyms.

A strong candidate can design the classic two semaphore producer consumer solution from memory and explain exactly why each semaphore alone is not sufficient without the other.

---

## 27. How To Explain This Cleanly In An Interview

1. Define a semaphore as a counting primitive that lets up to a fixed number of threads proceed at once
2. Explain that a semaphore has no ownership concept unlike a mutex which requires the same thread to release it
3. Describe the classic two semaphore pattern for coordinating a bounded producer consumer buffer
4. Mention a semaphore initialized at zero as a way to signal an event across two different threads

---

## 28. Common Misconceptions

- A binary semaphore is not identical to a mutex since it lacks any notion of thread ownership
- A single semaphore alone does not protect a bounded buffer's internal data without an accompanying mutex
- Releasing a semaphore permit does not require being the same thread that originally acquired it
- A bounded semaphore is not the default and must be explicitly chosen to catch an extra erroneous release

---

## 29. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. What is the core ownership difference between a semaphore and a mutex
2. Why does the classic producer consumer pattern need two separate semaphores rather than just one
3. How can a semaphore initialized at zero be used purely as a signaling mechanism
4. Why might a bounded buffer still need a plain mutex even when using the two semaphore pattern

> 💡 **Self Check**
> 
> If you can design the two semaphore producer consumer pattern from scratch without looking it up you have genuinely internalized this topic.

---

## 30. Key Terminology Recap

- A semaphore maintains a count and lets up to that many threads hold a permit at once
- A binary semaphore behaves similarly to a mutex but lacks any notion of thread ownership
- The classic producer consumer pattern pairs an empty semaphore and a full semaphore
- A bounded semaphore catches an erroneous extra release that exceeds the number of acquires

---

## 31. Key Takeaway

1. A semaphore generalizes mutual exclusion to allow a fixed number of concurrent holders rather than just one
2. The missing ownership rule is exactly what lets a semaphore signal across two completely different threads
3. The classic two semaphore pattern coordinates a bounded buffer's capacity without needing a separate counter
4. Semaphores and mutexes are complementary tools rather than interchangeable alternatives for the same problem
