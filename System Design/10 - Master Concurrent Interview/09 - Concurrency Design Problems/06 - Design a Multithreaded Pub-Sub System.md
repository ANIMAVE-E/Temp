# Design a Multithreaded Pub-Sub System

*Master Concurrent Interview › Concurrency Design Problems*

Source: https://algorithmxlr8.io/concurrency/design-a-multithreaded-pub-sub-system

*A publish subscribe system lets any number of publisher threads broadcast messages on named topics while any number of subscriber threads listen for exactly the topics they care about. Publishers and subscribers never need to know about each other directly. Building this correctly under real concurrency means safely managing a subscriber list that changes while messages are actively being delivered and preventing one slow subscriber from stalling delivery to every other subscriber.*

---

## 1. The Core Structure

A publisher sends a message to a named topic. That topic holds a list of every thread currently subscribed to it. Delivering the message means handing a copy to every one of those currently subscribed threads.

![A publisher thread sending a message to a named topic which holds a list of currently subscribed threads then delivering a copy of that message to each of the three example subscribers shown](../images/design-a-multithreaded-pub-sub-system/1788727822875-92024669.png)

> 💡 **Definition**
> 
> This design problem asks for a publish subscribe system where multiple publisher and subscriber threads exchange messages safely through shared topics. The core challenge is safely managing a subscriber list that changes concurrently with active message delivery.

---

## 2. The Subscriber List Race Condition

A publisher actively iterating a topic's subscriber list to deliver a message while a new thread simultaneously tries to subscribe or unsubscribe risks a corrupted iteration or depending on the underlying collection an outright exception thrown mid delivery.

![A publisher actively iterating the subscriber list to deliver a message while a new thread tries to subscribe at the exact same moment. This risks a corrupted or skipped delivery if the list is modified during that iteration](../images/design-a-multithreaded-pub-sub-system/1788727823783-729565374.png)

**java**

```java
// broken, modifying a plain ArrayList during iteration throws ConcurrentModificationException
for (Subscriber s : subscribers) {
    s.deliver(message); // another thread calling subscribers.add() here breaks this
}
```

*A plain list iterated directly during delivery is unsafe against a concurrent subscribe or unsubscribe happening on a different thread at the exact same time*

---

## 3. The Fix Using A Copy On Write List

A copy on write collection such as Java's CopyOnWriteArrayList gives every publish operation an immutable snapshot of the subscriber list to safely iterate while any subscribe or unsubscribe call creates an entirely new underlying array and atomically swaps it in for future publishes.

![A publish operation reading an immutable snapshot of the current subscriber list that is safe to iterate even while a subscribe or unsubscribe happens concurrently since any change creates an entirely new snapshot that gets atomically swapped in only for future publishes](../images/design-a-multithreaded-pub-sub-system/1788727824450-200317933.png)

**java**

```java
class Topic {
    private final CopyOnWriteArrayList<Subscriber> subscribers = new CopyOnWriteArrayList<>();

    void subscribe(Subscriber s) { subscribers.add(s); }
    void unsubscribe(Subscriber s) { subscribers.remove(s); }

    void publish(Message m) {
        for (Subscriber s : subscribers) { // safely iterates a stable snapshot
            s.deliver(m);
        }
    }
}
```

*CopyOnWriteArrayList giving every publish call a stable snapshot to iterate safely regardless of concurrent subscribe or unsubscribe calls happening on other threads*

---

## 4. Why Copy On Write Fits This Workload So Well

Copy on write collections pay a real cost on every write since they copy the entire underlying array but topics are typically subscribed to far less often than they are published to. This access pattern maps directly onto the reader writer pattern's core insight that a read heavy workload benefits enormously from optimizing reads even at some cost to writes.

---

## 5. Preventing A Slow Subscriber From Stalling Everyone Else

Delivering a message by directly calling a slow subscriber's processing logic on the publisher's own thread would block that publisher and every subscriber behind it in the iteration until the slow subscriber finishes. Giving each subscriber its own bounded per subscriber queue and a dedicated worker thread decouples delivery speed from any individual subscriber's processing speed.

![A fast publisher continuously sending messages into a slow subscribers own dedicated per subscriber queue. That specific subscribers queue fills up and applies backpressure or drops messages without affecting delivery to any other subscriber](../images/design-a-multithreaded-pub-sub-system/1788727825115-639956971.png)

> **Interview Tip**
> 
> Proactively raising the slow subscriber problem and proposing per subscriber queues is one of the clearest ways to show you understand a real production concern beyond just the basic subscriber list race condition.

---

## 6. Applying The Producer Consumer Pattern Per Subscriber

Each subscriber's own bounded queue combined with its dedicated worker thread is a direct instance of the producer consumer pattern covered earlier in this course with the publisher acting as producer for every subscriber's individual queue simultaneously.

---

## 7. Common Mistakes Engineers Make On This Problem

- Iterating a plain unsynchronized list directly during publish while allowing concurrent subscribe and unsubscribe calls
- Delivering messages synchronously on the publisher's own thread which lets one slow subscriber stall every other subscriber
- Using copy on write for a workload where subscriptions actually change extremely frequently which defeats its purpose
- Forgetting to bound each subscriber's individual queue which risks unbounded memory growth if that subscriber falls behind

---

## 8. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can safely handle a mutable shared list under concurrent modification and recognize that a naive synchronous delivery design lets one slow consumer degrade the entire system's throughput.

---

## 9. How To Explain Your Design Cleanly In An Interview

1. Describe the subscriber list race condition and why a plain list is unsafe during concurrent modification
2. Propose a copy on write collection and explain why the read heavy access pattern justifies its write cost
3. Raise the slow subscriber problem proactively and propose per subscriber queues with dedicated workers
4. Connect the per subscriber queue design back to the producer consumer pattern covered earlier in this course

---

## 10. Common Misconceptions

- A copy on write collection is not free since its cost on every write is a deliberate tradeoff for read heavy access patterns
- Delivering messages synchronously is not automatically wrong for every use case since it only matters when subscriber processing time varies significantly
- This design does not require locking every publish call since a copy on write collection avoids that entirely for reads
- A bounded per subscriber queue does not guarantee no messages are ever lost since backpressure or dropping decisions still need explicit handling

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why is iterating a plain list directly during publish unsafe under concurrent subscription changes
2. Why does a copy on write collection fit a publish subscribe system's typical access pattern well
3. How does a slow subscriber stall other subscribers under synchronous delivery and how do per subscriber queues fix it
4. How does the per subscriber queue design relate to the producer consumer pattern covered earlier in this course

> 💡 **Self Check**
> 
> If you can explain exactly why copy on write trades write cost for read safety here you have genuinely internalized this design problem.

---

## 12. Key Takeaway

1. A copy on write collection safely handles a subscriber list that changes concurrently with active message delivery
2. This tradeoff fits publish subscribe systems well since subscriptions change far less often than messages get published
3. Per subscriber queues with dedicated workers prevent one slow subscriber from stalling delivery to every other subscriber
4. The next topic covers a task scheduler with dependencies which applies ordering constraints on top of concurrent execution
