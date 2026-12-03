# std::atomic and Memory Orders

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/cpp-std-atomic-and-memory-orders

*Picture two engineers implementing what looks like the exact same lock free counter. One engineer writes a tight compare and swap loop that correctly retries whenever another thread sneaks in an update between the read and the write. The other engineer writes a single fetch_add call that accomplishes the exact same goal in one line with no loop at all. Both are completely correct and both are std atomic in action and knowing when a single atomic operation suffices and when a full compare and swap retry loop is actually required is exactly the practical skill this topic builds on top of the memory ordering theory covered in the previous one.*

---

## 1. The Std Atomic Template

Std atomic is a class template that can wrap any trivially copyable type and turn its operations into indivisible steps that never tear even when several threads touch that same variable at once.

![Any trivially copyable type being wrapped in std atomic which turns its load store exchange and fetch operations into indivisible steps](../images/cpp-std-atomic-and-memory-orders/1788700977844-297637989.png)

**cpp**

```cpp
std::atomic<int> counter{0};
std::atomic<bool> flag{false};
std::atomic<double> total{0.0};
```

*Several different types wrapped in std atomic each gaining the same indivisibility guarantee*

The standard library also provides convenient type aliases such as std atomic_int and std atomic_bool which are simply shorthand for the equivalent template instantiation.

---

## 2. Atomics On Custom Structs

A small trivially copyable struct can also be wrapped in std atomic though whether that instantiation is genuinely lock free depends entirely on the platform and the struct's exact size.

**cpp**

```cpp
struct Point { int x; int y; };
std::atomic<Point> position{{0, 0}};
```

*Wrapping a small custom struct in std atomic which may or may not be genuinely lock free depending on the platform*

---

## 3. Load And Store

Load reads the current value and store writes a new one and both accept an optional memory order parameter that defaults to sequentially consistent when none is explicitly given.

**cpp**

```cpp
std::atomic<int> value{0};
value.store(5, std::memory_order_release);
int current = value.load(std::memory_order_acquire);
```

*Explicit release and acquire ordering on a plain load and store pair*

---

## 4. Exchange For Atomic Swap

Exchange atomically replaces the current value with a new one and returns whatever the previous value was in one single indivisible step.

**cpp**

```cpp
int old = value.exchange(10);
```

*Atomically swapping in a new value while capturing exactly what the old value was*

---

## 5. Fetch Add And Fetch Sub

Fetch_add and fetch_sub perform an atomic increment or decrement and return the value that existed immediately before the operation which is by far the most common atomic operation seen in real code.

![A shared atomic counter supporting fetch add fetch sub fetch and and fetch or as its standard family of atomic read modify write operations](../images/cpp-std-atomic-and-memory-orders/1788700980644-994901199.png)

**cpp**

```cpp
std::atomic<int> requests{0};
int previous = requests.fetch_add(1, std::memory_order_relaxed);
```

*Incrementing a request counter atomically and capturing the value it held immediately beforehand*

---

## 6. Fetch And Fetch Or And Fetch Xor

Integer atomics also support bitwise fetch_and fetch_or and fetch_xor which are useful for atomically manipulating flag bits packed into a single shared integer without needing a separate lock.

**cpp**

```cpp
std::atomic<unsigned> flags{0};
flags.fetch_or(0x1, std::memory_order_relaxed);
```

*Atomically setting one specific bit inside a shared flags integer*

---

## 7. Compare Exchange In Practice

Compare_exchange_strong takes an expected value by reference and a desired value. If the atomic currently holds the expected value it updates to the desired value and reports success. Otherwise it writes the actual current value into expected and reports failure instead.

![Reading a current value computing a new one from it and attempting a compare and swap that retries automatically whenever another thread changed the value first](../images/cpp-std-atomic-and-memory-orders/1788700978713-311969140.png)

**cpp**

