# Concurrent Collections

*Java › Multithreading and Concurrency*

Source: https://algorithmxlr8.io/languages/java/module-17-multithreading-and-concurrency/concurrent-collections

Module 12's Collections Framework covered **ArrayList**, **HashMap**, and their relatives in depth, and Collections Class showed **Collections.synchronizedList** as a way to make one thread-safe. Synchronization, earlier in this module, established exactly why plain collections need any of this in the first place: shared mutable state accessed by multiple threads without coordination corrupts.

This topic closes Module 17 by covering **java.util.concurrent**'s purpose-built alternatives, **ConcurrentHashMap**, **CopyOnWriteArrayList**, and **BlockingQueue**, why they exist as a genuine improvement over wrapping a collection with a single lock, and where each one actually fits.

---

## 1. Why Plain Collections Are Not Thread-Safe

**ArrayList** and **HashMap** from Module 12 were designed for speed in the single-threaded case, and that design includes no internal locking whatsoever. When two threads call **add()** on the same ArrayList at the same time, both can read the same internal array size, both write to the same slot, and the list's internal bookkeeping ends up inconsistent with what actually got stored, exactly the race condition Synchronization introduced with a shared counter.

![Two threads call add on the same plain ArrayList at once with no internal locking, corrupting its internal state](images/concurrent-collections/1784307021949-595943372.png)

*This is not a rare edge case, it is the default, guaranteed outcome of sharing an unsynchronized collection across threads that modify it.*

With a HashMap specifically, concurrent modification can do worse than lose an update, resizing the internal bucket array while another thread is reading it can, in older JDK versions, corrupt its internal linked structure badly enough to spin one thread in an infinite loop. Modern HashMap avoids the worst of that specific failure, but concurrent modification without any synchronization remains fundamentally unsafe.

> **ConcurrentModificationException Is a Different, Milder Problem**
>
> Iterating a plain ArrayList or HashMap with a for-each loop while another thread modifies it often throws ConcurrentModificationException, a fail-fast safety check, not silent corruption. That check exists specifically because the collection itself offers no real thread-safety guarantee, it is a symptom of the same underlying problem this topic addresses.

---

## 2. The Old Approach: Collections.synchronizedList and synchronizedMap

Collections Class covered **Collections.synchronizedList()**, along with synchronizedMap and synchronizedSet, wrapping a plain collection so every individual method call is automatically synchronized on **one single lock** shared by the whole wrapped collection. This does make individual calls safe, but that single lock is exactly its limitation.

![A synchronizedList wrapper guards the entire list with one single lock, every thread contends for that same lock regardless of what operation it is doing](images/concurrent-collections/1784307023793-417473754.png)

*Even two threads doing completely unrelated operations, one adding, one just reading size, still serialize behind the same lock.*

Because the lock covers the **entire** collection, every operation from every thread serializes behind it, an add() on one part of the list blocks a get() on a completely different part, even though the two do not actually conflict with each other. Under light concurrent use this barely matters, under heavy concurrent use it becomes a real bottleneck: only one thread can be inside the collection at any given moment, no matter how many CPU cores are available.

```java
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

// Every call into syncedList funnels through one single lock, even
// calls from threads doing completely unrelated work on the list.
List<String> syncedList = Collections.synchronizedList(new ArrayList<>());
```

---

## 3. The Modern Approach: java.util.concurrent Collections

java.util.concurrent, the same package that supplies ExecutorService, Callable, and CompletableFuture from earlier in this module, also supplies purpose-built thread-safe collections. Rather than wrapping an existing plain collection with one blanket lock, each one is designed from scratch around a concurrency strategy that fits its typical usage pattern.

![java.util.concurrent provides ConcurrentHashMap, CopyOnWriteArrayList, and BlockingQueue as purpose-built thread-safe collections](images/concurrent-collections/1784307025339-193344684.png)

*Each of these solves the same underlying problem, safe concurrent access, with a different strategy suited to different usage patterns.*

