# Compare-And-Swap (CAS)

*Master Concurrent Interview › Lock-Free Programming*

Source: https://algorithmxlr8.io/concurrency/compare-and-swap-cas

*Picture a vending machine that only dispenses a snack if the exact coin you insert matches the exact coin it currently expects. It checks that match and drops the snack in one single uninterruptible motion with no possible moment where someone could sneak a different coin in halfway through. Compare and swap works exactly like this at the level of a single CPU instruction. It compares a memory location against an expected value and only writes a new value if that comparison succeeds with the entire compare and write happening as one indivisible hardware operation.*

---

## 1. What Compare And Swap Actually Does

Compare and swap reads a memory location compares it against an expected value the caller supplies and writes a new value only if that comparison matches. If the comparison fails the operation simply reports failure and writes nothing at all.

![Reading the current value at a memory location then comparing it against the expected value then atomically writing the new value if it still matches or returning failure with no write at all if it does not match](../images/compare-and-swap-cas/1788723457894-280585376.png)

> 💡 **Definition**
> 
> Compare and swap is an atomic instruction that updates a memory location only if it still holds an expected value. This atomic read compare and write forms the basis of many lock free algorithms.

---

## 2. Why This Runs As A Single CPU Instruction

Compare and swap is implemented directly in hardware as a single indivisible CPU instruction on essentially every modern processor architecture. Since the entire read compare and write happens as one atomic step no other core can ever observe it in a half finished state.

![A single CPU instruction handling the read compare and write together as one atomic step so no other core can ever observe a half finished state. This is exactly what lets code avoid a traditional lock entirely](../images/compare-and-swap-cas/1788723458808-264921292.png)

**java**

```java
AtomicInteger counter = new AtomicInteger(5);
boolean success = counter.compareAndSet(5, 6);
// success is true, the value moved from 5 to 6 atomically
boolean secondAttempt = counter.compareAndSet(5, 7);
// secondAttempt is false, the value is already 6 not 5
```

*A compare and set call succeeding only when the current value still matches the expected value passed in. It fails harmlessly otherwise with no partial update ever occurring*

---

## 3. The Standard Compare And Swap Retry Loop

Since compare and swap can fail whenever another thread changes the value first the standard usage pattern wraps it in a loop that rereads the current value recomputes the desired new value and retries the swap until it finally succeeds.

![Reading the current value then computing the desired new value from it then attempting a compare and swap from old to new. It loops back to reread and recompute whenever another thread changed the value first and finishes once the swap finally succeeds](../images/compare-and-swap-cas/1788723459477-532358950.png)

**java**

```java
AtomicInteger counter = new AtomicInteger();
int oldValue, newValue;
do {
    oldValue = counter.get();
    newValue = oldValue + 1;
} while (!counter.compareAndSet(oldValue, newValue));
```

*The standard compare and swap retry loop that keeps rereading and recomputing until its swap attempt finally succeeds against whatever the current value happens to be*

---

## 4. Why This Avoids A Traditional Lock Entirely

A traditional lock forces every other thread to fully block while one thread works. A compare and swap retry loop instead lets every thread keep making progress since a failed attempt simply means retrying immediately rather than waiting for anyone else to release anything at all.

> **Interview Tip**
> 
> A strong answer distinguishes compare and swap from a lock by pointing out that no thread ever blocks another. A failed attempt only costs that one thread a quick retry rather than costing every other thread a wait.

---

## 5. The Famous ABA Problem

A subtle failure mode called the ABA problem occurs when a value changes from A to B and then back to A again before a compare and swap checks it. The compare and swap sees the expected value A and succeeds even though the value genuinely changed twice in between. This can be wrong for certain algorithms that care about that intermediate change.

![A value starting at A then another thread changing it to B then changing it back to A again. This causes a compare and swap expecting A to succeed even though the value actually changed twice in between](../images/compare-and-swap-cas/1788723460159-547129903.png)

- The classic example is a lock free stack where a node gets popped then reused elsewhere and then pushed back with the same memory address
- A compare and swap checking only the pointer value cannot distinguish this reused node from the original one
- The standard fix attaches a version counter alongside the value so each genuine change is distinguishable even if the value returns to something seen before

