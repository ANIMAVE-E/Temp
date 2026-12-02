# Reactive Programming Basics

*Java › Advanced Java*

Source: https://algorithmxlr8.io/languages/java/module-25-advanced-java/reactive-programming-basics

Client-Server Applications, in Module 21, built a working server around one thread per connected client, and honestly noted its real ceiling, every connection ties up a full operating system thread for as long as it stays open, a cost that adds up fast at tens of thousands of simultaneous connections. It briefly mentioned NIO's Selector as one alternative worth its own study.  
This closing topic of the entire course is that alternative's broader idea. **Reactive programming** handles asynchronous streams of data efficiently under high concurrency, without dedicating a thread to every connection. This topic covers the problem it addresses, the basics of the Reactive Streams specification, Publisher, Subscriber, and Subscription as defined in java.util.concurrent.Flow since Java 9, and backpressure, the core idea that makes the whole approach work.

---

## 1. The Problem: Blocking I/O Under High Concurrency

The thread per client model from Module 21 is genuinely correct code, and it is exactly how a great many real Java servers are built. Its limitation is specifically about scale: a thread blocked waiting on network I/O, reading a socket that has no data yet, is still a full operating system thread, with its own stack memory and its own real scheduling cost, sitting there doing nothing useful while it waits.

![Ten thousand simultaneous clients under the thread per client model means ten thousand OS threads, and a large share of them are simply blocked waiting on I/O at any given moment, not doing any actual work](images/reactive-programming-basics/1784373772945-355845447.png)

*This is precisely the ceiling Module 21 identified honestly, correct for a few thousand connections, genuinely costly at the scale a large production service might need.*

CompletableFuture, covered in Module 17, already solved a related but narrower problem, running one asynchronous computation without blocking a thread for its entire duration. Reactive programming extends that same non blocking idea from a single future result to an entire ongoing **stream** of values arriving over time, which is a genuinely different shape of problem.

> **This is not a claim that blocking I/O is wrong**
>
> A thread per client server remains a completely reasonable, simple choice for many real systems, exactly as Module 21 built it. Reactive programming earns its added complexity specifically at high concurrency, many thousands of connections or events, where the per thread cost of blocking I/O genuinely becomes the bottleneck.

---

## 2. The Reactive Streams Idea

**Reactive Streams** is a specification, not a single library, describing a standard, minimal set of interfaces for passing a sequence of asynchronous, non blocking events from a producer to a consumer, correctly and efficiently, no matter how many events arrive or how quickly. The specification was developed collaboratively across the Java ecosystem and eventually standardized directly into the JDK.

![A producer emits a stream of items over time rather than all at once, and a consumer processes each item as it arrives, asynchronously, without either side blocking a thread waiting on the other](images/reactive-programming-basics/1784373775311-667193421.png)

*This asynchronous, over time delivery is the core shape reactive programming is built around, distinct from a single CompletableFuture resolving once with one value.*

Since **Java 9**, this specification's core interfaces live directly in the JDK as **java.util.concurrent.Flow**, a small set of nested interfaces with no implementation of their own, meant as a shared, standard contract that different reactive libraries can all interoperate through.

---

## 3. Publisher, Subscriber, and Subscription

Flow defines three central interfaces. A **Publisher** produces a stream of items. A **Subscriber** receives them, through onNext for each item, onComplete when the stream finishes normally, and onError if something goes wrong. A **Subscription**, handed to the subscriber through onSubscribe when it first subscribes, is how the subscriber actually asks the publisher for more items.

![A Subscriber subscribes to a Publisher, receives a Subscription through onSubscribe, uses that Subscription to request items, and then receives them through onNext, onComplete, or onError](images/reactive-programming-basics/1784373777361-793272999.png)

*Nothing flows from the Publisher to the Subscriber until the Subscriber actively requests it through the Subscription, this is deliberate, not an oversight.*

| Interface | Role |
|---|---|
| Publisher | Produces items of type T, accepts a subscribe call from a Subscriber |
| Subscriber | Receives onSubscribe, onNext, onError, and onComplete callbacks |
| Subscription | Lets the subscriber request(n) more items, or cancel() the stream entirely |

> **Flow is a set of interfaces, not a ready to use library**
>
> java.util.concurrent.Flow defines the contract but ships only one concrete, directly usable class built on it, SubmissionPublisher. Most real reactive code is written against a fuller library built on these same interfaces, covered later in this topic.

---

## 4. Backpressure: Letting the Consumer Set the Pace

**Backpressure** is the core idea that makes this whole model work under load: a slow consumer can tell a fast producer to slow down, instead of being overwhelmed by items arriving faster than it can process them. This is exactly what Subscription.request(n) is for, a subscriber only ever receives as many items as it has explicitly asked for.