| Old Approach | Modern Alternative | Core Idea |
|---|---|---|
| Collections.synchronizedMap | ConcurrentHashMap | Fine-grained internal locking instead of one lock for the whole map |
| Collections.synchronizedList | CopyOnWriteArrayList | Writes copy the array, reads never need to lock at all |
| A manually synchronized queue | BlockingQueue implementations | Threads block automatically when the queue is empty or full |

---

## 4. ConcurrentHashMap: Fine-Grained Locking

**ConcurrentHashMap** supports the same core operations as HashMap, put, get, containsKey, but instead of guarding the whole map with one lock, it splits locking across many smaller internal segments, so operations on different parts of the map genuinely run concurrently without contending with each other.

![Threads writing to different buckets of a ConcurrentHashMap proceed without contention, reads generally need no locking at all](images/concurrent-collections/1784307026770-428824808.png)

*This is the exact difference from Collections.synchronizedMap: many independent lock points instead of one shared bottleneck.*

```java
import java.util.concurrent.ConcurrentHashMap;
import java.util.Map;

Map<String, Integer> inventory = new ConcurrentHashMap<>();
inventory.put("widget", 100);
inventory.put("gadget", 50);

// Safe to call from multiple threads concurrently, no external
// synchronized block needed, unlike a plain HashMap.
inventory.merge("widget", -1, Integer::sum); // atomic decrement
```

> **merge, compute, and putIfAbsent Are Atomic**
>
> ConcurrentHashMap provides atomic compound operations like merge(), compute(), and putIfAbsent(), each running as a single indivisible step. This matters because a naive get-then-put pair, even on a ConcurrentHashMap, is not itself atomic, another thread can modify the same key between the get and the put.

---

## 5. CopyOnWriteArrayList: Optimized for Reads

**CopyOnWriteArrayList** takes an entirely different strategy: every write, add, remove, set, copies the entire underlying array, modifies the copy, then atomically swaps the list's internal reference to point at the new array. Reads never acquire any lock at all, they simply read whichever array the internal reference currently points to.

![A CopyOnWriteArrayList read uses the current array directly with no locking, a write copies the whole array, modifies it, then swaps the reference](images/concurrent-collections/1784307028245-259960665.png)

*Reads paying zero locking cost is what makes this collection excel specifically for read-heavy, write-rare workloads.*

```java
import java.util.List;
import java.util.concurrent.CopyOnWriteArrayList;

List<String> listeners = new CopyOnWriteArrayList<>();
listeners.add("logger");
listeners.add("metrics");

// Iterating never throws ConcurrentModificationException, it safely
// sees a snapshot of the array as it was when iteration started.
for (String listener : listeners) {
    System.out.println("Notifying: " + listener);
}
```

> **CopyOnWriteArrayList Is a Poor Fit for Write-Heavy Use**
>
> Copying the entire array on every single write makes this collection expensive for a list that changes often, especially a large one. It genuinely shines for the opposite case: a small list read constantly, like a set of event listeners, and modified rarely, exactly the scenario its name is built around.

---

## 6. BlockingQueue: Coordination Built Into the Collection

wait and notify built a bounded producer-consumer buffer entirely by hand: a synchronized method, a while loop checking the condition, an explicit wait(), and a notifyAll() once state changed. **BlockingQueue**, implemented by classes like **ArrayBlockingQueue** and **LinkedBlockingQueue**, provides exactly that same coordination, built directly into the collection itself.

![A producer calling put on a full BlockingQueue blocks automatically, a consumer calling take on an empty one blocks automatically too](images/concurrent-collections/1784307030081-609818304.png)

*This is precisely the SharedBuffer behavior from the wait and notify topics, provided as a ready-made collection instead of hand-written coordination.*

```java
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.BlockingQueue;

BlockingQueue<Integer> queue = new ArrayBlockingQueue<>(5);

Thread producer = new Thread(() -> {
    try {
        for (int i = 1; i <= 10; i++) {
            queue.put(i); // blocks automatically once the queue is full
            System.out.println("Produced: " + i);
        }
    } catch (InterruptedException e) {
        Thread.currentThread().interrupt();
    }
});

Thread consumer = new Thread(() -> {
    try {
        for (int i = 1; i <= 10; i++) {
            int value = queue.take(); // blocks automatically once the queue is empty
            System.out.println("Consumed: " + value);
        }
    } catch (InterruptedException e) {
        Thread.currentThread().interrupt();
    }
});

producer.start();
consumer.start();
```

