# Publisher

*Spring Boot & Microservices › Spring WebFlux*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-37-spring-webflux/spring-boot-microservices-a-to-z-publisher

*A Publisher is the source of a reactive stream responsible for emitting items to a subscriber according to the demand that subscriber requests.*

![A data origin producing a Publisher whose subscribe method emits items over time until it completes or errors](../images/spring-boot-microservices-a-to-z-publisher/1788502192626-404010874.png)

---

## 1. What is a Publisher?

A Publisher is the Reactive Streams interface responsible for producing a potentially unbounded sequence of items to a Subscriber.

It does nothing on its own until a Subscriber calls its subscribe method.

From that point on the Publisher only emits as many items as the Subscriber has requested through its Subscription.

> 💡 **Definition**
> 
> A Publisher is a source of data in a reactive pipeline that emits items to a Subscriber upon subscription. It respects the demand signaled through a Subscription rather than pushing items unconditionally. Reactor's Mono and Flux are both concrete implementations of the Publisher interface.

---

## 2. Why Publisher Matters

Every reactive pipeline in Spring WebFlux begins with some Publisher whether it comes from a database call an HTTP client or a manually constructed sequence.

Understanding how a Publisher behaves on subscription is the foundation for reasoning correctly about any reactive code.

### What Understanding Publisher Behavior Enables

- Correctly predicting the exact moment a reactive pipeline starts doing work
- Understanding why subscribing twice to the same Publisher can run the underlying work twice
- Debugging surprising behavior around shared versus independent emissions
- Writing custom Publisher wrapping logic correctly when a library does not provide one already

---

## 3. Analogy: The Streaming Service

On demand content starts fresh for each viewer. A live broadcast is shared by every viewer watching the same moment together.

> 💡 **Analogy**
> 
> A streaming service plays an on demand movie from the beginning for every new viewer independently. A live broadcast instead shows every viewer the exact same moment regardless of when they tuned in. Cold and hot Publishers behave the same way. A cold Publisher starts fresh per subscriber while a hot Publisher shares one ongoing emission across everyone.

![A streaming service where cold on demand content starts fresh per viewer and a live broadcast is shared by all viewers watching the same moment](../images/spring-boot-microservices-a-to-z-publisher/1788502193750-34703349.png)

---

## 4. Core Concepts

Publishers fall into two broad categories based on how they behave across multiple subscribers.

### 4.1 Cold Publishers

A cold Publisher starts a fresh independent run of its underlying work for every new subscriber such as a fresh database query per subscription.

### 4.2 Hot Publishers

A hot Publisher emits continuously regardless of subscribers and any subscriber joining late simply misses whatever was already emitted.

![A cold publisher starting a fresh independent run per subscriber compared against a hot publisher sharing one ongoing emission across all subscribers](../images/spring-boot-microservices-a-to-z-publisher/1788502194905-713142258.png)

---

## 5. How It Works

A Publisher follows a strict signal sequence defined by the Reactive Streams specification.

1. A Subscriber calls subscribe on the Publisher
2. The Publisher calls onSubscribe passing a Subscription back to the Subscriber
3. The Subscriber requests a number of items through that Subscription
4. The Publisher calls onNext up to that many times followed by exactly one onComplete or onError

![A subscriber calling subscribe receiving onSubscribe with a subscription requesting demand and the publisher calling onNext followed by a single terminal signal](../images/spring-boot-microservices-a-to-z-publisher/1788502195868-875821038.png)

---

## 6. Architecture & Components

Reactor provides two primary concrete Publisher types covering the common cardinality cases.

- Mono representing a Publisher of zero or one item
- Flux representing a Publisher of zero to many items
- Both implementing the plain Reactive Streams Publisher interface underneath
- Operators on both types returning new Publishers rather than mutating the original

| Publisher Type | Cardinality |
|---|---|
| Mono | Zero or one item |
| Flux | Zero to many items |

