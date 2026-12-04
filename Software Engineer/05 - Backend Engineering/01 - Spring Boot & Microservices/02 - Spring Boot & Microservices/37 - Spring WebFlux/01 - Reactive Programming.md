# Reactive Programming

*Spring Boot & Microservices › Spring WebFlux*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-37-spring-webflux/spring-boot-microservices-a-to-z-reactive-programming

*Reactive programming builds applications around asynchronous streams of data so a thread never sits idle waiting for something slow to finish.*

![A data source emitting an asynchronous stream to a subscriber that reacts to each item and takes action without blocking a thread](../images/spring-boot-microservices-a-to-z-reactive-programming/1788501880665-484688888.png)

---

## 1. What is Reactive Programming?

Reactive programming is a programming paradigm built around asynchronous streams of data and the propagation of change through them.

Instead of a thread calling a method and waiting for its result a subscriber reacts to items as they arrive.

This model lets a small number of threads handle a very large number of concurrent operations.

> 💡 **Definition**
> 
> Reactive programming is a paradigm centered on asynchronous data streams where consumers react to items as they are published rather than blocking a thread to wait for a result. A publisher emits items over time and a subscriber processes each one as it arrives. This decouples the number of concurrent operations from the number of threads needed to handle them.

---

## 2. Why Reactive Programming Matters

A traditional blocking call ties up an entire thread for the full duration of a slow operation such as a network call.

Under high concurrency that model needs one thread per in flight request which becomes expensive at scale.

### What Reactive Programming Improves

- Far higher concurrency supported by a small fixed thread pool
- No threads sitting idle waiting on slow network or database calls
- Natural backpressure so a fast producer never overwhelms a slow consumer
- Composable pipelines built from small reusable transformation steps

---

## 3. Analogy: The Newsletter Subscription

A newsletter subscriber signs up once. Each new issue arrives in their mailbox without them ever checking the website repeatedly.

> 💡 **Analogy**
> 
> A newsletter reader does not refresh a website every hour hoping a new issue was published. They subscribe once and each new issue simply arrives when it is ready. Reactive programming works the same way. A subscriber reacts to each item as the publisher emits it instead of repeatedly polling and blocking while waiting.

![A newsletter subscriber signing up once and receiving each issue as published without checking the website repeatedly](../images/spring-boot-microservices-a-to-z-reactive-programming/1788501881710-522044169.png)

---

## 4. Core Concepts

The core difference between imperative and reactive code comes down to what a thread does while waiting.

### 4.1 Imperative Blocking Style

A traditional blocking call keeps its thread idle for the entire duration of a slow operation before returning a result.

### 4.2 Reactive Declarative Style

A reactive pipeline declares what should happen when data arrives and frees the thread to do other work in the meantime.

![An imperative blocking call leaving a thread idle waiting for a result compared against a reactive declarative pipeline freeing the thread for other work](../images/spring-boot-microservices-a-to-z-reactive-programming/1788501882475-401072695.png)

---

## 5. How It Works

A reactive pipeline follows the Reactive Streams protocol of subscription demand and emission.

1. A subscriber subscribes to a publisher
2. The subscriber requests a specific number of items it is ready to process
3. The publisher emits up to that many items calling onNext for each one
4. The publisher calls onComplete once finished letting the pipeline conclude without blocking

![A subscriber subscribing requesting a number of items the publisher emitting them through onNext and calling onComplete when finished](../images/spring-boot-microservices-a-to-z-reactive-programming/1788501883229-321137153.png)

---

## 6. Architecture & Components

A small set of core building blocks makes up any reactive pipeline.

- A Publisher producing a stream of items over time
- A Subscriber consuming those items and reacting to each one
- Operators transforming filtering or combining streams declaratively
- A Subscription connecting a publisher and subscriber and carrying demand signals

| Concept | Role |
|---|---|
| Publisher | Produces items over time |
| Subscriber | Consumes items and reacts to them |
| Subscription | Carries demand signals between the two |

