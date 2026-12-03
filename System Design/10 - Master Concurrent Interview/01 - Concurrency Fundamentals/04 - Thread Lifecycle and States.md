# Thread Lifecycle and States

*Master Concurrent Interview › Concurrency Fundamentals*

Source: https://algorithmxlr8.io/concurrency/thread-lifecycle-and-states

*Imagine you are debugging a production application that occasionally freezes under heavy load. You attach a profiler and dump the exact state of every thread running inside the process at that frozen moment. A few threads say NEW because they were just created and never started. Several say RUNNABLE. A worrying number say BLOCKED. A couple say WAITING and appear to have been sitting there for several minutes. A handful have simply vanished from the dump because they already reached TERMINATED long ago. Every single one of these words describes one specific stage in a well defined lifecycle that every thread must pass through from the moment it is created until the moment it finishes. Understanding exactly what each of these states means and what causes a thread to move from one into the next is precisely the skill that turns a confusing thread dump into an obvious root cause within minutes instead of hours.*

![A snapshot of five threads captured mid execution showing one thread new one runnable two stuck in blocked or waiting and one already terminated](../images/thread-lifecycle-and-states/1788101672725-874736632.png)

---

## 1. What Is A Thread Lifecycle

A thread lifecycle is the fixed sequence of states a thread passes through from creation to completion. Every thread on every major platform follows some version of this same basic shape even though the exact names can vary slightly between languages.

Knowing these states by name is not just academic trivia. A thread stuck in the wrong state for too long is one of the most common root causes behind a frozen application or a mysterious performance cliff under load.

> 💡 **Definition**
> 
> A thread lifecycle is the ordered set of states a thread moves through starting at creation and ending at termination with well defined rules governing every transition between states.

---

## 2. The New State

A thread enters the NEW state the moment it is created but before its start method has ever been called. At this point the thread object exists in memory but the underlying operating system thread has not been created yet and no code inside the thread has run.

**java**

```java
Thread worker = new Thread(() -> processOrder());
// worker is now in the NEW state
```

*A thread sitting in the NEW state right after construction*

A thread can sit in the NEW state indefinitely if start is never called. Forgetting to call start is a surprisingly common beginner mistake that silently leaves an entire task never running at all.

---

## 3. From New To Runnable

Calling start moves a thread out of NEW and into RUNNABLE. This single call is what actually asks the underlying operating system to allocate a real stack and register the thread with the scheduler.

![A thread object created then moved into the runnable state once start is called and the JVM allocates a real stack for it](../images/thread-lifecycle-and-states/1788101669889-501786005.png)

This transition can only happen once per thread. Calling start a second time on the same thread object throws an exception on most platforms rather than silently restarting it.

---

## 4. The Runnable State

A thread in the RUNNABLE state is eligible to run but is not necessarily executing on a CPU core at this exact instant. It is simply sitting in a pool of threads the scheduler is free to pick from.

On a machine with fewer cores than runnable threads most of those threads will spend meaningful time sitting in RUNNABLE waiting their turn rather than actually executing every single moment.

The size of this runnable pool grows the moment more threads are created than the machine has cores to run them simultaneously which is the normal situation for almost every real server application handling more than a handful of concurrent requests.

---

## 5. Runnable Does Not Mean Running

This distinction trips up a surprising number of engineers. RUNNABLE only means eligible to run. Whether a thread is physically executing on a core right now depends entirely on the scheduler and how many cores are actually available.

![Three threads sitting in the runnable pool while the scheduler picks exactly one of them to actually run on the available core](../images/thread-lifecycle-and-states/1788101670559-116998454.png)

Some languages formally split this into two separate states named RUNNABLE and RUNNING while others fold both into one single RUNNABLE label and treat actual execution as an implementation detail underneath it.

---

## 6. The Running State

A thread that has actually been picked by the scheduler and is currently executing instructions on a CPU core is in the RUNNING state. Only as many threads can be RUNNING at once as there are available cores to run them on.

