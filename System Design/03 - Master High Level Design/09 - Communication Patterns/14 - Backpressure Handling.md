# Backpressure Handling

*Master High Level Design › Communication Patterns*

Source: https://algorithmxlr8.io/hld/backpressure-handling

A producer is generating a million events a second, but the consumer downstream can only handle a hundred thousand. What happens to the other nine hundred thousand? If nothing is done, they pile up in memory until the consumer runs out of it and crashes, taking the whole pipeline down with it.

That mismatch, a fast producer and a slower consumer, is one of the most common failure modes in real systems. Backpressure is the set of techniques for handling it: a way for a struggling consumer to say slow down, or for the system to safely manage the overload.

The word comes from plumbing. If water is pushed into a pipe faster than it can drain, pressure builds back up the pipe. Backpressure in software is the same idea, the pressure of too much data flowing backward to the source, and how you respond to it.

Almost every system that moves data at scale hits this eventually, which is why backpressure is a favourite senior interview topic and a common cause of real production incidents.

The reassuring part is that there are only a handful of ways to respond, and once you know them, the design almost writes itself.

Think of it as pressure in a pipe: push water in faster than it drains and the pressure has to go somewhere. In software that somewhere is memory, latency, or dropped data, and backpressure is how you choose which.

![A fast producer overwhelms a slow consumer, and the buffer between them fills up](../images/backpressure-handling/1785396028796-615682186.png)

---

## 1. What Backpressure Is

Backpressure is the mechanism by which a system handles a producer that is faster than its consumer. It is either a signal that flows from the overwhelmed consumer back to the producer asking it to slow down, or a strategy for coping with the excess when you cannot slow the producer.

At its heart it is about a speed mismatch. Any time one component produces work faster than the next can process it, you have a backpressure problem, whether that is events, requests, network packets, or database writes.

The goal of backpressure is stability. A system under backpressure should degrade gracefully, slowing down, buffering, or shedding load in a controlled way, rather than falling over when it is pushed past its limits.

- A response to a producer being faster than a consumer
- Either a slow down signal upstream, or a controlled way to handle the excess
- The goal is graceful degradation instead of collapse
- Applies anywhere data flows: events, requests, streams, and networks

> **The one line version**
> 
> Backpressure is how a system copes when data arrives faster than it can be processed, by slowing the source, buffering, or dropping, so it degrades gracefully instead of crashing.

You can also frame it with Little law, a simple result that says the amount of work in flight equals the arrival rate times the time each item takes. If arrival outpaces service, the work in flight, your buffer, grows without limit.

Backpressure is how you keep that equation in check, either by lowering the arrival rate or by adding capacity so the service rate keeps up.

It is a useful lens because it makes the problem quantitative. If you know the arrival rate and the service time, you can predict exactly when a buffer will fill, rather than being surprised in production.

---

## 2. The Problem: Fast Producer, Slow Consumer

Every backpressure situation is a variation of the same picture: a producer pushing work toward a consumer that cannot keep up.

This mismatch is everywhere. A service emitting events faster than the database can store them. A user uploading data faster than the server can process it. A Kafka topic receiving messages faster than the consumers drain them. A stream reading a file faster than it can be transformed.

The mismatch is often temporary, a spike, or persistent, a consumer that is simply undersized. Either way, the excess data has to go somewhere, and the choice of where is what backpressure is all about.

- A producer emits work faster than the consumer processes it
- The gap can be a brief spike or a sustained overload
- The excess must be buffered, absorbed by slowing down, or discarded
- Ignoring the mismatch leads to memory exhaustion and crashes

> **Speed mismatch is the root**
> 
> Every backpressure problem reduces to one thing: something is producing faster than something else can consume. Spot that mismatch and you have found where backpressure is needed.

A helpful habit in a design review is to walk each arrow and ask, what if the right side is slower than the left. Every arrow where that can happen is a place that needs a backpressure answer.

Video streaming is a familiar everyday example. Your player buffers ahead so a fast network fills a cushion that a momentary slowdown can drain, which is buffering as backpressure in action.

The same player also drops quality, switching to a lower resolution, when the network stays slow. That is load shedding, trading fidelity to keep the stream playing rather than freezing.

---

## 3. What Happens Without Backpressure

To appreciate why backpressure matters, look at what happens when there is none. The excess data has to be stored somewhere while it waits, and without a limit, that somewhere is an ever growing buffer in memory.