Compared to the hand-written SharedBuffer from earlier in this module, this is the identical bounded producer-consumer behavior, put() blocks while full, take() blocks while empty, with no synchronized keyword, no explicit wait(), and no explicit notifyAll() anywhere in this code. BlockingQueue's own internal implementation handles exactly that mechanism.

---

## 7. A Real Example: A Thread-Safe Request Counter and Log

A realistic use case combining two of these: a small web server tracking request counts per endpoint in a ConcurrentHashMap, while a CopyOnWriteArrayList holds a small, rarely changing list of registered logging listeners notified on every request.

```java
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;

public class RequestTracker {
    private final Map<String, Integer> requestCounts = new ConcurrentHashMap<>();
    private final List<String> listeners = new CopyOnWriteArrayList<>();

    public void registerListener(String listenerName) {
        listeners.add(listenerName); // rare write, fine for CopyOnWriteArrayList
    }

    public void recordRequest(String endpoint) {
        requestCounts.merge(endpoint, 1, Integer::sum); // atomic, thread-safe increment

        for (String listener : listeners) { // frequent read, no locking cost
            System.out.println(listener + " notified of a request to " + endpoint);
        }
    }

    public int getCount(String endpoint) {
        return requestCounts.getOrDefault(endpoint, 0);
    }
}
```

> **Choosing Between These Is About the Access Pattern, Not Just Safety**
>
> All three, ConcurrentHashMap, CopyOnWriteArrayList, and BlockingQueue, are thread-safe, but picking the right one is about matching the access pattern: frequent reads and writes spread across keys fits ConcurrentHashMap, rare writes with frequent reads fits CopyOnWriteArrayList, and producer-consumer coordination fits BlockingQueue.

---

## 8. Why This Beats a Single Global Lock

The core improvement java.util.concurrent's collections offer over Collections.synchronizedMap and synchronizedList is not thread-safety itself, the old wrappers were already safe. It is **concurrency**: how many threads can genuinely make progress inside the collection at the same time, rather than queuing up behind one shared lock regardless of what they are each actually trying to do.

![Collections.synchronizedMap uses one lock for the whole map so every operation contends, ConcurrentHashMap splits locking across buckets so unrelated operations rarely contend](images/concurrent-collections/1784307031853-225993860.png)

*This is the whole point: not safety alone, since both approaches provide that, but how much real concurrency is preserved while staying safe.*

This closes out Module 17. Starting from raw **Thread** objects and the six-state lifecycle, through **synchronized** and **volatile**, through **wait** and **notify** coordinating threads by hand, through **ExecutorService** and thread pools managing threads at scale, through **Callable**, **Future**, and **CompletableFuture** handling results from async work, this final topic's concurrent collections are where all of it lands in practice: safe, genuinely concurrent shared state, ready to use directly instead of built by hand every time.

---

## 9. Key Takeaways

- Plain **ArrayList** and **HashMap** from Module 12 have no internal locking at all, concurrent modification from multiple threads corrupts their internal state rather than merely producing a wrong answer.
- **Collections.synchronizedList** and synchronizedMap make individual calls safe using one single shared lock for the whole collection, which serializes even unrelated operations and limits real concurrency under heavy use.
- **ConcurrentHashMap** uses fine-grained internal locking, split across the map rather than one lock for the whole thing, so unrelated operations on different keys rarely contend with each other.
- **CopyOnWriteArrayList** copies its entire backing array on every write and lets reads proceed with no locking at all, ideal for a list read constantly and modified rarely.
- **BlockingQueue** builds the exact producer-consumer coordination the wait and notify topics constructed by hand, put() and take() block automatically, directly into the collection.
- This closes Module 17, Multithreading and Concurrency: from raw threads and manual synchronization through executor services, futures, and finally these concurrent collections as the practical, ready-made tools built on everything the module covered.
