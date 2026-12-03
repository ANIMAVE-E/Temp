# Multithreaded Fizz Buzz

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/synchronization-problems-multithreaded-fizz-buzz

*Picture an assembly line inspector checking each item against four possible stamps in a strict priority order. It stamps fizzbuzz first if an item qualifies for both fizz and buzz then checks fizz alone then buzz alone and only stamps the plain number if none of those special conditions actually apply. Multithreaded fizz buzz takes the familiar single threaded coding exercise and turns it into a genuine four thread coordination problem where getting that priority order wrong produces visibly incorrect output.*

---

## 1. Understanding The Problem

Four separate threads must cooperate to print a sequence following the classic fizz buzz rules. A number divisible by both three and five prints fizzbuzz. A number divisible only by three prints fizz. A number divisible only by five prints buzz. Every other number prints the plain number itself.

![A current number being checked against four possible rules in order routing to the fizzbuzz thread for numbers divisible by fifteen the fizz thread for numbers divisible by three only the buzz thread for numbers divisible by five only and the number thread for everything else](../images/synchronization-problems-multithreaded-fizz-buzz/1788725555354-554425018.png)

> 💡 **Definition**
> 
> This problem requires four threads to cooperate to print numbers fizz buzz and fizzbuzz in the correct order. Exactly one of the four threads must be the correct one to act for any given number based on that number's specific divisibility.

---

## 2. Why Getting The Priority Order Right Matters So Much

A number divisible by fifteen is technically divisible by both three and five at once. The fizzbuzz condition must be checked before the plain fizz or buzz conditions or a number like fifteen would incorrectly print fizz or buzz instead of fizzbuzz.

![A number divisible by both three and five needing the fizzbuzz condition checked first before the fizz only and buzz only conditions since checking those simpler conditions first would produce the wrong output for numbers like fifteen](../images/synchronization-problems-multithreaded-fizz-buzz/1788725556353-935285992.png)

---

## 3. Structuring The Shared Coordination

A shared counter tracks the current number under consideration. Each of the four threads waits on a shared lock and only proceeds once it determines through the exact same divisibility check the single threaded version would use that the current number is genuinely its own responsibility.

**java**

```java
class FizzBuzz {
    private int n;
    private int current = 1;
    private final Object lock = new Object();

    public void fizzbuzz(Runnable printFizzBuzz) throws InterruptedException {
        while (true) {
            synchronized (lock) {
                if (current > n) return;
                while (current % 3 != 0 || current % 5 != 0) {
                    if (current > n) return;
                    lock.wait();
                }
                printFizzBuzz.run();
                current++;
                lock.notifyAll();
            }
        }
    }
    // fizz, buzz, and number follow the exact same shape with their own condition
}
```

*The fizzbuzz thread checking that the current number is divisible by both three and five before printing while following the same shared counter and wait notify structure the other three threads also use*

---

## 4. Why All Four Threads Wake Up But Only One Proceeds

Every increment of the shared counter calls notifyAll which wakes all four waiting threads at once. Each thread rechecks its own specific condition against the new current number and exactly one of the four conditions actually holds. Only that one thread proceeds while the other three immediately go back to waiting.

![The shared counter advancing to the next number and notifyAll waking all four waiting threads at once. Exactly one threads own condition actually matches that number so only that thread prints and advances the counter while the rest return to waiting](../images/synchronization-problems-multithreaded-fizz-buzz/1788725557070-833978381.png)

---

## 5. Why This Problem Genuinely Needs Four Separate Conditions

Unlike the previous two problems in this section which alternated between a small fixed number of turns this problem requires four genuinely independent conditions evaluated against the exact same shared counter. This makes it a good test of whether a candidate can generalize the wait notify pattern beyond a simple turn rotation.

> **Interview Tip**
> 
> Explicitly stating the fizzbuzz before fizz before buzz priority ordering out loud before writing any code is a strong signal since silently getting that ordering wrong produces output that looks almost correct and can be easy to miss during a live review.

---

## 6. Terminating All Four Threads Cleanly

Every thread's loop must check whether the current number has already exceeded the limit even while it is still waiting inside the loop. Otherwise a thread whose specific condition never becomes true again near the very end of the sequence could wait forever after the other threads have already finished.

