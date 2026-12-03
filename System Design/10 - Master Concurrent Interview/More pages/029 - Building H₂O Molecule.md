# Building H₂O Molecule

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/synchronization-problems-building-h2o-molecule

*Picture a boarding gate agent for a specialty tour that only ever admits guests in groups of exactly three made of two people wearing a red badge and one person wearing a blue badge while holding everyone at the gate until that exact combination is ready to walk through together. Building an h2o molecule brings this exact fixed ratio grouping requirement to concurrent programming. It coordinates hydrogen and oxygen threads so they only ever combine in valid groups of two hydrogen atoms to one oxygen atom.*

---

## 1. Understanding The Problem

Threads representing hydrogen and oxygen atoms arrive at unpredictable times and in unpredictable order. They must synchronize so that they form complete water molecules with each one made of exactly two hydrogen threads and exactly one oxygen thread bonding together at the same moment.

![Many hydrogen threads and oxygen threads arriving independently and needing to be grouped so that exactly two hydrogen threads and one oxygen thread come together to form one complete water molecule at a time](../images/synchronization-problems-building-h2o-molecule/1788725728885-674635407.png)

> 💡 **Definition**
> 
> This problem requires threads representing hydrogen and oxygen atoms to synchronize so that water molecules form in the correct two to one ratio. No molecule may ever form with the wrong count of either atom type.

---

## 2. Why A Naive Approach Breaks The Ratio

Simply letting any three arriving threads bond together the moment three of them happen to be present risks forming an invalid molecule such as three hydrogen threads bonding together with no oxygen present at all. This violates the required chemistry entirely.

![Three hydrogen threads incorrectly bonding together without any oxygen thread present at all. This forms an invalid molecule that violates the required two hydrogen to one oxygen ratio](../images/synchronization-problems-building-h2o-molecule/1788725729998-574461546.png)

---

## 3. The Semaphore And Barrier Based Solution

A hydrogen semaphore limits how many hydrogen threads can proceed in any given round to exactly two. An oxygen semaphore limits oxygen threads to exactly one per round. Once both semaphores have released their limited threads a barrier holds all three until every one of them is actually present before letting them bond together.

![A hydrogen semaphore allowing only two hydrogen threads through per round and an oxygen semaphore allowing only one oxygen thread through per round while a barrier holds all three until every one of them is ready before they bond together at once](../images/synchronization-problems-building-h2o-molecule/1788725730730-563433967.png)

**java**

```java
class H2O {
    private final Semaphore hydrogenSem = new Semaphore(2);
    private final Semaphore oxygenSem = new Semaphore(1);
    private final CyclicBarrier barrier = new CyclicBarrier(3);

    public void hydrogen(Runnable releaseHydrogen) throws Exception {
        hydrogenSem.acquire();
        releaseHydrogen.run();
        barrier.await();
        hydrogenSem.release();
    }

    public void oxygen(Runnable releaseOxygen) throws Exception {
        oxygenSem.acquire();
        releaseOxygen.run();
        barrier.await();
        oxygenSem.release();
    }
}
```

*A semaphore capping each atom type to its required count per round combined with a barrier that holds all three threads until every one of them has actually arrived. This guarantees every completed group is a valid molecule*

---

## 4. Why The Barrier Is The Piece That Actually Enforces Correctness

The semaphores alone only limit how many threads of each type can be released into a given round. It is specifically the barrier requiring exactly three parties to arrive before any of them proceeds that guarantees a complete valid molecule forms before any bonding actually happens.

> **Interview Tip**
> 
> Recognizing this problem as a direct application of the barrier concept covered earlier in the synchronization primitives section combined with semaphores limiting each atom type's count is a strong way to connect this problem back to core primitives rather than treating it as an isolated puzzle.

---

## 5. Why Releasing The Semaphore Permits After The Barrier Matters

Releasing each semaphore permit only after the barrier completes ensures a new round of hydrogen and oxygen threads cannot start forming a new molecule until the current group has actually finished bonding together. This keeps distinct molecules cleanly separated from each other.

---

## 6. An Alternative Using A Counting Approach

A simpler but less elegant alternative tracks counts of waiting hydrogen and oxygen threads directly using a lock and a condition then releases exactly two hydrogen and one oxygen thread together the moment enough of each have accumulated. This works correctly but requires more careful manual bookkeeping than the semaphore and barrier combination.