![A subscriber that calls request 1 receives exactly one item before it needs to ask again, while one that calls request 100 lets the producer send up to a hundred, the pace is set entirely by the consumer, not the producer](images/reactive-programming-basics/1784373779482-904576483.png)

*Without this, a producer generating events faster than a consumer can handle them would either have to buffer unboundedly, risking memory exhaustion, or drop items silently, neither of which is a good default.*

This is the opposite of how a typical blocking method call behaves, where the caller simply waits until the callee is done. Here, the roles are reversed: the consumer is in control of how much work it takes on at any moment, which is precisely what allows one producer to serve many consumers, each progressing at its own pace, without any of them blocking a thread while they wait.

---

## 5. A Minimal Flow Example

SubmissionPublisher, in java.util.concurrent, is a ready to use Publisher implementation. Pairing it with a custom Subscriber that requests one item at a time shows backpressure directly, the subscriber only receives its next item once it has explicitly asked for it inside onNext.

```java
import java.util.concurrent.Flow;
import java.util.concurrent.SubmissionPublisher;

public class SlowSubscriber implements Flow.Subscriber<String> {
    private Flow.Subscription subscription;

    @Override
    public void onSubscribe(Flow.Subscription subscription) {
        this.subscription = subscription;
        subscription.request(1); // ask for just one item at a time
    }

    @Override
    public void onNext(String item) {
        System.out.println("Received: " + item);
        subscription.request(1); // only now ask for the next one
    }

    @Override
    public void onError(Throwable throwable) {
        throwable.printStackTrace();
    }

    @Override
    public void onComplete() {
        System.out.println("Stream finished");
    }
}

public class FlowExample {
    public static void main(String[] args) throws InterruptedException {
        SubmissionPublisher<String> publisher = new SubmissionPublisher<>();
        publisher.subscribe(new SlowSubscriber());

        publisher.submit("first");
        publisher.submit("second");
        publisher.submit("third");

        publisher.close();
        Thread.sleep(100); // let the async subscriber finish
    }
}
```

![Each call to submit is delivered as onNext, the subscriber processes it and only then calls subscription.request 1 to ask for the next item, one at a time, all running asynchronously behind the scenes](images/reactive-programming-basics/1784373781621-898815845.png)

*SubmissionPublisher runs subscriber callbacks on a background executor by default, so main continues immediately, this is why the example waits briefly before exiting.*

> **This is a deliberately minimal example**
>
> A real SlowSubscriber would typically request a small batch, rather than one at a time, and handle errors and cancellation more carefully. The point of this example is to show request(n) actually controlling delivery pace directly, not to be production ready code.

---

## 6. Real-World Reactive: Project Reactor and RxJava

In practice, most reactive Java code is not written directly against java.util.concurrent.Flow. It is written against a fuller library, most commonly **Project Reactor** or **RxJava**, both of which implement the same Reactive Streams contract underneath, and both of which are, in fact, interoperable with Flow's interfaces directly.

![java.util.concurrent.Flow sits as the shared, standard contract at the base, while Project Reactor and RxJava are the fuller libraries most real application code is actually written against](images/reactive-programming-basics/1784373783288-674591384.png)

*Flow exists specifically so libraries like these can interoperate through one common contract, rather than each defining an incompatible set of interfaces of its own.*

These libraries add what Flow deliberately leaves out: a large set of operators for transforming, combining, filtering, and error handling across a stream, expressed as method chains, plus integration with frameworks that build entire reactive HTTP and database layers on top. Flow's own interfaces are intentionally minimal, a shared foundation, not a complete toolkit meant for daily direct use.

> **An honest, practical takeaway**
>
> Knowing Publisher, Subscriber, Subscription, and backpressure is genuinely useful for understanding what a reactive library is doing underneath, and for reading code written against one. Actually writing reactive application code day to day, though, almost always means reaching for Project Reactor or RxJava rather than java.util.concurrent.Flow's raw interfaces directly.

---

## 7. Key Takeaways

- Reactive programming addresses the same ceiling Module 21 identified honestly in the thread per client model, the real cost of one blocked OS thread per connection at very high concurrency.
- **Reactive Streams** is a specification for passing asynchronous, non blocking sequences of events from a producer to a consumer, standardized into the JDK since Java 9 as **java.util.concurrent.Flow**.
- **Publisher**, **Subscriber**, and **Subscription** are Flow's three core interfaces, a subscriber receives items through onNext, onError, and onComplete, and requests them through its Subscription.
- **Backpressure** lets a slow consumer set the pace by requesting only as many items as it can currently handle, rather than being overwhelmed by a producer sending faster than it can keep up.
- In practice, most real reactive Java code is written against a fuller library like **Project Reactor** or **RxJava**, both built on the same Reactive Streams contract Flow defines, rather than against Flow's own interfaces directly.
- This closes Module 25 and, with it, the full Java curriculum, from What is Java in Module 1 through to reactive streams here, two hundred and three topics covering the language end to end.
