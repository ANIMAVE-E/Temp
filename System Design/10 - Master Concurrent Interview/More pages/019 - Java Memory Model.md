# Java Memory Model

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/java-java-memory-model

*Picture a piece of code that looks completely correct on paper. One thread sets a flag to true right after finishing some setup work and a second thread waits for that flag to become true before reading the result of that setup work. Every step is in exactly the right order when you read the source code from top to bottom and yet occasionally the second thread reads garbage that could not possibly exist if the steps had truly happened in that order. Nothing crashed and no exception was thrown. The compiler and the processor were both fully within their rights to run those two writes in a different order than the one you typed simply because nothing told them not to. The Java Memory Model exists precisely to define the rules under which this kind of silent reordering is and is not allowed to happen.*

---

## 1. What Is The Java Memory Model

The Java Memory Model is the formal specification that defines exactly which reordering of reads and writes a compiler and a processor are legally allowed to perform and exactly what guarantees a program can rely on when multiple threads touch the same shared data.

It does not describe how any particular machine physically stores memory. It describes a contract between your source code and every possible optimization a compiler or processor might apply underneath it.

Every language that supports real concurrency needs a document exactly like this one since without it no two implementations of the same language could agree on the expected behavior of a concurrent program at all.

> 💡 **Definition**
> 
> The Java Memory Model defines the rules for when a write made by one thread is guaranteed to become visible to a read performed by another thread.

---

## 2. Why A Memory Model Is Needed At All

Compilers reorder instructions to make single threaded code run faster and processors execute instructions out of order for the exact same reason. Neither optimization breaks a single threaded program since the final observable result from that one thread's own perspective stays identical.

The moment a second thread starts observing that same memory directly those same optimizations can produce results that look impossible if you only reasoned about the order the source code was written in.

Without a formal specification every JVM vendor and every hardware platform could legally interpret correctness differently which would make writing portable concurrent Java code effectively impossible.

---

## 3. The Danger Of Reordering

A compiler or processor is free to swap the order of two writes to two different variables as long as nothing in a single thread ever notices the difference.

![Two writes to a flag and a data variable being reordered by the compiler or the processor since nothing in a single thread would ever notice the difference on its own](../images/java-java-memory-model/1788696491794-429601700.png)

A second thread reading both of those variables without any synchronization has no guarantee it will observe them in the order they appear in the source code at all.

---

## 4. A Concrete Reordering Example

**java**

```java
// writer thread
data = 42;
flag = true;

// reader thread
if (flag) {
    System.out.println(data); // could print 0 without synchronization
}
```

*The reader thread can observe flag as true while data still shows its default value if neither field is volatile*

This exact example is not a theoretical curiosity. It has genuinely been observed on real hardware whenever a program leaves out the synchronization this topic explains how to add correctly.

---

## 5. Visibility Ordering And Atomicity As Three Separate Guarantees

Visibility asks whether a write made by one thread is even seen by another thread at all. Ordering asks whether operations appear to happen in a particular sequence from another thread's point of view. Atomicity asks whether an operation completes as one indivisible step.

These three guarantees are independent of each other and a common mistake is assuming that fixing one of them automatically fixes the other two as well.

A field can be perfectly visible to every thread the instant it changes while the operation that changes it is still not atomic at all which is exactly the trap volatile falls into for compound operations.

---

## 6. Happens Before Relationship

The Java Memory Model expresses all of its visibility guarantees through a single relationship called happens before. If one action happens before a second action then every effect of the first action is guaranteed to be visible to the second one.

Without an explicit happens before relationship connecting two actions performed on two different threads the specification makes no promise about ordering or visibility between them whatsoever.

---

## 7. Program Order Rule

Within a single thread every action is guaranteed to happen before every later action that appears after it in that same thread's own program order. This rule is the one guarantee that never requires any synchronization at all.

This rule only protects a single thread's own view of its own actions. It says nothing about what a completely different thread is allowed to observe about that same sequence of actions.

---

## 8. Monitor Lock Rule

Releasing a lock happens before any later acquisition of that exact same lock by another thread. This single rule is the entire foundation underneath why synchronized blocks make shared state safe to share between threads.

