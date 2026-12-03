# Sleeping Barber

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/synchronization-problems-sleeping-barber

*Picture an old fashioned barbershop with exactly one barber and a small waiting room with a handful of chairs. When there is nobody to serve the barber naps in the barber chair itself rather than standing around uselessly. A customer arriving wakes the sleeping barber if the shop is empty takes an open waiting room seat if the barber is already busy or simply turns around and leaves if every waiting room seat is already taken. The sleeping barber problem models exactly this shop as a concurrency coordination challenge.*

---

## 1. Understanding The Problem

A barber thread sleeps whenever there are no customers present and wakes up the moment one arrives. Customer threads that arrive while the barber is busy wait in a limited number of waiting room seats if any are open and leave immediately without service if the waiting room is already completely full.

![A barber sleeping when no customer is present and being woken the moment one arrives. An arriving customer either takes an open waiting room seat if the barber is already busy or leaves immediately without service if every seat is already taken](../images/synchronization-problems-sleeping-barber/1788726237397-468781114.png)

> 💡 **Definition**
> 
> This problem requires a barber thread to sleep when there are no customers and wake up when one arrives while customer threads wait if the barber is busy and the waiting room has room or leave otherwise. The waiting room's fixed capacity is the key constraint.

---

## 2. The Bounded Waiting Room As A Semaphore

The waiting room's fixed number of chairs maps naturally onto a counting semaphore capped at that exact chair count. A customer arriving tries to acquire a chair from that semaphore. If none is available the customer simply turns away rather than blocking indefinitely.

![A waiting room semaphore capped at the fixed number of chairs where a new customer tries to acquire one. The customer sits and waits their turn if a chair was available or turns away immediately if none was left](../images/synchronization-problems-sleeping-barber/1788726238319-565168156.png)

**java**

```java
class SleepingBarber {
    private final Semaphore waitingRoom;
    private final Semaphore barberReady = new Semaphore(0);
    private final Semaphore customerReady = new Semaphore(0);
    private final Queue<Customer> queue = new LinkedList<>();
    private final Object lock = new Object();

    public SleepingBarber(int chairs) {
        waitingRoom = new Semaphore(chairs);
    }

    public boolean customerArrives(Customer c) {
        if (!waitingRoom.tryAcquire()) return false; // no open chair, customer leaves
        synchronized (lock) { queue.add(c); }
        customerReady.release();
        barberReady.acquireUninterruptibly();
        return true;
    }
}
```

*A bounded semaphore representing the waiting room's fixed chair count using tryAcquire so an arriving customer leaves immediately rather than blocking when every chair is already taken*

---

## 3. The Barber's Own Sleep And Wake Loop

The barber thread runs a simple loop checking whether any customer is currently waiting. If the queue is empty the barber sleeps until a customer signals arrival. Once awake the barber pulls the next customer from the queue and cuts their hair before returning to check the queue again.

![The barber checking the waiting customer queue and sleeping until woken if it is empty. Otherwise it cuts the next customers hair and then returns to check the queue again](../images/synchronization-problems-sleeping-barber/1788726239034-899674184.png)

**java**

```java
public void barberLoop() throws InterruptedException {
    while (true) {
        customerReady.acquire(); // sleeps here if no customer waiting
        Customer next;
        synchronized (lock) { next = queue.poll(); }
        cutHair(next);
        waitingRoom.release(); // frees the chair the customer had occupied
        barberReady.release();
    }
}
```

*The barber blocking efficiently on the customerReady semaphore whenever no customer is waiting. This is the exact sleeping behavior the problem requires without wasting CPU on active polling*

---

## 4. Why This Problem Combines Two Coordination Ideas At Once

This problem layers the bounded capacity idea from the bounded buffer problem in the previous topic together with the signaling pattern for waking a sleeping worker. This makes it a natural test of whether a candidate can combine multiple primitives correctly rather than applying just one in isolation.

> **Interview Tip**
> 
> Explicitly naming both ideas at play here namely a bounded semaphore for waiting room capacity and a signaling semaphore pair for the barber's sleep and wake cycle demonstrates a structured understanding rather than an ad hoc solution.

---

## 5. Why The Barber Must Not Simply Poll For Customers

A barber implementation that repeatedly checks the queue in a tight loop rather than blocking on a semaphore wastes CPU exactly like the polling anti pattern covered in the signaling pattern topic earlier in this course. The entire point of a sleeping barber is that it consumes no resources while genuinely idle.

---

## 6. Common Mistakes Engineers Make On This Problem

