# Design Lock-Free Queue

*Master Concurrent Interview › Concurrent Data Structures*

Source: https://algorithmxlr8.io/concurrency/design-lock-free-queue

*A lock free queue lets many threads enqueue and dequeue simultaneously without a single thread ever blocking another. It is built entirely from the compare and swap operations covered earlier in this course rather than any traditional lock. The classic Michael and Scott algorithm is the standard reference design for exactly this structure and is worth understanding node by node.*

---

## 1. The Two Pointer Structure

A head pointer tracks the front of the queue where dequeues happen and a tail pointer tracks the back where enqueues happen. Keeping these as two independent atomic references rather than one shared lock is what allows enqueues and dequeues to proceed fully in parallel most of the time.

![A head pointer tracking the front of the queue where dequeues happen and a tail pointer tracking the back where enqueues happen connected through a chain of linked nodes in between](../images/design-lock-free-queue/1788728938752-895543771.png)

> 💡 **Definition**
> 
> This design problem asks for a queue that supports concurrent enqueue and dequeue operations using atomic operations instead of locks. The Michael and Scott algorithm using two independent atomic pointers is the standard reference design.

---

## 2. Enqueue Using Compare And Swap On The Tail's Next Pointer

Enqueuing creates a new node and attempts a compare and swap linking it as the next node after whatever the tail currently points to. Once that link succeeds the tail pointer itself gets advanced to the new node.

![Creating a new node and attempting a compare and swap linking it as the next node after the current tail. It advances the tail pointer to the new node on success or rereads the tail and retries if another thread enqueued first](../images/design-lock-free-queue/1788728939603-477562850.png)

**java**

```java
class LockFreeQueue<T> {
    private final AtomicReference<Node<T>> head, tail;

    void enqueue(T value) {
        Node<T> newNode = new Node<>(value);
        while (true) {
            Node<T> curTail = tail.get();
            Node<T> tailNext = curTail.next.get();
            if (tailNext == null) {
                if (curTail.next.compareAndSet(null, newNode)) {
                    tail.compareAndSet(curTail, newNode);
                    return;
                }
            } else {
                tail.compareAndSet(curTail, tailNext); // help advance a lagging tail
            }
        }
    }
}
```

*The classic Michael and Scott enqueue algorithm linking a new node onto the tail's next pointer atomically then advancing the tail with a helping step for a tail that has fallen behind*

---

## 3. Why Helping A Lagging Tail Matters

Between successfully linking a new node and successfully advancing the tail pointer to it another thread could observe the tail still pointing at the old node whose next pointer is already populated. Rather than waiting that other thread helps by advancing the tail itself before proceeding with its own operation.

![A tail pointer still pointing at a node that already has its next pointer set because the enqueuing thread has not yet advanced it. A different thread notices this and advances the tail itself before continuing with its own enqueue](../images/design-lock-free-queue/1788728940305-421480293.png)

> **Interview Tip**
> 
> Explaining this helping mechanism unprompted where one thread completes a step another thread started is one of the clearest signals of genuinely understanding the Michael and Scott algorithm rather than only its surface shape.

---

## 4. Dequeue Using Compare And Swap On The Head Pointer

Dequeuing reads the current head checks whether the queue is empty by comparing head against tail and attempts a compare and swap moving head to head's own next node. A successful swap returns the value that node held.

![Reading the current head node and checking whether it equals tail to detect an empty queue. Otherwise it attempts a compare and swap moving head to heads next node and returns the dequeued value on success or retries if another thread dequeued first](../images/design-lock-free-queue/1788728941020-29567848.png)

---

## 5. Why A Sentinel Dummy Node Simplifies This Design

The real Michael and Scott algorithm keeps one permanent dummy node at the front that never holds real data. This avoids needing special case logic for the transition between an empty queue and a queue with exactly one element.

---

## 6. The ABA Problem Applies Here Directly

This structure is genuinely vulnerable to the ABA problem covered earlier in this course if a dequeued node gets reused and re-enqueued with the exact same memory address before a concurrent compare and swap notices the change. Production implementations typically pair each pointer with a version stamp using the same AtomicStampedReference technique covered earlier.

---

## 7. Common Mistakes Engineers Make On This Problem

- Forgetting the helping step that advances a lagging tail on behalf of another thread
- Omitting the sentinel dummy node and adding unnecessary special case logic for the empty to one element transition
- Ignoring the ABA problem risk entirely in a design that reuses or recycles dequeued nodes
- Using a single lock around the entire queue instead of the two independent atomic pointers this design relies on

---

## 8. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can implement a genuinely nontrivial lock free structure correctly including the subtle helping mechanism rather than only the simpler single reference compare and swap patterns covered earlier in this course.

---

## 9. How To Explain Your Design Cleanly In An Interview

1. Describe the two independent atomic pointers for head and tail as the core structure
2. Walk through the enqueue compare and swap sequence including the helping step for a lagging tail
3. Walk through the dequeue compare and swap sequence and how it detects an empty queue
4. Mention the ABA problem risk and the stamped reference fix for a production grade version

---

## 10. Common Misconceptions

- This structure is not simply a linked list with two atomic references and no additional coordination logic
- The helping mechanism is not an optional optimization since it is required for the algorithm's correctness under concurrency
- A sentinel dummy node is not just a convenience since it genuinely simplifies correctness around the empty queue case
- This design is not automatically immune to the ABA problem just because it uses compare and swap throughout

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does enqueue need a helping step that can advance the tail on behalf of another thread
2. How does dequeue detect an empty queue using the head and tail pointers
3. Why does a sentinel dummy node simplify this design
4. Why is this structure genuinely vulnerable to the ABA problem without an additional fix

> 💡 **Self Check**
> 
> If you can explain exactly why the helping step is required for correctness rather than just an optimization you have genuinely internalized this design problem.

---

## 12. Key Takeaway

1. The Michael and Scott algorithm uses two independent atomic pointers for head and tail rather than any lock
2. A helping mechanism where one thread advances a lagging tail on behalf of another is required for correctness
3. A sentinel dummy node avoids special case logic around the empty to one element transition
4. The next topic covers a concurrent priority queue which applies similar atomic techniques to an ordered structure