![Thread A writing shared data and releasing a lock followed by Thread B acquiring that same lock and guaranteed to see every write Thread A made before releasing it](../images/java-java-memory-model/1788696492710-598417992.png)

**java**

```java
synchronized (lock) {
    sharedData = compute();
}
// later on another thread
synchronized (lock) {
    use(sharedData);
}
```

*The release of the lock by the first block happens before the acquisition of the same lock by the second block*

---

## 9. Volatile Variable Rule

A write to a volatile field happens before every later read of that same field by any thread. This makes volatile fields a lightweight way to publish a single flag or reference safely without needing a full lock.

![A volatile write acting as a one way barrier so a later read of the same volatile field by another thread sees every ordinary write that happened before it](../images/java-java-memory-model/1788696493377-646727004.png)

**java**

```java
private volatile boolean ready = false;

// writer thread
data = loadData();
ready = true;

// reader thread
if (ready) {
    use(data);
}
```

*Marking ready as volatile guarantees the reader thread sees the fully loaded data once it observes ready as true*

---

## 10. Thread Start And Join Rules

Calling start on a thread happens before any action performed inside that newly started thread. Every action inside a thread happens before another thread successfully returns from a join call on it.

These two rules are exactly why it is safe to prepare data before starting a worker thread and safe to read a result produced by a worker thread once join has returned.

---

## 11. Transitivity Of Happens Before

If action one happens before action two and action two happens before action three then action one is guaranteed to happen before action three even though no direct relationship connects the first and the last action.

This transitive property is what allows a chain of locks or volatile fields passed between several threads to still carry a full visibility guarantee all the way from the very first thread to the very last one.

---

## 12. The Classic Broken Double Checked Locking

A famous historical bug in Java involved a lazy singleton that checked whether an instance was null outside a lock and only synchronized when it actually needed to create one for the first time.

**java**

```java
if (instance == null) {
    synchronized (Singleton.class) {
        if (instance == null) {
            instance = new Singleton();
        }
    }
}
```

*The classic pattern that was broken for years without volatile on the instance field*

Constructing an object involves several internal steps and without volatile the reference assignment can become visible to another thread before the constructor has actually finished running.

---

## 13. Why The Bug Happens Underneath

![Allocating memory and running a constructor being reordered ahead of finishing initialization so another thread can read a non null reference to an object that is not fully built yet](../images/java-java-memory-model/1788696494043-488490970.png)

A second thread performing the outer null check outside the lock can read a non null reference pointing at an object whose constructor has not actually finished running and can then start using a half built instance.

> **Practical Note**
> 
> This exact bug went unfixed in real production Java code for years since it only shows up under specific timing on specific hardware and almost never during ordinary testing.

---

## 14. Fixing Double Checked Locking With Volatile

Marking the instance field as volatile restores the missing happens before relationship and guarantees that any thread reading a non null reference also sees a fully constructed object behind it.

**java**

```java
private static volatile Singleton instance;

if (instance == null) {
    synchronized (Singleton.class) {
        if (instance == null) {
            instance = new Singleton();
        }
    }
}
```

*Adding volatile is the entire fix and nothing else about the pattern needs to change*

---

## 15. Why Not Just Synchronize Every Access

Removing the outer unlocked check and simply synchronizing every single call would also fix the bug correctly but it would force every future call to pay the cost of acquiring a lock forever even long after the singleton already exists.

The volatile version keeps the fast unlocked path for every call after the first one while still guaranteeing correctness which is exactly why this specific pattern became so well known.

---

## 16. Final Fields And Safe Publication

A final field assigned inside a constructor is guaranteed to be fully visible to any other thread the moment that thread obtains a reference to the object once construction has completed normally.

![A constructor setting a final field and the reference only being published once construction finishes so every other thread that later sees the reference also sees the completed final field](../images/java-java-memory-model/1788696494643-890291599.png)

This guarantee exists specifically because final fields cannot change after construction which lets the memory model provide strong visibility for them without requiring any explicit synchronization from the programmer.

