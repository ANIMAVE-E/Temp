# Producer Consumer Problem

*Operating System › Synchronization & Concurrency*

Source: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/producer-consumer-problem

*The producer consumer problem, also called the bounded buffer problem, is the single most classic synchronization exercise in operating systems. One or more producer threads generate items and place them into a shared buffer of fixed size, while one or more consumer threads remove and process those items from that same buffer.*

This chapter builds the problem up piece by piece: the setup, the two hazards that must both be solved at once, the classic three semaphore solution, a fully worked numeric trace, the deadlock trap hidden in the wait order, real world uses, and common mistakes.

![producer-consumer-problem](../images/producer-consumer-problem/1785408416626-827943208.png)

---

## 1. The Setup

A producer is any thread whose job is to create data and hand it off, a consumer is any thread whose job is to take that data and process it. They do not talk to each other directly. Instead they share one fixed size buffer that sits between them, most commonly implemented as a circular array or ring queue with a fixed capacity N.

> **In one sentence**
> 
> The producer consumer problem asks how producer and consumer threads can safely share a fixed size buffer without corrupting it or stepping on each other.

Because the buffer has a fixed capacity, it can be completely full or completely empty at any moment, and both of those states demand special handling. Everything else in this chapter follows from that one fact.

---

## 2. Two Problems That Must Be Solved Together

Solving only one of these two problems is not enough. A correct solution must handle both mutual exclusion and buffer boundary conditions at the same time.

#### Problem A: Mutual Exclusion

Only one thread, producer or consumer, should be modifying the buffer at any instant. If a producer and a consumer update a shared counter or shared slot at the same time with no protection, one update can silently overwrite the other.

![Problem A: Mutual Exclusion](../images/producer-consumer-problem/1785408416627-929322800.png)

In the diagram above, the producer increment is completely lost because both threads read the same stale value before either one writes back. This is a classic lost update, and it happens silently, with no error or crash.

#### Problem B: Buffer Boundary Conditions

A producer must never add to a buffer that is already full, and a consumer must never remove from a buffer that is already empty. Each side must wait for the other to make room or make data.

![Problem B: Buffer Boundary Conditions](../images/producer-consumer-problem/1785408416627-234355333.png)

![Problem B: Buffer Boundary Conditions](../images/producer-consumer-problem/1785408416628-987797996.png)

> **Why both problems matter**
> 
> Mutual exclusion alone stops corruption but does not stop overflow or underflow. Boundary checking alone stops overflow and underflow but does not stop corruption. A real solution needs both at once.

---

## 3. The Classic Solution: Three Semaphores

A semaphore is a synchronization counter with two atomic operations, wait, which decrements the counter and blocks the calling thread if the counter would go below zero, and signal, which increments the counter and wakes a waiting thread if one exists. The classic solution to this problem uses exactly three of them.

| Semaphore | Initial value | Purpose |
|---|---|---|
| empty | N (buffer capacity) | Counts how many empty slots remain, producers wait on this |
| full | 0 | Counts how many filled slots exist, consumers wait on this |
| mutex | 1 (binary) | Protects the actual add or remove operation on the buffer |

#### Producer Sequence

A producer waits for an empty slot first, then waits for exclusive access to the buffer, adds its item, releases exclusive access, then signals that one more slot is full.

![Producer Sequence](../images/producer-consumer-problem/1785408416628-534923948.png)

#### Consumer Sequence

A consumer follows the mirror image, it waits for a filled slot first, then waits for exclusive access, removes an item, releases exclusive access, then signals that one more slot is empty.

![Consumer Sequence](../images/producer-consumer-problem/1785408416628-871740302.png)

**c**

```c
// producer
wait(empty);   // block until a slot is free
wait(mutex);   // get exclusive access to the buffer
add_item();
signal(mutex); // release exclusive access
signal(full);  // announce one more filled slot

// consumer
wait(full);    // block until an item exists
wait(mutex);   // get exclusive access to the buffer
remove_item();
signal(mutex); // release exclusive access
signal(empty); // announce one more free slot
```

---

## 4. A Worked Trace With Real Numbers

Take a buffer with capacity 3, starting empty. Watch how the empty and full semaphore values move as one producer adds two items and then one consumer removes one item.

![A Worked Trace With Real Numbers](../images/producer-consumer-problem/1785408416628-686268684.png)

| Step | Action | empty | full |
|---|---|---|---|
| 0 | Start, buffer has 0 items | 3 | 0 |
| 1 | Producer adds item 1 | 2 | 1 |
| 2 | Producer adds item 2 | 1 | 2 |
| 3 | Consumer removes one item | 2 | 1 |

Notice empty and full always add up to 3, the buffer capacity, at every single step. That invariant is exactly what keeps the buffer from ever overflowing or underflowing.

---

## 5. Why the Order of Wait Calls Matters

The producer must wait on empty before it waits on mutex, never the other way around. Swapping that order looks harmless but it can deadlock the entire system.

![Why the Order of Wait Calls Matters](../images/producer-consumer-problem/1785408416804-119414858.png)

If a producer grabs mutex first and then finds the buffer full, it blocks on empty while still holding mutex. No consumer can ever acquire mutex to remove an item and free a slot, so the producer waits forever, and so does every consumer behind it.

> **The rule to remember**
> 
> Always wait on the resource count semaphore, empty or full, before waiting on mutex. Mutex should be held only for the brief moment the buffer itself is actually touched.

---

## 6. Real World Analogues

This exact pattern shows up constantly in production systems, not just textbooks. A bounded task queue sitting between a web server request handler threads and a pool of worker threads is a direct real world instance of the producer consumer problem.

![Real World Analogues](../images/producer-consumer-problem/1785408416805-612912319.png)

Message brokers, logging pipelines, and thread pool executors all rely on some version of this same bounded buffer discipline to apply backpressure and avoid unbounded memory growth.

---

## 7. Common Mistakes

- Using an unbounded buffer and dropping the empty semaphore entirely, which removes backpressure and lets a fast producer exhaust memory.
- Waiting on mutex before waiting on empty or full, which risks the deadlock shown above.
- Forgetting mutex altogether and relying only on empty and full, which stops overflow and underflow but still allows corrupted concurrent writes.
- Holding mutex for too long, such as doing slow processing work inside the critical section instead of just the buffer add or remove.

---

## 8. Interview Angle

The producer consumer problem is one of the most frequently asked classic synchronization questions in system level interviews, precisely because it forces a candidate to reason about two hazards at once and get the wait order exactly right.

> If you can draw the three semaphores, state their initial values, and trace a few steps of empty and full changing, you can answer almost any variant of this question.

