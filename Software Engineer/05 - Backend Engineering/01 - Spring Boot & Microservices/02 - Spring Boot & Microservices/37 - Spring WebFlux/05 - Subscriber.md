# Subscriber

*Spring Boot & Microservices › Spring WebFlux*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-37-spring-webflux/spring-boot-microservices-a-to-z-subscriber

*A Subscriber is the consuming side of a reactive stream that controls exactly how many items it is ready to process at once.*

![A Publisher feeding a Subscriber that requests demand receives items through onNext and reacts to each one](../images/spring-boot-microservices-a-to-z-subscriber/1788502310024-669196259.png)

---

## 1. What is a Subscriber?

A Subscriber is the Reactive Streams interface that consumes items emitted by a Publisher.

It controls the pace of emission by requesting a specific number of items through its Subscription rather than passively receiving everything at once.

This request based control is what implements backpressure in a reactive pipeline.

> 💡 **Definition**
> 
> A Subscriber is the consumer side of a reactive pipeline implementing four callback methods onSubscribe onNext onError and onComplete. It receives a Subscription through onSubscribe and uses it to request exactly as many items as it can handle. This puts the Subscriber in control of flow rather than the Publisher pushing data unconditionally.

---

## 2. Why Subscriber Matters

Without a Subscriber controlling demand a fast Publisher could flood a slow consumer faster than it can process items.

The Subscriber's ability to request a bounded number of items is what keeps memory usage predictable under any load.

### What Understanding Subscriber Behavior Enables

- Predictable memory usage even when processing very large or unbounded streams
- Correct implementation of custom backpressure aware consumers when needed
- Understanding why most application code never implements Subscriber directly
- Debugging subtle timing issues around exactly when items get processed

---

## 3. Analogy: The Restaurant Diner

A diner orders one course at a time. The kitchen paces each dish to the order so the diner is never overwhelmed with plates.

> 💡 **Analogy**
> 
> A diner does not have every course of a meal dumped on the table at once. They order one course at a time and the kitchen sends each dish only once requested. A Subscriber controls a reactive stream the same way. It requests items at a pace it can truly handle instead of being flooded all at once.

![A restaurant diner ordering one course at a time with the kitchen pacing dishes to the order so the diner is never overwhelmed](../images/spring-boot-microservices-a-to-z-subscriber/1788502311477-286315634.png)

---

## 4. Core Concepts

Four callback methods define the entire contract a Subscriber implements.

### 4.1 The Four Callback Methods

onSubscribe onNext onError and onComplete are called in a strict order defined by the Reactive Streams specification.

### 4.2 Requesting Demand

The Subscription object received in onSubscribe is what the Subscriber uses to request exactly how many items it wants next.

