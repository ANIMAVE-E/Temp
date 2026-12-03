# Synchronization Exercises

*Master Concurrent Interview › Synchronization Primitives*

Source: https://algorithmxlr8.io/concurrency/synchronization-exercises

*Picture a technical interview that has already covered mutexes semaphores condition variables read write locks and latches individually and now asks you to combine several of them together to solve one single problem from scratch on a whiteboard. This exact combination skill of reaching for the right primitive at the right moment and wiring several of them together correctly is what separates candidates who have merely memorized definitions from those who can genuinely design working concurrent code. This topic works through a handful of classic synchronization exercises end to end and shows exactly which tool fits each piece of the puzzle and why the alternative choices would have fallen short.*

---

## 1. How To Approach A Synchronization Exercise

Every exercise in this topic follows the same three step approach. Identify exactly which pieces of state are shared. Identify exactly what ordering or exclusivity guarantee the problem actually requires. Only then pick the specific primitive or combination of primitives that expresses that requirement most directly.

![The full synchronization toolbox covered across this section including mutexes semaphores condition variables read write locks and latches or barriers, each fitting a different shape of coordination problem](../images/synchronization-exercises/1788719719671-257241851.png)

---

## 2. Exercise One The Even Odd Sequencer

Two threads must alternate printing even and odd numbers in strict order with the even thread only ever printing when it is genuinely its turn and likewise for the odd thread.

![An even thread and an odd thread each waiting for a shared turn flag before printing and flipping that flag to hand control to the other thread](../images/synchronization-exercises/1788719720843-572097040.png)

**java**

```java
class Sequencer {
    private final Object lock = new Object();
    private boolean evenTurn = true;

    void printEven(int n) throws InterruptedException {
        synchronized (lock) {
            while (!evenTurn) lock.wait();
            System.out.println(n);
            evenTurn = false;
            lock.notifyAll();
        }
    }

    void printOdd(int n) throws InterruptedException {
        synchronized (lock) {
            while (evenTurn) lock.wait();
            System.out.println(n);
            evenTurn = true;
            lock.notifyAll();
        }
    }
}
```

*A condition variable directly expressing the strict alternation requirement rather than relying on any busy polling*

This exercise calls for a condition variable specifically because the requirement is a strict ordering handoff between exactly two threads rather than simple mutual exclusion. NotifyAll rather than notify is used since both threads wait on the exact same shared object.

---

## 3. Exercise Two The Bounded Buffer Revisited

A bounded buffer must let producers add items and consumers remove them without ever overfilling or underflowing. This exercise specifically asks for a solution using one mutex paired with two condition checks rather than the two semaphore pattern covered in an earlier topic.

![A producer waiting on a not full condition and a consumer waiting on a not empty condition, both coordinated through one single mutex protecting the shared bounded buffer](../images/synchronization-exercises/1788719721463-345775192.png)

**java**

```java
class BoundedBuffer {
    private final Object lock = new Object();
    private final Queue<Integer> queue = new LinkedList<>();
    private final int capacity;

    void put(int item) throws InterruptedException {
        synchronized (lock) {
            while (queue.size() == capacity) lock.wait();
            queue.add(item);
            lock.notifyAll();
        }
    }

    int take() throws InterruptedException {
        synchronized (lock) {
            while (queue.isEmpty()) lock.wait();
            int item = queue.poll();
            lock.notifyAll();
            return item;
        }
    }
}
```

*One shared mutex and one shared condition variable expressing both the not full and not empty waits through the same while loop pattern*

This solution deliberately uses one single condition variable for both waits rather than two. This is simpler to reason about at the cost of occasionally waking a thread whose specific condition still is not true which is exactly the tradeoff covered in the notify versus notifyAll discussion earlier in this section.

---

## 4. Exercise Three Readers And Writers From First Principles

This exercise asks you to build the reader writer coordination behavior from scratch using only a mutex and a condition variable rather than reaching directly for a language's built in read write lock class specifically to demonstrate genuine understanding of what that built in class actually does underneath.

![Many readers sharing concurrent access to shared data while exactly one writer at a time gets fully exclusive access, the exact behavior a read write lock provides built entirely from a mutex and a condition variable](../images/synchronization-exercises/1788719722076-151779166.png)

**java**