A thread does not stay RUNNING forever even while it still has more work remaining. The scheduler can and does interrupt a running thread to give another runnable thread a turn through a behavior known as preemption.

Most operating system schedulers give every RUNNING thread a small slice of time before forcibly moving it back to RUNNABLE regardless of whether it finished its work so no single thread can monopolize a core forever even if it never blocks or waits on anything.

---

## 7. Why Threads Leave Running Without Finishing

A running thread can be pulled back out of RUNNING for several distinct reasons and each reason lands it in a different next state entirely.

- It finishes its work completely and moves to TERMINATED
- It tries to acquire a lock that another thread already holds and moves to BLOCKED
- It calls a method like wait and moves to WAITING
- It calls a method like sleep with a fixed duration and moves to TIMED WAITING
- The scheduler simply preempts it to give another thread a fair turn and it moves back to RUNNABLE

---

## 8. The Blocked State

A thread enters the BLOCKED state specifically when it is trying to enter a synchronized section of code that another thread is already occupying. It cannot proceed until that other thread releases the exact lock it needs.

![Thread A holding a lock while Thread B wants the exact same lock and sits in the blocked state until Thread A releases it](../images/thread-lifecycle-and-states/1788101671289-870449932.png)

A thread stuck in BLOCKED for an unusually long time is one of the strongest possible signals of a lock contention problem or even a full deadlock somewhere in the running application.

---

## 9. What Causes A Thread To Block

Blocking is almost always tied to competing for a mutually exclusive resource such as a synchronized method a synchronized block or an explicit lock object. The blocked thread is not choosing to wait voluntarily since it simply has no way to proceed until the lock frees up.

**java**

```java
synchronized (sharedLock) {
    // another thread already inside here blocks the caller
    updateSharedState();
}
```

*A thread entering a synchronized block that another thread already occupies moves to BLOCKED*

This is exactly why minimizing the amount of code held inside a lock is such a common piece of performance advice. Every extra line of work done while holding a lock is extra time every other competing thread spends sitting in BLOCKED.

---

## 10. The Waiting State

A thread enters the WAITING state when it voluntarily calls a method such as wait or join with no timeout specified. Unlike BLOCKED this is not caused by lock contention since the thread has simply chosen to pause until some other thread explicitly wakes it up.

**java**

```java
synchronized (queueLock) {
    while (queue.isEmpty()) {
        queueLock.wait();
    }
}
```

*A thread voluntarily entering the waiting state until another thread calls notify*

A WAITING thread will sit there forever until another thread performs the specific action it is waiting for such as calling notify or notifyAll or finishing the thread it was joined to.

---

## 11. What Causes A Thread To Wait Indefinitely

The most common cause of an unexpectedly long WAITING state is a missing or forgotten notify call somewhere in the code that was supposed to wake the waiting thread back up.

A producer consumer setup where the producer thread crashes before ever calling notify will leave every consumer thread stuck in WAITING permanently since nothing in the system will ever wake them again.

> **Practical Note**
> 
> Always wrap a wait call inside a loop that rechecks its condition rather than a plain if statement since a thread can wake up from a spurious wakeup without the awaited condition actually becoming real.

---

## 12. The Timed Waiting State

A thread enters TIMED WAITING when it calls a method such as sleep with an explicit duration or calls wait or join with a timeout value supplied. This state behaves exactly like WAITING except it comes with a built in expiration.

![A thread calling wait and sleeping until notify arrives with no automatic wake up compared with a thread calling sleep for a fixed duration and waking up automatically once that time elapses](../images/thread-lifecycle-and-states/1788101672039-704150375.png)

Once the specified duration elapses the thread automatically transitions back to RUNNABLE on its own with no other thread needing to lift a finger to wake it up.

---

## 13. Waiting Vs Timed Waiting In One Sentence

WAITING has no built in expiration and depends entirely on another thread to wake it up. TIMED WAITING has a built in expiration and wakes itself up automatically once that time passes.