---

## 7. Setup & Configuration

In a Spring Boot project reactive programming is enabled by bringing in Project Reactor through the WebFlux starter.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webflux</artifactId>
</dependency>
```

This single dependency brings in Reactor's Mono and Flux types along with the reactive web runtime.

---

## 8. Basic Implementation

A simple reactive pipeline transforms a stream of values declaratively without any blocking call.

**java**

```java
Flux<Integer> numbers = Flux.range(1, 5)
    .map(n -> n * 2)
    .filter(n -> n > 4);

numbers.subscribe(System.out::println);
```

Nothing runs until subscribe is called since a reactive pipeline is lazy by default until a subscriber requests items.

---

## 9. Advanced Concepts

Backpressure is what truly distinguishes reactive streams from a simple asynchronous callback style.

### 9.1 Backpressure As Flow Control

A subscriber controls how many items it requests at a time preventing a fast producer from flooding a slower consumer.

### 9.2 Composable Operators

Operators such as map filter and flatMap chain together into a readable pipeline that expresses complex asynchronous logic without nested callbacks.

![A slow downstream consumer requesting only a few items at a time letting a fast producer respect that request and never overwhelm the consumer](../images/spring-boot-microservices-a-to-z-reactive-programming/1788501883943-145388969.png)

---

## 10. Practical / Real-World Usage

A high traffic notification service shows reactive programming sustaining throughput a thread per request model could not match.

- The notification service processes a continuous stream of incoming events
- A reactive pipeline handles each event without blocking a dedicated thread
- A small fixed thread pool handles thousands of concurrent event streams
- The service sustains high throughput even under a sudden traffic spike

![A high traffic notification service using a reactive pipeline handled by a small thread pool achieving high throughput under load](../images/spring-boot-microservices-a-to-z-reactive-programming/1788501884744-547222254.png)

---

## 11. Error Handling & Troubleshooting

Reactive bugs often come from mixing blocking calls into a reactive pipeline or forgetting to subscribe.

| Problem | Likely Cause | Fix |
|---|---|---|
| A pipeline never appears to run | No subscriber ever subscribed to the publisher | Ensure something subscribes such as returning the Mono or Flux from a controller |
| A blocking call inside the pipeline stalls the thread pool | A traditional JDBC or blocking HTTP call runs inside a reactive operator | Replace the blocking call with its reactive equivalent or offload it to a bounded scheduler |
| Memory grows unexpectedly under load | No backpressure is applied and items accumulate faster than they are consumed | Apply backpressure aware operators instead of buffering unbounded |
| Errors silently disappear | No onError handler was attached to the subscription | Add explicit error handling through onErrorResume or similar operators |

> **Note**
> 
> A reactive pipeline is lazy. Building a Flux or Mono chain does nothing on its own until something subscribes to it.

---

## 12. Testing Performance & Security

### Testing

Use StepVerifier from reactor-test to assert the exact sequence of emitted items and completion signals.

### Performance

Reactive code shines under high concurrency with slow IO but adds little benefit for simple CPU bound synchronous work.

### Security

Reactive security context propagation needs explicit handling since the traditional thread local SecurityContext does not survive across reactive operator boundaries.

---

## 13. Best Practices

- Never call a blocking method from inside a reactive pipeline
- Keep operator chains readable by breaking very long pipelines into named steps
- Always attach explicit error handling rather than relying on default propagation alone
- Reach for reactive programming when IO bound concurrency is the real bottleneck
- Avoid reactive programming for simple low concurrency CPU bound logic where it adds complexity without benefit

### Key Takeaway

1. Reactive programming builds pipelines around asynchronous streams instead of blocking calls
2. A small thread pool can handle far more concurrent operations than a thread per request model
3. Backpressure lets a subscriber control how fast a publisher sends it data
4. Reactive programming pays off most under high concurrency with slow IO bound work