At first this seems to work. The buffer absorbs the extra data and the consumer slowly catches up. But if the producer stays faster for long enough, the buffer grows without bound. Eventually the process runs out of memory and crashes, often taking unrelated work down with it.

This is the classic unbounded queue failure. It is deceptive because it works perfectly in testing, where load is light, and only fails in production under real, sustained load. The system does not slow down gracefully, it falls off a cliff.

- Excess data collects in a buffer while the consumer catches up
- With no limit, the buffer grows until memory is exhausted
- The process then crashes, often abruptly and under peak load
- It passes light testing and fails only under real load, making it dangerous

> **Unbounded buffers are the trap**
> 
> The most common backpressure mistake is an unbounded buffer. It hides the problem until production, then converts a slow consumer into a hard crash. Every buffer needs a limit.

This failure even has a nickname in networking, buffer bloat, where oversized buffers hide the overload and add huge latency instead of signalling that the system is behind.

The lesson is counterintuitive: a bigger buffer is not safer. Beyond smoothing brief spikes, extra buffer just delays and worsens the eventual collapse while adding latency in the meantime.

This is why modern systems favour small buffers with fast feedback over large buffers that mask trouble. A buffer should be big enough to smooth a spike and no bigger.

---

## 4. Strategy 1: Buffering

The first and most natural strategy is to buffer the excess in a bounded queue. The buffer absorbs short spikes, letting the consumer catch up once the burst passes.

The crucial word is bounded. A buffer must have a maximum size. When it fills, the system has to do something else, block the producer or drop data, because the buffer alone cannot solve a sustained overload, only a temporary one.

- A bounded buffer smooths out short spikes in the producer rate
- It gives the consumer time to catch up after a burst
- It must have a limit, or it becomes the unbounded queue trap
- When it fills, another strategy, blocking or dropping, must take over

Buffering is best understood as a shock absorber, not a solution to a permanent imbalance. If the producer is consistently faster than the consumer, no buffer size will save you, because it will always eventually fill. Buffering buys time, it does not create capacity.

> **Buffers handle spikes, not sustained overload**
> 
> A bounded buffer is perfect for smoothing bursts. But if the producer is faster on average, the buffer only delays the problem. For that, you need to slow the producer or add capacity.

Buffers are often managed with high and low watermarks. When the buffer fills past the high watermark, the system applies backpressure, and it releases once it drains below the low watermark, which avoids rapidly flapping on and off.

Node streams use exactly this idea with their highWaterMark setting, which decides when write starts returning false to tell the producer to pause.

The two watermarks matter because a single threshold would cause thrashing, flipping backpressure on and off rapidly right at the boundary. The gap between high and low gives the system hysteresis and calm.

---

## 5. Strategy 2: Slowing the Producer

The cleanest solution, when it is possible, is to slow the producer down. If the consumer cannot keep up, the producer simply produces less, and the system stays balanced with no data lost.

This is real backpressure in its truest sense: the pressure flows all the way back to the source. In a program this often means the producer blocks, waiting until the consumer is ready before producing more.

**javascript**

```javascript
// Node stream: write returns false when the buffer is full
if (!writable.write(chunk)) {
  readable.pause();                 // stop producing
  writable.once('drain', () => readable.resume()); // resume when ready
}
```

**java**

```java
class BoundedBuffer {
    private final java.util.Queue<Integer> buffer = new java.util.LinkedList<>();
    private final int capacity;

    BoundedBuffer(int capacity) {
        this.capacity = capacity;
    }

    synchronized void put(int item) throws InterruptedException {
        while (buffer.size() == capacity) {
            System.out.println("Buffer full, producer blocked (backpressure) at item " + item);
            wait();
        }
        buffer.add(item);
        System.out.println("Produced " + item + ", buffer size=" + buffer.size());
        notifyAll();
    }

    synchronized int take() throws InterruptedException {
        while (buffer.isEmpty()) {
            wait();
        }
        int item = buffer.poll();
        System.out.println("Consumed " + item + ", buffer size=" + buffer.size());
        notifyAll();
        return item;
    }
}

public class Main {
    public static void main(String[] args) throws InterruptedException {
        BoundedBuffer boundedBuffer = new BoundedBuffer(3);
        int count = 6;

        Thread producer = new Thread(() -> {
            for (int i = 1; i <= count; i++) {
                try {
                    boundedBuffer.put(i);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            }
        });

        Thread consumer = new Thread(() -> {
            for (int i = 0; i < count; i++) {
                try {
                    Thread.sleep(50);
                    boundedBuffer.take();
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            }
        });

        producer.start();
        consumer.start();
        producer.join();
        consumer.join();
    }
}
```

