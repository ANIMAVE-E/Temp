# C++ Memory Model

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/cpp-cpp-memory-model

*Picture a piece of C plus plus code that sets up some data and then sets a plain boolean flag to true to signal that the data is ready. A second thread spins in a loop checking that same flag and once it sees true it reads the data. This looks obviously correct and yet the C plus plus standard makes no guarantee whatsoever about what happens here. The compiler is free to reorder those two writes and the processor is free to reorder them again and the second thread might see the flag as true while the data underneath is still completely uninitialized. Understanding exactly why the standard allows this and exactly what tools fix it is the entire subject of the C plus plus memory model.*

---

## 1. What The C Plus Plus Memory Model Is

The C plus plus memory model is the part of the language standard that defines precisely which reorderings of memory operations a compiler and a processor are legally allowed to perform and precisely what a multi threaded program is allowed to assume.

This model was formally introduced in C plus plus eleven alongside std thread itself since before that standard the language had no official concept of threads or concurrent memory access at all.

> 💡 **Definition**
> 
> The C plus plus memory model defines the legal reorderings of memory operations and the guarantees a multi threaded program can rely on when multiple threads access shared data.

---

## 2. Data Races Are Undefined Behavior

Unlike some other languages covered in this course C plus plus does not merely produce a wrong but defined result when two threads race on the same memory without synchronization. The standard classifies this as undefined behavior with no guarantees at all.

![Two threads touching the same memory location with at least one write and no synchronization between them which the standard classifies as undefined behavior rather than merely a wrong result](../images/cpp-cpp-memory-model/1788699292153-507371092.png)

> **Practical Note**
> 
> Undefined behavior in this context can mean anything from a wrong value to a crash to the compiler silently optimizing away code in ways that seem impossible when reading the source.

---

## 3. A Concrete Data Race

**cpp**

```cpp
int data = 0;
bool ready = false;

// thread one
data = 42;
ready = true;

// thread two
while (!ready) {}
print(data); // technically undefined behavior in standard C++
```

*Two plain variables shared across threads with no atomic types or synchronization involved at all*

Even though this often happens to work correctly in casual testing on a particular compiler and platform the standard offers zero guarantee it will keep working correctly under a different compiler flag or a different processor architecture.

---

## 4. Std Atomic Fixes The Race

Wrapping the flag in std atomic bool gives it well defined atomicity and when combined with the right memory order it also guarantees a happens before relationship with the data written before it.

**cpp**

```cpp
std::atomic<bool> ready{false};
int data = 0;

// thread one
data = 42;
ready.store(true, std::memory_order_release);

// thread two
while (!ready.load(std::memory_order_acquire)) {}
print(data); // well defined and guaranteed to see 42
```

*Using an atomic flag with acquire release ordering to guarantee thread two sees the fully written data*

---

## 5. Happens Before In C Plus Plus

Just like the Java memory model covered earlier in this course C plus plus expresses its guarantees through a happens before relationship. A release store synchronizes with a matching acquire load and everything written before that release is guaranteed visible after that acquire.

![A release store on an atomic variable synchronizing with a matching acquire load so every ordinary write made before the release becomes visible after the acquire](../images/cpp-cpp-memory-model/1788699293066-424371397.png)

---

## 6. The Memory Order Parameter

Every atomic operation in C plus plus accepts an explicit memory order parameter controlling exactly how strong a guarantee that specific operation provides which gives far more fine grained control than Java's simpler volatile keyword.

![Memory order relaxed offering no ordering guarantee at all compared with acquire release ordering around one atomic and sequentially consistent ordering providing one single global order every thread agrees on](../images/cpp-cpp-memory-model/1788699293700-161489578.png)

---

## 7. Memory Order Relaxed

Relaxed ordering only guarantees the atomic operation itself is indivisible and provides absolutely no ordering guarantee relative to any other memory access which makes it the fastest but also the least safe option for coordinating other data.

**cpp**

```cpp
std::atomic<int> counter{0};
counter.fetch_add(1, std::memory_order_relaxed);
```

*Incrementing a counter atomically with no ordering guarantee since nothing else depends on happening before or after this specific increment*

---

## 8. Memory Order Acquire And Release

A release store combined with a matching acquire load establishes exactly one happens before relationship between the releasing thread and the acquiring thread which is precisely the pattern used to fix the data race shown earlier in this topic.

---

## 9. Memory Order Sequentially Consistent

Sequentially consistent ordering is the strictest and also the default memory order if none is specified. It guarantees every thread observes every sequentially consistent atomic operation in one single agreed upon global order.

![Every thread agreeing on one single global order for every sequentially consistent atomic operation regardless of which thread performed it](../images/cpp-cpp-memory-model/1788699295603-41370213.png)

**cpp**

```cpp
std::atomic<int> x{0};
x.store(1); // defaults to memory_order_seq_cst
```

*Using the default sequentially consistent order which is the safest choice and also usually the slowest one*

---

## 10. Why Weaker Orders Exist At All

Sequential consistency requires real hardware synchronization instructions on most processor architectures which carries a genuine performance cost. Relaxed and acquire release orders exist specifically to avoid paying that cost when a weaker guarantee is already sufficient.

