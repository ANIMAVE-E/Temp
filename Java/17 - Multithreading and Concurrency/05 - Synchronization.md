# Synchronization

*Java › Multithreading and Concurrency*

Source: https://algorithmxlr8.io/languages/java/module-17-multithreading-and-concurrency/synchronization

Threads share their process's heap, exactly as Threads introduced, and that sharing is what makes multithreading useful: threads can cooperate on the same data instead of working in complete isolation. It is also exactly what makes multithreading dangerous, when more than one thread modifies the same mutable data at the same time, the result can be wrong in ways that never show up in single-threaded code.

This topic works through that danger concretely, a **race condition** on a shared counter, then covers the **synchronized** keyword, the tool Java provides to prevent it, and closes with the real performance cost that protection carries.

---

## 1. The Race Condition Problem

A **race condition** happens when two or more threads access the same mutable data at the same time, at least one of them modifying it, and the final outcome ends up depending on the unpredictable timing of exactly how their operations happened to interleave. Run the same program twice and it can produce two different, both wrong, results.

Reading shared data is harmless on its own, and threads that only ever touch their own private local variables can never race, each has an entirely separate call stack. The danger appears specifically when a shared, mutable field gets read, modified, and written back by more than one thread without any coordination between them.

---

## 2. Why It Happens: i++ Is Not Atomic

**count++** reads as a single operation in source code, but it is not one at the level the CPU actually executes. It breaks down into three separate steps: read the current value from memory, add one to that value in a local copy, and write the new value back to memory. An operation is called **atomic** when it behaves as one indivisible step, no other thread can observe it half finished. count++ is the opposite of that, three separate steps another thread can slip in between.

![count++ decomposes into a read step, an increment step, and a write step, not one atomic operation](images/synchronization/1784305976525-789030924.png)

*Any of these three steps can be interrupted by another thread doing the same three steps on the same variable.*

---

## 3. A Concrete Example: Two Threads, One Counter

The program below starts two threads, each incrementing the same shared Counter one hundred thousand times, then waits for both to finish and prints the final count. If increments never interfered with each other, the answer would always be exactly two hundred thousand.

```java
class Counter {
    private int count = 0;

    public void increment() {
        count++;
    }

    public int getCount() {
        return count;
    }
}

public class RaceConditionDemo {
    public static void main(String[] args) throws InterruptedException {
        Counter counter = new Counter();

        Runnable incrementTask = () -> {
            for (int i = 0; i < 100_000; i++) {
                counter.increment();
            }
        };

        Thread t1 = new Thread(incrementTask);
        Thread t2 = new Thread(incrementTask);

        t1.start();
        t2.start();
        t1.join();
        t2.join();

        System.out.println("Final count: " + counter.getCount());
        // Expected 200000, the actual number printed varies between runs
        // and is almost always lower.
    }
}
```

Running this program repeatedly prints a different number nearly every time, and it is essentially always less than two hundred thousand. Some increments from one thread get silently lost when the other thread's read-modify-write sequence overlaps with it, exactly as the three-step breakdown above predicts.

![Two threads each read count as 0, increment their own local copy, then both write back 1, losing one entire increment](images/synchronization/1784305982762-159838086.png)

*Both threads did real work, one increment simply vanished because their steps overlapped.*

> **This Bug Is Silent, Not Crashing**
>
> A race condition on a counter does not throw an exception or print an error, it just quietly produces the wrong number. That makes it far more dangerous in practice than a bug that fails loudly, it can sit in production code for a long time before anyone notices the totals are slightly off.

---

## 4. The synchronized Keyword: Methods

Marking a method **synchronized** makes the JVM acquire a lock before running the method's body and release that lock once the method returns, whether normally or by throwing an exception. For an instance method, the lock acquired is the lock belonging to **this**, the specific object the method was called on.

```java
class Counter {
    private int count = 0;

    public synchronized void increment() {
        count++;
    }

    public synchronized int getCount() {
        return count;
    }
}
```

A **static** method can be synchronized too, there is no **this** in a static context, so the lock acquired is the lock belonging to the **Class object** itself, shared by every call to that static method across the entire program regardless of which instance, if any, is involved.

---

## 5. The synchronized Keyword: Blocks

A **synchronized block** narrows the protection down to exactly the statements that need it, rather than an entire method, and lets code choose exactly which object's lock to acquire instead of always using this. The syntax is **synchronized (lockObject) { ... }**.

```java
class Counter {
    private int count = 0;
    private final Object lock = new Object();

    public void increment() {
        synchronized (lock) {
            count++;
        }
    }

    public int getCount() {
        synchronized (lock) {
            return count;
        }
    }
}
```