---

## 17. Why Final Fields Are Special

An ordinary non final field assigned inside a constructor carries no such guarantee. Another thread could still observe the object's reference before that ordinary field's assignment becomes visible depending on how the reference itself escaped the constructor.

> **Interview Tip**
> 
> If asked why immutable objects built entirely from final fields are considered safe to share between threads this exact publication guarantee is the correct underlying reason.

---

## 18. Immutable Objects And This Guarantee Together

An object built entirely from final fields with no way to mutate any of them after construction becomes automatically safe to hand to any thread without a lock precisely because of the final field guarantee just described.

**java**

```java
final class Point {
    private final int x;
    private final int y;
    Point(int x, int y) { this.x = x; this.y = y; }
}
```

*A fully immutable class whose fields are always safely visible to any thread that receives a reference to it*

---

## 19. Hardware Caches And Why Visibility Is Not Automatic

Modern processors give each core its own local cache to avoid constantly hitting slower main memory. A write made on one core can sit in that core's own cache for a while before it becomes visible to other cores at all.

![Core A writing a variable into its own local cache while Core B continues reading a stale cached value since the write has not yet been flushed to main memory](../images/java-java-memory-model/1788696495260-161014762.png)

Synchronization primitives like locks and volatile fields work in part by forcing exactly this kind of cache flush and cache invalidation at the hardware level so visibility actually happens when the language specification promises it will.

---

## 20. Compiler And CPU Reordering In Practice

A compiler can reorder instructions during optimization and a processor can additionally execute instructions out of order internally regardless of what order the compiled bytecode presents them in.

Both layers are required to respect every happens before relationship the memory model defines which is exactly why correct concurrent code never needs to reason about compiler or hardware internals directly and only needs to reason about the happens before rules themselves.

---

## 21. Memory Barriers Underneath Volatile And Synchronized

Underneath the language level guarantees the JVM inserts hardware specific memory barrier instructions around volatile accesses and lock acquisition and release to physically enforce the ordering the specification promises.

A programmer never writes these barriers directly. Understanding that they exist is mainly useful for explaining why volatile and synchronized carry a real performance cost rather than being entirely free.

---

## 22. The Cost Of A Memory Barrier

A memory barrier can prevent the processor from using some of its normal reordering optimizations around that specific point in the code which is why sprinkling volatile everywhere is not automatically a free safety upgrade.

---

## 23. Real World Example Singleton Initialization

Dependency injection frameworks and configuration loaders frequently rely on exactly the double checked locking pattern described earlier which is precisely why the volatile fix became such a widely known piece of Java folklore.

---

## 24. Real World Example Configuration Flags

A feature flag that gets flipped by an administrative thread and read by many request handling threads is a textbook case for a volatile boolean since the flag itself needs simple visibility rather than complex coordination.

---

## 25. Real World Example Publishing An Immutable Snapshot

A service that periodically rebuilds an entire configuration object and swaps it into a volatile reference field lets every reading thread always see either the old complete snapshot or the new complete snapshot and never anything in between.

This pattern combines both guarantees covered in this topic since the snapshot itself is immutable thanks to final fields while the reference swap itself is made visible instantly thanks to the volatile keyword.

---

## 26. Sequential Consistency Versus Relaxed Models

Sequential consistency is the intuitive idea that every thread sees all operations happen in one single global order matching the order they appear in each thread's own source code. Java does not guarantee this for ordinary unsynchronized memory access.

The memory model instead offers a relaxed guarantee that only kicks in once a proper happens before relationship connects two actions which is exactly why unsynchronized code can behave in ways that feel deeply unintuitive at first.

---

## 27. The Role Of The JIT Compiler

The just in time compiler aggressively rewrites bytecode into optimized native machine code while the program is already running and it is free to reorder eliminate or even hoist memory accesses out of a loop entirely as long as single threaded correctness is preserved.

This is precisely why a field that looks like it should update visibly across threads can appear frozen in a tight loop on one thread. Without a happens before relationship the JIT is completely free to cache that field's value in a register and never reread it from memory again.

**java**