**python**

```python
import queue
import threading
import time


class BoundedBuffer:
    def __init__(self, capacity):
        self.buffer = queue.Queue(maxsize=capacity)

    def put(self, item):
        if self.buffer.full():
            print(f"Buffer full, producer blocked (backpressure) at item {item}")
        self.buffer.put(item)  # blocks here until the consumer drains a slot
        print(f"Produced {item}, buffer size={self.buffer.qsize()}")

    def take(self):
        item = self.buffer.get()
        print(f"Consumed {item}, buffer size={self.buffer.qsize()}")
        return item


def produce(buffer, count):
    for i in range(1, count + 1):
        buffer.put(i)


def consume(buffer, count):
    for _ in range(count):
        time.sleep(0.05)
        buffer.take()


if __name__ == "__main__":
    bounded_buffer = BoundedBuffer(3)
    count = 6

    producer_thread = threading.Thread(target=produce, args=(bounded_buffer, count))
    consumer_thread = threading.Thread(target=consume, args=(bounded_buffer, count))

    producer_thread.start()
    consumer_thread.start()
    producer_thread.join()
    consumer_thread.join()
```

**cpp**

```cpp
#include <iostream>
#include <queue>
#include <thread>
#include <mutex>
#include <condition_variable>
#include <chrono>

class BoundedBuffer {
public:
    explicit BoundedBuffer(std::size_t capacity) : capacity_(capacity) {}

    void put(int item) {
        std::unique_lock<std::mutex> lock(mutex_);
        if (buffer_.size() == capacity_) {
            std::cout << "Buffer full, producer blocked (backpressure) at item " << item << std::endl;
        }
        notFull_.wait(lock, [this] { return buffer_.size() < capacity_; });
        buffer_.push(item);
        std::cout << "Produced " << item << ", buffer size=" << buffer_.size() << std::endl;
        notEmpty_.notify_all();
    }

    int take() {
        std::unique_lock<std::mutex> lock(mutex_);
        notEmpty_.wait(lock, [this] { return !buffer_.empty(); });
        int item = buffer_.front();
        buffer_.pop();
        std::cout << "Consumed " << item << ", buffer size=" << buffer_.size() << std::endl;
        notFull_.notify_all();
        return item;
    }

private:
    std::queue<int> buffer_;
    std::size_t capacity_;
    std::mutex mutex_;
    std::condition_variable notFull_;
    std::condition_variable notEmpty_;
};

int main() {
    BoundedBuffer boundedBuffer(3);
    const int count = 6;

    std::thread producer([&boundedBuffer, count] {
        for (int i = 1; i <= count; ++i) {
            boundedBuffer.put(i);
        }
    });

    std::thread consumer([&boundedBuffer, count] {
        for (int i = 0; i < count; ++i) {
            std::this_thread::sleep_for(std::chrono::milliseconds(50));
            boundedBuffer.take();
        }
    });

    producer.join();
    consumer.join();
    return 0;
}
```

- The producer slows or pauses when the consumer falls behind
- No data is lost, because nothing is produced that cannot be handled
- The pressure propagates upstream, all the way to the original source
- Only possible when you actually control the producer

The limitation is that you cannot always slow the source. If the producer is an external system, a user, or the internet, you cannot tell it to wait. Blocking works within a system you control, but at the edges you often have to buffer or drop instead.

> **The best option when you have it**
> 
> Slowing the producer loses nothing and keeps the system balanced. It is the ideal, but it only works when you control the source. External producers cannot be told to wait.

When you can slow the source, the pressure propagates all the way back through the pipeline, one stage telling the previous stage to wait, until it reaches the very origin. This is why it is called backpressure, the pressure travels backward.

There is a cost, though. Blocking the producer ties up its resources while it waits, and if it in turn cannot slow its own source, the pressure keeps climbing, so blocking needs to reach a real, controllable origin to be safe.

In a well built pipeline this chain is exactly what you want: a slow database gently slows the service, which gently slows its callers, all the way to the edge, with nothing crashing.

