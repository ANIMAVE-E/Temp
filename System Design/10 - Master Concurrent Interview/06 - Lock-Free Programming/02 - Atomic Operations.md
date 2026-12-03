# Atomic Operations

*Master Concurrent Interview › Lock-Free Programming*

Source: https://algorithmxlr8.io/concurrency/atomic-operations

*Picture flipping a single light switch in a room compared against a more elaborate process where you first check whether the light is currently on then walk across the room then flip it after a brief delay. The single flip cannot be caught halfway between on and off by any other observer. The three step process absolutely can be interrupted at any point by some other person touching that exact fixture. Atomic operations bring the simplicity and safety of that single indivisible flip to shared variables in concurrent programs.*

---

## 1. Why An Ordinary Increment Is Not Atomic

An ordinary increment like counter++ actually compiles down to three separate steps. Reading the current value into a register then adding one to that register then writing the register back to memory. Another thread can interleave between any of these three steps and cause one increment to silently disappear.

![Reading the current value into a register then adding one then writing it back as three separate steps. Another thread interleaving between these steps can cause one of the two increments to be silently lost](../images/atomic-operations/1788723621571-853705421.png)

> 💡 **Definition**
> 
> An atomic operation completes as a single indivisible step so no other thread can ever observe it half finished. This lets threads update shared variables safely without needing a traditional lock at all.

---

## 2. How An Atomic Increment Actually Works

Java's AtomicInteger and similar classes implement their increment methods directly on top of the hardware compare and swap instruction covered in the previous topic. The entire read modify write sequence happens as one indivisible hardware step that no other thread can ever observe partway through.

![A thread calling incrementAndGet where the read modify write happens as one indivisible hardware step. This ensures every increment from every concurrent thread gets correctly counted with none silently lost](../images/atomic-operations/1788723622463-860953192.png)

**java**

```java
AtomicInteger counter = new AtomicInteger();
// one thousand threads calling this concurrently produces exactly one thousand
counter.incrementAndGet();
```

*An atomic increment guaranteeing every single call from every thread is correctly counted with none lost to an interleaved race unlike a plain counter++ on a shared int*

---

## 3. The Family Of Atomic Classes In Java

Java's java.util.concurrent.atomic package provides several atomic classes covering the most common shared variable types. AtomicInteger and AtomicLong handle whole numbers. AtomicBoolean handles true or false flags. AtomicReference handles any object reference at all.

![Java atomic classes covering AtomicInteger for whole numbers AtomicLong for larger whole numbers AtomicBoolean for true or false flags and AtomicReference for any object reference](../images/atomic-operations/1788723623096-490293799.png)

---

## 4. Common Atomic Operations Beyond A Simple Increment

- get and set for reading or writing the current value directly
- incrementAndGet and decrementAndGet for adjusting a numeric value by one and returning the new result
- getAndAdd for adding an arbitrary amount and returning the value that existed before the addition
- compareAndSet as the underlying compare and swap operation exposed directly for custom logic
- updateAndGet for applying an arbitrary function to the current value atomically with an internal retry loop

---

## 5. Why Atomic Classes Usually Outperform A Synchronized Block

A synchronized block can involve real operating system level coordination under heavy contention including a thread actually being suspended and later resumed. An atomic class typically resolves contention with a cheap compare and swap retry that never leaves user space at all. This is usually significantly faster.

![A synchronized block path that can involve an actual operating system level context switch under contention compared against an atomic class path that resolves contention with a cheap compare and swap retry entirely in user space](../images/atomic-operations/1788723623744-583954597.png)

> **Interview Tip**
> 
> A strong answer explains that atomic classes are usually faster under moderate contention specifically because they avoid operating system level blocking rather than simply because they sound more modern.

---

## 6. When A Plain Lock Is Still The Better Choice

Atomic classes work well for a single independent value. A scenario that must update several related variables together as one consistent unit genuinely needs a lock since no single atomic operation can cover multiple independent memory locations at once.

**java**

```java
// this needs a real lock, two fields must change together consistently
synchronized (accountLock) {
    balance -= amount;
    transactionCount++;
}
```

