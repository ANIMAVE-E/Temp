# Print Zero Even Odd

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/synchronization-problems-print-zero-even-odd

*Picture a relay race with three specialized runners where the exact same first runner always starts every single leg of the race and control then passes to whichever of the other two runners matches the current leg number since odd numbered legs go to one runner and even numbered legs go to the other. This print zero even odd problem extends the two thread alternation idea from the previous topic into a genuine three way coordination challenge.*

---

## 1. Understanding The Problem

Three threads must cooperate to print a sequence like zero one zero two zero three and so on up to some limit. The zero thread always prints a zero immediately before every single number. The odd thread only prints odd numbers and the even thread only prints even numbers.

![A zero thread printing a zero before every number an odd thread printing the number whenever it is odd and an even thread printing the number whenever it is even. It cycles back to the zero thread after every single number](../images/synchronization-problems-print-zero-even-odd/1788725389246-553031880.png)

> 💡 **Definition**
> 
> This problem requires three threads to coordinate to print zero even and odd numbers in the correct sequence. The zero thread always runs first for each number and hands off correctly to either the odd or even thread depending on that number's parity.

---

## 2. Extending The Turn Tracking Idea To Three Roles

Rather than a simple boolean flag this problem needs a shared state variable capable of representing three distinct turns. The zero thread checks whether it is its turn prints zero and then sets the state to whichever of odd or even should run next based on the upcoming number's parity.

![A shared state variable tracking whose turn it is among three roles where the zero thread prints and hands off to whichever of odd or even matches the next number and that thread prints and hands control back to zero afterward](../images/synchronization-problems-print-zero-even-odd/1788725390146-188814694.png)

**java**

```java
class ZeroEvenOdd {
    private int state = 0; // 0 = zero's turn, 1 = odd's turn, 2 = even's turn
    private final Object lock = new Object();

    public void zero(IntConsumer printNumber) throws InterruptedException {
        for (int i = 1; i <= n; i++) {
            synchronized (lock) {
                while (state != 0) lock.wait();
                printNumber.accept(0);
                state = (i % 2 == 1) ? 1 : 2;
                lock.notifyAll();
            }
        }
    }

    public void odd(IntConsumer printNumber) throws InterruptedException {
        for (int i = 1; i <= n; i += 2) {
            synchronized (lock) {
                while (state != 1) lock.wait();
                printNumber.accept(i);
                state = 0;
                lock.notifyAll();
            }
        }
    }

    public void even(IntConsumer printNumber) throws InterruptedException {
        for (int i = 2; i <= n; i += 2) {
            synchronized (lock) {
                while (state != 2) lock.wait();
                printNumber.accept(i);
                state = 0;
                lock.notifyAll();
            }
        }
    }
}
```

*A three state shared variable coordinated through the exact same wait and notify signaling mechanics from the previous topic extended to route control among three distinct roles*

---

## 3. Why NotifyAll Is Essentially Required Here

With three different threads potentially waiting on the exact same lock calling plain notify risks waking the wrong one entirely since the runtime picks arbitrarily among all current waiters. NotifyAll wakes every waiting thread and lets each one recheck the shared state itself to decide whether it is actually its turn.

> **Interview Tip**
> 
> Explicitly explaining why notify alone becomes unsafe once more than two threads share a single wait set is a strong way to demonstrate you understand the underlying mechanics rather than just adapting the previous problem's code by pattern matching.

---

## 4. An Alternative Using Three Semaphores

Following the same pattern from the previous topic three separate semaphores can replace the single shared state variable. The zero semaphore starts with one permit so it runs first. The odd and even semaphores each start with zero permits and only receive a release from the zero thread once it determines whose turn comes next.

![Three separate semaphores where the zero semaphore starts with one permit so it runs first while the odd and even semaphores both start with zero permits and wait until the zero thread specifically releases the correct one](../images/synchronization-problems-print-zero-even-odd/1788725390846-718180542.png)

---

## 5. Why This Problem Naturally Follows The Previous One

This problem is a direct escalation of the two thread alternation problem covered in the previous topic. Recognizing that escalation explicitly during an interview rather than treating this as an entirely unrelated new problem demonstrates a stronger grasp of the underlying pattern.

---

## 6. Common Mistakes Engineers Make On This Problem

- Calling notify instead of notifyAll once three threads share the same wait set
- Computing the next state incorrectly so the zero thread hands off to the wrong role for a given number's parity
- Forgetting that the odd and even threads each only iterate every other number rather than every single number
- Introducing three separate locks instead of one shared lock which reintroduces the exact ordering problem the pattern is meant to solve

