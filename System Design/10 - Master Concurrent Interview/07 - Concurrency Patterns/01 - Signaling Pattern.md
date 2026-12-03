# Signaling Pattern

*Master Concurrent Interview › Concurrency Patterns*

Source: https://algorithmxlr8.io/concurrency/signaling-pattern

*Picture waiting for a package delivery in one of two very different ways. One approach means standing at the window checking the street every few seconds for hours burning through your entire afternoon on constant fruitless checking. The other approach means going about your day normally and simply reacting the instant your phone buzzes with a delivery notification. The signaling pattern in concurrent programming brings that second far more efficient approach to threads that need to wait for something to happen.*

---

## 1. The Problem This Pattern Solves

A thread that needs to wait for some condition to become true has two very different options. It can repeatedly check that condition in a tight loop which wastes CPU cycles constantly or it can go to sleep efficiently and only wake up once another thread actually signals that something changed.

![A thread repeatedly checking a flag in a tight loop burning CPU cycles even though nothing has actually happened yet and only eventually noticing the change after wasting significant computation](../images/signaling-pattern/1788723855006-710870488.png)

> 💡 **Definition**
> 
> The signaling pattern uses a condition variable or similar primitive to let one thread notify another that an event has occurred. The waiting thread sleeps efficiently instead of repeatedly polling and wakes up only once real news actually arrives.

---

## 2. How The Signaling Pattern Actually Works

A waiting thread calls wait on a shared lock which releases that lock and puts the thread to sleep without consuming any CPU at all. A signaling thread does whatever work needs to happen and then calls notify or notifyAll to wake up whichever thread or threads are currently sleeping on that same condition.

![A waiting thread calling wait and sleeping efficiently with no CPU usage while a signaling thread does its own work and then calls notify. This wakes the waiting thread up only once there is actual news to act on](../images/signaling-pattern/1788723855881-113227763.png)

**java**

```java
// waiting thread
synchronized (lock) {
    while (!ready) {
        lock.wait();
    }
    processReadyData();
}

// signaling thread
synchronized (lock) {
    ready = true;
    lock.notifyAll();
}
```

*The waiting thread sleeps efficiently through wait while the signaling thread wakes it up through notifyAll only once the shared flag actually becomes true*

---

## 3. Why The While Loop Is Still Required Here

This pattern still requires wrapping the wait call in a while loop rather than an if statement for exactly the same spurious wakeup reason covered in an earlier topic. A woken thread must always recheck the actual condition rather than assuming the wakeup itself proves anything.

> **Interview Tip**
> 
> Mentioning the while loop requirement unprompted when describing the signaling pattern signals genuine familiarity with the underlying wait and notify mechanics rather than a purely surface level answer.

---

## 4. Signaling One Waiter Versus Many Waiters

Calling notify wakes at most one waiting thread chosen arbitrarily by the runtime. Calling notifyAll wakes every thread currently waiting on that condition object. Each woken thread rechecks its own condition and any whose condition still reads false simply goes back to waiting.

![One signaling thread calling notifyAll and waking three separate waiters at once. Each one rechecks its own condition independently before deciding whether to proceed or go back to waiting](../images/signaling-pattern/1788723856567-40508823.png)

---

## 5. Choosing Between Notify And NotifyAll

Notify is slightly cheaper since it only wakes one thread but it is only safe when every waiting thread is interchangeable and any one of them being woken would be correct. NotifyAll is the safer default whenever different waiters might be waiting for genuinely different conditions on the same lock.

| Aspect | notify | notifyAll |
|---|---|---|
| Threads woken | At most one chosen arbitrarily | Every currently waiting thread |
| Safety | Only safe if all waiters are interchangeable | Safe in essentially every situation |
| Typical default choice | Rarely and only after careful analysis | Almost always the safer starting point |

---

## 6. Real World Example A Background Report Generator