```cpp
std::atomic<int> maxSeen{0};
int current = maxSeen.load();
while (newValue > current &&
       !maxSeen.compare_exchange_weak(current, newValue)) {
    // current has been updated with the latest value, loop retries
}
```

*A retry loop that keeps track of the running maximum atomically without ever needing an explicit lock*

---

## 8. Why The Loop Pattern Is Necessary Here

A single fetch_add cannot express updating a value to whichever is larger since that decision depends on reading the current value first. This is exactly the class of problem compare and swap loops exist to solve.

---

## 9. Checking Whether An Atomic Is Genuinely Lock Free

Not every atomic type is guaranteed to be implemented using a real lock free hardware instruction on every platform. Is_lock_free reports whether a specific atomic instance actually is.

![Calling is lock free on an atomic variable to check whether it is genuinely backed by a hardware instruction or falls back to an internal hidden mutex on a given platform](../images/cpp-std-atomic-and-memory-orders/1788700979360-326966204.png)

**cpp**

```cpp
std::atomic<MyStruct> value;
if (!value.is_lock_free()) {
    logWarning("this atomic falls back to a hidden internal mutex");
}
```

*Checking whether a larger custom type actually achieves lock free atomicity on the current platform*

---

## 10. Atomics On Pointers

Std atomic works directly on pointer types which lets a reader always see either a fully old pointer or a fully new one and never anything in between while a concurrent exchange is happening.

![A pointer being atomically exchanged so any concurrent reader always observes either the complete old pointer value or the complete new one](../images/cpp-std-atomic-and-memory-orders/1788700980010-515674900.png)

**cpp**

```cpp
std::atomic<Config*> currentConfig{new Config()};

// writer
Config* old = currentConfig.exchange(new Config());
delete old;

// reader
Config* cfg = currentConfig.load();
```

*Publishing a fresh configuration object atomically so readers always see a fully valid pointer*

---

## 11. Memory Order Consume

Memory order consume was designed as a weaker alternative to acquire that only orders operations that actually depend on the loaded value rather than every prior write. In practice most compilers treat it identically to acquire since correctly implementing the weaker guarantee proved too difficult.

![A release store by a producer paired with memory order consume by a consumer which in theory only orders operations dependent on the loaded value rather than every prior write](../images/cpp-std-atomic-and-memory-orders/1788700981227-431714187.png)

> **Practical Note**
> 
> Most style guides recommend avoiding memory order consume entirely in new code and reaching for acquire instead given how compilers actually implement it today.

---

## 12. Waiting And Notifying On An Atomic

C plus plus twenty added wait notify_one and notify_all directly to std atomic which lets a thread block efficiently until an atomic value changes without needing a separate condition variable and mutex pair.

**cpp**

```cpp
std::atomic<bool> ready{false};

// waiting thread
ready.wait(false); // blocks efficiently while the value is still false

// signaling thread
ready.store(true);
ready.notify_one();
```

*A thread waiting efficiently on an atomic value changing rather than busy spinning in a loop checking it repeatedly*

This addition closes a real gap that previously forced engineers to reach for a full condition variable purely to wait efficiently on a single atomic flag.

---

## 13. The ABA Problem A Preview

A compare and swap loop can be fooled if a value changes from A to B and back to A again between the initial read and the compare and swap since the comparison alone cannot detect that an intermediate change ever happened.

> **Coming Later**
> 
> The ABA problem and the versioned pointer techniques used to solve it get their own complete dedicated explanation in the lock free programming section later in this course.

---

## 14. A Lock Free Stack Push Sketch

Implementing even a simple lock free stack push requires a compare and swap loop that repeatedly attempts to link a new node onto the current head until no other thread has changed it in between.

**cpp**

```cpp
struct Node { int value; Node* next; };
std::atomic<Node*> head{nullptr};

void push(int value) {
    Node* newNode = new Node{value, head.load()};
    while (!head.compare_exchange_weak(newNode->next, newNode)) {
        // newNode->next now holds the latest head, loop retries the swap
    }
}
```

