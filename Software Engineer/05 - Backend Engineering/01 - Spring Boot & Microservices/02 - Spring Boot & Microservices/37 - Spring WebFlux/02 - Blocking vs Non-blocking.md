# Blocking vs Non-blocking

*Spring Boot & Microservices › Spring WebFlux*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-37-spring-webflux/spring-boot-microservices-a-to-z-blocking-vs-non-blocking

*The choice between blocking and non blocking IO decides whether a thread sits idle waiting for a slow operation or gets freed to handle other work in the meantime.*

![An incoming request either taking a blocking path that holds a thread until response or a non blocking path that releases the thread immediately handling far more concurrent requests](../images/spring-boot-microservices-a-to-z-blocking-vs-non-blocking/1788501998746-933246159.png)

---

## 1. What is Blocking vs Non-blocking?

A blocking call ties up the calling thread until the operation finishes and returns a result.

A non blocking call returns immediately and delivers its result later through a callback or a reactive signal instead.

The difference matters most for IO operations such as network or database calls that spend most of their time waiting rather than computing.

> 💡 **Definition**
> 
> Blocking IO means the calling thread pauses and cannot do any other work until the operation completes. Non blocking IO means the calling thread starts the operation and returns immediately letting it do other work while the operation finishes elsewhere. A result becomes available later through a callback or a reactive publisher rather than a direct synchronous return.

---

## 2. Why Blocking vs Non-blocking Matters

A blocking architecture needs roughly one thread per concurrent in flight request since each thread sits idle during IO.

That model runs out of threads and starts queueing requests once concurrency exceeds the thread pool size.

### What Non Blocking IO Improves

- Far higher achievable concurrency using a small fixed number of threads
- No thread sitting idle waiting on a slow network call or database query
- Better resource utilization under bursty or unpredictable traffic
- A natural fit for services that spend most of their time waiting on IO

---

## 3. Analogy: The Restaurant Waiter

A waiter who stands at one table waiting for food serves far fewer tables than one who serves many tables while the kitchen cooks.

> 💡 **Analogy**
> 
> A restaurant waiter does not stand frozen at one table staring at the kitchen until that table's food is ready. They take other orders and serve other tables while the kitchen works letting one waiter serve far more tables overall. Non blocking IO gives a thread the same freedom. It moves on to other work instead of waiting idle for a slow operation to finish.

![A restaurant waiter standing at one table waiting for food serving fewer tables compared to a waiter serving many tables while the kitchen cooks](../images/spring-boot-microservices-a-to-z-blocking-vs-non-blocking/1788502000051-753632645.png)

---

## 4. Core Concepts

The threading model each approach requires differs fundamentally under concurrent load.

### 4.1 Thread Per Request

A blocking architecture ties up one thread for the full duration of every in flight request regardless of how much of that time is spent waiting.

### 4.2 Event Loop Model

A non blocking architecture uses a small number of event loop threads that switch between many in flight operations without ever waiting idle.

![A blocking IO call tying up one thread per in flight request compared against a non blocking IO call where one event loop handles many requests](../images/spring-boot-microservices-a-to-z-blocking-vs-non-blocking/1788502000954-729068468.png)

---

## 5. How It Works

A non blocking call registers interest in a future result instead of waiting for it directly.

1. An IO operation starts and a callback is registered with the operating system or runtime
2. The calling thread returns to the pool immediately without waiting
3. The runtime detects when the underlying data becomes ready
4. The registered callback fires delivering the result without ever needing a dedicated waiting thread

![An IO operation registering a callback returning the thread immediately and firing that callback once data is ready delivering a result without a waiting thread](../images/spring-boot-microservices-a-to-z-blocking-vs-non-blocking/1788502001775-131900949.png)

---

## 6. Architecture & Components

Different Spring stacks embody each model with distinct threading approaches underneath.

- Spring MVC's Tomcat thread pool representing the blocking thread per request model
- Spring WebFlux's Netty event loop representing the non blocking model
- Blocking JDBC clients versus non blocking R2DBC clients for database access
- RestTemplate as a blocking HTTP client versus WebClient as a non blocking one

