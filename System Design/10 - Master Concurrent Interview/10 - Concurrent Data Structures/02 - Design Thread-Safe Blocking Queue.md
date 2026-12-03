# Design Thread-Safe Blocking Queue

*Master Concurrent Interview › Concurrent Data Structures*

Source: https://algorithmxlr8.io/concurrency/design-thread-safe-blocking-queue

*A thread safe blocking queue is the exact structure underneath java.util.concurrent's BlockingQueue implementations and the same structure this course already built manually while solving the bounded buffer problem earlier in this section. This topic revisits that same design from a pure data structure lens focusing on the internal correctness rather than the producer consumer framing.*

---

## 1. The Core Requirements

A thread safe blocking queue must block a thread trying to remove an item when the queue is completely empty block a thread trying to insert an item when the queue is completely full and correctly wake exactly the right waiting thread the moment space or an item actually becomes available.

![A thread safe blocking queue blocking a remover when empty blocking an inserter when full and correctly waking the right waiting thread the moment space or an item actually becomes available](../images/design-thread-safe-blocking-queue/1788728537674-419908343.png)

> 💡 **Definition**
> 
> This design problem asks for a queue where threads block when trying to remove from an empty queue or insert into a full one. Two separate conditions one for not empty and one for not full are the standard mechanism for correctly waking the right waiter.

---

## 2. Using Two Separate Conditions Rather Than One

A single shared condition would wake every waiting thread on any change including inserters waking other inserters unnecessarily. Using two separate conditions follows the exact signaling pattern covered earlier in this course. It lets a remove operation specifically wake only waiting inserters and an insert operation specifically wake only waiting removers.

![A notFull condition signaled whenever an item is removed which specifically wakes a waiting inserter. A notEmpty condition signaled whenever an item is added which specifically wakes a waiting remover](../images/design-thread-safe-blocking-queue/1788728538565-427053787.png)

**java**

```java
class BoundedBlockingQueue<T> {
    private final Queue<T> items = new ArrayDeque<>();
    private final int capacity;
    private final ReentrantLock lock = new ReentrantLock();
    private final Condition notFull = lock.newCondition();
    private final Condition notEmpty = lock.newCondition();

    void put(T item) throws InterruptedException {
        lock.lock();
        try {
            while (items.size() == capacity) notFull.await();
            items.add(item);
            notEmpty.signal();
        } finally {
            lock.unlock();
        }
    }

    T take() throws InterruptedException {
        lock.lock();
        try {
            while (items.isEmpty()) notEmpty.await();
            T item = items.poll();
            notFull.signal();
            return item;
        } finally {
            lock.unlock();
        }
    }
}
```

*Two separate conditions on the same lock each precisely targeting the waiters that actually need to wake up rather than waking every waiting thread indiscriminately*

---

## 3. Why The While Loop Still Applies Here Too

Both await calls sit inside a while loop rather than an if statement for exactly the same spurious wakeup reason covered earlier in this course. A thread waking up must always recheck the actual queue state rather than assuming the wakeup itself proves anything.

---

## 4. Why signal Rather Than signalAll Is Usually Safe Here

Since each condition only ever wakes threads waiting for exactly one specific kind of change calling the narrower signal rather than signalAll is generally safe in this specific design unlike scenarios covered earlier in this course where signalAll was the safer choice.

> **Interview Tip**
> 
> Explicitly explaining why signal is safe here specifically because of the two condition split rather than defaulting to the generally safer signalAll without justification shows a nuanced understanding of the underlying mechanics.

---

## 5. Comparing To Java's Actual ArrayBlockingQueue

Java's real ArrayBlockingQueue implementation uses this exact same two condition structure internally on top of a single ReentrantLock. This confirms that the design covered here is not a simplified toy version but genuinely reflects production grade implementation.

---

## 6. Extending With A Timed Offer And Poll

Adding timed variants that give up after a specified duration rather than waiting indefinitely follows the exact timed locking technique covered earlier in this course using awaitNanos on the relevant condition instead of an unconditional await call.

**java**

```java
boolean offer(T item, long timeoutNanos) throws InterruptedException {
    lock.lock();
    try {
        long remaining = timeoutNanos;
        while (items.size() == capacity) {
            if (remaining <= 0) return false;
            remaining = notFull.awaitNanos(remaining);
        }
        items.add(item);
        notEmpty.signal();
        return true;
    } finally {
        lock.unlock();
    }
}
```

*A timed offer variant giving up and returning false once the specified timeout genuinely elapses rather than waiting indefinitely for space to open up*

---

## 7. Common Mistakes Engineers Make On This Problem

- Using one single condition instead of two separate ones for the not full and not empty states
- Guarding an await call with an if statement instead of a while loop
- Signaling the wrong condition and waking an inserter after a remove or a remover after an insert
- Forgetting to release the lock in a finally block which leaves it held if an exception occurs mid operation

---

## 8. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can build a correct blocking queue from primitive locks and conditions rather than only knowing how to call a language's built in version and whether they understand exactly why two conditions are used instead of one.

---

## 9. How To Explain Your Design Cleanly In An Interview

1. Describe the two separate conditions and exactly which operation signals each one
2. Explain why a while loop remains necessary around each await call
3. Justify why signal rather than signalAll is safe specifically because of the two condition split
4. Mention that this exact structure mirrors Java's real ArrayBlockingQueue implementation

---

## 10. Common Misconceptions

- This design is not simplified compared to a real implementation since it closely mirrors ArrayBlockingQueue's actual internals
- Using two conditions is not more complex than necessary since it precisely targets the correct waiters
- Signal is not always safe in general since it is specifically safe here because each condition only ever has one kind of waiter
- A while loop is still required around each await call even though this design already carefully targets its signals

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does this design use two separate conditions rather than a single shared one
2. Why does using signal rather than signalAll remain safe in this specific design
3. Why does an await call still need a surrounding while loop even with targeted conditions
4. How would you add a timed offer variant that gives up after a specified duration

> 💡 **Self Check**
> 
> If you can explain exactly why signal is safe here specifically because of the two condition split you have genuinely internalized this design problem.

---

## 12. Key Takeaway

1. Two separate conditions namely one for not full and one for not empty correctly target exactly the right waiters
2. The while loop discipline around await remains essential even with precisely targeted conditions
3. Signal rather than signalAll is safe here specifically because each condition only ever has one kind of waiter
4. The next topic covers a concurrent bloom filter which applies atomic bit level operations to a probabilistic structure
