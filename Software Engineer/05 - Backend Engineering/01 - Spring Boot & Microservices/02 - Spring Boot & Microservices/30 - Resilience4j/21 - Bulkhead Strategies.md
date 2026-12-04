# Bulkhead Strategies

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-bulkhead-strategies

*Bulkhead Strategies covers the two different ways Resilience4j isolates concurrency and choosing between them depends on how much isolation a call needs against the overhead each approach costs.*

![Combining timeout and retry covered pairing bounded attempts together while bulkhead strategies covers the two different ways resilience4j isolates concurrency since choosing between them depends on how much isolation a call needs](../images/spring-boot-microservices-a-to-z-bulkhead-strategies/1788280325683-54893671.png)

---

## 1. What are Bulkhead Strategies?

A semaphore bulkhead limits permits on the calling thread itself.

A thread pool bulkhead runs calls on a separate dedicated thread pool.

Thread pool isolation costs more overhead but isolates more completely.

> 💡 **Definition**
> 
> Bulkhead strategies are the two isolation approaches Resilience4j offers a semaphore bulkhead limiting permits on the calling thread and a thread pool bulkhead running calls on a separate dedicated pool for more complete isolation.

---

## 2. Why Bulkhead Strategy Choice Matters

Using a semaphore bulkhead for a call that can hang indefinitely still lets that hanging call occupy a caller thread until it finishes.

Using a thread pool bulkhead for that same risky call instead keeps caller threads free since the work runs on its own isolated pool.

### What Choosing The Right Strategy Provides

- Low overhead protection for lightweight predictable calls
- True thread isolation for calls with real hang risk
- A deliberate match between isolation level and actual risk
- Protection for caller threads from calls that could hang forever

---

## 3. Analogy: A Shared Queue Versus Separate Counters

Picture a ticket queue versus separate dedicated counters where a shared queue limits how many people wait at once for one counter and separate counters instead give each line its own physically isolated space.

> 💡 **Analogy**
> 
> A ticket queue versus separate dedicated counters has a shared queue limit how many people wait at once for one counter. Separate counters instead give each line its own physically isolated space entirely apart from the others. Bulkhead strategies isolate calls that same layered way.

![A ticket queue versus separate dedicated counters where a shared queue limits how many people wait at once for one counter and separate counters instead give each line its own physically isolated space](../images/spring-boot-microservices-a-to-z-bulkhead-strategies/1788280326308-668110475.png)

---

## 4. Core Concepts

A few core ideas define exactly how the two bulkhead strategies differ.

### 4.1 Semaphore Bulkhead

A semaphore bulkhead limits permits on the calling thread itself.

### 4.2 Thread Pool Bulkhead

A thread pool bulkhead runs calls on a separate dedicated thread pool.

### 4.3 The Overhead Tradeoff

Thread pool isolation costs more overhead but isolates more completely.

![Core bulkhead strategy ideas including a semaphore bulkhead limits permits on the calling thread itself a thread pool bulkhead runs calls on a separate dedicated thread pool and thread pool isolation costs more overhead but isolates more completely](../images/spring-boot-microservices-a-to-z-bulkhead-strategies/1788280326896-457037069.png)

---

## 5. How It Works

Each strategy handles the protected call on a fundamentally different thread.

1. A call protected by a semaphore bulkhead acquires a permit on the calling thread
2. A call protected by a thread pool bulkhead is submitted to its own executor
3. The semaphore version blocks or rejects on the same thread that called it
4. The thread pool version runs completely separate from the calling thread

![Call protected by a semaphore bulkhead acquiring a permit on the calling thread a call protected by a thread pool bulkhead being submitted to its own executor the semaphore version blocking or rejecting on the same thread that called it and the thread pool version running completely separate from the calling thread](../images/spring-boot-microservices-a-to-z-bulkhead-strategies/1788280327508-316157527.png)

---

## 6. Architecture & Components

Resilience4j exposes both bulkhead types as separate configurable modules with distinct annotations.

- The Bulkhead annotation for semaphore based isolation
- The ThreadPoolBulkhead annotation for dedicated pool isolation
- Separate configuration blocks for each strategy's specific settings
- Independent metrics exposed per bulkhead instance and type

| Isolation Level | Tradeoff |
|---|---|
| Using a semaphore bulkhead for a call that can hang indefinitely | Still lets that hanging call occupy a caller thread until it finishes |
| Using a thread pool bulkhead for that same risky call instead | Keeps caller threads free since the work runs on its own isolated pool |