---

## 7. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can generalize a two thread coordination pattern to three participants correctly rather than needing an entirely new mental model. It also naturally tests the notify versus notifyAll distinction under real pressure.

---

## 8. How To Explain Your Solution Cleanly In An Interview

1. State explicitly that this problem generalizes the previous two thread alternation problem to three roles
2. Explain why a single shared state variable with three possible values replaces the earlier boolean flag
3. Justify using notifyAll instead of notify given that three separate threads now share one wait set
4. Walk through what happens for the first few numbers to prove the handoff logic is correct

---

## 9. Common Misconceptions

- This problem does not require three separate locks since a single shared lock still coordinates all three threads correctly
- The odd and even threads are not required to check every number since they only cover their own half of the full sequence
- Using three semaphores is not a fundamentally different approach from the shared state variable since it is the same turn taking idea expressed differently
- This problem does not become easier by adding more locks since more locks generally only add more coordination complexity

---

## 10. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does this problem require notifyAll rather than the simpler notify used in the previous topic
2. How does the zero thread decide whether to hand control to the odd thread or the even thread
3. How would the three semaphore alternative decide which specific semaphore to release after zero prints
4. How does this problem generalize the two thread alternation problem from the previous topic

> 💡 **Self Check**
> 
> If you can explain exactly why notify alone becomes unsafe with three waiting threads you have genuinely internalized this problem.

---

## 11. An Alternative Implementation Using Three Semaphores In Detail

Rather than a single shared integer state variable this problem can be solved with three separate binary semaphores one per role following the exact same handoff idea used in the print foo bar alternately problem covered earlier in this section.

![A zero semaphore starting with one permit so it runs first while the odd and even semaphores both start with zero permits and wait until the zero thread specifically releases the correct one for the upcoming numbers parity](../images/synchronization-problems-print-zero-even-odd/1788758581731-833828935.png)

**java**

```java
class ZeroEvenOddSemaphore {
    private final Semaphore zeroSem = new Semaphore(1);
    private final Semaphore oddSem = new Semaphore(0);
    private final Semaphore evenSem = new Semaphore(0);
    private int current = 1;

    void zero(IntConsumer printNumber) throws InterruptedException {
        for (int i = 1; i <= n; i++) {
            zeroSem.acquire();
            printNumber.accept(0);
            if (current % 2 == 1) oddSem.release(); else evenSem.release();
        }
    }

    void odd(IntConsumer printNumber) throws InterruptedException {
        for (int i = 1; i <= n; i += 2) {
            oddSem.acquire();
            printNumber.accept(current++);
            zeroSem.release();
        }
    }

    void even(IntConsumer printNumber) throws InterruptedException {
        for (int i = 2; i <= n; i += 2) {
            evenSem.acquire();
            printNumber.accept(current++);
            zeroSem.release();
        }
    }
}
```

*Three binary semaphores handing control between zero odd and even in strict rotation while avoiding any explicit shared state variable or manual while loop entirely*

---

## 12. Why The Zero Thread Alone Decides Which Semaphore To Release

Only the zero thread ever inspects the current number's parity before deciding whether to release the odd or the even semaphore. Neither the odd thread nor the even thread ever needs to check parity themselves since they simply wait to be woken.

![The number about to be printed being checked for its parity by the zero thread alone which releases the odd semaphore for an odd number or the even semaphore for an even number so the correct thread proceeds next](../images/synchronization-problems-print-zero-even-odd/1788758582645-286840108.png)

---

## 13. Comparing The Wait Notify Version Against The Semaphore Version

| Aspect | Shared State With Wait Notify | Three Semaphore Version |
|---|---|---|
| Coordination mechanism | One integer state variable and notifyAll | Three independent binary semaphores |
| Risk if implemented incorrectly | Waking the wrong thread if notify is used instead of notifyAll | Releasing the wrong semaphore for a given parity |
| Readability | Requires tracing through the shared state transitions | Reads closer to a direct translation of the turn order |

---

## 14. A Common Mistake Specific To The Semaphore Version

Forgetting to release the zero semaphore at the end of both the odd and even methods leaves the zero thread permanently blocked after printing its very next zero since nothing would ever hand control back to it.

- The odd thread must release the zero semaphore immediately after printing its own number
- The even thread must do the exact same thing after printing its own number
- Forgetting either release deadlocks the entire sequence partway through

---

## 15. Extending This Problem To Four Threads With A Modulo Case

A natural follow up extends this problem with a fourth thread printing multiples of a specific number such as five requiring an additional semaphore and an additional parity style check inside the zero thread before it decides which of now three possible semaphores to release.