> **Interview Tip**
> 
> If asked why anyone would use a weaker memory order than the default the correct answer centers on performance since the default sequentially consistent order is always safe but not always necessary.

Choosing the weakest order that is still correct for a given situation is a skill that typically only develops through careful reasoning about exactly which happens before relationships a piece of code genuinely depends on.

---

## 11. Compiler And Hardware Reordering

Without any synchronization at all a compiler is free to reorder two independent writes and a processor can reorder them again during execution since neither optimization changes the result observed by a single thread on its own.

![Two independent writes being reordered by the compiler or the processor since nothing in a single thread would ever notice the difference without another thread observing both variables](../images/cpp-cpp-memory-model/1788699294353-964610541.png)

---

## 12. Torn Writes

A plain non atomic variable larger than the processor's natural word size may not be written or read as one indivisible step which means a concurrent reader can observe a torn value made up of part old and part new data.

![A large non atomic structure being written by one thread while another thread reads it concurrently and observes a torn value made up partly of old data and partly of new data](../images/cpp-cpp-memory-model/1788699294974-512315674.png)

Std atomic guarantees its operations never tear regardless of the underlying type's size which is one of the concrete guarantees atomics provide beyond plain variables even setting aside ordering entirely.

---

## 13. Compare And Swap With Compare Exchange

Std atomic provides compare_exchange_weak and compare_exchange_strong which atomically compare a value against an expected value and only update it if they match. This forms the foundation for most lock free algorithms covered in a later dedicated topic.

**cpp**

```cpp
std::atomic<int> value{10};
int expected = 10;
bool success = value.compare_exchange_strong(expected, 20);
```

*Atomically updating value to twenty only if it currently equals ten and reporting whether that update succeeded*

The weak variant may fail spuriously even when the comparison would have succeeded which makes it slightly cheaper on some hardware and is why it is typically used inside a retry loop rather than a single check.

---

## 14. Std Atomic Flag The Simplest Atomic Type

Std atomic_flag is the one atomic type the standard guarantees is always genuinely lock free on every platform which makes it a common building block for implementing a simple spinlock from scratch.

**cpp**

```cpp
std::atomic_flag lock = ATOMIC_FLAG_INIT;

while (lock.test_and_set(std::memory_order_acquire)) {}
// critical section
lock.clear(std::memory_order_release);
```

*A minimal spinlock built directly from atomic_flag which busy waits rather than blocking the way a mutex would*

---

## 15. Spinlocks Versus Mutexes

A spinlock busy waits by repeatedly checking the flag which wastes CPU cycles but avoids the overhead of putting a thread to sleep making it occasionally faster than a mutex for extremely short critical sections under low contention.

A std mutex instead puts a waiting thread to sleep and lets the operating system schedule something else which is almost always the better choice for anything beyond a handful of instructions worth of protected work.

---

## 16. The Performance Cost Of Sequential Consistency

Benchmarking the same atomic counter under relaxed ordering versus sequentially consistent ordering on a heavily contended multi core system typically shows a real measurable difference since sequential consistency requires stronger hardware synchronization instructions on most architectures.

**cpp**

```cpp
// relaxed: counter.fetch_add(1, std::memory_order_relaxed);
// seq_cst: counter.fetch_add(1, std::memory_order_seq_cst);
// benchmark both under heavy contention to see the real difference on your target hardware
```

*A benchmarking exercise worth running directly on your own target hardware rather than trusting a single universal number*

---

## 17. False Sharing

Two atomic variables that happen to sit on the same processor cache line can cause threads updating each one independently to constantly invalidate each other's cache even though the variables themselves have no logical relationship at all.

Padding or aligning hot atomic variables to their own separate cache lines through alignas can remove this entirely artificial contention and meaningfully improve throughput under heavy concurrent access.

**cpp**

```cpp
struct alignas(64) PaddedCounter {
    std::atomic<int> value{0};
};
```

*Aligning a counter to a typical sixty four byte cache line so it never shares a cache line with an unrelated variable*

---

## 18. Comparing The C Plus Plus And Java Memory Models

| Aspect | Java Memory Model | C++ Memory Model |
|---|---|---|
| Unsynchronized Race | Produces a wrong but defined result | Classified as undefined behavior entirely |
| Ordering Control | Volatile provides one fixed level of ordering | Explicit memory order parameter offers several levels |
| Primary Tool | Synchronized blocks and volatile fields | Std atomic types combined with an explicit memory order |

---

## 19. Mutexes Also Establish Happens Before

Locking a std mutex and later unlocking it establishes the exact same kind of happens before relationship as an atomic release and acquire pair which is why protecting shared data with a mutex is just as valid a fix as using atomics directly.

**cpp**

```cpp
std::mutex m;
int data = 0;

// thread one
{
    std::lock_guard<std::mutex> lock(m);
    data = 42;
}

// thread two
{
    std::lock_guard<std::mutex> lock(m);
    print(data); // guaranteed to see 42
}
```

*A mutex establishing the same happens before guarantee as an atomic release and acquire pair*

