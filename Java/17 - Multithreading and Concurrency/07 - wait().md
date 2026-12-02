# wait()

*Java › Multithreading and Concurrency*

Source: https://algorithmxlr8.io/languages/java/module-17-multithreading-and-concurrency/wait

Thread Lifecycle introduced WAITING as one of a thread's six possible states, without showing what actually puts a thread there. **Object.wait()** is the most direct way: a method every object in Java carries, that pauses the calling thread until another thread wakes it back up.

This topic covers wait's two hard rules, that it must be called while holding the object's lock and that it releases that lock while paused, then builds a real producer-consumer example around it, one this module's next topic, notify(), goes on to complete.

---

## 1. What wait() Does

**wait()** is defined on **Object**, not Thread, which lines up directly with Synchronization's point that every object carries its own intrinsic lock. Calling **obj.wait()** pauses the calling thread and moves it into the **WAITING** state from Thread Lifecycle, where it stays until another thread calls **obj.notify()** or **obj.notifyAll()** on that same object, the subject of this module's very next topic.

wait() also has two overloads that accept a timeout, **wait(long millis)** and **wait(long millis, int nanos)**, placing the thread in **TIMED_WAITING** instead, exactly mirroring the distinction Thread Lifecycle drew between those two states. Every form of wait() declares a checked **InterruptedException**, since a waiting thread can also be woken early by an interrupt.

---

## 2. Why wait() Must Be Called Inside a synchronized Block

wait() only makes sense for a thread that already owns the object's monitor, the exact intrinsic lock Synchronization introduced. Calling it from outside a synchronized section on that same object, without holding its lock at all, throws **IllegalMonitorStateException**, an unchecked exception, at the moment wait() is called.

![Calling wait on an object without first holding its lock throws IllegalMonitorStateException immediately](images/wait/1784306234857-837494290.png)

*This is a runtime check, the compiler does not catch a missing synchronized block around a wait call.*

```java
public class WaitOutsideSync {
    public static void main(String[] args) throws InterruptedException {
        Object lock = new Object();
        lock.wait(); // throws IllegalMonitorStateException: this thread never
                     // acquired lock's monitor, there is no synchronized block here
    }
}
```

> **InterruptedException vs IllegalMonitorStateException**
>
> These are easy to mix up. InterruptedException is checked and expected, it signals a normal interruption while waiting. IllegalMonitorStateException is unchecked and always a programming mistake, it means wait() was called without holding the object's lock in the first place.

---

## 3. Releasing the Lock While Waiting

The moment a thread calls wait(), it gives up the object's lock entirely, not just its turn to run. This is what separates wait() from **Thread.sleep()**: sleep() pauses a thread without releasing any lock it currently holds, wait() releases the lock as the very first thing it does.

![A thread holding the lock inside a synchronized section calls wait, releases the lock, and becomes WAITING](images/wait/1784306233077-430175909.png)

*Releasing the lock is not optional, it is the entire reason wait exists as a separate mechanism from sleep.*

Releasing the lock is essential, not incidental. If a waiting thread kept holding the lock, no other thread could ever enter a synchronized section on that same object to change the condition being waited on, or to call notify(). The waiting thread would then wait forever, holding the exact lock any thread would need to wake it. When the thread is eventually woken, it must **reacquire** the lock before wait() actually returns, briefly competing for it like any other thread would.

---

## 4. A Real Use Case: Producer-Consumer Setup

The classic use case for wait() is a **producer-consumer** setup: one thread adds items to a shared, bounded buffer, another thread removes them, and neither should proceed when the buffer cannot support the operation, full for a producer, empty for a consumer.

```java
import java.util.LinkedList;
import java.util.Queue;

class SharedBuffer {
    private final Queue<Integer> queue = new LinkedList<>();
    private final int capacity;

    public SharedBuffer(int capacity) {
        this.capacity = capacity;
    }

    public synchronized void put(int value) throws InterruptedException {
        while (queue.size() == capacity) {
            wait();
        }
        queue.add(value);
        System.out.println("Produced: " + value);
        // A consumer that is currently waiting needs to be woken up here.
        // notify() and notifyAll(), covered in the very next topic, are
        // exactly the missing piece that completes this method.
    }

    public synchronized int take() throws InterruptedException {
        while (queue.isEmpty()) {
            wait();
        }
        int value = queue.remove();
        System.out.println("Consumed: " + value);
        return value;
    }
}
```