---

## 6. Fixing The ABA Problem With A Version Counter

**java**

```java
AtomicStampedReference<Node> ref = new AtomicStampedReference<>(initialNode, 0);
int[] stampHolder = new int[1];
Node current = ref.get(stampHolder);
int currentStamp = stampHolder[0];
ref.compareAndSet(current, newNode, currentStamp, currentStamp + 1);
```

*Pairing every value with an incrementing stamp so a compare and swap only succeeds when both the value and the stamp still match. This correctly detects a value that changed and changed back*

---

## 7. Compare And Swap Across The Languages Covered In This Course

Java exposes this through the Atomic classes covered in the very next topic. C plus plus provides std atomic compare_exchange_weak and compare_exchange_strong directly. C sharp offers Interlocked.CompareExchange. Go's sync atomic package provides CompareAndSwap functions for the common integer and pointer types.

---

## 8. Weak Versus Strong Compare And Swap

Some platforms including C plus plus distinguish a weak version that may occasionally fail even when the comparison would have matched from a strong version that only fails when the comparison genuinely does not match. The weak version can be faster on certain hardware and is meant to be used inside a retry loop anyway.

---

## 9. Real World Example A Lock Free Counter

A shared counter implemented purely with a compare and swap retry loop rather than any lock at all is a common building block underneath higher level atomic counter types. It lets many threads increment the same counter with far less contention overhead than a traditional lock would introduce.

---

## 10. Real World Example A Lock Free Stack Push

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

*Pushing onto a lock free stack by repeatedly attempting a compare and swap on the top reference until no other thread has changed it in the meantime*

---

## 11. Common Mistakes Engineers Make

- Forgetting to wrap a compare and swap call inside a retry loop and only attempting it once
- Overlooking the ABA problem in an algorithm that reuses memory or object references
- Assuming compare and swap eliminates all contention rather than just avoiding blocking
- Using compare and swap for a scenario complex enough that a well tested lock based structure would be clearer and safer

---

## 12. Why Interviewers Test This

This topic checks whether a candidate understands the actual atomic hardware primitive underneath higher level constructs like atomic counters. It also reveals whether a candidate knows the ABA problem which is a favorite deeper follow up question.

---

## 13. How To Explain This Cleanly In An Interview

1. Define compare and swap as an atomic instruction that updates a value only if it still matches an expected value
2. Explain the standard retry loop pattern used whenever a compare and swap attempt fails
3. Contrast it against a traditional lock by pointing out that no thread ever blocks another
4. Describe the ABA problem and how a version counter or stamped reference fixes it

---

## 14. Common Misconceptions

- Compare and swap is not a software level trick but a real single hardware instruction on modern processors
- A failed compare and swap attempt does not mean anything went wrong since it simply means another thread updated the value first
- Compare and swap does not eliminate contention entirely since many threads can still retry against the same value repeatedly
- The ABA problem is a genuine correctness risk rather than a purely theoretical curiosity

---

## 15. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. What three things does a compare and swap operation check and do atomically
2. Why does a compare and swap based algorithm typically wrap the call in a retry loop
3. What exactly is the ABA problem and what is the standard fix for it
4. How does compare and swap differ from a traditional lock in terms of blocking behavior

> 💡 **Self Check**
> 
> If you can explain why a version counter fixes the ABA problem without changing the actual value being compared you have genuinely internalized this topic.

---

## 16. Key Terminology Recap

- Compare and swap atomically updates a memory location only if it still matches an expected value
- A retry loop is the standard pattern used to handle a failed compare and swap attempt
- The ABA problem occurs when a value changes and changes back before a compare and swap checks it
- A version counter or stamped reference is the standard fix for the ABA problem

---

## 17. Key Takeaway

1. Compare and swap is a single atomic hardware instruction that forms the foundation of lock free programming
2. A retry loop handles the case where another thread updates the value before a given attempt succeeds
3. The ABA problem is a genuine subtle risk that a version counter reliably fixes
4. The next topic covers atomic operations which build higher level safe constructs directly on top of compare and swap
