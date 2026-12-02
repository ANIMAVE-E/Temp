# Thread Lifecycle

*Java › Multithreading and Concurrency*

Source: https://algorithmxlr8.io/languages/java/module-17-multithreading-and-concurrency/thread-lifecycle

Creating a thread and starting it, as the last two topics covered, is only the beginning of its life. Between the moment a Thread object is constructed and the moment its run method finishes, the JVM tracks it moving through a small, fixed set of states.

This topic walks through all six states Java defines for a thread, what causes it to move from one to the next, and how to actually observe a thread's current state with **Thread.getState()**.

---

## 1. The Thread.State Enum

Java represents a thread's current status with **Thread.State**, a nested enum with exactly six constants: **NEW**, **RUNNABLE**, **BLOCKED**, **WAITING**, **TIMED_WAITING**, and **TERMINATED**. Every thread is in exactly one of these six states at any given moment, and calling **getState()** on a Thread object returns whichever one currently applies.

![The six Thread.State values and the calls that move a thread between them](images/thread-lifecycle/1784305832860-892102900.png)

*Every arrow in this diagram corresponds to a specific method call or event covered in the sections below.*

| State | How a thread enters it | How a thread leaves it |
|---|---|---|
| NEW | A Thread object is constructed with new | start() is called |
| RUNNABLE | start() is called, or a wait finishes | The thread needs a held lock, calls wait or join, or run completes |
| BLOCKED | The thread needs an intrinsic lock another thread currently holds | The lock becomes available and this thread acquires it |
| WAITING | The thread calls wait() or join() with no timeout | Another thread calls notify or notifyAll, or the joined thread finishes |
| TIMED_WAITING | The thread calls sleep, or wait or join with a timeout | The specified time elapses, or the thread is notified early |
| TERMINATED | The run() method completes, normally or via an uncaught exception | Never, a terminated thread cannot be restarted |

---

## 2. NEW and RUNNABLE

A Thread object is in the **NEW** state from the moment it is constructed until **start()** is actually called on it. In this state, no thread of execution exists yet at all, it is only a plain Java object sitting in memory describing work that has not begun.

Calling start() moves the thread to **RUNNABLE**. Somewhat surprisingly, Java uses this one state to cover two genuinely different situations: a thread that is **actually executing** on a CPU core right now, and a thread that is **ready and waiting** for the OS scheduler to give it a turn. The JVM has no direct visibility into which of those two a RUNNABLE thread is in at any instant, so it does not attempt to report them separately.

```java
public class NewThenRunnable {
    public static void main(String[] args) {
        Thread worker = new Thread(() -> System.out.println("running"));
        System.out.println(worker.getState()); // NEW

        worker.start();
        // Somewhere very shortly after this line, worker becomes RUNNABLE
    }
}
```

> **There Is No RUNNING State**
>
> A common assumption is that Java must distinguish an actively executing thread from one merely ready to run. It does not, both are reported as RUNNABLE. Whether a RUNNABLE thread happens to be on a CPU core right this instant is an operating system scheduling detail the JVM deliberately does not expose.

---

## 3. BLOCKED: Waiting for a Lock

A thread enters **BLOCKED** when it tries to enter a piece of code protected by an intrinsic lock, a synchronized method or block, and that lock is currently held by a different thread. It stays BLOCKED until the lock becomes available and the JVM grants it ownership, at which point it returns to RUNNABLE.

![Thread A holds a shared lock while running inside a synchronized section, Thread B wanting the same lock is BLOCKED](images/thread-lifecycle/1784305834766-274217669.png)

*The next topic, Synchronization, covers exactly what intrinsic locks are and why code needs them.*

```java
class SharedResource {
    synchronized void access() {
        try {
            Thread.sleep(1000);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
}

// If two threads both call access() on the same SharedResource instance,
// whichever thread does not get the lock first reports getState() as BLOCKED
// until the first thread's synchronized call finishes.
```

This state is a direct preview of the next topic. **Synchronization** explains exactly why code needs an intrinsic lock in the first place, and BLOCKED is simply what a thread's state looks like while it waits its turn for one.

---

## 4. WAITING and TIMED_WAITING