> **A Private Lock Object Avoids Surprises**
>
> Synchronizing on this exposes the lock to any external code holding a reference to the same object, that outside code could synchronize on it too and hold it far longer than expected, blocking this class's own methods. A private, dedicated lock field like the one above is only ever touched from inside this class, keeping full control over how long it is held.

---

## 6. Intrinsic Locks (Monitors)

Every object in Java carries its own built-in lock, called an **intrinsic lock** or **monitor**, without needing to create anything extra for it, an object gets one the moment it is constructed. Only one thread can hold a given object's monitor at a time, any other thread that tries to enter a synchronized section guarded by that same object moves to the **BLOCKED** state, exactly the state Thread Lifecycle introduced, and stays there until the lock is released.

![Thread A holds the Counter object monitor while running increment, Thread B wanting the same monitor becomes BLOCKED](images/synchronization/1784305978283-645435898.png)

*This is precisely the BLOCKED transition from the Thread Lifecycle state diagram, now shown with the lock that causes it.*

| Approach | Lock acquired | Typical use |
|---|---|---|
| synchronized instance method | The lock on this | Protecting all of an object's state with one simple rule |
| synchronized static method | The lock on the Class object | Protecting static, class-level shared state |
| synchronized (lockObject) block | Whichever object is named | Protecting only a specific critical section, often with a private lock field |

> **Intrinsic Locks Are Reentrant**
>
> A thread that already holds an object's lock can enter another synchronized section guarded by the same lock without blocking on itself, this is called a reentrant lock. A synchronized method calling another synchronized method on the same object works correctly for exactly this reason.

---

## 7. How Synchronization Fixes the Race Condition

Wrapping count++ inside a synchronized method or block forces its three steps, read, increment, write, to run as one uninterrupted unit as far as every other thread can tell. No other thread guarded by the same lock can enter that section while one thread is in the middle of it, so the lost-update interleaving from Section 3 becomes impossible.

Rerunning the exact same driver code from Section 3, two threads each calling increment() one hundred thousand times, but now calling the synchronized version of Counter, prints **Final count: 200000** reliably, every single run.

![The unsynchronized counter produces a varying, usually too low, final count, the synchronized version prints 200000 every run](images/synchronization/1784305979804-573145508.png)

*Same driver code, same two threads, the only change is the synchronized keyword on the shared method.*

---

## 8. The Performance Cost of Synchronization

Synchronization is not free. When a thread is BLOCKED waiting for a lock, it is not doing any useful work, and unblocking it involves the operating system's scheduler, real overhead beyond just the CPU time the critical section itself needs. A synchronized section, however small, also serializes execution, exactly one thread runs it at a time, directly working against the parallelism benefit Threads introduced as one of multithreading's main reasons to exist.

The usual guidance is to keep synchronized sections as small as possible, covering only the actual shared mutable state that needs protecting, and nothing else. A method that does significant unrelated work before or after touching shared state should synchronize only the part that touches it, using a synchronized block rather than marking the entire method synchronized.

![Synchronizing an entire method serializes all of it, synchronizing only the critical section leaves the rest free to run in parallel](images/synchronization/1784305981298-695070091.png)

*Smaller locked sections mean less time other threads spend BLOCKED and more real parallel work getting done.*

| Guideline | Why it matters |
|---|---|
| Synchronize only the critical section | Leaves the rest of the method free to run in parallel across threads |
| Use a small, private lock object | Prevents unrelated code from contending on, or accidentally holding, the same lock |
| Avoid slow work, like I/O, inside a synchronized section | A thread holding the lock during slow work makes every other thread wait that much longer |

> **Different Objects Mean Different Locks**
>
> Synchronizing an instance method only protects against threads calling it on that same instance. Two threads calling synchronized methods on two different Counter objects never block each other at all, and still cannot race on each other's separate state, since that state is not actually shared. Synchronization only helps when the lock in question genuinely matches the data being protected.

---

## 9. Key Takeaways

- A **race condition** happens when multiple threads read and modify the same shared mutable data without coordination, producing a result that depends on unpredictable timing.
- **count++** is not atomic, it is a read step, an increment step, and a write step, which is exactly why two threads incrementing the same counter can lose updates.
- **synchronized** on a method or block makes the JVM acquire a lock before entering and release it on exit, ensuring only one thread runs that section at a time.
- Every object has a built-in **intrinsic lock**, a thread waiting for one already held moves to the **BLOCKED** state from Thread Lifecycle.
- Correct synchronization fixes the lost-update problem entirely, but it carries a real performance cost, keeping locked sections small preserves as much parallelism as possible.