```java
class ReadersWriters {
    private final Object lock = new Object();
    private int activeReaders = 0;
    private boolean writerActive = false;

    void readLock() throws InterruptedException {
        synchronized (lock) {
            while (writerActive) lock.wait();
            activeReaders++;
        }
    }

    void readUnlock() {
        synchronized (lock) {
            activeReaders--;
            if (activeReaders == 0) lock.notifyAll();
        }
    }

    void writeLock() throws InterruptedException {
        synchronized (lock) {
            while (writerActive || activeReaders > 0) lock.wait();
            writerActive = true;
        }
    }

    void writeUnlock() {
        synchronized (lock) {
            writerActive = false;
            lock.notifyAll();
        }
    }
}
```

*A hand built read write lock demonstrating exactly what a language's own built in ReadWriteLock class actually does underneath its own API*

Notice this hand built version has no writer preference at all which means it can theoretically suffer the exact writer starvation problem covered in the read write locks topic. This is precisely the reason production read write lock implementations add that extra fairness logic on top of this same basic idea.

---

## 5. Exercise Four The Turnstile Pattern

A common building block problem requires an entire first group of threads to finish passing through a checkpoint before any thread from a second group is allowed through without knowing in advance exactly how many threads belong to either group.

![The entire first group of threads passing through a semaphore acting as a turnstile before the second group is allowed through, gated by confirming every member of the first group has actually passed](../images/synchronization-exercises/1788719722777-786918010.png)

**java**

```java
class Turnstile {
    private final Semaphore turnstile = new Semaphore(0);
    private final CountDownLatch firstGroupDone;

    Turnstile(int firstGroupSize) {
        this.firstGroupDone = new CountDownLatch(firstGroupSize);
    }

    void firstGroupMember() throws InterruptedException {
        doFirstGroupWork();
        firstGroupDone.countDown();
    }

    void secondGroupMember() throws InterruptedException {
        firstGroupDone.await();
        doSecondGroupWork();
    }
}
```

*A latch acting as the turnstile gate, letting the second group proceed only once every single member of the first group has genuinely finished*

This exercise deliberately combines a latch's exact one time counting behavior with the fact that its waiters and counters can be entirely different threads. This is precisely the distinguishing property covered in the barriers and latches topic earlier in this section.

---

## 6. Exercise Five Rate Limiting With A Semaphore And A Scheduler

A rate limiter must allow at most a fixed number of operations within a rolling time window by combining a counting semaphore for the concurrency limit with a scheduled task that periodically releases permits back.

**java**

```java
class RateLimiter {
    private final Semaphore permits;

    RateLimiter(int maxPerWindow) {
        this.permits = new Semaphore(maxPerWindow);
        ScheduledExecutorService scheduler = Executors.newScheduledThreadPool(1);
        scheduler.scheduleAtFixedRate(() -> permits.release(maxPerWindow - permits.availablePermits()), 1, 1, TimeUnit.SECONDS);
    }

    void acquire() throws InterruptedException {
        permits.acquire();
    }
}
```

*A semaphore paired with a scheduled task replenishing permits, combining two entirely different tools from this section into one working rate limiter*

---

## 7. Exercise Six A Fair Ticketing Counter

Several threads representing customers must be served strictly in the order they arrived even though they all attempt to acquire service at unpredictable times. This mirrors the ticket lock idea introduced in the mutex topic but expressed here as a standalone exercise.

**java**

```java
class FairCounter {
    private final Object lock = new Object();
    private int nextTicket = 0;
    private int nowServing = 0;

    void serve() throws InterruptedException {
        int myTicket;
        synchronized (lock) {
            myTicket = nextTicket++;
        }
        synchronized (lock) {
            while (nowServing != myTicket) lock.wait();
            doService();
            nowServing++;
            lock.notifyAll();
        }
    }
}
```

*A condition variable enforcing strict arrival order service rather than allowing the underlying lock implementation to pick any arbitrary waiting thread*

This exercise specifically demonstrates why a plain mutex alone cannot guarantee ordering on its own since most mutex implementations make no fairness promise unless explicitly configured to. This is exactly why the explicit ticket number and condition variable check shown here are necessary.

---

## 8. Exercise Seven A Reusable Batch Aggregator

A system must process work in fixed size batches and requires every worker thread to finish its own item before a single aggregation step runs once. The entire group is then released together and the same coordination point is reused for the next batch.

**java**

```java
CyclicBarrier barrier = new CyclicBarrier(4, () -> {
    aggregateResultsFromCurrentBatch();
});

void worker() throws Exception {
    while (moreBatchesRemain()) {
        processOwnItemForThisBatch();
        barrier.await();
    }
}
```

*A cyclic barrier with an attached action reused automatically across every batch without any manual reset logic required*

This exercise specifically calls for a barrier rather than a latch precisely because the exact same fixed group of four workers must repeat this same coordination point across many batches rather than only once.

---

## 9. Why These Exercises Combine Rather Than Isolate Tools