- Using a blocking acquire for the waiting room chair instead of tryAcquire which would incorrectly block a customer instead of turning them away
- Having the barber poll the queue in a loop instead of blocking efficiently on a semaphore
- Forgetting to release the waiting room chair once a customer's haircut actually finishes
- Allowing more than one barber thread to pull from the queue simultaneously in the single barber version of this problem

---

## 7. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can combine a bounded resource constraint with an efficient sleep and wake mechanism in one coherent design rather than solving each piece of the puzzle in isolation.

---

## 8. How To Explain Your Solution Cleanly In An Interview

1. Describe the waiting room as a bounded semaphore that turns customers away once full
2. Explain why the barber must block efficiently rather than poll the customer queue
3. Walk through the full lifecycle of one customer from arrival through haircut to departure
4. Mention that a multi barber variant would need additional coordination to prevent two barbers grabbing the same customer

---

## 9. Common Misconceptions

- This problem does not require the barber to actively check for customers on any kind of timer or polling loop
- A blocking acquire on the waiting room semaphore is not correct here since customers must be turned away rather than made to wait indefinitely
- This problem is not solved by a single semaphore alone since it genuinely needs separate signaling for the barber and the bounded waiting room capacity
- The waiting room chair must be released only once the customer's haircut is actually finished rather than as soon as they start being served

---

## 10. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why must an arriving customer use tryAcquire rather than a blocking acquire on the waiting room semaphore
2. Why must the barber block efficiently on a semaphore rather than polling the customer queue
3. At what exact point should a customer's waiting room chair be released
4. How would this solution need to change to support more than one barber working at once

> 💡 **Self Check**
> 
> If you can explain exactly why tryAcquire rather than acquire is required for the waiting room chair you have genuinely internalized this problem.

---

## 11. Tracing Through A Complete Scenario Step By Step

Walking through a concrete sequence clarifies the moving pieces. The shop starts empty with the barber asleep. Customer one arrives and wakes the barber directly since the shop was empty. Customer two arrives while the barber is still cutting customer one's hair and takes an open waiting room chair rather than being served immediately.

![A shop starting empty with the barber asleep then customer one arriving and waking the barber directly then customer two arriving while the barber is busy and taking an open waiting room chair. The barber eventually finishes customer one and serves customer two next](../images/synchronization-problems-sleeping-barber/1788758831918-543602280.png)

---

## 12. The Edge Case Of An Already Full Waiting Room

When the waiting room is already at full capacity a new customer's attempt to acquire a chair through tryAcquire fails immediately. This causes that customer to leave without ever waiting at all rather than being queued somewhere invisible.

![A waiting room already at full capacity causing a new customers tryAcquire attempt to fail immediately so that customer simply leaves without waiting at all rather than joining any invisible overflow queue](../images/synchronization-problems-sleeping-barber/1788758832743-733333737.png)

---

## 13. Why This Problem Is Considered Harder Than The Producer Consumer Problem

The bounded buffer problem covered earlier in this section only needs to distinguish full from not full and empty from not empty. This problem additionally needs a distinct sleep and wake mechanism for the single barber role layered on top of that same bounded capacity idea. It is a genuine combination of two techniques rather than either one in isolation.

---

## 14. A Fully Worked Reference Implementation

**java**

```java
class SleepingBarber {
    private final Semaphore waitingRoom;
    private final Semaphore barberReady = new Semaphore(0);
    private final Semaphore customerReady = new Semaphore(0);
    private final Object lock = new Object();
    private final Queue<Customer> queue = new LinkedList<>();

    SleepingBarber(int chairs) {
        waitingRoom = new Semaphore(chairs);
    }

    boolean customerArrives(Customer c) throws InterruptedException {
        if (!waitingRoom.tryAcquire()) return false;
        synchronized (lock) { queue.add(c); }
        customerReady.release();
        barberReady.acquire();
        return true;
    }

    void barberLoop() throws InterruptedException {
        while (true) {
            customerReady.acquire();
            Customer next;
            synchronized (lock) { next = queue.poll(); }
            cutHair(next);
            waitingRoom.release();
            barberReady.release();
        }
    }
}
```

*A fully worked reference implementation combining a bounded waiting room semaphore with a pair of signaling semaphores coordinating exactly one barber and any number of customers*

---

## 15. Why Each Customer Blocks Until Their Own Haircut Finishes

The customerArrives method itself blocks on barberReady after signaling the barber meaning the calling customer thread does not return until its own specific haircut has actually completed. This correctly models a customer physically waiting through their entire service rather than just being queued.

---

## 16. A Variation Where Customers Do Not Wait For Service To Complete