When the origin is a human, blocking is actually pleasant: the upload progress bar simply moves at the speed the server can accept, and nobody notices any problem at all.

---

## 6. Strategy 3: Dropping and Load Shedding

When you cannot slow the producer and the buffer is full, sometimes the right answer is to throw data away. This is called dropping, or load shedding, and though it sounds bad, it is often the correct choice.

The key insight is that shedding some load deliberately is far better than crashing and losing everything. A system that drops the least important ten percent under overload keeps serving the other ninety percent, while a system that refuses to drop anything falls over and serves nobody.

- Drop excess data when you cannot slow the producer and the buffer is full
- Shedding load protects the system, keeping most of it working
- Choose what to drop wisely, prefer the least important data
- Sampling is a gentler form, keeping a representative fraction

Load shedding is common at the front door of large systems. Under extreme load, a service might reject some requests immediately with a try again response, protecting its core from collapse. It is a deliberate, controlled sacrifice to preserve overall health.

> **Dropping beats dying**
> 
> For data where some loss is acceptable, like metrics or live updates, shedding load under pressure is a feature, not a failure. Losing a little on purpose is better than losing everything in a crash.

Reactive libraries expose this as explicit choices. RxJS, for example, offers strategies like keep the latest value and drop the rest, or drop new values when the buffer is full, so you decide exactly what to sacrifice.

Choosing what to drop is the real skill. Dropping the oldest stale price is fine, dropping a payment is not, so load shedding must be aware of what each message is worth.

A gentler cousin is sampling, keeping one in every few messages, which preserves the shape of the data, like a metrics trend, while cutting the volume the consumer must handle.

The golden rule of shedding is to fail fast and cheaply. Rejecting a request in a millisecond, before doing expensive work, protects far more capacity than letting it partway through and then giving up.

---

## 7. Strategy 4: Rate Limiting and Throttling

Rate limiting tackles the problem at the source by capping how fast a producer is allowed to go, regardless of how fast it could go. It puts a ceiling on the incoming rate so the consumer is never asked to handle more than it can.

This is proactive rather than reactive. Instead of waiting for a buffer to fill and then reacting, you set a limit up front, say a thousand requests per second per client, and the system simply refuses or delays anything above it.

- A cap on the producer rate, applied up front
- Protects the consumer by never letting the rate exceed its capacity
- Often applied per client, so one heavy user cannot starve others
- Excess is rejected or delayed, giving predictable, stable behavior

Rate limiting is especially common for public APIs, where you cannot trust or control the clients. By enforcing a rate limit at the edge, the system protects itself from being overwhelmed, whether by a genuine spike or a misbehaving client. It converts an unpredictable flood into a predictable, manageable stream.

Rate limiting pairs naturally with a queue. Requests above the limit can be queued briefly rather than rejected outright, smoothing short bursts while still capping the sustained rate.

The common algorithms are the token bucket and the leaky bucket, which allow controlled bursts while enforcing an average rate, and they are the standard tools behind most API rate limiters.

Rate limiting also gives fairness. Applied per client, it stops a single noisy user or a runaway script from consuming all the capacity and starving everyone else.

---

## 8. Demand-Based Flow: Reactive Streams

The most elegant form of backpressure flips the whole model around. Instead of the producer pushing data at the consumer, the consumer pulls, asking for only as much as it can currently handle.

![The consumer requests a specific amount, so the producer never sends more than it can handle](../images/backpressure-handling/1785279104362-860058441.png)

This is the idea behind reactive streams. The consumer signals its demand, for example request ten items, and the producer sends exactly that many and then waits. When the consumer is ready for more, it requests more. The consumer is always in control of the pace.

- The consumer requests a specific number of items it can handle
- The producer sends only up to that demand, then waits
- Backpressure is built in, because the consumer sets the rate
- It cannot be overwhelmed, since it never receives more than it asked for

This demand based approach is the foundation of reactive libraries like Project Reactor, RxJava, and Akka Streams. It turns backpressure from an afterthought into a core property of the stream, so overload simply cannot happen by construction. It is pull based flow control at the application level.

> **Pull beats push for backpressure**
> 
> When the consumer pulls what it can handle, rather than the producer pushing, overwhelming it becomes impossible. This is why reactive streams make demand based backpressure a first class feature.

