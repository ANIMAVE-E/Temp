# Race Conditions and Critical Sections

*Master Concurrent Interview › Concurrency Fundamentals*

Source: https://algorithmxlr8.io/concurrency/race-conditions-and-critical-sections

*Imagine you are reviewing a bug report for an online banking application. A customer swears their account balance is wrong after two transfers landed within the same second. Nothing in the code looks broken when you read it top to bottom since every line does exactly what it says and every individual transfer function works perfectly when you test it alone. The bug only appears when two threads run that same balance update function at almost the exact same instant. One update quietly disappears as if it never happened. This single scenario is the race condition which is one of the most feared and most common bugs in all of concurrent programming and by the end of this topic you will know exactly why it happens and exactly which piece of code you must protect to stop it.*

![Two threads both reading a balance of one hundred then writing their own updated value where the second write silently overwrites and loses the first thread's update](../images/race-conditions-and-critical-sections/1788103427896-311867192.png)

---

## 1. What Is A Race Condition

A race condition occurs when the correctness of a program depends on the relative timing or ordering of multiple threads accessing shared data. If the threads happen to run in one order the result is correct and if they happen to run in a different order the result is wrong.

The word race captures exactly what is happening. Multiple threads are racing to read and write the same piece of shared state and whichever thread happens to finish last simply overwrites whatever came before it without knowing another thread was even involved.

> 💡 **Definition**
> 
> A race condition is a flaw where the correctness of a program depends on the unpredictable timing or interleaving of multiple threads accessing shared data.

---

## 2. What Is A Critical Section

A critical section is the specific region of code that reads or writes shared data in a way that can produce a race condition if more than one thread executes it at the same time.

Identifying the critical section correctly is the single most important skill in this entire topic. Protecting too little code leaves the race condition intact and protecting too much code needlessly slows the program down for no safety benefit.

> 💡 **Definition**
> 
> A critical section is the exact block of code accessing shared state that must never be executed by more than one thread at the same time in order to keep that shared state correct.

![A critical section guarded by an entry check that only allows one thread through at a time followed by an exit that releases access for the next waiting thread](../images/race-conditions-and-critical-sections/1788103429790-466590149.png)

---

## 3. Granularity Of A Critical Section

A critical section can be as small as a single line updating one counter or as large as an entire function touching several related fields that all need to stay consistent with each other.

Choosing the right size matters a great deal. Wrapping too little code inside the protected region leaves part of the race condition exposed while wrapping too much code turns every thread into a single file queue waiting its turn even for work that never actually needed to be serialized.

---

## 4. The Core Difference In One Sentence

A race condition is the bug that can happen. A critical section is the piece of code you protect to stop it from happening.

Every race condition traces back to some critical section that was left unprotected. Finding that exact critical section is usually more than half the work of fixing the bug.

---

## 5. A Classic Example The Lost Update

Picture a bank balance stored as a single shared integer starting at one hundred. Thread A wants to add ten and Thread B wants to add five and both threads run their update at almost the same moment.

**java**

```java
int balance = readBalance();       // both threads read 100
int updated = balance + amount;    // A computes 110, B computes 105
writeBalance(updated);             // whichever write happens last wins
```

*The three step read modify write pattern where the last write silently overwrites the other*

Both threads read the same starting value of one hundred before either of them writes anything back. Whichever thread writes last determines the final balance and the other thread's entire update simply vanishes.

---

## 6. Visualizing The Interleaving

Seeing the exact order these four steps can interleave in makes the bug far easier to spot than reading the code alone.

![A timeline showing Thread A reading then Thread B reading then Thread A writing and finally Thread B writing which is exactly the interleaving that causes the lost update](../images/race-conditions-and-critical-sections/1788103428874-894528621.png)

Notice that neither thread did anything individually wrong. Each one correctly read a value added its amount and wrote the result back. The bug exists entirely in the gap between the read and the write where another thread was allowed to sneak in.

---

## 7. Why Order Matters

If Thread A had fully finished its read modify write sequence before Thread B ever started reading the final balance would correctly land at one hundred and fifteen with both updates preserved.

The exact same two threads running the exact same code can produce a correct result on one execution and a wrong result on the very next execution depending entirely on how the operating system happens to schedule them that particular time.

> **Practical Note**
> 
> A race condition bug can pass a thousand test runs and then appear once in production under real load. Timing dependent bugs are notoriously unreliable to reproduce on demand.

---

## 8. Race Condition Vs Data Race

These two terms sound similar but a data race has a stricter technical definition in most languages. A data race specifically means two threads access the same memory location at the same time with at least one of them writing and with no synchronization between them at all.

![A data race involving two threads touching the same memory with zero synchronization leading to undefined behavior compared with a race condition that is properly synchronized but still order dependent and produces a wrong result rather than undefined behavior](../images/race-conditions-and-critical-sections/1788103431427-345863397.png)

A race condition can technically exist even with proper locking in place if the logic itself is still order dependent in a way that produces the wrong answer. A data race on the other hand is specifically about missing synchronization and in languages like C++ it is formally classified as undefined behavior.

| Property | Race Condition | Data Race |
|---|---|---|
| Synchronization present | Can exist either way | Always absent by definition |
| Outcome | Wrong but defined result | Undefined behavior in languages like C++ |
| Fix | Reorder or protect the logic | Add synchronization or an atomic type |

---

## 9. Check Then Act Race Conditions

A subtler variant of this same bug happens whenever a thread checks a condition and then acts on it separately with another thread able to change that condition in the gap between the check and the act.

**java**

```java
if (!cache.containsKey(key)) {
    cache.put(key, computeExpensiveValue());
}
```

*Two threads both passing the check before either one performs the act leading to duplicate expensive work or lost data*

Two threads can both see the key missing during the check and both proceed to compute and insert their own value wasting work at best and silently overwriting each other's result at worst.

---

## 10. Compound Actions And Why They Need Special Care

Any operation that is actually made up of more than one underlying step even if it reads like one line of code is a compound action and every compound action touching shared state is a candidate critical section.

A single expression like count plus plus looks atomic to the eye but actually expands into a separate read a separate addition and a separate write underneath which is exactly why it needs the same protection as any obviously multi step block of code.

---

## 11. Identifying A Critical Section In Real Code

The fastest way to spot a critical section is to look for any place where a shared variable is read modified and then written back based on that read. This exact pattern is the classic sign a critical section is present.

- Any increment or decrement of a shared counter such as count plus plus
- Any check then act sequence such as checking if a collection is empty before adding to it
- Any read of a shared field followed later by a write derived from that same read
- Any update to more than one related shared field that must stay consistent with each other

---

## 12. Protecting A Critical Section With A Lock

The standard fix is wrapping the critical section in a mutual exclusion lock so only one thread can execute that exact block of code at a time forcing every other thread to wait its turn.

![Thread A acquiring a lock before entering the critical section while Thread B waits for that same lock to be released before it can enter](../images/race-conditions-and-critical-sections/1788103430542-354070280.png)

**java**

```java
synchronized (balanceLock) {
    int balance = readBalance();
    writeBalance(balance + amount);
}
```

*Wrapping the entire read modify write sequence inside one lock so no other thread can interleave in the middle*

The key detail here is that the entire read modify write sequence sits inside one single lock. Locking only the read or only the write and leaving a gap in between would not fix anything at all.

---

## 13. Why Locks Alone Are Not Automatic Safety

A lock only protects the code that actually uses it. If one part of the program forgets to acquire the same lock before touching the shared variable that unprotected access can still race with everything else regardless of how carefully the rest of the code was written.

This is exactly why a single missed synchronized block anywhere in a large codebase can quietly reintroduce the exact same bug that every other access point was carefully protected against.

---

## 14. The Cost Of Over Locking

Wrapping far more code than necessary inside a single lock is a common overcorrection once a team has been burned by a race condition once. Every thread now has to wait in line even for work that never actually touches the contested shared state.

A well designed critical section is kept as small as correctness allows since the goal is never to eliminate concurrency altogether but only to serialize the exact handful of operations that genuinely cannot safely overlap.

---

## 15. Volatile Variables Are Not Enough

A common beginner mistake is reaching for a volatile field expecting it to fix a race condition. Volatile only guarantees that a written value becomes visible to other threads promptly and it does nothing to make a compound read modify write sequence atomic.

**java**

```java
private volatile int count = 0;
count++; // still a race even though count is volatile
```

*Volatile guarantees visibility but never guarantees atomicity for a compound operation like this*

Fixing this exact mistake requires either a real lock or an atomic type since visibility and atomicity are two completely separate guarantees that solve two completely different problems.

---

## 16. Atomic Operations As An Alternative

Some languages provide atomic operations that perform an entire read modify write sequence as one indivisible hardware level step removing the need for an explicit lock entirely for simple cases like counters.

![Two threads both calling an atomic increment operation on the same counter where the hardware guarantees a correct final result without needing an explicit lock](../images/race-conditions-and-critical-sections/1788103432211-64946779.png)

**java**

```java
AtomicInteger counter = new AtomicInteger(0);
counter.incrementAndGet();
```

*An atomic increment that cannot be interrupted midway by another thread*

Atomic operations are typically faster than a full lock for simple cases because they avoid the overhead of actually blocking a thread and instead rely on special hardware instructions that guarantee correctness.

---

## 17. Real World Example Bank Account Balance

The opening scenario of this topic is not a hypothetical exaggeration. Early or poorly reviewed financial software has genuinely lost money this exact way when two concurrent transfers both read the same starting balance before either one wrote back its result.

This is precisely why every serious financial system either wraps balance updates in strict locking or uses database level transactions with proper isolation guarantees instead of trusting application code to get the timing right on its own.

---

## 18. Real World Example Counter In A Web Server

A web server tracking how many requests it has handled with a simple shared counter is one of the most common places this exact bug shows up in practice since every incoming request runs on its own thread touching that same counter.

Under light traffic this bug can go completely unnoticed for months because two requests rarely land at the exact same instant. Under heavy traffic the exact same code can start undercounting requests noticeably and consistently.

---

## 19. Why Race Conditions Are Hard To Reproduce

The timing window where two threads actually collide is often measured in nanoseconds so most executions never hit it even though the flawed code path exists every single time the program runs.

This is exactly why race conditions are infamous for disappearing the moment a developer adds a debug print statement or attaches a debugger since either one changes the timing just enough to avoid the exact interleaving that triggered the bug.

> **Interview Tip**
> 
> If asked why a bug only appears in production under load and never locally race conditions triggered by timing differences under real concurrency are one of the strongest possible answers.

Financial systems and inventory systems are two of the domains where this class of bug carries the highest real cost which is exactly why both domains lean so heavily on database transactions and strict locking rather than trusting timing to work out on its own.

---

## 20. Tools For Detecting Race Conditions

Specialized tools exist precisely because race conditions are so hard to catch through manual testing alone. These tools work by instrumenting memory access rather than relying on luck to trigger the exact bad timing.

- Thread sanitizers instrument every shared memory access and flag any pair of accesses that were not properly synchronized
- Static analysis tools scan source code for common patterns known to cause race conditions without ever running the program
- Stress testing tools deliberately run many threads under heavy load to increase the odds of hitting a rare timing window

---

## 21. Common Mistakes Engineers Make

- Locking only part of a read modify write sequence and leaving a gap where the race can still happen
- Assuming a bug that never appears in local testing does not exist simply because it is timing dependent
- Using a plain variable increment on a shared counter without any atomic operation or lock protecting it
- Forgetting to apply the same lock consistently everywhere a shared variable is touched throughout a large codebase

---

## 22. How Different Languages Handle This

Java provides both the synchronized keyword and a rich java.util.concurrent.atomic package specifically for solving exactly this class of problem without needing hand written locking logic.

C++ requires explicit use of std::mutex or atomic types from its standard library and touching shared memory without either one is formally classified as undefined behavior by the language specification itself.

Python's global interpreter lock happens to prevent many classic race conditions on simple operations by accident though this protection disappears the moment more than one operation needs to happen together as a single logical unit.

> **Coming Later**
> 
> Exactly how Python's global interpreter lock changes which race conditions are and are not possible gets its own dedicated explanation in the Python section of this course.

Go leans on its own preferred idiom of sharing memory only by communicating through channels rather than direct shared variables which sidesteps a large fraction of classic race conditions by design rather than by discipline.

Stress testing catches far more real bugs than any other approach here since it does not rely on guessing where the race lives ahead of time and instead simply increases the odds that a rare timing window actually gets hit during a test run.

---

## 23. Why Interviewers Test This On Purpose

This is one of the single most commonly asked concurrency interview questions because it tests whether a candidate can reason precisely about what happens when two threads interleave rather than only reciting a memorized definition.

A strong candidate does not just define the term correctly since they can also point to the exact critical section in a piece of sample code and explain precisely how to fix it with minimal changes.

---

## 24. How To Explain This Cleanly In An Interview

1. Define a race condition as correctness depending on unpredictable thread timing or ordering
2. Define a critical section as the exact code region that must run one thread at a time
3. Walk through a concrete read modify write example such as a shared counter or bank balance
4. Name at least one fix such as a lock or an atomic operation and explain why it works

---

## 25. Common Misconceptions

- A race condition is not the same thing as a data race even though the two terms are frequently used interchangeably
- Passing every local test run does not prove a piece of concurrent code is free of race conditions
- A lock only protects the exact code wrapped inside it and not the shared variable everywhere else it is touched
- Atomic operations solve simple single variable races but do not automatically solve races involving multiple related variables

---

## 26. Quick Practice Questions

Try answering each of these before continuing to the next topic in this course.

1. Why can two individually correct threads still produce a wrong final result when run together
2. What is the exact difference between a race condition and a data race
3. Why must an entire read modify write sequence sit inside one single lock rather than two separate locks
4. Why do race conditions often disappear the moment a debugger is attached

> 💡 **Self Check**
> 
> If you can answer all four of these questions confidently in your own words you have genuinely internalized this topic rather than just memorized its definitions.

---

## 27. Key Terminology Recap

- A race condition is a bug where correctness depends on unpredictable thread timing or ordering
- A critical section is the exact code region that must be executed by only one thread at a time
- A data race is the stricter case of two threads touching the same memory with zero synchronization at all
- Locks and atomic operations are the two most common tools for protecting a critical section

---

## 28. Key Takeaway

1. Race conditions come from unprotected critical sections where shared state is read modified and written back
2. Protecting the entire read modify write sequence in one lock or atomic operation is what actually fixes the bug
3. Race conditions are timing dependent which makes them notoriously hard to reproduce and test for directly
4. Correctly identifying the critical section is usually more than half the work of fixing a race condition