A slightly different variation has customers simply drop off a request and continue with other work immediately similar to the future promise pattern covered earlier in this course. They receive a notification only once their specific haircut actually finishes rather than blocking synchronously.

- Return a future immediately from customerArrives rather than blocking the caller
- Complete that future from inside the barber loop once the specific customers haircut finishes
- This separates the concern of joining the queue from the concern of waiting for completion

---

## 17. Comparing This Problem Against The Task Scheduler Design

| Aspect | Sleeping Barber | Task Scheduler With Dependencies |
|---|---|---|
| Worker count | Exactly one barber in the classic version | A bounded pool of workers |
| Waiting mechanism | A bounded semaphore for the waiting room | A priority queue ordered by readiness |
| Core lesson | Combining bounded capacity with sleep and wake signaling | Combining atomic counters with a worker pool |

---

## 18. Common Follow Up Questions Interviewers Ask

- How would you extend this to support multiple barbers serving from one shared waiting room
- How would you add a maximum wait time after which a waiting customer gives up and leaves
- How would you track statistics such as how many customers were turned away over a given period
- How would you make the barber loop terminate gracefully during an application shutdown

---

## 19. Adding A Maximum Wait Time For A Waiting Customer

Supporting a customer who gives up after waiting too long requires replacing the unconditional barberReady.acquire call inside customerArrives with a timed tryAcquire following the exact timed locking technique covered earlier in this course. The waiting room chair must be released back if the timeout actually fires.

---

## 20. Why Statistics Tracking Needs Its Own Careful Synchronization

A simple counter tracking turned away customers incremented every time tryAcquire fails on the waiting room semaphore needs to be an AtomicLong rather than a plain field since multiple customer threads could be turned away at nearly the same instant.

---

## 21. Graceful Shutdown Of The Barber Loop

> **Interview Tip**
> 
> Mentioning that a real shutdown needs a poison pill value or a dedicated shutdown flag checked inside the barber loop rather than simply interrupting the thread abruptly shows awareness of a realistic production concern beyond the textbook version of this problem.

---

## 22. Why This Problem Is Sometimes Modeled With A Deque Instead

Some variations model the waiting room as a deque rather than a plain queue letting a customer who becomes impatient leave from wherever they currently sit in line rather than only from the front. This requires additional bookkeeping to still release the correct waiting room permit.

---

## 23. Handling A Barber Who Occasionally Takes A Break

A more realistic variant lets the barber occasionally step away for a short break between customers. This can be modeled with an additional flag the barber checks before calling customerReady.acquire again without touching the core waiting room or signaling logic at all.

**java**

```java
void barberLoop() throws InterruptedException {
    while (true) {
        if (onBreak.get()) {
            Thread.sleep(breakDurationMillis);
            onBreak.set(false);
        }
        customerReady.acquire();
        // rest of the loop unchanged
    }
}
```

*A barber occasionally taking a short break modeled as an additional check at the top of the loop without disturbing the existing waiting room and signaling logic at all*

---

## 24. Why Small Additions Like This Rarely Break The Core Design

This problem's core design cleanly separates concerns. The waiting room semaphore only ever governs capacity. The signaling semaphores only ever govern who wakes up next. Adding a new concern like breaks slots in without disturbing either of those two existing responsibilities.

---

## 25. Quick Practice Questions

1. Why does an already full waiting room cause tryAcquire to fail rather than blocking the new customer
2. Why does the customerArrives method block on barberReady rather than returning immediately after joining the queue
3. How would you extend this design to support a barber occasionally taking a short break
4. Why does adding a break feature not require touching the waiting room semaphore at all

---

## 26. A Final Thought On Named Classic Problems Generally

The sleeping barber problem earns its lasting popularity precisely because it forces two genuinely distinct concerns to coexist correctly in one small scenario. This is exactly the kind of combination real production systems require far more often than any single isolated primitive on its own.

---

## 27. Where This Leads Next

The next problem in this section returns to a resource acquisition challenge rather than a service queue but reuses several of the same instincts around fairness and correctness built across this entire topic.

---

## 28. Key Takeaway Revisited

> **Interview Tip**
> 
> This problem rewards candidates who can cleanly separate the bounded capacity concern from the sleep and wake concern rather than tangling both into one large block of conditional logic.

---

## 29. Key Takeaway

1. This problem combines a bounded capacity constraint with an efficient sleep and wake mechanism in one design
2. A bounded semaphore with tryAcquire correctly turns customers away once the waiting room is full
3. The barber blocks efficiently on its own semaphore rather than wasting CPU on active polling
4. The next topic covers the dining philosophers problem which shifts focus from a service queue toward deadlock avoidance