Real production concurrency problems almost never map cleanly onto exactly one primitive from this section in isolation. This is precisely why every exercise here deliberately reaches for at least two tools together rather than testing each primitive purely on its own.

---

## 10. Exercise Eight A Two Stage Resource Handoff

A resource must pass through exactly two processing stages in strict order for every single item where the second stage must never begin processing an item before the first stage has genuinely finished it while multiple items should still be able to flow through the pipeline concurrently.

**java**

```java
BlockingQueue<Item> stageOneOutput = new LinkedBlockingQueue<>();

void stageOne() throws InterruptedException {
    while (true) {
        Item item = takeNextRawItem();
        processStageOne(item);
        stageOneOutput.put(item);
    }
}

void stageTwo() throws InterruptedException {
    while (true) {
        Item item = stageOneOutput.take();
        processStageTwo(item);
    }
}
```

*A blocking queue expressing the strict ordering and concurrent flow requirement far more directly than a hand rolled mutex and condition variable pair would*

This exercise deliberately reaches for a higher level BlockingQueue rather than hand building the equivalent from a mutex and two condition variables. It illustrates that recognizing when a higher level tool already solves the exact shape of a problem is itself part of the skill this section builds.

---

## 11. Exercise Nine Coordinating A Fixed Number Of Retries

A task should retry a flaky operation up to a fixed number of times across multiple concurrent callers while ensuring no more than a fixed number of retries happen system wide within a given window by combining a semaphore for the system wide limit with ordinary per call retry logic.

**java**

```java
Semaphore retryBudget = new Semaphore(10);

void callWithBudgetedRetries() throws InterruptedException {
    for (int attempt = 0; attempt < 3; attempt++) {
        if (attempt > 0 && !retryBudget.tryAcquire()) {
            throw new RuntimeException("system wide retry budget exhausted");
        }
        try {
            performCall();
            return;
        } catch (Exception e) {
            continue;
        }
    }
}
```

*A semaphore acting as a shared system wide retry budget layered on top of ordinary per call retry logic*

---

## 12. Why Recognizing The Right Abstraction Level Matters

Exercises eight and nine both deliberately step back from the lowest level primitives covered earlier in this section since real production code frequently benefits from a higher level tool like BlockingQueue or a plain Semaphore rather than hand rolling every coordination detail from scratch every single time.

---

## 13. Exercise Ten A Single Writer Multiple Reader Cache Refresh

A cache is read constantly by many threads and refreshed periodically by exactly one background thread which must never let a reader observe a half updated cache while a refresh is in progress.

**java**

```java
class RefreshableCache {
    private final ReadWriteLock lock = new ReentrantReadWriteLock();
    private volatile Map<String, String> data = new HashMap<>();

    String get(String key) {
        lock.readLock().lock();
        try {
            return data.get(key);
        } finally {
            lock.readLock().unlock();
        }
    }

    void refresh(Map<String, String> newData) {
        lock.writeLock().lock();
        try {
            data = newData;
        } finally {
            lock.writeLock().unlock();
        }
    }
}
```

*A read write lock directly expressing the many concurrent readers and exactly one exclusive refresher requirement from this exercise*

This exercise deliberately reuses the exact read write lock tool covered in its own dedicated topic earlier in this section. It reinforces that recognizing a previously learned pattern is just as valuable a skill as building something new from scratch.

---

## 14. Exercise Eleven Waiting For The Slowest Of A Fixed Group

A computation must combine the results of exactly five independent parallel subtasks but cannot proceed until every single one of them has genuinely finished regardless of how much slower one particular subtask might run compared with the others.

**java**

```java
CountDownLatch latch = new CountDownLatch(5);
List<Result> results = Collections.synchronizedList(new ArrayList<>());

for (int i = 0; i < 5; i++) {
    int index = i;
    pool.submit(() -> {
        results.add(computeSubtask(index));
        latch.countDown();
    });
}

latch.await();
combineResults(results);
```

*A latch directly expressing waiting for a fixed number of independent subtasks regardless of which one happens to finish last*

Notice this exercise reuses the exact latch pattern from the opening scenario of this entire topic which is intentional since recognizing the same underlying shape across superficially different problem descriptions is precisely what interviewers are trying to test.

---

## 15. Reflecting On The Full Set Of Exercises

Across all eleven exercises in this topic only five distinct underlying tools ever actually appear. Every single exercise reduces to correctly identifying which of those five tools or which combination of them the specific problem genuinely needs.

---

## 16. Debugging A Failed Synchronization Exercise