The technical name for this is a credit based protocol. The consumer grants the producer credits, one per item it can accept, and the producer spends a credit for each item it sends, stopping when credits run out.

Because the producer literally cannot send without credit, the consumer is protected by construction, not by hoping a buffer does not overflow. It is the strongest form of backpressure there is.

The tradeoff is a little chattiness, since the consumer must keep signalling demand, but that overhead is tiny next to the safety of never overrunning a consumer.

---

## 9. Backpressure in TCP and Networks

Backpressure is not a new idea invented for application streams. The network stack has done it for decades, and TCP is the classic example.

TCP uses a mechanism called flow control, built on a receive window. The receiver constantly tells the sender how much buffer space it has free, and the sender never sends more than that. If the receiver is slow and its buffer fills, it advertises a smaller window, and the sender slows down. This is backpressure, built right into the protocol.

- TCP flow control uses a receive window advertised by the receiver
- The sender never sends more than the receiver has room for
- A slow receiver shrinks its window, slowing the sender automatically
- This is the same idea as reactive demand, at the network layer

Recognising that TCP already does this is useful, because it means the pattern is proven and universal. Demand based backpressure at the application level is really just bringing TCP timeless idea, do not send more than the receiver can take, up into your own code.

> **TCP invented this**
> 
> The receive window in TCP is credit based backpressure decades old. When you design application backpressure, you are re applying a pattern the network has relied on all along.

The idea reappears at every layer. HTTP/2 has per stream flow control windows, and gRPC, built on it, inherits the same backpressure so a slow reader naturally slows a fast writer.

Seeing the same window and credit pattern from TCP up through HTTP/2 and into reactive libraries is a good reminder that backpressure is one idea applied consistently, not many separate tricks.

Once you internalise the window and credit idea, you start noticing it everywhere, and new systems become much easier to reason about because you already know the shape of their flow control.

---

## 10. Backpressure Across a Distributed System

In a distributed system, backpressure plays out across services and often uses the messaging tools from earlier in this section.

A message queue is itself a giant, durable buffer that provides backpressure between services. If a consumer service slows down, messages accumulate in the queue rather than crashing the producer, and the queue depth becomes the visible signal of the imbalance. A steadily growing queue is backpressure telling you the consumer cannot keep up.

- A queue acts as a buffer, decoupling a fast producer from a slow consumer
- Growing queue depth is the signal that the consumer is falling behind
- The usual response is to scale out consumers to drain the queue faster
- If the queue itself risks overflowing, you fall back to shedding or throttling the producer

This ties the whole section together. The queue absorbs the mismatch, the consumer group scales to add capacity, and monitoring the queue depth is how you see and respond to backpressure. When scaling is not enough, load shedding and rate limiting protect the system as a last resort.

> **Queue depth is distributed backpressure**
> 
> Across services, a growing queue is backpressure made visible. Watching queue depth and scaling consumers, with shedding as a backstop, is how large systems stay stable under load.

Backpressure also connects to resilience patterns you may know. A circuit breaker is backpressure at the extreme, cutting off a struggling downstream entirely, and a bulkhead isolates load so one overwhelmed component cannot drag the rest down.

Timeouts play a part too. A caller that waits forever on a slow downstream is itself a source of backpressure building up, so bounded timeouts keep the pressure from silently accumulating.

Together these turn backpressure from a single technique into a whole discipline of building systems that bend under load rather than break.

The mindset shift is to treat overload not as a rare emergency but as a normal operating condition that the design must handle on purpose.

---

## 11. Choosing a Strategy

With several strategies available, the right one follows from two questions about your situation.

![A simple decision path for choosing a backpressure strategy](../images/backpressure-handling/1785279106046-831722801.png)

- Can you slow the producer? If yes, block or use demand based pull, the cleanest option with no loss
- If the source is external and cannot be slowed, can you drop data? If yes, shed load or sample
- If you can neither slow nor drop, buffer within a limit and scale out consumers to add capacity
- In practice, combine them: buffer for spikes, scale for sustained load, and shed as a last resort

The most robust systems layer these strategies. A bounded buffer absorbs short spikes, autoscaling adds consumer capacity for sustained load, rate limiting protects the edge, and load shedding is the final safety valve that keeps the system alive when everything else is saturated.

> Slow the producer if you can, drop data if you must, and buffer with a limit while you scale. The one option never on the table is an unbounded buffer.