---

## 7. Setup & Configuration

A semaphore bulkhead configuration is lightweight and limits concurrent permits directly.

**yaml**

```yaml
resilience4j:
  bulkhead:
    instances:
      internalLookup:
        max-concurrent-calls: 20
```

This exact configuration limits internalLookup to twenty concurrent calls using semaphore based isolation on the calling thread.

---

## 8. Basic Implementation

A thread pool bulkhead configuration adds its own dedicated executor sizing.

**yaml**

```yaml
resilience4j:
  thread-pool-bulkhead:
    instances:
      thirdPartyIntegration:
        max-thread-pool-size: 10
        core-thread-pool-size: 5
        queue-capacity: 20
```

This exact configuration runs thirdPartyIntegration calls on a dedicated pool sized independently from the rest of the application.

---

## 9. Advanced Concepts

Choosing semaphore isolation versus thread pool isolation dramatically affects how a hanging call impacts the caller.

### 9.1 Semaphore Isolation For A Risky Call

Using a semaphore bulkhead for a call that can hang indefinitely still lets that hanging call occupy a caller thread until it finishes.

### 9.2 Thread Pool Isolation Instead

Using a thread pool bulkhead for that same risky call instead keeps caller threads free since the work runs on its own isolated pool.

![Using a semaphore bulkhead for a call that can hang indefinitely still letting that hanging call occupy a caller thread until it finishes compared to using a thread pool bulkhead for that same risky call instead keeping caller threads free since the work runs on its own isolated pool](../images/spring-boot-microservices-a-to-z-bulkhead-strategies/1788280328108-823504325.png)

---

## 10. Practical / Real-World Usage

Matching each call to the right bulkhead type shows exactly how strategy choice fits real risk profiles.

- A lightweight internal lookup uses a semaphore bulkhead for low overhead
- A risky third party integration uses a thread pool bulkhead instead
- Each call gets isolation matched to its actual risk profile
- Neither call pays for more isolation overhead than it needs

![Lightweight internal lookup using a semaphore bulkhead for low overhead with a risky third party integration using a thread pool bulkhead instead so each call gets isolation matched to its actual risk profile](../images/spring-boot-microservices-a-to-z-bulkhead-strategies/1788280328674-407227864.png)

---

## 11. Error Handling & Troubleshooting

Most bulkhead strategy issues trace back to using the wrong isolation type for a call's real risk profile.

| Problem | Likely Cause | Fix |
|---|---|---|
| Caller threads still get tied up during a hanging call | A semaphore bulkhead was used where thread pool isolation was needed | Switch to a thread pool bulkhead for calls with real hang risk |
| A lightweight call carries unnecessary overhead | A thread pool bulkhead was used where a semaphore would suffice | Switch to a semaphore bulkhead for low risk lightweight calls |
| Thread pool bulkhead queue fills up under load | Queue capacity or pool size does not match real traffic volume | Tune queue capacity and pool size against observed traffic |
| Metrics for the two bulkhead types are confused | Semaphore and thread pool bulkhead metrics were not distinguished | Review metrics separately per bulkhead type and instance name |

> **Note**
> 
> Bulkhead strategies only protect a service correctly when the isolation type is matched to how much risk a specific call carries.

---

## 12. Testing Performance & Security

### Testing

Verify a hanging call under thread pool isolation never blocks the calling thread while a semaphore protected call does.

### Performance

Semaphore bulkheads add minimal overhead while thread pool bulkheads add real but bounded overhead for stronger isolation.

### Security

Thread pool isolation limits how far a malicious or misbehaving dependency can affect the rest of a service's thread capacity.

---

## 13. Best Practices

- Use semaphore bulkheads for lightweight low risk internal calls
- Use thread pool bulkheads for calls with real hanging or blocking risk
- Size thread pools and queues against real observed traffic
- Monitor metrics separately for each bulkhead type
- Match isolation strength deliberately to each call's actual risk profile

### Key Takeaway

1. Semaphore and thread pool bulkheads offer different levels of isolation
2. Semaphore bulkheads are lightweight but still share the calling thread
3. Thread pool bulkheads fully isolate risky calls at the cost of more overhead
4. Choosing between them deliberately matches protection to actual call risk

