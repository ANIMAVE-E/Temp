# Bounded Buffer

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/synchronization-problems-bounded-buffer

*This problem returns to the producer consumer pattern covered earlier in the concurrency patterns section of this course. This time it is framed as a hands on interview exercise asking you to implement the bounded buffer's internal blocking behavior yourself rather than reaching for a language's built in blocking queue. Producer and consumer threads must share a fixed size buffer without producers ever overfilling it and without consumers ever reading from an empty buffer.*

---

## 1. Understanding The Problem

A fixed capacity buffer sits between producer threads adding items and consumer threads removing them. A producer attempting to add an item when the buffer is already completely full must wait. A consumer attempting to remove an item when the buffer is completely empty must also wait.

![A buffer with every slot currently occupied forcing any producer to wait before adding another item and a buffer with zero slots currently occupied forcing any consumer to wait before removing an item](../images/synchronization-problems-bounded-buffer/1788726076275-151728431.png)

> 💡 **Definition**
> 
> This problem requires producer and consumer threads to share a fixed size buffer without producers overfilling it or consumers reading from an empty buffer. It is the manual implementation of the bounded buffer at the heart of the producer consumer pattern.

---

## 2. The Classic Two Semaphore Solution

Two counting semaphores track available capacity from opposite directions. An empty slots semaphore starts at the full buffer capacity and a producer must acquire it before adding an item. A filled slots semaphore starts at zero and a consumer must acquire it before removing an item.

![An empty slots semaphore starting at the full buffer capacity that a producer acquires before adding an item and releases the filled slots semaphore for afterward. A filled slots semaphore starts at zero and a consumer acquires it before removing an item then releases the empty slots semaphore afterward](../images/synchronization-problems-bounded-buffer/1788726077327-836072163.png)

**java**

```java
class BoundedBuffer<T> {
    private final Queue<T> buffer = new LinkedList<>();
    private final Semaphore emptySlots;
    private final Semaphore filledSlots = new Semaphore(0);
    private final Object mutex = new Object();

    public BoundedBuffer(int capacity) {
        emptySlots = new Semaphore(capacity);
    }

    public void produce(T item) throws InterruptedException {
        emptySlots.acquire();
        synchronized (mutex) { buffer.add(item); }
        filledSlots.release();
    }

    public T consume() throws InterruptedException {
        filledSlots.acquire();
        T item;
        synchronized (mutex) { item = buffer.poll(); }
        emptySlots.release();
        return item;
    }
}
```

*Two semaphores tracking empty and filled slots from opposite directions blocking a producer when the buffer is full and blocking a consumer when the buffer is empty*

---

## 3. Why A Separate Mutex Is Also Required

The two counting semaphores alone control how many producers and consumers may proceed but they do not protect the actual buffer data structure itself from simultaneous modification. A separate mutex guarding the buffer's internal add and remove operations prevents corruption when multiple producers or a producer and consumer touch it at the exact same instant.

![A separate mutex guarding the actual buffer array itself and preventing two producers or a producer and consumer from corrupting the buffer's internal indexes even while the counting semaphores correctly track capacity](../images/synchronization-problems-bounded-buffer/1788726078102-810011297.png)

---

## 4. Why The Order Of Operations Matters

A producer must acquire the empty slots semaphore before touching the buffer and release the filled slots semaphore only after successfully adding the item. Reversing this order risks a consumer being woken to expect an item that has not actually been added to the buffer yet.

> **Interview Tip**
> 
> Explicitly walking through why acquiring the counting semaphore happens before touching the buffer and releasing the other semaphore happens after is a strong way to demonstrate you understand the exact ordering requirement rather than just having memorized the code.

---

## 5. Comparing This To A Language's Built In Blocking Queue

Java's ArrayBlockingQueue and similar blocking queues in other languages implement essentially this exact same two semaphore plus mutex structure internally. This problem exists specifically to verify a candidate can build that internal mechanism by hand rather than only knowing how to call the built in version.

| Aspect | Manual Two Semaphore Version | Built In Blocking Queue |
|---|---|---|
| Empty and full blocking | Implemented explicitly with two semaphores | Handled internally by the library |
| Buffer protection | A separate mutex guarding the underlying structure | Handled internally by the library |
| Interview purpose | Verifies understanding of the underlying mechanism | Not typically asked to be reimplemented |

---

## 6. An Alternative Using A Single Lock And Two Conditions

Rather than two separate semaphores this problem can also be solved with one lock and two condition variables. One signals that the buffer is no longer full and another signals that it is no longer empty following the exact wait and notify discipline covered earlier in this course.

---

## 7. Common Mistakes Engineers Make On This Problem

- Forgetting the separate mutex entirely and assuming the two counting semaphores alone protect the buffer data
- Releasing the wrong semaphore or releasing it in the wrong order relative to actually modifying the buffer
- Using a single semaphore instead of two which cannot correctly distinguish between the full and empty conditions
- Reaching immediately for a built in blocking queue without being able to explain its internal mechanism

---

## 8. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate understands the internal mechanics behind a bounded blocking queue rather than only knowing how to call one. It also tests careful reasoning about the exact ordering of semaphore operations relative to the actual buffer modification.

---

## 9. How To Explain Your Solution Cleanly In An Interview

1. Describe the two counting semaphores tracking empty and filled slots from opposite directions
2. Explain why a separate mutex is still needed to protect the buffer's actual data structure
3. Walk through the exact ordering of acquiring and releasing semaphores relative to the buffer modification
4. Mention that this manual implementation mirrors what a built in blocking queue does internally

---

## 10. Common Misconceptions

- A single semaphore is not sufficient since it cannot represent both the full and empty conditions at once
- The counting semaphores alone do not protect the buffer's internal data structure from concurrent corruption
- This problem is not purely academic since it mirrors the exact internal logic real bounded blocking queues use
- Getting the semaphore acquire and release order slightly wrong can still compile and often run correctly under light load while remaining genuinely broken

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does this problem need two separate counting semaphores rather than just one
2. Why is a separate mutex still required even with both counting semaphores in place
3. What would go wrong if a producer released the filled slots semaphore before actually adding the item
4. How does this manual implementation relate to a language's built in blocking queue

> 💡 **Self Check**
> 
> If you can explain exactly why the buffer mutex is separate from the two counting semaphores you have genuinely internalized this problem.

---

## 12. Key Takeaway

1. This problem is the manual hand implemented version of the bounded buffer behind the producer consumer pattern
2. Two counting semaphores track empty and filled slots while a separate mutex protects the buffer data itself
3. The exact ordering of semaphore operations relative to the buffer modification is essential to correctness
4. The next topic covers the sleeping barber problem which applies similar coordination ideas to a service queue scenario