---

## 20. Choosing Between Atomics And A Mutex

Atomics fit small single variable updates that need to be fast and lock free while a mutex fits protecting a larger region of related data where the extra bookkeeping an atomic operation alone cannot express is actually required.

---

## 21. Volatile Does Not Mean What Some Expect

Unlike Java's volatile keyword the C plus plus volatile keyword has nothing to do with thread safety at all and only prevents the compiler from optimizing away accesses to memory mapped hardware registers.

> **Practical Note**
> 
> Using volatile instead of atomic for thread safety is a common and serious mistake carried over by engineers who assume it behaves the same way it does in other languages.

---

## 22. Fences As A Lower Level Tool

Std atomic_thread_fence provides an even lower level way to establish ordering independent of any specific atomic variable which is occasionally used in specialized lock free code that this course's later dedicated topic covers in more depth.

---

## 23. Real World Example A Lock Free Flag

A background thread signaling that a large data structure has finished initializing is exactly the scenario opened at the start of this topic and it is one of the most common places acquire release ordering appears in real production code.

---

## 24. Real World Example A Statistics Counter

A simple hit counter incremented from many threads with no ordering requirement relative to any other data is a natural fit for a relaxed atomic increment since correctness only depends on the final count rather than on any specific ordering.

---

## 25. Real World Example A Hand Rolled Spinlock

A latency sensitive audio processing routine that cannot afford the overhead of putting a thread to sleep might reach for a small atomic_flag based spinlock specifically because its critical section spans only a handful of instructions.

---

## 26. Real World Example Padding To Avoid False Sharing

A high throughput counter array where each thread updates its own dedicated slot can suffer badly from false sharing unless each slot is padded to its own cache line exactly as shown earlier in this topic.

---

## 27. Common Mistakes Engineers Make

- Sharing plain non atomic variables across threads with no synchronization and triggering undefined behavior
- Reaching for volatile expecting thread safety the way it works in other languages covered in this course
- Using relaxed ordering for a flag that actually needs to guarantee visibility of other data written before it
- Assuming a struct larger than a machine word writes atomically without wrapping it in std atomic
- Placing two unrelated hot atomic variables on the same cache line and suffering false sharing under load
- Choosing a spinlock for a long critical section where a sleeping mutex would clearly perform better

---

## 28. A Short Checklist Before Choosing A Memory Order

1. Default to sequentially consistent ordering until profiling shows it is a genuine bottleneck
2. Reach for acquire release specifically when one thread needs to publish data to another
3. Reach for relaxed ordering only when no other memory access depends on this operation's ordering at all
4. Check for false sharing whenever hot atomic variables sit close together in memory under heavy contention

---

## 29. Why Interviewers Test This

This topic separates candidates who can name std atomic as a keyword from candidates who understand memory ordering well enough to choose the correct order for a given scenario.

A strong candidate can explain precisely why the opening flag and data scenario is undefined behavior without atomics and precisely how acquire release ordering fixes it.

---

## 30. How To Explain This Cleanly In An Interview

1. Define the C plus plus memory model as the rules for legal reordering and cross thread visibility
2. State that an unsynchronized data race on ordinary variables is undefined behavior rather than merely a wrong result
3. Explain relaxed acquire release and sequentially consistent as the three practical memory order categories
4. Mention that a mutex establishes the same happens before guarantee as an atomic release and acquire pair

---

## 31. Common Misconceptions

- C plus plus volatile has nothing to do with thread safety unlike the volatile keyword in some other languages
- A data race in C plus plus is undefined behavior rather than a merely wrong but defined result
- Relaxed atomic operations are still indivisible and never torn even though they provide no ordering guarantee
- Sequentially consistent ordering is the default when no memory order is specified rather than the fastest option

---

## 32. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why is an unsynchronized data race in C plus plus classified as undefined behavior rather than just a wrong result
2. What is the difference between memory order relaxed and memory order acquire release
3. Why does C plus plus volatile not provide the thread safety some engineers expect from it
4. Why does locking a std mutex establish the same guarantee as an atomic release and acquire pair
5. What causes false sharing and how does padding a variable to its own cache line fix it

Compare your answers against the acquire release fix shown earlier in this topic rather than against vague intuition alone.

> 💡 **Self Check**
> 
> If you can explain the opening flag and data scenario using the exact term happens before rather than vague intuition you have genuinely internalized this topic.

---

## 33. Key Terminology Recap

- The C plus plus memory model defines legal reordering and cross thread visibility guarantees for multi threaded code
- An unsynchronized data race in C plus plus is classified as undefined behavior rather than a defined wrong result
- Relaxed acquire release and sequentially consistent are the three practical memory order categories
- A mutex establishes the same happens before relationship as an atomic release and acquire pair

---

## 34. Key Takeaway

1. C plus plus treats an unsynchronized data race as undefined behavior rather than merely a wrong result
2. Std atomic combined with an explicit memory order is the standard fix for sharing simple values across threads
3. Weaker memory orders trade away some safety for real performance and should be chosen deliberately
4. The next topic goes deeper into std atomic itself and the full set of memory orders it supports