When a hand written solution to one of these exercises produces an inconsistent result the most productive first step is checking whether every single shared variable touched by more than one thread is actually protected by the same lock consistently rather than assuming the logic itself is wrong.

- List every single piece of state touched by more than one thread in the exercise
- Confirm every one of those pieces of state is protected by the exact same lock consistently
- Confirm every wait call sits inside a while loop rather than a single if statement
- Run the solution under a stress test with many threads rather than trusting a single manual run

---

## 17. A Recap Table Of Which Tool Fits Which Exercise

| Exercise | Primary Tool | Why It Fits |
|---|---|---|
| Even Odd Sequencer | A single condition variable | Requires a strict alternating handoff between exactly two threads |
| Bounded Buffer | A mutex plus one condition variable | Requires both mutual exclusion and waiting for a specific condition |
| Readers Writers From Scratch | A mutex plus one condition variable | Demonstrates what a read write lock builds on top of underneath |
| Turnstile Pattern | A semaphore plus a latch together | Requires both a gate and a one time count of an entire group finishing |

---

## 18. Common Mistakes Engineers Make

- Reaching immediately for a language's built in ReadWriteLock without understanding what it actually does underneath
- Using notify instead of notifyAll when a shared condition variable serves more than one distinct waiting purpose
- Forgetting the while loop pattern around wait in any of these exercises and missing a spurious wakeup
- Combining tools unnecessarily when a single simpler primitive would have already solved the entire exercise
- Hand rolling a producer consumer pipeline from scratch when a higher level BlockingQueue already expresses it directly
- Skipping a stress test and trusting a single manual run to prove a hand written solution is actually correct

---

## 19. A Short Checklist Before Presenting A Synchronization Solution

1. Confirm every shared variable is protected by exactly the same lock everywhere it is touched
2. Confirm every wait sits inside a while loop that rechecks the actual condition
3. Confirm the solution has actually been reasoned through for at least one alternative thread interleaving
4. Confirm a higher level tool does not already solve the exact same shape of problem more simply

---

## 20. Why Interviewers Test This

Combined exercises like these are exactly what separates a candidate who has memorized isolated definitions from one who can genuinely design working concurrent code under real interview pressure.

A strong candidate narrates their reasoning out loud and explains why each specific tool was chosen for each specific piece of the problem rather than jumping straight to code.

---

## 21. How To Explain This Cleanly In An Interview

1. Start by identifying exactly which state is shared and what guarantee the problem actually requires
2. Name the specific primitive that expresses that guarantee most directly rather than defaulting to a familiar one
3. Walk through the while loop and lock discipline explicitly rather than skipping straight to a final answer
4. Mention the tradeoffs of your chosen solution such as the writer starvation risk in the hand built readers writers exercise

---

## 22. Common Misconceptions

- A single synchronization primitive is not always sufficient and real problems often require combining two or more
- A hand built solution using only a mutex and a condition variable is not automatically inferior to a built in class
- Choosing the most familiar tool is not the same as choosing the tool that actually fits the problem best
- Combining tools unnecessarily adds complexity without adding correctness once a simpler primitive already suffices

---

## 23. Quick Practice Questions

Try answering each of these before moving on to the next section of this course.

1. Why does the even odd sequencer require a condition variable rather than a plain mutex alone
2. Why does the hand built readers writers exercise risk writer starvation while a production read write lock generally does not
3. Why does the turnstile pattern specifically combine a semaphore and a latch rather than using either one alone
4. What three step approach should you follow before picking a primitive for a new synchronization exercise
5. Why does the fair ticketing counter exercise need an explicit ticket number rather than trusting the lock alone
6. Why does the two stage handoff exercise reach for BlockingQueue instead of a hand rolled mutex and condition variable pair

> 💡 **Self Check**
> 
> If you can design a new synchronization exercise combining two tools from this section on your own you have genuinely internalized this entire section.

---

## 24. Key Terminology Recap

- Identifying shared state and the exact ordering or exclusivity guarantee required comes before choosing any tool
- A condition variable expresses a strict ordering handoff that a plain mutex alone cannot express
- A hand built readers writers solution demonstrates exactly what a built in read write lock does underneath
- A turnstile pattern combines a semaphore and a latch to gate one group behind another group finishing

---

## 25. Key Takeaway

1. Real synchronization problems frequently require combining more than one primitive from this section together
2. The three step approach of identifying shared state the required guarantee and then the fitting tool applies universally
3. Building a primitive from scratch such as a read write lock from a mutex deepens understanding of what the built in version actually provides
4. This closes out the synchronization primitives section which the next section builds directly upon by covering the classic failure modes these tools exist to prevent
