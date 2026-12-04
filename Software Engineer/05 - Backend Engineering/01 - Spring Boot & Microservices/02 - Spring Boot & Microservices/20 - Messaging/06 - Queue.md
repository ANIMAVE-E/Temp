# Queue

*Spring Boot & Microservices › Messaging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-20-messaging/spring-boot-microservices-a-to-z-queue

*A queue delivers each individual message to exactly one consumer even when several are listening making it the natural fit for distributing work across a pool of workers.*

![Multiple consumers listening with a queue delivering each message to exactly one consumer removed once acknowledged](../images/spring-boot-microservices-a-to-z-queue/1788112484220-561194384.png)

---

## 1. What is a Queue?

A queue is one of the two common ways a broker organizes messages with topic covered as the other in the next topic.

A queue delivers each individual message to exactly one consumer even if several consumers are listening at the same time.

This point to point delivery pattern is often called competing consumers since every listening consumer effectively competes for each incoming message.

A message is typically removed from the queue once it has been successfully consumed and acknowledged.

> 💡 **Definition**
> 
> A queue delivers each message to exactly one consumer removing it once successfully acknowledged even when multiple consumers are listening.

---

## 2. Why Queues Matter

Many workloads need each unit of work processed exactly once by whichever worker happens to be free.

A queue delivers exactly that behavior making it a natural fit for distributing work across a pool of identical workers.

### What A Queue Provides

- Guaranteed delivery of each message to exactly one consumer
- Natural load distribution across a pool of workers doing the same job
- Commonly first in first out ordering though this is not a universal guarantee
- A clean contrast with topic covered in the next topic for a different delivery pattern

---

## 3. Analogy: A Single Line At A Bank

Think of a queue like a single line at a bank with several tellers available where each customer is served by exactly one teller and leaves the line once that service is complete.

> 💡 **Analogy**
> 
> Even with several tellers working simultaneously each individual customer in the line only ever gets served by exactly one of them. Once served that customer leaves and the next one in line moves up. A queue plays that exact same point to point role for messages.

![A single line at a bank with several tellers available where each customer is served by exactly one teller and leaves the line afterward](../images/spring-boot-microservices-a-to-z-queue/1788112484782-893865559.png)

---

## 4. Core Concepts

A few core ideas define exactly how a queue behaves.

### 4.1 Point To Point Delivery

A queue delivers each message to exactly one consumer regardless of how many are listening.

### 4.2 Natural For Work Distribution

This point to point delivery makes a queue naturally suited to distributing work items across a pool of interchangeable workers.

### 4.3 Commonly FIFO Ordered

Many queue implementations preserve first in first out ordering though this specific guarantee is not universal across every broker.

![Core queue ideas including point to point delivery to one consumer only natural for distributing work across a pool of workers and commonly FIFO ordered](../images/spring-boot-microservices-a-to-z-queue/1788112485344-736961942.png)

---

## 5. How It Works

When several consumers listen to the same queue only one of them ever receives a given message.

1. A message arrives in the queue
2. Several competing consumers are ready to receive it
3. The broker picks exactly one of those consumers
4. Every other consumer never sees that specific message at all

![A message arriving in a queue with several competing consumers ready but the broker picking exactly one so every other consumer never sees it](../images/spring-boot-microservices-a-to-z-queue/1788112485932-316540365.png)

---

## 6. Architecture & Components

A queue is one of the two destination types a producer can choose to send a message to.

- Producer as what chooses to send a message to a specific queue
- Consumer as what competes with others listening on that same queue
- Topic covered in the next topic as the alternative destination type with different delivery semantics
- Consumer groups covered later in this module for a related pattern combining queue like and topic like behavior

| Destination | Delivery Pattern |
|---|---|
| Queue | Each message goes to exactly one consumer |
| Topic covered next | Each message can go to every subscribed consumer |

---

## 7. Setup & Configuration

A producer sends a message to a named queue destination.

**java**

```java
broker.send("image.processing.queue", processingRequest);
```

This routes the message to a specific queue where exactly one worker consumer will eventually pick it up.

---

## 8. Basic Implementation

Several worker consumers can listen on that exact same queue name to share the workload.

**java**

```java
@QueueListener("image.processing.queue")
public void processImage(ImageProcessingRequest request) { imageProcessor.process(request);
}
```

Deploying several instances of this consumer lets the broker distribute incoming work items across all of them automatically.

---

## 9. Advanced Concepts

A queue's competing consumer behavior directly enables scaling throughput without touching the producer's code at all.

### 9.1 Natural Load Distribution

A pool of workers consuming from one queue naturally distributes incoming load across whichever worker happens to be free.

### 9.2 Scaling By Adding Workers

Adding more workers to that same pool increases total throughput without requiring any change to the producer's own code.

![A worker pool consuming from one queue naturally distributing load with adding more workers increasing throughput without producer code changes](../images/spring-boot-microservices-a-to-z-queue/1788112486514-700592920.png)

---

## 10. Practical / Real-World Usage

An image processing workload shows exactly how a queue naturally distributes work across several workers.

- An image processing workload needs to handle many incoming images
- Three worker consumers share one single queue
- Each individual image is processed by exactly one of those three workers
- No image is ever processed twice and no worker sits idle while work is available

![An image processing workload with three worker consumers sharing one queue with each image processed by exactly one worker](../images/spring-boot-microservices-a-to-z-queue/1788112487078-489083603.png)

---

## 11. Error Handling & Troubleshooting

Most queue related problems come from confusing its point to point delivery with topic covered next's broadcast style delivery.

| Problem | Likely Cause | Fix |
|---|---|---|
| Only one of several expected services receives a message | A queue was used where topic covered next was needed | Switch to a topic if every subscriber needs its own copy |
| Work distribution feels uneven across workers | A slow worker holds onto messages longer skewing the natural distribution | Investigate why that specific worker is processing more slowly than others |
| Messages pile up faster than workers can process them | The worker pool is undersized for the actual incoming rate | Add more worker consumers as covered in the advanced section |
| A message appears to vanish without being processed | A worker received it but crashed before acknowledging | Verify acknowledgment behavior handles worker failures as covered later this module |

> **Note**
> 
> A queue delivers each message to exactly one consumer regardless of how many are listening. Use a topic covered next when every subscriber needs its own independent copy.

---

## 12. Testing Performance & Security

### Testing

Verify that with multiple consumers listening each message reaches exactly one of them rather than all of them.

### Performance

Adding more worker consumers to a queue directly increases total throughput as long as the workload can be parallelized.

### Security

Every consumer listening on a shared queue needs its own proper authentication to the broker.

---

## 13. Best Practices

- Use a queue whenever each message should be processed exactly once
- Scale throughput by adding more workers to the same queue rather than changing the producer
- Never assume every consumer listening on a queue will receive every message
- Monitor queue depth to detect when workers cannot keep up with incoming volume
- Choose topic covered next instead when every subscriber needs its own copy

### Key Takeaway

1. A queue delivers each message to exactly one consumer
2. This point to point pattern is natural for distributing work across a pool of workers
3. Scaling throughput means adding more workers rather than changing the producer
4. It contrasts directly with topic covered in the next topic's broadcast style delivery

