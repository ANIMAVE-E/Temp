# volatile

*Java › Multithreading and Concurrency*

Source: https://algorithmxlr8.io/languages/java/module-17-multithreading-and-concurrency/volatile

Synchronization solved a specific problem, a multi-step operation like count++ being interrupted halfway by another thread. There is a second, entirely different problem multithreaded code runs into: one thread writing a value and another thread simply never seeing that write happen at all.

This topic covers that **visibility problem**, the **volatile** keyword Java provides to solve it, and, just as importantly, exactly where volatile's guarantee stops, since mistaking it for a full replacement for synchronized is one of the most common concurrency bugs in real Java code.

---

## 1. The Visibility Problem

Consider a plain boolean field one thread writes and another thread only reads, with no compound operation anywhere in sight, nothing that looks like the read-modify-write pattern Synchronization covered. It seems like there is nothing left to go wrong. There is: the reading thread is not guaranteed to ever see the write, even long after it happened.

This is the **visibility problem**, and it is a genuinely different issue from the **atomicity problem** synchronized solves. Atomicity is about a multi-step operation being interrupted midway by another thread. Visibility is about whether a single, already-completed write is even observable to another thread at all.

---

## 2. Why Visibility Fails: CPU Caches and Reordering

Modern CPUs give each core its own small, fast **cache**, sitting between that core and the slower, shared **main memory**. Writing a variable does not necessarily reach main memory right away, it can sit in the writing core's cache for a while first, for performance reasons entirely outside a program's control. A thread running on a different core, reading its own cached copy of that same variable, can go on seeing the old value long after the write actually happened.

![Thread A writes flag = true into its own core cache, Thread B keeps reading a stale false from its own cache](images/volatile/1784306103971-669515708.png)

*The write is not lost, it simply has not reached the memory Thread B is actually reading from yet.*

The compiler adds a second version of the same problem. Without any indication that a field can change concurrently, the JIT compiler is legally permitted to treat a loop like **while (!flag) { }** as reading a value that never changes within the loop, and optimize that read to happen exactly once, outside the loop entirely. If another thread sets flag afterward, this thread's loop can, in principle, never exit.

![The compiler treats an ordinary field as loop-invariant and hoists its read outside the loop, so the loop can run forever](images/volatile/1784306106759-257338785.png)

*This is real, documented JVM behavior for ordinary fields, not a hypothetical worst case.*

> **Visibility Bugs Are Notoriously Hard to Reproduce**
>
> A busy-wait loop like this one can appear to work perfectly in casual testing and only fail unpredictably under specific JIT optimization levels or hardware, which is exactly why relying on an ordinary field for cross-thread signaling is dangerous even when it seems to work locally.

---

## 3. The volatile Keyword's Guarantee

Declaring a field **volatile** tells the JVM two things: every write to that field must go straight to main memory instead of staying in a core's local cache, and every read of it must come straight from main memory instead of a possibly stale cached copy. It also disables the compiler's freedom to hoist or reorder accesses to that field the way Section 2 described.

```java
class SignalHolder {
    private volatile boolean flag = false;

    public void raise() {
        flag = true;
    }

    public boolean isRaised() {
        return flag;
    }
}
```

![A write to a volatile field goes straight to main memory, a read of it always comes from main memory, guaranteeing visibility](images/volatile/1784306108873-336277930.png)

*This single guarantee, visibility of the latest write, is the entirety of what volatile provides.*

---

## 4. volatile vs synchronized: Two Different Problems

Both keywords touch the memory visibility problem, but **synchronized** solves a strictly larger problem than **volatile** does. A synchronized section guarantees both visibility and **atomicity**, mutual exclusion, only one thread runs it at a time. volatile guarantees visibility alone, for individual reads and writes of that one field, and nothing about mutual exclusion at all.

![volatile guarantees visibility only, synchronized guarantees visibility together with atomicity and mutual exclusion](images/volatile/1784306111093-208090441.png)

*synchronized is strictly stronger, at the cost of the performance discussed in the previous topic.*

| Capability | volatile | synchronized |
|---|---|---|
| Guarantees visibility of the latest write | Yes | Yes |
| Guarantees atomicity of compound operations | No | Yes |
| Can block a thread waiting for a lock | No, never blocks | Yes, a contending thread becomes BLOCKED |
| Relative performance cost | Low, no lock is acquired | Higher, involves acquiring and releasing a monitor |