*Two related fields that must change together as one consistent unit genuinely require a traditional lock since no single atomic operation spans multiple independent variables at once*

---

## 7. Atomic Operations Across The Languages Covered In This Course

C plus plus provides the std atomic template usable with many primitive types directly. C sharp offers the Interlocked class with methods like Increment and Add. Go's sync atomic package provides functions like AddInt64 and LoadInt64 operating on plain integer types through pointers rather than a dedicated wrapper type.

---

## 8. Volatile Versus Atomic A Common Point Of Confusion

Marking a variable volatile guarantees that reads and writes are visible across threads immediately but it does not make a compound operation like an increment atomic at all. A volatile int can still lose updates under concurrent increments exactly like a plain int would since volatile only addresses visibility rather than atomicity.

| Aspect | volatile Keyword | Atomic Classes |
|---|---|---|
| Guarantees visibility | Yes | Yes |
| Guarantees atomicity for compound operations | No | Yes |
| Safe for a simple increment | No | Yes |

---

## 9. Real World Example A Request Counter

A web server tracking how many requests it has handled so far across many concurrent request threads is a textbook use case for AtomicLong. Every request thread calls incrementAndGet once and the final count is always exactly correct regardless of how many threads run simultaneously.

---

## 10. Real World Example A Lazily Initialized Reference

**java**

```java
private final AtomicReference<Config> configRef = new AtomicReference<>();
public Config getConfig() {
    Config existing = configRef.get();
    if (existing != null) return existing;
    Config loaded = loadConfigFromDisk();
    configRef.compareAndSet(null, loaded);
    return configRef.get();
}
```

*An AtomicReference used to lazily initialize a shared configuration object safely across many concurrent threads without needing a traditional lock at all*

---

## 11. Common Mistakes Engineers Make

- Using several separate atomic variables where the fields actually need to change together consistently
- Assuming volatile alone makes a compound operation like an increment safe under concurrency
- Reaching for a full lock when a single atomic variable would have been simpler and faster
- Forgetting that updateAndGet still needs a pure side effect free function since it may be retried internally

---

## 12. Why Interviewers Test This

This topic checks whether a candidate understands the practical difference between atomic classes and locks rather than treating them as interchangeable. It also reveals whether a candidate can correctly explain why volatile alone does not make an increment safe.

---

## 13. How To Explain This Cleanly In An Interview

1. Define an atomic operation as one that completes as a single indivisible step with no observable partial state
2. Explain that Java atomic classes are built on top of compare and swap rather than traditional locking
3. State clearly that volatile guarantees visibility but not atomicity for compound operations
4. Mention that multiple related fields needing to change together still require a traditional lock

---

## 14. Common Misconceptions

- An atomic class is not automatically faster in every single situation since extremely high contention can still cause heavy retry overhead
- Volatile does not make an increment or any other compound read modify write operation safe by itself
- Atomic classes do not replace the need for locks entirely since multi variable consistency still requires one
- An atomic reference update is not the same as deep copying or cloning the object it points to

---

## 15. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why is counter++ on a plain int not safe under concurrent access
2. How do Java's atomic classes achieve thread safety without using a traditional lock
3. Why does volatile alone not make a compound operation like an increment safe
4. When does a scenario genuinely require a lock instead of a single atomic variable

> 💡 **Self Check**
> 
> If you can explain exactly why volatile fixes visibility but not atomicity you have genuinely internalized this topic.

---

## 16. Key Terminology Recap

- An atomic operation completes as one indivisible step with no observable partial state
- Java's atomic classes are built on top of the hardware compare and swap instruction
- Volatile guarantees visibility across threads but not atomicity for compound operations
- Multiple related variables needing to change together consistently still require a traditional lock

---

## 17. Key Takeaway

1. Atomic operations let a single shared variable be updated safely without any traditional lock at all
2. Java's atomic classes achieve this by building directly on the hardware compare and swap instruction
3. Volatile alone does not make a compound operation like an increment safe under concurrent access
4. The next topic applies compare and swap and atomic operations together in hands on lock free programming exercises