---

## 7. Common Mistakes Engineers Make On This Problem

- Checking the fizz or buzz condition before the fizzbuzz condition which produces wrong output for numbers divisible by fifteen
- Forgetting to recheck the termination condition inside the wait loop itself which leaves a thread stuck waiting forever near the end
- Calling notify instead of notifyAll which can leave the one correct thread for the next number still asleep
- Using four separate locks instead of one shared lock protecting the single shared counter

---

## 8. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can extend the wait notify pattern to four independent conditions rather than a small fixed rotation and whether a candidate notices the fizzbuzz before fizz before buzz priority issue without being prompted.

---

## 9. How To Explain Your Solution Cleanly In An Interview

1. State the fizzbuzz before fizz before buzz priority ordering explicitly before writing any code
2. Explain why a single shared counter combined with notifyAll lets exactly one thread proceed per number
3. Walk through why each thread must recheck the termination condition inside its own wait loop
4. Mention how this problem extends the turn based pattern from the previous two problems to four conditions

---

## 10. Common Misconceptions

- This problem is not solved correctly by simply assigning each thread a fixed rotation the way the previous two problems were
- Calling notify instead of notifyAll is not safe here since the wrong specific thread could easily be the one chosen
- A number divisible by fifteen is not a special fifth case since it is exactly the case the fizzbuzz condition is meant to catch
- This problem does not require four separate locks since one shared lock guarding the single shared counter is sufficient

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why must the fizzbuzz condition be checked before the plain fizz and buzz conditions
2. Why does this problem require notifyAll rather than notify
3. Why must every thread recheck the termination condition inside its own wait loop rather than only before entering it
4. How does this problem generalize the turn based coordination pattern from the previous two problems

> 💡 **Self Check**
> 
> If you can explain exactly why a number divisible by fifteen requires special priority handling you have genuinely internalized this problem.

---

## 12. A Complete Reference Implementation With All Four Threads

Seeing all four condition checks side by side clarifies exactly how the priority ordering plays out in real code.

**java**

```java
class FizzBuzz {
    private int n;
    private int current = 1;
    private final Object lock = new Object();

    private boolean done(int c) { return c > n; }

    public void fizzbuzz(Runnable printFizzBuzz) throws InterruptedException {
        synchronized (lock) {
            while (!done(current)) {
                while (!done(current) && (current % 15 != 0)) lock.wait();
                if (done(current)) return;
                printFizzBuzz.run();
                current++;
                lock.notifyAll();
            }
        }
    }

    public void fizz(Runnable printFizz) throws InterruptedException {
        synchronized (lock) {
            while (!done(current)) {
                while (!done(current) && !(current % 3 == 0 && current % 5 != 0)) lock.wait();
                if (done(current)) return;
                printFizz.run();
                current++;
                lock.notifyAll();
            }
        }
    }
}
```

*The fizzbuzz and fizz methods checking the current number against both the limit and their own specific divisibility rule before proceeding. The fizz method explicitly excludes numbers already claimed by fizzbuzz*

---

## 13. Tracing A Concrete Sequence Near A Priority Boundary

![The sequence around thirteen fourteen fifteen and sixteen where fifteen specifically triggers the fizzbuzz thread rather than fizz or buzz since it is divisible by both three and five at once](../images/synchronization-problems-multithreaded-fizz-buzz/1788759386641-127760314.png)

Numbers thirteen and fourteen trigger the plain number thread since neither is divisible by three or five.

Fifteen specifically triggers the fizzbuzz thread rather than fizz or buzz precisely because it satisfies the highest priority condition first.

---

## 14. Handling Termination Cleanly Across All Four Threads

![A thread waking from its wait call checking whether the current number has already exceeded the limit and exiting cleanly if so. Otherwise it rechecks its own specific condition as normal](../images/synchronization-problems-multithreaded-fizz-buzz/1788759387541-64403399.png)

Every thread must check the termination condition immediately after waking from wait rather than only before entering the wait loop in the first place.

Skipping this recheck can leave a thread waiting forever once the sequence has already fully completed and no further notifyAll calls will ever arrive.

---

