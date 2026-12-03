# Lock-Free Programming Exercises

*Master Concurrent Interview › Lock-Free Programming*

Source: https://algorithmxlr8.io/concurrency/lock-free-programming-exercises

*A skilled machinist does not just memorize the specifications of a lathe. They actually stand at the machine and cut real material until their hands understand exactly how the tool behaves under different pressures. This final topic in the lock free programming section works the same way. Rather than introducing a new concept it hands you concrete lock free structures to build using nothing but compare and swap and atomic operations covered across the previous two topics.*

---

## 1. Exercise One Building A Lock Free Stack Push

A lock free stack needs its push operation to safely handle many threads attempting to add a node at the exact same moment without ever using a traditional lock. The core idea is repeatedly attempting a compare and swap on the reference to the current top node until no other thread has changed it in between.

![Creating a new node pointing at the current top then attempting a compare and swap on the top reference. It loops back to recreate the node pointer whenever another thread pushed first and finishes once the swap succeeds](../images/lock-free-programming-exercises/1788723746370-484544472.png)

**java**

```java
class LockFreeStack<T> {
    private final AtomicReference<Node<T>> top = new AtomicReference<>();
    public void push(T value) {
        Node<T> newNode = new Node<>(value);
        Node<T> oldTop;
        do {
            oldTop = top.get();
            newNode.next = oldTop;
        } while (!top.compareAndSet(oldTop, newNode));
    }
}
```

*A complete lock free push implementation that repeatedly retries its compare and swap attempt until it succeeds against whatever the current top node happens to be*

---

## 2. Exercise Two Building A Lock Free Stack Pop

The pop side follows the same shape as push but must also handle the empty case correctly. It reads the current top checks whether the stack is empty and otherwise attempts a compare and swap moving the top reference to the next node in the chain.

![Reading the current top node then checking whether the stack is empty and returning an empty result if so. Otherwise it attempts a compare and swap moving top to the next node and loops back if another thread popped first](../images/lock-free-programming-exercises/1788723747316-461650497.png)

**java**

```java
public T pop() {
    Node<T> oldTop;
    Node<T> newTop;
    do {
        oldTop = top.get();
        if (oldTop == null) return null;
        newTop = oldTop.next;
    } while (!top.compareAndSet(oldTop, newTop));
    return oldTop.value;
}
```

*A complete lock free pop implementation handling the empty stack case explicitly before entering the same compare and swap retry loop used by push*

---

## 3. Watching Out For The ABA Problem Here

This simple lock free stack is actually vulnerable to the ABA problem covered in an earlier topic if nodes are ever reused after being popped. A production grade implementation typically pairs the top reference with a version stamp using AtomicStampedReference specifically to guard against this exact scenario.

---

## 4. Exercise Three Building A Simple Spin Lock

A spin lock is a lock built purely from an atomic boolean and a compare and swap loop rather than relying on the operating system to suspend and wake threads. A thread that fails to acquire it simply keeps retrying immediately in a tight loop instead of blocking.

![A thread attempting a compare and swap from unlocked to locked then entering the critical section on success or looping back and trying again immediately on failure then compare and swapping back from locked to unlocked when finished](../images/lock-free-programming-exercises/1788723748083-280175126.png)

**java**

```java
class SpinLock {
    private final AtomicBoolean locked = new AtomicBoolean(false);
    public void lock() {
        while (!locked.compareAndSet(false, true)) {
            // busy spin, retry immediately
        }
    }
    public void unlock() {
        locked.set(false);
    }
}
```

*A minimal spin lock implementation that busy waits by repeatedly retrying its compare and swap rather than ever asking the operating system to block the thread*

---

## 5. Why A Spin Lock Is Only Appropriate In Narrow Cases

A spin lock wastes CPU cycles actively while waiting rather than yielding that time to other work the way a blocking lock does. It only makes sense when the expected wait is extremely short typically shorter than the cost of an operating system context switch itself would be.

---

## 6. Exercise Four Building A Lock Free Counter

A shared counter built purely with an AtomicInteger and its built in compare and swap based methods avoids blocking entirely compared against a synchronized counter where every competing thread must wait its turn one at a time.

![A synchronized counter blocking every competing thread one at a time compared against an atomic counter that lets every thread retry its compare and swap without ever actually blocking](../images/lock-free-programming-exercises/1788723748732-711925927.png)

**java**

```java
class LockFreeCounter {
    private final AtomicInteger value = new AtomicInteger();
    public int incrementAndGet() {
        return value.incrementAndGet();
    }
}
```

*A lock free counter relying entirely on AtomicInteger's built in compare and swap based increment rather than any traditional synchronization at all*

---

## 7. Exercise Five Diagnosing A Broken Lock Free Attempt

**java**

```java
// broken, not actually atomic despite looking similar
public void push(T value) {
    Node<T> newNode = new Node<>(value);
    newNode.next = top.get();
    top.set(newNode); // BUG, another thread could push between get and set
}
```

*A broken push implementation that reads the current top and sets a new one as two separate steps. This leaves a gap where another thread's concurrent push can be silently overwritten and lost*

This broken version replaces the compare and swap loop with a plain read followed by a plain write. Since those two calls are not atomic together another thread pushing in between causes one of the two pushes to be silently lost. That is exactly the same failure mode a lost update race condition produces.

---

## 8. A General Process For Building Any Lock Free Structure

- Identify the exact single reference or value that needs to change atomically
- Read the current state without modifying anything yet
- Compute the desired new state entirely from that local read
- Attempt a compare and swap from the old state to the new state
- Loop back to reread and recompute whenever that compare and swap fails

---

## 9. Why Real Interviews Use Exactly This Format

Asking a candidate to implement a lock free stack or a spin lock from scratch is a common way senior concurrency knowledge gets tested directly. Practicing the exact read compute compare and swap retry shape repeatedly matters far more than memorizing any single example by heart.

---

## 10. Common Mistakes When Working Through These Exercises

- Replacing a compare and swap loop with a plain get followed by a plain set which silently loses atomicity entirely
- Ignoring the ABA problem in a structure that reuses or recycles nodes after they are removed
- Using a spin lock for a scenario where the expected wait is long enough to make busy waiting wasteful
- Forgetting to handle the empty case explicitly in a lock free pop or dequeue operation

---

## 11. How To Present Your Implementation Cleanly In An Interview

1. State clearly which single reference or value your compare and swap loop is protecting
2. Walk through what happens when two threads attempt the operation at the exact same moment
3. Mention the ABA problem proactively if your structure could plausibly reuse memory or references
4. Explain why you chose a lock free approach over a traditional lock for this specific scenario

---

## 12. Quick Practice Questions

Try implementing or reasoning through each of these before checking the answer against the exercises above.

1. Why does a lock free stack push need a retry loop around its compare and swap call
2. What specific bug appears if a lock free push is implemented with a plain get followed by a plain set
3. Why is a spin lock only appropriate for extremely short expected wait times
4. How would you extend the simple lock free stack shown here to guard against the ABA problem

> 💡 **Self Check**
> 
> If you can implement a correct lock free stack push and pop from memory including the retry loop you have genuinely internalized this entire section.

---

## 13. Key Takeaway

1. Every lock free structure in this section follows the same read compute compare and swap retry shape
2. Replacing a compare and swap loop with separate get and set calls silently breaks atomicity
3. A spin lock trades CPU cycles for avoiding an operating system level context switch and only fits very short waits
4. The next section moves into reusable concurrency patterns that combine these primitives into complete solutions