It is also worth watching for cascading failure. When one overwhelmed service slows down, its callers back up too, and without backpressure and timeouts that congestion can spread outward until a large part of the system is stuck.

Good backpressure contains the problem at its source, so a slow component degrades locally instead of dragging down everything that depends on it.

That is the difference between a bad day and an outage: contained backpressure keeps the blast radius small.

---

## 12. Backpressure in Real Tools

Backpressure is a first class concern in many of the tools you already use, which is a sign of how fundamental it is.

- Node.js streams: write returns false and pause and resume signal when to stop and start
- Reactive libraries: Project Reactor, RxJava, and Akka Streams build demand based backpressure into every stream
- Kafka: consumers pull at their own pace, and consumer lag is the backpressure signal
- Stream processors like Flink: propagate backpressure through the whole processing graph automatically

The common thread is that mature streaming systems do not treat backpressure as an add on. They build it into the core model, usually with a pull based or demand based design, so that a fast source can never silently overwhelm a slow stage.

When you use these tools well, backpressure is largely handled for you. The mistakes tend to come from bypassing their mechanisms, for example ignoring the write return value on a Node stream, and reintroducing the unbounded buffer problem by hand.

Autoscaling deserves a mention as the capacity side of the answer. Watching a signal like queue depth or consumer lag, you add consumers when the backlog grows and remove them when it clears, matching capacity to demand.

Autoscaling on queue depth or lag is popular precisely because those signals are direct measures of backpressure, so you are scaling on the thing that actually matters rather than a proxy like CPU.

But autoscaling has limits and lag of its own. It takes time to spin up capacity, and a shared downstream like a database can become the real bottleneck, so scaling is a partner to the other strategies, not a replacement for them.

So the mature answer is layered: pull based flow where you control the source, a bounded buffer for spikes, autoscaling for sustained growth, and load shedding as the final backstop when even scaling cannot keep up.

---

## 13. Common Mistakes

Backpressure bugs are especially nasty because they hide until real load arrives, and then they take the system down hard.

- Unbounded buffers, which pass testing and then exhaust memory in production
- Ignoring the signals a tool gives you, like a stream telling you to pause
- Buffering to solve a sustained imbalance, when only slowing or scaling can
- No load shedding, so the system collapses entirely under extreme load instead of degrading
- Not monitoring queue depth or lag, so backpressure builds invisibly until it is a crisis

The unifying lesson is to make overload visible and bounded. Put limits on every buffer, expose the signals like queue depth and lag, and decide in advance what happens when a limit is hit. A system that has a plan for too much data is a system that survives its worst days.

> **Have a plan for too much**
> 
> Every component should have a defined behavior when it receives more than it can handle. If the answer is buffer forever and hope, that is not a plan, it is a future outage.

A simple test in review is to ask, for each stage, what happens at ten times the expected load. If the honest answer is it falls over, that stage needs a backpressure strategy before it ships.

Making overload visible is half the battle. Metrics on buffer size, queue depth, and lag turn an invisible, creeping problem into an alert you can act on well before users feel it.

Buffer size, queue depth, and consumer lag are the three numbers to put on a dashboard, because a steady rise in any of them is backpressure announcing itself early.

The systems that survive their busiest days are the ones that decided, in advance and on purpose, exactly what to do with the load they cannot handle.

---

## 14. HLD Interview: How to Talk About This

Backpressure is a strong topic to raise unprompted, because it shows you think about what happens when a system is pushed past its limits, not just the happy path.

**Name the mismatch:** I point out that a fast producer and a slow consumer will exhaust memory without backpressure, so I plan for the imbalance explicitly.

**Prefer slowing the source:** If I control the producer, I use demand based or pull based flow so the consumer sets the pace and can never be overwhelmed.

**Shed load at the edge:** For external producers I use rate limiting and load shedding, because dropping the least important load beats crashing and losing everything.

**Use the queue as backpressure:** Between services I let a bounded queue absorb spikes, scale consumers for sustained load, and monitor queue depth as the signal to act.

**Connect the strategies:** I lay out slow the source, buffer with a limit, shed load, and scale consumers, and tie them to real tools like reactive streams, rate limiters, and queue depth monitoring, which shows I can keep a system stable under load.

**Show the failure instinct:** I explicitly say what happens at ten times the load, which signals that I design for overload rather than only the happy path.