## 15. Why This Problem Uses A Shared Counter Rather Than Four Separate Counters

Using one single shared current counter rather than four separate per thread counters keeps the numbers in strict overall order across all four threads.

Four separate counters would let threads drift out of sync with each other and produce numbers out of order in the final combined output.

---

## 16. Comparing Notify Versus NotifyAll Once More In This Specific Context

| Choice | Outcome Here | Reason |
|---|---|---|
| notify | Unsafe | The runtime cannot guarantee the correct one of four threads wakes |
| notifyAll | Safe and required | Every thread rechecks its own condition and only the correct one proceeds |

---

## 17. A Variant Using Four Separate Semaphores Instead

An alternative design gives each of the four roles its own semaphore with a single dispatcher thread computing which role should run next and releasing exactly that one semaphore.

**java**

```java
void dispatcher() {
    for (int i = 1; i <= n; i++) {
        if (i % 15 == 0) fizzbuzzSem.release();
        else if (i % 3 == 0) fizzSem.release();
        else if (i % 5 == 0) buzzSem.release();
        else numberSem.release();
    }
}
```

*A dedicated dispatcher thread computing exactly which role should act next and releasing only that specific semaphore while avoiding the need for any thread to check the others condition at all*

---

## 18. Why The Dispatcher Variant Trades Simplicity For An Extra Thread

This dispatcher approach avoids the notifyAll fan out entirely since exactly one semaphore gets released per number.

It introduces an additional coordinating thread that the original wait notify version did not need at all. This is a real tradeoff worth mentioning if asked to compare the two designs.

---

## 19. Common Mistakes Engineers Make On This Problem

- Checking fizz or buzz before fizzbuzz and producing incorrect output for multiples of fifteen
- Forgetting to recheck the termination condition immediately after waking from wait
- Using notify instead of notifyAll and risking the wrong thread staying asleep
- Letting four separate counters drift out of sync instead of sharing one single counter

---

## 20. Quick Practice Questions

1. Why must fifteen specifically trigger the fizzbuzz thread rather than fizz or buzz
2. Why does every thread need to recheck termination immediately after waking rather than only before waiting
3. What tradeoff does the dispatcher based semaphore variant introduce compared to the original wait notify version
4. Why does this problem use one shared counter rather than four separate per thread counters

---

## 21. Why This Problem Extends Naturally To More Divisors

Adding a fifth rule for a number divisible by seven follows the exact same layered priority approach already covered.

The highest priority check now covers three way overlaps before falling back through the existing two way and single divisor checks in the same descending order.

---

## 22. A Note On Performance Under This Design

Every thread rechecking a full condition on every single wakeup is perfectly fine at the small scale this problem is normally asked at.

A version processing an extremely large range would more likely reach for the dispatcher variant to avoid the overhead of four threads repeatedly waking and rechecking conditions for numbers that were never going to match anyway.

---

## 23. Final Recap List

- Check the combined divisibility conditions in strict descending priority order
- Recheck termination immediately after every single wakeup from wait
- Prefer notifyAll whenever more than two distinct roles share one condition
- Keep exactly one shared counter to guarantee output stays in strict overall order

---

## 24. Closing Note

> **Interview Tip**
> 
> This problem along with the two before it in this section forms a natural progression from two roles to three roles to four roles. Walking an interviewer through that progression explicitly is a strong way to demonstrate depth.

---

## 25. Where This Leaves You

The next problem shifts away from printing sequences entirely into a genuinely different fixed ratio coordination challenge involving two distinct types of participants rather than a single shared counter.

---

## 26. Key Takeaway Revisited

> **Interview Tip**
> 
> This problem rewards a candidate who states the exact priority ordering out loud before writing any code since silently getting that ordering wrong produces output that looks nearly correct and is easy to miss in a quick review.

---

## 27. Key Takeaway

1. This problem extends the wait notify coordination pattern to four independent conditions sharing one counter
2. Correct priority ordering between fizzbuzz fizz and buzz is essential to producing correct output
3. NotifyAll combined with each thread rechecking its own specific condition lets exactly one thread proceed per number
4. The next topic covers building an H2O molecule which introduces a genuinely different two to one ratio coordination challenge