![A producer and a consumer thread share one bounded buffer, put waits while it is full, take waits while it is empty](images/wait/1784306236365-430486898.png)

*Both methods are synchronized on the same SharedBuffer instance, so they share one lock and one set of waiters.*

> **This Example Is Not Finished Yet, On Purpose**
>
> As written, a consumer that calls take() on an empty buffer calls wait() and genuinely waits forever, nothing in this topic has any way to wake it back up. That missing piece is notify() and notifyAll(), which the next topic adds to put() and take() to complete this exact producer-consumer example.

![The consumer calls wait and releases the lock, freeing the producer to acquire it and add an item, though nothing wakes the consumer yet](images/wait/1784306239455-150065310.png)

*This is exactly the lock-release behavior Section 3 covered, shown as an actual sequence between two threads.*

---

## 5. Spurious Wakeups: Why a Loop, Not an if

Both put() and take() above check their condition with a **while** loop, not a single **if**, and that choice is not stylistic. The Java specification permits a waiting thread to wake up occasionally with no notify() call behind it at all, a **spurious wakeup**, and even a wakeup caused by a genuine notify() can find the condition already false again by the time this thread reacquires the lock, because some other thread got there first.

![An if check assumes the condition holds after waking and can proceed incorrectly, a while check rechecks and waits again if needed](images/wait/1784306237916-278065085.png)

*A while loop treats every wakeup as only a suggestion to recheck, never as proof the condition is now true.*

```java
// wrong: assumes waking up means the condition is now satisfied
public synchronized int takeWrong() throws InterruptedException {
    if (queue.isEmpty()) {
        wait();
    }
    return queue.remove(); // can still throw if the queue is empty again
}

// correct: rechecks the actual condition after every wakeup
public synchronized int takeRight() throws InterruptedException {
    while (queue.isEmpty()) {
        wait();
    }
    return queue.remove();
}
```

> **Always wait() in a Loop**
>
> This rule has no exceptions: any code calling wait() should recheck its condition in a while loop immediately after wait() returns, every single time, regardless of how unlikely a spurious wakeup or a beaten-to-it race seems. It costs one extra condition check and prevents an entire category of rare, hard to reproduce bugs.

---

## 6. wait() vs sleep(): A Quick Comparison

wait() and sleep() both pause the current thread, and both declare InterruptedException, which is often exactly what causes them to get confused. Everything else about them differs.

| Aspect | wait() | Thread.sleep() |
|---|---|---|
| Defined on | Object, an instance method | Thread, a static method |
| Requires holding a lock to call | Yes, throws IllegalMonitorStateException otherwise | No lock needed at all |
| Releases locks it holds while paused | Yes, releases the object's lock immediately | No, keeps holding any locks the whole time |
| What wakes it | notify(), notifyAll(), a timeout if given one, or an interrupt | The specified time elapsing, or an interrupt |
| Typical use | Waiting for another thread to change some shared condition | Pausing execution for a fixed amount of time |

---

## 7. Key Takeaways

- **wait()** is defined on Object, calling it pauses the current thread and moves it to the **WAITING** state, or **TIMED_WAITING** with a timeout, until notify() or notifyAll() wakes it.
- wait() must be called while holding the object's lock, inside a synchronized method or block, calling it otherwise throws **IllegalMonitorStateException**.
- Unlike Thread.sleep(), wait() **releases the lock** it was called under while paused, and reacquires it before returning, which is what lets other threads make progress and eventually wake it.
- A producer-consumer setup is the classic real use case, a consumer waits while a shared buffer is empty, a producer waits while it is full, this topic builds that structure without yet completing it.
- **Spurious wakeups** mean wait() must always sit inside a while loop rechecking its actual condition, never an if that assumes waking up proves the condition is true.
- This module's next topic, notify(), adds the missing piece: waking a thread that is sitting in wait(), which is exactly what completes the producer-consumer example started here.