![The Subscriber interface's four methods onSubscribe onNext onError and onComplete all called in a strict defined order](../images/spring-boot-microservices-a-to-z-subscriber/1788502312402-143396351.png)

---

## 5. How It Works

A Subscriber drives its own pace by repeatedly requesting more demand as it finishes processing prior items.

1. subscribe is called on the Publisher connecting it to the Subscriber
2. The Subscriber receives onSubscribe with a Subscription object
3. The Subscriber calls request on that Subscription to signal how many items it wants
4. Items arrive through onNext and the Subscriber requests more as needed until a terminal signal arrives

![subscribe called on a publisher onSubscribe received with a subscription the subscriber calling request and items arriving through onNext in a loop until a terminal signal arrives](../images/spring-boot-microservices-a-to-z-subscriber/1788502313294-968225789.png)

---

## 6. Architecture & Components

Most application code interacts with a much higher level API rather than the raw Subscriber interface directly.

- The raw Subscriber interface with its four callback methods
- Reactor's subscribe convenience methods accepting simple lambdas instead
- BaseSubscriber as a helper class for cases needing explicit demand control
- StepVerifier acting as a specialized test Subscriber for assertions

| API Level | Typical Usage |
|---|---|
| Raw Subscriber interface | Rarely implemented directly outside library internals |
| Reactor subscribe lambdas | Common everyday consumption of a Mono or Flux |
| BaseSubscriber | Explicit fine grained control over requested demand |

---

## 7. Setup & Configuration

No special configuration is needed beyond Reactor already being available through the WebFlux starter.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webflux</artifactId>
</dependency>
```

Everyday code almost never implements Subscriber directly and instead uses Reactor's higher level subscribe methods.

---

## 8. Basic Implementation

Reactor's simple subscribe overload handles the full Subscriber contract behind a plain lambda.

**java**

```java
Flux.range(1, 5)
    .subscribe(
        item -> System.out.println("Received: " + item),
        error -> System.err.println("Error: " + error),
        () -> System.out.println("Done"));
```

This single call implements onNext onError and onComplete implicitly with unbounded demand by default.

---

## 9. Advanced Concepts

Explicit demand control matters most when processing very large streams with limited memory.

### 9.1 Unbounded Versus Bounded Demand

Requesting Long.MAX_VALUE effectively disables backpressure while requesting a small fixed number applies real flow control.

### 9.2 Custom Subscribers With BaseSubscriber

Extending BaseSubscriber and overriding hookOnSubscribe lets code request a controlled batch size explicitly for memory sensitive processing.

![Requesting Long MAX VALUE effectively disabling backpressure with risk of being overwhelmed compared against requesting a small fixed number applying real flow control at a safe pace](../images/spring-boot-microservices-a-to-z-subscriber/1788502314211-471114835.png)

---

## 10. Practical / Real-World Usage

A large CSV export job shows a custom Subscriber keeping memory usage flat regardless of export size.

- A CSV export job processes potentially millions of rows
- A custom Subscriber requests rows in small fixed size batches
- Each batch is written to the file before requesting the next one
- Memory usage stays constant regardless of how large the export grows

![A large CSV export job using a custom subscriber that requests small batches and writes each to file keeping memory usage constant regardless of export size](../images/spring-boot-microservices-a-to-z-subscriber/1788502315127-615992436.png)

---

## 11. Error Handling & Troubleshooting

Subscriber related problems usually trace back to unbounded demand or a missing error handler.

| Problem | Likely Cause | Fix |
|---|---|---|
| Memory grows unbounded while processing a large stream | Default unbounded demand requests every item at once | Use a custom Subscriber or bounded operators to limit in flight items |
| Errors crash silently with no visible cause | No error consumer was provided to the subscribe call | Always provide an explicit error handler in the subscribe call |
| Processing appears to stop partway through a stream | A custom Subscriber never requests more demand after processing a batch | Call request again after finishing each processed batch |
| A test never receives expected items | The test Subscriber's demand was never requested | Use StepVerifier which manages demand correctly for tests automatically |

> **Note**
> 
> Reactor's simple subscribe overloads request unbounded demand by default. Explicit demand control only becomes necessary for truly memory sensitive processing of very large streams.

---

## 12. Testing Performance & Security

### Testing

StepVerifier acts as a specialized test Subscriber letting assertions check exact emitted items and terminal signals.

### Performance

A bounded demand Subscriber trades some throughput for predictable memory usage which matters most for very large or unbounded streams.

### Security

Always attach explicit error handling in a Subscriber since an unhandled error in a reactive pipeline can otherwise fail silently.

---

## 13. Best Practices

- Always provide an explicit error handler when subscribing to a Publisher
- Use bounded demand for very large or unbounded streams instead of relying on default unbounded requests
- Prefer Reactor's higher level subscribe methods over implementing the raw interface directly
- Use BaseSubscriber only when genuine explicit demand control is needed
- Test reactive pipelines with StepVerifier rather than manual subscribe calls

### Key Takeaway

1. A Subscriber consumes items from a Publisher while controlling demand through its Subscription
2. The four callback methods onSubscribe onNext onError and onComplete follow a strict order
3. Bounded demand implements real backpressure while unbounded demand effectively disables it
4. Most application code uses Reactor's higher level subscribe API rather than the raw Subscriber interface