| Model | Typical Spring Component |
|---|---|
| Blocking | Spring MVC with Tomcat and JDBC |
| Non blocking | Spring WebFlux with Netty and R2DBC |

---

## 7. Setup & Configuration

Choosing a non blocking stack starts with the WebFlux starter instead of the standard web starter.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webflux</artifactId>
</dependency>
```

This dependency swaps the embedded server to Netty and brings in the non blocking WebClient by default.

---

## 8. Basic Implementation

A blocking call using RestTemplate ties up its thread until the response arrives.

**java**

```java
String result = restTemplate.getForObject("https://api.example.com/data", String.class);
```

The equivalent non blocking call using WebClient returns immediately with a Mono that resolves later.

**java**

```java
Mono<String> result = webClient.get()
    .uri("https://api.example.com/data")
    .retrieve()
    .bodyToMono(String.class);
```

---

## 9. Advanced Concepts

Mixing blocking and non blocking code carelessly is one of the most common reactive mistakes.

### 9.1 Blocking Calls Inside A Reactive Pipeline

Calling a blocking method from inside a reactive operator blocks an event loop thread defeating the entire purpose of the non blocking model.

### 9.2 Offloading Unavoidable Blocking Work

A truly unavoidable blocking legacy call can be offloaded to a bounded elastic scheduler keeping it off the small event loop thread pool.

![A reactive pipeline calling a blocking method blocking the event loop thread causing other requests to queue up and application throughput to degrade](../images/spring-boot-microservices-a-to-z-blocking-vs-non-blocking/1788502002958-76555554.png)

---

## 10. Practical / Real-World Usage

A payment gateway integration shows the real throughput difference between the two models under load.

- A service calls a slow external payment gateway on every checkout
- Using a blocking client ties up one thread per in flight payment call
- Under heavy load the blocking thread pool becomes exhausted
- Switching to a non blocking WebClient keeps throughput stable under the same load

![A call to a slow payment gateway using a blocking client exhausting the thread pool compared against a non blocking WebClient maintaining stable throughput](../images/spring-boot-microservices-a-to-z-blocking-vs-non-blocking/1788502004139-717593971.png)

---

## 11. Error Handling & Troubleshooting

Most blocking versus non blocking bugs come from accidentally mixing the two models together.

| Problem | Likely Cause | Fix |
|---|---|---|
| Throughput drops sharply under moderate load | A blocking call runs inside a WebFlux request handler | Replace the blocking call with its non blocking equivalent or offload it properly |
| Thread pool exhaustion under concurrent requests | A blocking client is used inside a limited thread environment | Switch to a non blocking client or size the thread pool for blocking work explicitly |
| Reactive tests hang indefinitely | A blocking call inside the reactive chain deadlocks the single test thread | Isolate and remove blocking calls from reactive test paths |
| Response times spike unpredictably | Mixed blocking and non blocking code paths create inconsistent latency | Audit the codebase for accidental blocking calls inside reactive components |

> **Note**
> 
> Non blocking IO does not make an individual request faster. It lets far more requests run concurrently using the same number of threads.

---

## 12. Testing Performance & Security

### Testing

Load test both models under realistic concurrency to see the actual throughput difference rather than relying on theory alone.

### Performance

Non blocking IO pays off most when concurrency is high and each operation spends significant time waiting on external systems.

### Security

Security context propagation differs between the two models and reactive security context handling needs its own explicit setup.

---

## 13. Best Practices

- Choose non blocking IO for services with high concurrency and significant wait time
- Never call a blocking method directly from inside a reactive pipeline
- Offload unavoidable blocking work to a dedicated bounded scheduler
- Stick with a blocking model for simple low concurrency services where added complexity is not worth it
- Load test under realistic concurrency before committing to either architecture

### Key Takeaway

1. Blocking IO ties up a thread for the full duration of an operation while non blocking IO frees it immediately
2. Non blocking IO supports far higher concurrency using a small fixed thread pool
3. Mixing blocking calls into a non blocking pipeline defeats its purpose and hurts throughput
4. Choosing between the two depends on real concurrency and IO wait characteristics not blanket preference