> **volatile Never Blocks**
>
> Reading or writing a volatile field never puts a thread into the BLOCKED state Thread Lifecycle covered, there is no lock to wait for. That is exactly why volatile is cheaper than synchronized, and exactly why it cannot provide mutual exclusion, there is nothing enforcing that only one thread touches the field at a time.

---

## 5. Why volatile Alone Does Not Fix i++

It is tempting to assume volatile fixes the exact race condition Synchronization demonstrated, since that problem also involved threads not seeing each other's work. It does not. Marking count volatile guarantees every read sees the latest write, but count++ is still three separate steps, read, increment, write, and volatile does nothing to stop two threads from performing those three steps interleaved.

```java
class VolatileCounter {
    private volatile int count = 0;

    public void increment() {
        count++; // still a read, then a local increment, then a write
    }

    public int getCount() {
        return count;
    }
}

// Running the exact same two-thread, one hundred thousand iteration
// driver from Synchronization against VolatileCounter still prints
// a Final count below 200000, just as unpredictably as the
// unsynchronized version did.
```

![Both threads correctly read the freshest value, 5, thanks to volatile, but both still write back the same 6, losing an update](images/volatile/1784306115469-575789400.png)

*Fresh reads did not save this, the gap between reading and writing is still completely unprotected.*

> **volatile Fixes Staleness, Not Races**
>
> Every individual read of a volatile field is guaranteed fresh. That says nothing about what happens between a thread's read and its later write. count++, count += 1, and any other read-modify-write sequence need synchronized, or one of the atomic classes in java.util.concurrent.atomic like AtomicInteger, not volatile, to be safe under concurrent access.

---

## 6. Real Use Case: A Boolean Flag for Signaling

volatile fits perfectly when a variable involves only simple, independent reads and writes, never a compound operation, and the classic example is a boolean flag one thread uses to signal another to stop. A worker thread repeatedly checks the flag in its loop condition, and a controlling thread flips it once to request a clean shutdown.

```java
class Worker implements Runnable {
    private volatile boolean running = true;

    public void stop() {
        running = false;
    }

    @Override
    public void run() {
        while (running) {
            // repeated work goes here
        }
        System.out.println("Worker stopped cleanly");
    }
}

public class SignalingDemo {
    public static void main(String[] args) throws InterruptedException {
        Worker worker = new Worker();
        Thread t = new Thread(worker);
        t.start();

        Thread.sleep(100);
        worker.stop();
        t.join();
    }
}
```

![main writes the volatile running flag to false, the worker thread's very next loop check reads it and exits cleanly](images/volatile/1784306113354-214785258.png)

*Without volatile here, this loop is exactly the kind Section 2 showed can run forever under JIT optimization.*

---

## 7. When to Reach for volatile vs synchronized

The deciding question is whether the shared variable ever needs a **compound** operation, anything that reads its current value and depends on it while writing a new one. A plain assignment or a plain read is not compound, incrementing, appending, or a check-then-act sequence like checking a value before deciding whether to change it, is.

| Situation | Reach for |
|---|---|
| A single flag one thread sets and another only reads, like a shutdown signal | volatile |
| A counter incremented by multiple threads | synchronized, or AtomicInteger from java.util.concurrent.atomic |
| A larger block of related shared state that must change together consistently | synchronized |
| A value read constantly but only written rarely by one thread | volatile |

> **The Atomic Classes Are Worth Knowing About**
>
> java.util.concurrent.atomic.AtomicInteger and its relatives provide atomic increment, compare-and-swap, and similar operations without the overhead of acquiring a full lock. They exist for precisely the gap between what volatile can guarantee and what a full synchronized block costs.

---

## 8. Key Takeaways

- The **visibility problem**, one thread's write not being seen by another due to CPU caching or compiler optimizations, is distinct from the **atomicity problem** synchronized solves.
- **volatile** guarantees every read of a field sees the most recent write, forcing writes to main memory and disabling unsafe compiler reordering of accesses to that field.
- volatile provides **visibility only**, it never provides atomicity or mutual exclusion, and unlike synchronized it never blocks a thread.
- count++ on a volatile field is still unsafe under concurrent access, volatile does nothing to protect the gap between reading a value and writing a new one back.
- The clearest real use case for volatile is a simple signaling flag, like a boolean a worker thread checks to know when to stop, where only single, independent reads and writes are ever involved.
- Compound operations on shared state need synchronized, or a purpose-built class from java.util.concurrent.atomic, volatile alone is never enough for them.