---

## 7. Common Mistakes Engineers Make On This Problem

- Letting any three threads regardless of type bond together instead of enforcing the specific two to one ratio
- Releasing semaphore permits before the barrier completes which allows a new round to start prematurely
- Using a single semaphore for both atom types instead of two separate semaphores capping each type's count individually
- Forgetting that a CyclicBarrier automatically resets itself which is exactly what allows multiple molecules to form in sequence

---

## 8. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can combine two distinct primitives namely semaphores and a barrier to enforce a specific numeric ratio requirement rather than a simple turn based alternation like the earlier problems in this section.

---

## 9. How To Explain Your Solution Cleanly In An Interview

1. State the exact two to one ratio requirement explicitly before writing any code
2. Explain why a semaphore alone is not enough and a barrier is specifically needed to enforce group completeness
3. Walk through why releasing semaphore permits after the barrier keeps separate molecules from overlapping incorrectly
4. Mention the CyclicBarrier's automatic reset behavior as what enables forming multiple molecules over time

---

## 10. Common Misconceptions

- This problem is not solved correctly by simply waiting for any three threads regardless of their specific type
- A single shared semaphore is not sufficient since each atom type needs its own independently enforced count
- The barrier in this solution is not optional since it is the actual mechanism guaranteeing group completeness
- This problem is not fundamentally different from ordinary semaphore usage since it specifically combines semaphores with a barrier for group coordination

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why is limiting hydrogen and oxygen threads with separate semaphores not sufficient on its own
2. What specific role does the barrier play in guaranteeing a valid molecule forms
3. Why must semaphore permits be released only after the barrier completes rather than before
4. How does a CyclicBarrier's automatic reset behavior enable forming multiple molecules over time

> 💡 **Self Check**
> 
> If you can explain exactly why the barrier rather than the semaphores is what guarantees correctness you have genuinely internalized this problem.

---

## 12. A Complete Reference Implementation Using CyclicBarrier

Java's CyclicBarrier class exists specifically for this exact requirement of making a fixed size group wait for each other before proceeding together.

![A CyclicBarrier configured for exactly three parties where each party calls await and blocks until all three have arrived. All three are then released together at the exact same moment](../images/synchronization-problems-building-h2o-molecule/1788759578873-496094499.png)

**java**

```java
class H2O {
    private final Semaphore hydrogenSem = new Semaphore(2);
    private final Semaphore oxygenSem = new Semaphore(1);
    private final CyclicBarrier barrier = new CyclicBarrier(3);

    public void hydrogen(Runnable releaseHydrogen) throws Exception {
        hydrogenSem.acquire();
        try {
            releaseHydrogen.run();
            barrier.await();
        } finally {
            hydrogenSem.release();
        }
    }

    public void oxygen(Runnable releaseOxygen) throws Exception {
        oxygenSem.acquire();
        try {
            releaseOxygen.run();
            barrier.await();
        } finally {
            oxygenSem.release();
        }
    }
}
```

*A CyclicBarrier configured for exactly three parties combined with semaphores capping the count of each atom type. This guarantees every completed group is a valid two to one water molecule*

---

## 13. Why CyclicBarrier Automatically Resets Itself

A CyclicBarrier is specifically designed to be reused across many rounds without any manual reset code needed at all.

![Round one completing with two hydrogen and one oxygen bonding together then the barrier automatically resetting itself so a new round can begin cleanly with a completely fresh group of three parties](../images/synchronization-problems-building-h2o-molecule/1788759578009-167345610.png)

This automatic reset is exactly what lets this design form molecule after molecule indefinitely without any additional bookkeeping.

---

## 14. Why Releasing Semaphore Permits Inside A Finally Block Matters Here

Wrapping the release call in a finally block ensures the permit gets returned even if an exception occurs during the actual bonding action.

Without this safeguard a single failure partway through one round could permanently strand a permit and eventually stall every future round.

---

## 15. Comparing CyclicBarrier To A Manually Built Barrier

| Aspect | CyclicBarrier | Manually Built Barrier |
|---|---|---|
| Reset behavior | Automatic after every round | Must be implemented explicitly |
| Implementation effort | Minimal since it is built into the standard library | Requires careful manual counter and wait logic |
| Risk of subtle bugs | Low since it is well tested library code | Higher since it is easy to miss an edge case |

