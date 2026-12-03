# Print Foo Bar Alternately

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/synchronization-problems-print-foo-bar-alternately

*Picture two people trying to have a polite conversation where each one is supposed to speak exactly once before the other responds but neither one actually waits for a cue and they simply talk whenever they feel like it. The conversation degenerates into random overlapping fragments rather than a clean back and forth exchange. Two threads trying to alternately print foo and bar face the exact same problem. This classic interview question tests whether you can enforce that strict back and forth ordering correctly.*

---

## 1. Understanding The Problem

Two threads are given the job of printing foo and bar respectively a fixed number of times. The required output must strictly alternate as foo bar foo bar and so on. Without any coordination between them both threads simply run at whatever pace the scheduler happens to give them.

![A foo thread and a bar thread both running freely with no coordination between them. This produces a scrambled output order like foo foo bar rather than the required strict alternation](../images/synchronization-problems-print-foo-bar-alternately/1788725254398-442366902.png)

> 💡 **Definition**
> 
> This problem requires two threads to print foo and bar alternately in the correct order using synchronization. The core challenge is enforcing strict turn taking between two otherwise independent threads.

---

## 2. The Turn Based Solution Using A Shared Flag

A shared flag tracks whose turn it currently is. The foo thread waits until that flag says foo prints it and flips the flag to bar. The bar thread does the exact mirror image waiting for bar printing it and flipping the flag back to foo.

![A shared turn flag that the foo thread waits on before printing foo and flipping it to bar and that the bar thread waits on before printing bar and flipping it back to foo](../images/synchronization-problems-print-foo-bar-alternately/1788725255295-300620432.png)

**java**

```java
class FooBar {
    private final Object lock = new Object();
    private boolean fooTurn = true;

    public void foo() throws InterruptedException {
        for (int i = 0; i < n; i++) {
            synchronized (lock) {
                while (!fooTurn) lock.wait();
                System.out.print("foo");
                fooTurn = false;
                lock.notifyAll();
            }
        }
    }

    public void bar() throws InterruptedException {
        for (int i = 0; i < n; i++) {
            synchronized (lock) {
                while (fooTurn) lock.wait();
                System.out.print("bar");
                fooTurn = true;
                lock.notifyAll();
            }
        }
    }
}
```

*A shared boolean flag guarded by the exact same wait and notify signaling mechanics covered earlier in this course. This enforces strict alternation between the two threads*

---

## 3. Why The While Loop Around Wait Still Matters Here

This solution still needs the exact same while loop discipline around wait covered in the spurious wakeup topic earlier in this course. A spurious wakeup that lets a thread proceed without actually rechecking the flag would immediately break the required strict alternation.

> **Interview Tip**
> 
> Explicitly connecting this problem back to the while loop discipline and the lost wakeup risk covered earlier signals that you understand the underlying primitives rather than having simply memorized this one specific solution.

---

## 4. An Alternative Solution Using Two Semaphores

A cleaner alternative uses two semaphores instead of a shared boolean flag. The foo semaphore starts with one permit so the foo thread can run immediately. The bar semaphore starts with zero permits so the bar thread blocks until the foo thread explicitly releases it.

![A foo semaphore starting with one permit letting the foo thread run immediately print foo and release the bar semaphore while the bar semaphore starts with zero permits so the bar thread blocks until that release actually happens](../images/synchronization-problems-print-foo-bar-alternately/1788725255979-4808335.png)

**java**

```java
class FooBar {
    private final Semaphore fooSem = new Semaphore(1);
    private final Semaphore barSem = new Semaphore(0);

    public void foo() throws InterruptedException {
        for (int i = 0; i < n; i++) {
            fooSem.acquire();
            System.out.print("foo");
            barSem.release();
        }
    }

    public void bar() throws InterruptedException {
        for (int i = 0; i < n; i++) {
            barSem.acquire();
            System.out.print("bar");
            fooSem.release();
        }
    }
}
```

*Two semaphores handing control back and forth between the two threads while avoiding any explicit boolean flag or manual while loop entirely*

---

## 5. Why The Semaphore Version Is Often Considered Cleaner

The semaphore version reads almost like a direct translation of the requirement itself. Each thread simply acquires its own permit does its printing and releases the other thread's permit with no shared mutable flag or explicit locking syntax cluttering the actual logic.

---

## 6. Extending This Idea Beyond Two Threads

The exact same alternation idea extends naturally to three or more threads taking turns by tracking whose specific turn it is among all of them rather than just a single flag. This same extension appears directly in the next two problems in this section.

![This exact same alternation idea used for two threads extending naturally to three or more threads taking turns by tracking whose specific turn it is among all of the participating threads](../images/synchronization-problems-print-foo-bar-alternately/1788725256627-483540679.png)

---

## 7. Common Mistakes Engineers Make On This Problem

- Using an if statement instead of a while loop around wait which leaves the solution vulnerable to a spurious wakeup
- Forgetting to call notifyAll and only calling notify which risks waking a thread whose turn has not actually arrived
- Not resetting the shared flag correctly at the end of a run which breaks a second execution of the same threads
- Overcomplicating the solution with more locks or flags than the two states actually require

---

## 8. Why Interviewers Ask This Specific Problem

This problem is popular precisely because it looks trivial on the surface but genuinely tests whether a candidate can correctly apply the signaling pattern under a strict ordering requirement. It also opens naturally into follow up questions about extending it to more threads.

---

## 9. How To Explain Your Solution Cleanly In An Interview

1. State the required strict alternation explicitly before writing any code at all
2. Choose either the shared flag with wait and notify or the two semaphore approach and explain why
3. Walk through what happens if a spurious wakeup or a missed notify occurred in your solution
4. Mention how your approach would extend to a third thread if asked as a follow up

---

## 10. Common Misconceptions

- This problem is not solved correctly by simply alternating which thread starts first without any actual synchronization
- Using notify instead of notifyAll is not automatically wrong here but it does require more careful reasoning about which thread it might wake
- The semaphore based solution is not fundamentally different from the wait and notify version since it expresses the exact same turn taking idea through a different primitive
- This problem does not require a fair lock since the strict turn order already comes entirely from the flag or semaphore state itself

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does this problem still need a while loop around wait rather than a simple if statement
2. How do the two semaphores in the alternative solution avoid needing an explicit shared boolean flag
3. What would break if the foo thread called notify instead of notifyAll in the wait based solution
4. How would you extend either solution to alternate correctly among three threads instead of two

> 💡 **Self Check**
> 
> If you can implement both the wait notify version and the semaphore version from memory you have genuinely internalized this problem.

---

## 12. Key Takeaway

1. This problem is a direct application of the signaling pattern under a strict two state turn taking requirement
2. Both a shared flag with wait and notify and a pair of semaphores solve it correctly through different primitives
3. The while loop discipline around wait remains essential to guard against a spurious wakeup breaking the ordering
4. The next topic extends this exact same turn taking idea to three threads printing zero even and odd numbers