---

## 16. Why Interviewers Often Ask For Both Implementations

Asking a candidate to implement both the shared state version and the semaphore version back to back tests whether they understand the underlying turn taking problem deeply enough to express it through two structurally different primitives rather than having memorized only one specific solution.

---

## 17. A Deeper Look At Why NotifyAll Was Required Earlier

Revisiting the original wait notify solution three threads sharing one lock and one condition genuinely require notifyAll rather than notify since the runtime has no way to know which specific one of the three waiting threads actually needs to wake up for a given state transition.

---

## 18. Quick Practice Questions For The Semaphore Variant

1. Why does only the zero thread need to check the current numbers parity
2. What would go wrong if the odd thread forgot to release the zero semaphore
3. How would you extend this three semaphore design to support a fourth role printing multiples of five
4. Why might an interviewer prefer the semaphore version over the shared state version for readability

---

## 19. Tracing Through A Concrete Example Sequence

Walking through the first five numbers concretely makes the rotation easy to verify. Zero prints first then hands off to the odd thread for one then back to zero then to the even thread for two then back to zero then to the odd thread again for three.

![The first several outputs of this problem alternating zero one zero two zero three showing the strict rotation between the zero thread and whichever of odd or even matches the next numbers parity](../images/synchronization-problems-print-zero-even-odd/1788758681885-224410424.png)

---

## 20. Why This Problem Is A Favorite Warm Up Question

Interviewers often use this problem as an early warm up specifically because it is approachable enough to solve within a few minutes yet still tests the exact wait notify or semaphore fundamentals that harder problems later in an interview will build on.

---

## 21. A Common Off By One Mistake In The Odd And Even Loops

A frequent implementation mistake starts the odd thread's loop counter at zero instead of one or fails to increment by two each iteration. This produces a sequence that skips or repeats a number entirely even though the underlying synchronization logic is otherwise completely correct.

**java**

```java
// correct loop bounds for the odd and even threads
for (int i = 1; i <= n; i += 2) { /* odd thread body */ }
for (int i = 2; i <= n; i += 2) { /* even thread body */ }
```

*Correct loop bounds ensuring the odd thread only ever prints odd numbers and the even thread only ever prints even numbers with neither skipping nor repeating any value*

---

## 22. How This Problem Connects To Round Robin Scheduling

The strict rotation enforced here is conceptually similar to a round robin scheduler giving each of several tasks a fixed turn in sequence except here the turns are triggered by explicit signaling rather than a timer interrupting after a fixed time slice.

---

## 23. Testing This Solution Thoroughly

- Run the solution with a small value of n first and manually verify the printed sequence by eye
- Run it repeatedly under a stress test to catch a rare race that only manifests occasionally
- Test with n equal to one and n equal to zero to confirm the edge cases terminate cleanly
- Confirm all three threads actually terminate rather than one being left waiting forever

---

## 24. What Happens At Termination For Each Thread

Once every number up to n has been printed each of the three threads must exit its own loop cleanly. A thread stuck waiting past the last valid iteration indicates a bug in how the loop bounds interact with the shared state or semaphore signaling.

---

## 25. A Note On Thread Safety Of The Shared Counter Variable

The shared current variable incremented by both the odd and even threads must itself be accessed safely either by keeping it inside the same synchronized block as the state check or by relying on the semaphore acquisition itself to establish the necessary happens before relationship.

---

## 26. Summary Comparison With The Earlier Foo Bar Problem

| Aspect | Print Foo Bar Alternately | Print Zero Even Odd |
|---|---|---|
| Number of participating threads | Two | Three |
| State representation | A single boolean flag | A three way integer state or three semaphores |
| Core lesson | Basic two way turn taking | Generalizing turn taking to more than two roles |

---

## 27. Final Practice Prompt

Before moving to the next problem in this section try implementing this solution completely from memory in a language other than the one shown here. Translating the exact same logic into a different syntax is a strong test of whether you understand the underlying mechanics rather than having memorized the specific code shown.

---

## 28. One More Perspective Before Moving On

This problem quietly teaches a lesson that reappears throughout the rest of this section. Generalizing a two participant coordination pattern to three or more participants almost always means widening the shared state representation rather than inventing an entirely new mechanism.

---

## 29. Key Takeaway

1. This problem generalizes two thread alternation into a three way coordination challenge
2. A shared state variable with three possible values or three separate semaphores both solve it correctly
3. NotifyAll becomes essentially required once more than two threads share the same underlying wait set
4. The next topic extends this exact same coordination idea to four threads in the classic fizz buzz problem