---

## 16. A Manually Built Barrier For Comparison

**java**

```java
class ManualBarrier {
    private int count = 0;
    private final int parties;
    private final Object lock = new Object();

    void await() throws InterruptedException {
        synchronized (lock) {
            count++;
            if (count == parties) {
                count = 0;
                lock.notifyAll();
            } else {
                while (count != 0) lock.wait();
            }
        }
    }
}
```

*A hand rolled barrier tracking arrivals with a shared counter and resetting itself once the last party arrives. This illustrates what CyclicBarrier actually does internally*

---

## 17. Why Understanding The Manual Version Still Matters

Even though CyclicBarrier handles this correctly out of the box being able to build the equivalent behavior manually proves genuine understanding rather than only knowing which class name to import.

---

## 18. A Subtle Failure Mode If The Barrier Size Is Wrong

Configuring the barrier for the wrong number of parties such as two instead of three causes it to release a group before every actual participant has genuinely arrived.

- Double check the barrier party count matches the exact number of roles that must assemble together
- Confirm every one of those roles actually calls await exactly once per round
- Verify no role can somehow skip its own await call under an exception path

---

## 19. Real World Analogy Extended Further

A car pool requiring exactly four riders before departing behaves exactly like this barrier since it automatically resets for the next departure once the current group of four actually leaves.

---

## 20. Quick Practice Questions

1. Why does CyclicBarrier fit this problem better than a one time use barrier would
2. What would happen if the barrier were configured for the wrong number of parties
3. Why must semaphore permits be released inside a finally block in this specific design
4. How would you implement the equivalent of CyclicBarrier manually using wait and notify

---

## 21. Extending This Problem To A Different Molecule Ratio

A hypothetical molecule requiring three of one atom and two of another simply needs the semaphore permit counts and the barrier party count adjusted to match that new ratio.

**java**

```java
// generalized to any fixed ratio, only the constants change
Semaphore atomASem = new Semaphore(3);
Semaphore atomBSem = new Semaphore(2);
CyclicBarrier barrier = new CyclicBarrier(5);
```

*The exact same structural design generalizing cleanly to any fixed ratio molecule simply by adjusting the semaphore permit counts and the barrier party count to match*

---

## 22. Why This Generalization Works So Cleanly

Nothing about the core design actually depends on the specific numbers two and one used in the classic water molecule version.

The semaphores enforce the correct count of each type while the barrier enforces that a complete group has genuinely assembled regardless of what those exact counts happen to be.

---

## 23. A Real World System That Mirrors This Exact Ratio Requirement

A batch processing system that only starts a job once exactly three input files and one configuration file have all arrived mirrors this exact fixed ratio synchronization requirement.

- Each file type gets its own semaphore capped at its required count for one batch
- A barrier configured for the total files needed ensures a batch never starts incomplete
- The same automatic reset behavior lets the system process batch after batch continuously

---

## 24. Common Mistakes Engineers Make On This Problem

- Configuring the CyclicBarrier for the wrong total party count after generalizing to a new ratio
- Forgetting that semaphore permits must still be released even when generalizing beyond the original two to one case
- Assuming the barrier alone is sufficient without also capping each type through its own semaphore

---

## 25. Quick Practice Questions For The Generalized Version

1. How would you adjust this design for a molecule requiring three of one atom and two of another
2. Why does the barrier party count need to equal the total number of atoms in one complete group
3. What real world batch processing scenario mirrors this exact fixed ratio requirement

---

## 26. A Final Thought

> **Interview Tip**
> 
> Demonstrating that you can generalize this solution beyond the specific two to one water molecule ratio shown in the textbook version is a strong signal that you understand the underlying mechanism rather than having memorized one specific scenario.

---

## 27. Key Takeaway Revisited

> **Interview Tip**
> 
> Explicitly naming CyclicBarrier and explaining why its automatic reset behavior fits this problem so well is a strong way to connect this classic problem back to a concrete standard library tool.

---

## 28. Key Takeaway

1. This problem enforces a specific numeric ratio between two different thread types rather than a simple alternation
2. Semaphores cap each atom type's count per round while a barrier enforces that a complete group actually assembles
3. Releasing semaphore permits only after the barrier completes keeps separate molecules cleanly separated
4. The next topic covers the readers writers problem which returns to the reader writer pattern from a classic interview framing