*A minimal lock free stack push built entirely from a single atomic pointer and a compare and swap retry loop*

This exact sketch is expanded into a complete and carefully reasoned implementation in the concurrent data structures section later in this course.

---

## 15. Comparing To Java's Atomic Classes

| Aspect | Java AtomicInteger | C++ std::atomic |
|---|---|---|
| Memory Ordering Control | Fixed to a single strong default | Explicit memory order parameter on every operation |
| Compare And Swap | compareAndSet returns a boolean | compare_exchange returns a boolean and updates expected |
| Lock Free Guarantee | Implementation dependent internally | Directly queryable through is_lock_free |

This comparison highlights a recurring theme across this entire course. Every language solves the same underlying problem but C plus plus consistently trades simplicity for explicit fine grained control.

---

## 16. Atomic Reference For Non Atomic Types

Std atomic_ref introduced in C plus plus twenty lets existing non atomic memory be treated atomically for a limited scope without needing to redeclare the original variable's type as std atomic everywhere it is used.

**cpp**

```cpp
int plainValue = 0;
std::atomic_ref<int> ref(plainValue);
ref.fetch_add(1, std::memory_order_relaxed);
```

*Treating an existing plain integer as atomic temporarily without changing its declared type*

---

## 17. Converting A Mutex Protected Counter To Atomic

A counter previously protected entirely by a std mutex can often be simplified to a single atomic variable once the only shared operation is a straightforward increment with no other related state to keep consistent.

**cpp**

```cpp
// before
std::mutex m;
int counter = 0;
{ std::lock_guard<std::mutex> lock(m); counter++; }

// after
std::atomic<int> counter{0};
counter.fetch_add(1, std::memory_order_relaxed);
```

*Replacing a mutex protected increment with a single atomic fetch_add once no other state needs to stay consistent with it*

---

## 18. When A Mutex Is Still Required

The moment more than one related piece of shared state needs to change together as one logical unit a single atomic variable can no longer express that requirement and a mutex protecting the whole group becomes necessary again.

Recognizing this boundary correctly is the single most important judgment call this topic asks of you since reaching too far with atomics alone tends to produce code that looks correct while quietly missing an edge case a mutex would have prevented entirely.

---

## 19. Benchmarking Atomics Against A Mutex

Under light contention a well optimized atomic counter and a mutex protected counter often perform similarly since modern mutex implementations are heavily optimized for the uncontended situation. Under heavy contention the atomic version typically pulls ahead since it avoids the cost of putting a thread to sleep entirely.

---

## 20. Real World Example A Reference Count

Shared pointer implementations rely internally on an atomic reference count incremented and decremented with fetch_add and fetch_sub which is exactly why shared_ptr is safe to copy across threads even though the object it points to might not be.

---

## 21. Real World Example A Lock Free Maximum Tracker

A monitoring system tracking the highest latency observed across many concurrent requests is a direct real world use of the compare and swap retry loop pattern shown earlier in this topic.

---

## 22. Real World Example Efficient Shutdown Signaling

A pool of worker threads that all need to wake up the instant a shutdown flag is set is a natural fit for atomic wait and notify_all rather than each worker spinning in its own busy loop burning CPU cycles.

---

## 23. Real World Example Sequence Numbers For Detecting Change

A common defense against the ABA problem pairs a pointer with a separate sequence number inside one larger atomic value so any intermediate change however brief is reflected in a sequence number that never repeats.

---

## 24. Common Mistakes Engineers Make

- Reaching for a compare and swap loop when a single fetch_add or fetch_sub would already express the update directly
- Assuming every std atomic instantiation is genuinely lock free without ever calling is_lock_free to check
- Using compare_exchange_weak outside of a retry loop where its occasional spurious failure is never handled
- Forgetting that combining several related atomics does not make the combination of them atomic as a whole
- Writing a compare and swap loop for a pointer based structure without considering the ABA problem at all
- Busy spinning in a manual loop to wait on an atomic instead of reaching for the newer wait and notify methods