---

## 7. Setup & Configuration

No special configuration is required to create a Publisher beyond having Reactor on the classpath through WebFlux.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webflux</artifactId>
</dependency>
```

Reactor's factory methods construct a Publisher directly without any additional setup.

---

## 8. Basic Implementation

A simple cold Publisher constructed from a range produces a fresh sequence per subscriber.

**java**

```java
Flux<Integer> coldPublisher = Flux.range(1, 3);

coldPublisher.subscribe(v -> System.out.println("Subscriber A: " + v));
coldPublisher.subscribe(v -> System.out.println("Subscriber B: " + v));
```

Both subscribers here see the full sequence one through three independently since this Publisher is cold.

---

## 9. Advanced Concepts

Turning a cold Publisher into a hot one requires explicit sharing operators.

### 9.1 Sharing A Publisher

Reactor's share and cache operators convert a cold Publisher into one whose emissions are shared or replayed across multiple subscribers.

### 9.2 Custom Publisher Implementations

Building a custom Publisher correctly by hand requires carefully following the specification's demand and signal ordering rules which is why most code relies on Reactor's tested factory methods instead.

![Two subscribers subscribing to a cold publisher each triggering their own independent run producing fully independent results](../images/spring-boot-microservices-a-to-z-publisher/1788502196833-930887189.png)

---

## 10. Practical / Real-World Usage

A live stock price feed shows a hot Publisher's late subscriber behavior in a realistic scenario.

- A live stock price feed emits continuously as a hot Publisher
- Dashboard A subscribes partway through the trading day
- Dashboard B subscribes later that same day
- Both dashboards miss every price emitted before they joined since neither triggered a fresh run

![A live stock price feed as a hot publisher with two dashboards subscribing at different times both missing prices emitted before they joined](../images/spring-boot-microservices-a-to-z-publisher/1788502197605-739094579.png)

---

## 11. Error Handling & Troubleshooting

Publisher related bugs usually come from a misunderstanding of cold versus hot behavior.

| Problem | Likely Cause | Fix |
|---|---|---|
| An expensive operation runs twice unexpectedly | The same cold Publisher was subscribed to twice | Cache the result or share the Publisher if it should only run once |
| A subscriber misses early emitted items | The subscriber joined a hot Publisher after emission had already started | Use a replay or caching operator if late subscribers need earlier items |
| Nothing happens when a Publisher is built | No subscriber ever called subscribe on it | Ensure something subscribes such as returning it from a controller |
| Multiple subscribers see different results from the same call | The underlying source is non deterministic per subscription | Cache or share the Publisher if consistent results are required across subscribers |

> **Note**
> 
> A Publisher built but never subscribed to does absolutely nothing. Reactive pipelines are lazy by design until a Subscriber requests items.

---

## 12. Testing Performance & Security

### Testing

Use StepVerifier to subscribe to a Publisher in a test and assert its exact emitted sequence and terminal signal.

### Performance

A cold Publisher wrapping an expensive operation should be cached or shared when multiple subscribers need the same result to avoid redundant work.

### Security

A hot Publisher broadcasting sensitive data to every subscriber should apply access control before subscription is allowed.

---

## 13. Best Practices

- Understand whether a given Publisher is cold or hot before subscribing to it more than once
- Use share or cache deliberately rather than accidentally relying on default cold behavior
- Prefer Reactor's tested factory methods over hand rolling a custom Publisher
- Always ensure something subscribes to a built Publisher or its work never runs
- Document whether a returned Publisher is safe to subscribe to multiple times

### Key Takeaway

1. A Publisher emits items to a Subscriber only after subscription and only up to requested demand
2. Cold Publishers run fresh per subscriber while hot Publishers share one ongoing emission
3. Mono and Flux are Reactor's concrete Publisher implementations for different cardinalities
4. Misunderstanding cold versus hot behavior is a common source of subtle reactive bugs