| Property | Waiting | Timed Waiting |
|---|---|---|
| Needs another thread to wake it | Yes | No wakes itself eventually |
| Typical trigger | wait or join with no timeout | sleep or wait or join with a timeout |
| Risk if forgotten | Can wait forever | Bounded by the timeout |

---

## 14. The Terminated State

A thread enters the TERMINATED state once its run method completes normally or once it exits because of an uncaught exception. This is a final state and the thread cannot leave it or be reused after reaching it.

A terminated thread still exists as a Java object in memory until it is garbage collected but its underlying operating system thread and stack have already been cleaned up and released back to the operating system.

---

## 15. A Terminated Thread Cannot Be Restarted

Calling start again on a thread that has already reached TERMINATED throws an exception on most platforms. If you need to run the same task again you must create a brand new thread object rather than reusing the old one.

This exact limitation is one of the main reasons thread pools exist. A thread pool reuses live worker threads that stay in RUNNABLE or WAITING between tasks rather than creating and terminating a fresh thread for every single piece of work.

Reusing threads this way also avoids repeatedly paying the real operating system cost of allocating and destroying a stack for every unit of work which becomes significant once an application is handling thousands of short lived tasks per second.

---

## 16. Thread Priorities And Scheduling Hints

Most threading platforms let a developer set a priority hint on a thread suggesting how urgently it should be scheduled relative to other runnable threads. Java for example exposes priority values ranging from one up to ten.

This priority is only ever a hint and never a guarantee. The actual operating system scheduler underneath is free to ignore it entirely or apply it loosely depending on the platform so priority should never be relied on as a substitute for correct synchronization.

---

## 17. Interrupting A Waiting Or Sleeping Thread

A thread sitting in WAITING or TIMED WAITING can be woken up early by another thread calling interrupt on it which throws an InterruptedException inside the waiting thread and pulls it back to RUNNABLE immediately.

**java**

```java
worker.interrupt();
// inside worker: catch (InterruptedException e) { cleanUpAndExit(); }
```

*Waking a sleeping or waiting thread early through an explicit interrupt call*

This mechanism is the standard way to ask a long running background thread to stop early such as canceling a slow task the moment a user closes the window that requested it.

---

## 18. Visualizing The Full Lifecycle

Seeing every state and every transition laid out together makes the whole lifecycle far easier to reason about than reading the states one at a time in isolation.

![The full thread lifecycle showing new moving to runnable then running with transitions out to blocked waiting and timed waiting that all eventually return to runnable before the thread reaches terminated](../images/thread-lifecycle-and-states/1788101668648-704837700.png)

Notice that BLOCKED WAITING and TIMED WAITING all funnel back into RUNNABLE rather than directly back into RUNNING. A thread that becomes eligible again still has to wait its turn through the scheduler like every other runnable thread.

---

## 19. Reading A Real Thread Dump

A thread dump is simply a snapshot of every thread in a running process along with its current state and stack trace at that exact instant. Most production debugging of frozen applications starts with exactly this kind of snapshot.

- A large number of threads stuck in BLOCKED on the same lock strongly suggests lock contention or a deadlock
- Threads stuck in WAITING for an unusually long time suggest a missing notify or a stuck producer
- Threads endlessly cycling between RUNNABLE and RUNNING with no progress suggest a livelock rather than a deadlock
- A healthy application under load typically shows most worker threads in either RUNNABLE or TIMED WAITING

---

## 20. Common Mistakes Engineers Make

- Forgetting to call start on a newly created thread and assuming it is already running
- Assuming a thread in RUNNABLE is definitely executing on a core right now
- Confusing BLOCKED caused by lock contention with WAITING caused by a voluntary wait call
- Calling wait outside a loop that rechecks its condition and missing a spurious wakeup
- Trying to call start a second time on a thread that has already reached TERMINATED

---

## 21. Why Interviewers Test This On Purpose