A thread enters **WAITING** when it calls **Object.wait()** with no timeout, or **Thread.join()** with no timeout, in both cases it pauses indefinitely until some other thread produces the specific event it is waiting for, a notification or the joined thread finishing. There is no automatic wakeup, if that event never happens, the thread waits forever.

**TIMED_WAITING** is the same idea with a deadline attached. **Thread.sleep(ms)**, **wait(ms)**, and **join(ms)** all place a thread here, and it returns to RUNNABLE either when it is woken early by the relevant event or, failing that, once the specified time simply runs out on its own.

![wait with no timeout leaves a thread WAITING indefinitely, sleep or a timed wait leaves it TIMED_WAITING with an automatic wakeup](images/thread-lifecycle/1784305836163-781449964.png)

*The presence or absence of a deadline is the entire difference between these two states.*

| Cause | Resulting state | Wakes up when |
|---|---|---|
| Thread.sleep(ms) | TIMED_WAITING | The specified time elapses |
| Object.wait() with no arguments | WAITING | Another thread calls notify() or notifyAll() |
| Object.wait(ms) | TIMED_WAITING | Notified, or the time elapses, whichever comes first |
| Thread.join() with no arguments | WAITING | The joined thread terminates |
| Thread.join(ms) | TIMED_WAITING | The joined thread terminates, or the time elapses |

> **wait() Is Covered in Full Later in This Module**
>
> wait(), the lock it needs, and why it must be called from inside a synchronized block are the entire subject of this module's wait() topic. This section only covers the resulting Thread.State, not the mechanics, that comes later.

---

## 5. TERMINATED

A thread reaches **TERMINATED** once its run() method finishes, whether it returns normally or an exception propagates out of it uncaught. This is a genuinely final state, unlike every other transition covered so far, nothing moves a thread out of TERMINATED and back into any other state.

![Once run completes a thread is TERMINATED for good, calling start again on it throws an exception](images/thread-lifecycle/1784305839185-911603495.png)

*This is the same IllegalThreadStateException the Creating Threads topic mentioned.*

Creating Threads already noted the practical consequence of this: calling **start()** a second time on a thread that has already run throws **IllegalThreadStateException**. A finished Thread object is not reusable, running the same logic again means constructing an entirely new Thread.

---

## 6. Watching Transitions with getState()

**getState()** returns a snapshot of a thread's state at the exact moment it is called, that state can change immediately afterward, so it is a diagnostic and learning tool more than something production code should branch its logic on. The example below observes a worker thread at three different points in its life.

```java
public class LifecycleDemo {
    public static void main(String[] args) throws InterruptedException {
        Thread worker = new Thread(() -> {
            try {
                Thread.sleep(500);
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        });

        System.out.println("Before start: " + worker.getState());   // NEW

        worker.start();
        Thread.sleep(100);
        System.out.println("While sleeping: " + worker.getState()); // TIMED_WAITING

        worker.join();
        System.out.println("After join: " + worker.getState());     // TERMINATED
    }
}
```

![The same worker thread observed as NEW before start, TIMED_WAITING while sleeping, and TERMINATED after join](images/thread-lifecycle/1784305837772-496580594.png)

*join() itself places the calling thread, main here, into WAITING or TIMED_WAITING until worker finishes.*

> **join() Pauses the Caller, Not the Target**
>
> worker.join() does not change worker's state directly, it places the thread that calls it, main in the example above, into WAITING until worker terminates. It is a way for one thread to wait on another's completion, used constantly once a program spawns several threads that need to finish before main continues.

---

## 7. Key Takeaways

- **Thread.State** defines exactly six values, NEW, RUNNABLE, BLOCKED, WAITING, TIMED_WAITING, and TERMINATED, and every thread is in exactly one at any moment.
- **RUNNABLE** covers both actually executing and merely ready to run, Java does not expose a separate running state.
- **BLOCKED** means the thread wants an intrinsic lock another thread already holds, the subject of the next topic, Synchronization.
- **WAITING** pauses indefinitely for another thread's action, **TIMED_WAITING** is the same but with an automatic deadline.
- **TERMINATED** is final, once run() completes a Thread object cannot be restarted, a second start() call throws IllegalThreadStateException.
- **getState()** returns a live snapshot useful for observing and debugging thread behavior, not something to branch production logic on.