```java
while (!stopRequested) {
    doWork();
}
// without volatile the JIT may hoist stopRequested into a register
// and this loop can spin forever even after another thread sets it true
```

*A classic infinite loop bug caused entirely by a missing happens before relationship rather than by faulty logic*

---

## 28. Volatile Versus Atomic Classes

Volatile solves visibility for a single field while atomic classes such as AtomicInteger solve both visibility and atomicity together for operations that would otherwise require a separate read and a separate write.

| Aspect | Volatile Field | Atomic Class |
|---|---|---|
| Visibility | Guaranteed for every read and write | Guaranteed for every read and write |
| Atomicity Of Compound Operations | Not guaranteed at all | Guaranteed through methods like incrementAndGet |
| Typical Use Case | A simple flag or a published reference | A shared counter or accumulator updated by many threads |

---

## 29. Diagnosing A Memory Model Bug In Practice

A bug caused by a missing happens before relationship almost never reproduces reliably under a debugger since attaching one changes timing enough to mask the exact reordering that triggered the failure in the first place.

- Look for a shared field read by one thread and written by another with no lock or volatile involved
- Check whether the field participates in a compound read modify write rather than a single plain assignment
- Reproduce under real load or a dedicated concurrency stress testing tool rather than a single manual test run
- Add the missing volatile or lock and confirm the symptom disappears under the exact same stress conditions

---

## 30. Common Mistakes Engineers Make

- Assuming a plain field will always be visible across threads without any volatile keyword or lock involved
- Fixing a visibility bug with volatile while the actual problem was a compound operation that also needed atomicity
- Forgetting that final fields only carry their strong guarantee once construction has fully completed
- Believing that adding synchronized somewhere in a class automatically protects every field in that class
- Sprinkling volatile on every field out of caution without understanding what guarantee it actually adds

---

## 31. Why Interviewers Test This

This topic separates candidates who can name synchronized and volatile as keywords from candidates who can actually explain what happens before means and why either keyword provides that guarantee underneath.

A strong candidate can walk through the broken double checked locking example from memory and explain precisely which happens before relationship was missing before volatile was added.

---

## 32. How To Explain This Cleanly In An Interview

1. Define the Java Memory Model as the contract for when writes on one thread become visible on another
2. Explain happens before as the relationship the model uses to express every visibility guarantee it provides
3. Name the monitor lock rule and the volatile variable rule as the two most commonly used sources of that guarantee
4. Use the double checked locking singleton as a concrete example of a real bug this model explains and fixes

---

## 33. Common Misconceptions

- Volatile makes a single read or write visible immediately but does not make a multi step compound operation atomic
- A memory model bug does not require multiple processor cores to reproduce and can appear on a single core through compiler reordering alone
- Synchronized blocks protect a critical section rather than protecting a class or an entire object automatically
- Final fields are safe to share across threads only once the constructor has actually finished running

---

## 34. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. What does the happens before relationship actually guarantee between two actions
2. Why was the classic double checked locking singleton broken before volatile was added to it
3. Why does a final field carry a stronger visibility guarantee than an ordinary field
4. Name two of the specific happens before rules covered in this topic
5. Why is sprinkling volatile on every shared field not automatically a safe default

> 💡 **Self Check**
> 
> If you can explain the double checked locking bug from first principles using happens before rather than reciting it as a memorized fact you have genuinely internalized this topic.

---

## 35. Key Terminology Recap

- The Java Memory Model defines which reordering is legal and which visibility guarantees a program can rely on
- Happens before is the single relationship the model uses to express every visibility guarantee it makes
- The monitor lock rule and the volatile variable rule are the two most common everyday sources of that guarantee
- Final fields receive a strong visibility guarantee automatically once a constructor has fully completed

---

## 36. Key Takeaway

1. Compilers and processors are free to reorder operations as long as no single thread notices on its own
2. The happens before relationship is what tells you exactly when one thread's writes are guaranteed visible to another
3. Locks volatile fields and final fields are the three everyday tools that establish a happens before relationship
4. The classic double checked locking bug is the clearest real world illustration of what happens when that relationship is missing