---

## 25. A Short Checklist Before Writing Lock Free Code

1. Confirm a single fetch operation cannot already express the required update before reaching for a retry loop
2. Call is_lock_free during development to confirm the chosen type is actually backed by hardware
3. Consider whether the ABA problem could realistically occur for any pointer based compare and swap loop
4. Prefer atomic wait and notify over a hand rolled busy spin loop for efficient waiting

---

## 26. Atomic Shared Pointer

C plus plus twenty added a full std atomic specialization for shared_ptr itself which finally provides a standard safe way to atomically read and update a shared pointer that previously required careful hand written workarounds.

**cpp**

```cpp
std::atomic<std::shared_ptr<Config>> currentConfig;
currentConfig.store(std::make_shared<Config>());
auto snapshot = currentConfig.load();
```

*Atomically publishing and reading a shared pointer using the standard library's own dedicated specialization*

---

## 27. Debugging Lock Free Code

Lock free code built from compare and swap loops is notoriously difficult to debug with a traditional debugger since pausing execution at a breakpoint can itself change the timing enough to hide the exact interleaving that caused a bug.

Specialized tools that model every possible thread interleaving exhaustively are often the only reliable way to gain real confidence in a hand written lock free algorithm beyond ordinary testing.

---

## 28. Why Interviewers Test This

This topic checks whether a candidate can translate memory ordering theory into practical decisions about which specific atomic operation actually fits a given problem.

A strong candidate recognizes immediately when a described update genuinely requires a compare and swap retry loop rather than a simpler single atomic operation.

---

## 29. How To Explain This Cleanly In An Interview

1. State that std atomic wraps a type and makes its operations indivisible with a configurable memory order
2. Explain fetch_add and exchange as simple single step atomic operations
3. Explain compare_exchange as the retry loop building block for updates that depend on the current value
4. Mention is_lock_free as the way to confirm an atomic is genuinely backed by hardware rather than a hidden mutex

---

## 30. Common Misconceptions

- Not every std atomic instantiation is guaranteed to be lock free on every platform without checking is_lock_free
- Compare_exchange_weak failing does not mean an error occurred and simply means the retry loop should try again
- Wrapping several related variables each in their own atomic does not make updates across all of them atomic together
- Memory order consume is not simply a free weaker alternative to acquire given how compilers actually implement it today

---

## 31. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. When does an update require a compare and swap retry loop rather than a single fetch_add call
2. What does is_lock_free actually tell you about a given atomic variable
3. Why can atomic pointers be exchanged safely while atomic structs of arbitrary size sometimes cannot
4. Why is memory order consume generally discouraged in new code today
5. What is the ABA problem and why can a simple compare and swap loop miss it entirely

Cross reference your answers on the ABA question against the full explanation waiting for you in the lock free programming section.

> 💡 **Self Check**
> 
> If you can immediately recognize whether a described update needs fetch_add or a full compare and swap loop you have genuinely internalized this topic.

---

## 32. Key Terminology Recap

- Std atomic wraps a type and makes its load store and read modify write operations indivisible
- Fetch_add fetch_sub and exchange are simple single step atomic operations for common updates
- Compare_exchange forms the retry loop foundation for updates that depend on reading the current value first
- Is_lock_free reports whether a given atomic is genuinely backed by hardware or an internal hidden mutex

---

## 33. Key Takeaway

1. Std atomic provides a rich family of operations beyond the simple load and store covered in the previous topic
2. Simple updates fit fetch_add or exchange while value dependent updates require a compare and swap retry loop
3. Checking is_lock_free matters whenever a genuine lock free guarantee is required rather than assumed
4. The next topic shifts from raw atomics to RAII wrappers that make locking itself far harder to get wrong