This topic is a favorite interview question precisely because it separates candidates who have only read about threads from candidates who have actually debugged a real stuck application using this exact vocabulary.

A candidate who can correctly explain why a thread is BLOCKED rather than WAITING while looking at a real thread dump signals genuine hands on experience that theoretical knowledge alone cannot fake.

Interviewers also frequently ask what a healthy thread pool looks like under normal load and the strongest answers describe most worker threads sitting comfortably in RUNNABLE or TIMED WAITING rather than piling up in BLOCKED.

> **Interview Tip**
> 
> If asked to explain thread states always distinguish BLOCKED as lock contention from WAITING as a voluntary pause. This single distinction is the detail interviewers listen for most closely.

---

## 22. How Different Languages Model Thread States

Java exposes exactly six named states through its Thread.State enum which are NEW RUNNABLE BLOCKED WAITING TIMED WAITING and TERMINATED matching almost exactly the states covered in this topic.

Python threads expose a simpler is_alive check rather than a rich set of named states since the global interpreter lock already limits how much true parallel execution Python threads can achieve in the standard implementation.

Operating system level threads in C and C++ generally expose fewer formal states directly to application code leaving most of this bookkeeping to whatever threading library or runtime sits on top of the raw operating system thread.

> **Coming Later**
> 
> How Go models its lightweight goroutines with an entirely different scheduling model than operating system threads gets its own dedicated explanation in the Go section of this course.

---

## 23. Daemon Threads And Lifecycle

A daemon thread follows the exact same lifecycle as any other thread with one important exception at the very end. The entire application is allowed to exit even while daemon threads are still alive and running.

**java**

```java
Thread background = new Thread(() -> monitorHealth());
background.setDaemon(true);
background.start();
```

*A daemon thread that will not prevent the application from shutting down*

A normal non daemon thread that is still alive will keep the entire application running even after every other thread has finished which is exactly why background monitoring threads are so often marked as daemon threads on purpose.

> **Practical Note**
> 
> Never mark a thread performing critical unfinished work such as writing data to disk as a daemon thread since the application can exit mid write the moment every non daemon thread finishes.

---

## 24. How To Explain This Cleanly In An Interview

1. Name the six core states new runnable blocked waiting timed waiting and terminated
2. Explain that runnable only means eligible to run and not currently executing
3. Distinguish blocked as lock contention from waiting as a voluntary pause
4. Mention that a terminated thread can never be restarted and a new thread object must be created instead

---

## 25. Common Misconceptions

- A runnable thread is not guaranteed to be executing on a core at this exact instant
- Blocked and waiting are not the same thing even though both look identical from the outside as a paused thread
- Calling start twice on the same thread object does not restart it and instead throws an exception
- A daemon thread still goes through the exact same lifecycle states as any other thread

---

## 26. Quick Practice Questions

Try answering each of these before continuing to the next topic in this course.

1. What state is a thread in immediately after being created but before start is called
2. What is the key difference between blocked and waiting
3. Why does timed waiting eventually resolve itself without another thread doing anything
4. Can a terminated thread be restarted by calling start again

> 💡 **Self Check**
> 
> If you can answer all four of these questions confidently in your own words you have genuinely internalized this topic rather than just memorized its definitions.

---

## 27. Key Terminology Recap

- New is a thread object that has been created but never started
- Runnable means eligible to run and does not guarantee current execution on a core
- Blocked means waiting specifically to acquire a lock another thread already holds
- Waiting and timed waiting are voluntary pauses that differ only in whether a timeout is set
- Terminated is a final state a thread can never leave or be restarted from

---

## 28. Key Takeaway

1. Every thread follows the same fixed lifecycle from creation through to termination
2. Runnable only means eligible to run while running means actually executing on a core right now
3. Blocked is caused by lock contention while waiting is a voluntary pause for another thread to act
4. Reading these states correctly is the fastest way to turn a confusing thread dump into a clear root cause