A background worker thread that prepares a large report while a user interface thread waits efficiently for that report to finish is a natural fit for the signaling pattern. The interface thread sleeps without wasting any CPU and wakes up the instant the worker actually signals completion.

![A background worker finishing a report and signaling the waiting user interface thread that data is ready. This lets that interface thread wake up and render the finished report immediately](../images/signaling-pattern/1788723857249-804566009.png)

---

## 7. The Signaling Pattern Across The Languages Covered In This Course

Java implements this directly through wait notify and notifyAll on any object's intrinsic monitor or through an explicit Condition object paired with a Lock. C plus plus uses condition_variable with wait and notify_one or notify_all. C sharp uses Monitor.Wait and Monitor.Pulse or PulseAll. Go typically favors channels for signaling rather than sync.Cond since receiving on a channel naturally blocks until a value arrives.

---

## 8. Signaling Through A Channel In Go

**go**

```go
done := make(chan struct{})
go func() {
    doBackgroundWork()
    close(done) // signals completion to any number of waiters
}()
<-done // blocks efficiently until the channel closes

```

*Closing a channel as a completion signal that any number of receiving goroutines can efficiently wait on without polling at all*

---

## 9. A Common Mistake Signaling Before Anyone Is Waiting

Calling notify or closing a signaling channel before the intended receiver has actually started waiting risks the exact lost wakeup problem covered in an earlier topic. The signaling and waiting sides must coordinate through a shared lock or a mechanism like a persistent flag to avoid this entirely.

---

## 10. Common Mistakes Engineers Make

- Polling a flag in a tight loop instead of using an actual signaling mechanism
- Guarding a wait call with an if statement instead of a while loop
- Calling notify instead of notifyAll when different waiters are actually waiting for different conditions
- Signaling before the intended waiter has started waiting which risks a lost wakeup

---

## 11. Why Interviewers Test This

This topic checks whether a candidate can connect the individual wait and notify mechanics covered earlier into an actual named reusable pattern. It also reveals whether a candidate can articulate the notify versus notifyAll tradeoff clearly.

---

## 12. How To Explain This Cleanly In An Interview

1. Define the signaling pattern as one thread waiting efficiently while another notifies it once an event occurs
2. Explain why a while loop around wait remains necessary within this pattern
3. State when notify is safe to use versus when notifyAll is the required safer choice
4. Mention that Go typically favors channels over sync.Cond for the same underlying signaling purpose

---

## 13. Common Misconceptions

- The signaling pattern is not the same thing as polling even though both eventually detect the same condition change
- Notify does not guarantee which specific waiting thread wakes up when multiple threads are waiting
- A signaling mechanism still requires careful coordination to avoid a lost wakeup between signaler and waiter
- Go's preference for channels over sync.Cond is a style convention rather than a sign that sync.Cond does not work

---

## 14. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does the signaling pattern avoid the CPU waste that polling introduces
2. Why must a wait call inside this pattern still sit inside a while loop rather than an if statement
3. When is calling notify safe compared against needing notifyAll instead
4. How does Go's channel based signaling compare against Java's wait and notify approach

> 💡 **Self Check**
> 
> If you can explain exactly when notify is safe versus when notifyAll is required you have genuinely internalized this topic.

---

## 15. Key Terminology Recap

- The signaling pattern lets one thread notify another that an event has occurred rather than relying on polling
- A while loop around wait remains required to guard against a spurious wakeup
- Notify wakes one arbitrary waiter while notifyAll wakes every waiter on that condition
- Go commonly implements this same pattern through channels rather than a dedicated condition variable

---

## 16. Key Takeaway

1. The signaling pattern replaces wasteful polling with an efficient sleep and wake mechanism
2. NotifyAll is the generally safer default whenever multiple distinct conditions share the same lock
3. This pattern still depends on the same wait and notify discipline covered earlier in this course
4. The next topic covers the thread pool pattern which reuses a fixed set of worker threads across many submitted tasks
