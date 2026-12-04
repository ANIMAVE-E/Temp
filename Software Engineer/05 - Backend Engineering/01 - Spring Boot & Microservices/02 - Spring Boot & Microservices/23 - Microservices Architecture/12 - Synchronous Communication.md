# Synchronous Communication

*Spring Boot & Microservices › Microservices Architecture*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-23-microservices-architecture/spring-boot-microservices-a-to-z-synchronous-communication

*Synchronous communication is the immediate response style service communication named where the caller blocks until the callee responds back.*

![Service communication named two broad styles with synchronous communication as the immediate response style where caller blocks until the callee responds back](../images/spring-boot-microservices-a-to-z-synchronous-communication/1788162947952-634152706.png)

---

## 1. What is Synchronous Communication?

Synchronous communication has the caller's thread block until a response arrives.

Failure of the callee directly affects the caller since it is waiting on that response.

Timeouts are required to avoid waiting forever on a callee that never responds.

> 💡 **Definition**
> 
> Synchronous communication is a request response pattern where the caller's thread blocks until the callee's response arrives requiring a configured timeout to bound that wait.

---

## 2. Why Synchronous Communication Matters

Many operations need an immediate answer before continuing such as checking stock before confirming an order.

Understanding its tight coupling tradeoff helps a team use it deliberately rather than by default.

### What Synchronous Communication Provides

- An immediate answer before continuing execution
- Simple straightforward request response code
- Strong consistency guarantees for the exact moment of the call
- A natural fit for operations requiring an immediate decision

---

## 3. Analogy: A Phone Call

Picture a phone call where you wait on the line for an answer where you cannot hang up until the other person replies and the conversation stays open the whole time.

> 💡 **Analogy**
> 
> A phone call where you wait on the line for an answer means you cannot hang up until the other person replies. The conversation stays open the whole time until that answer arrives. Synchronous communication works exactly that same blocking way.

![A phone call where you wait on the line for an answer with you unable to hang up until the other person replies and the conversation staying open the whole time](../images/spring-boot-microservices-a-to-z-synchronous-communication/1788162948710-652295828.png)

---

## 4. Core Concepts

A few core ideas define exactly how synchronous communication behaves.

### 4.1 Caller Thread Blocks

The caller's thread blocks until a response arrives.

### 4.2 Failure Propagates To Caller

Failure of the callee directly affects the caller since it is waiting on the response.

### 4.3 Timeouts Are Required

Timeouts are required to avoid waiting forever on an unresponsive callee.

![Core synchronous communication ideas including caller thread blocks until a response arrives failure of the callee directly affects the caller and timeouts are required to avoid waiting forever](../images/spring-boot-microservices-a-to-z-synchronous-communication/1788162949329-138255257.png)

---

## 5. How It Works

A synchronous call keeps the caller's execution paused until a result arrives.

1. The caller service sends a request to another service
2. The caller's thread waits for a response synchronously
3. The callee processes the request and sends back a result
4. The caller resumes execution only once the result arrives

![Caller service sending a request to another service with caller thread waiting for a response synchronously callee processing the request and sending back a result and caller resuming execution only once the result arrives](../images/spring-boot-microservices-a-to-z-synchronous-communication/1788162949950-271752685.png)

---

## 6. Architecture & Components

Synchronous communication relies on standard request response protocols.

- REST or gRPC as common protocol choices
- A configured timeout bounding maximum wait time
- Client library such as RestClient handling the actual call
- Resilience patterns such as retry and circuit breaker layered on top

| Call Style | Tradeoff |
|---|---|
| Blocking synchronous calls | Tie up a thread while waiting giving simpler code but limiting concurrent throughput |
| Non blocking synchronous calls instead | Free the thread while waiting for the response |

---

## 7. Setup & Configuration

A synchronous client is configured with an explicit timeout to avoid waiting forever.

**java**

```java
@Bean
public RestClient inventoryClient() { return RestClient.builder().baseUrl("http://inventory-service:8082").requestFactory(ClientHttpRequestFactoryBuilder.detect().build()).build();
}
```

This exact bean creates a synchronous HTTP client targeting inventory-service.

---

## 8. Basic Implementation

A synchronous call blocks the calling method until a response comes back.

**java**

```java
public boolean checkStock(String productId) { InventoryResponse response = inventoryClient.get().uri("/inventory/{id}", productId).retrieve().body(InventoryResponse.class); return response.isAvailable();
}
```

This exact method blocks until inventory-service responds with the stock status.

---

## 9. Advanced Concepts

Choosing blocking versus non blocking synchronous calls directly affects thread utilization under load.

### 9.1 Blocking Calls

Blocking synchronous calls tie up a thread while waiting giving simpler code but limiting concurrent throughput.

### 9.2 Non Blocking Calls

Non blocking synchronous calls instead free the thread while waiting for the response.

![Blocking synchronous calls tying up a thread while waiting giving simpler code but limiting concurrent throughput compared to non blocking synchronous calls instead freeing the thread while waiting for the response](../images/spring-boot-microservices-a-to-z-synchronous-communication/1788162950746-42817047.png)

---

## 10. Practical / Real-World Usage

The order service needing an immediate stock answer shows exactly why synchronous communication fits well here.

- The order service needs an immediate stock answer
- A synchronous call is made to inventory service before confirming
- The order is only placed if stock is confirmed available
- No order is ever placed without a definitive stock check

![Order service needing an immediate stock answer with synchronous call made to inventory service before confirming so order is only placed if stock is confirmed available](../images/spring-boot-microservices-a-to-z-synchronous-communication/1788162951581-262605911.png)

---

## 11. Error Handling & Troubleshooting

Most synchronous communication related issues trace back to a missing timeout or cascading failure.

| Problem | Likely Cause | Fix |
|---|---|---|
| A caller hangs indefinitely waiting for a response | No timeout configured on the synchronous client | Configure an explicit timeout on every synchronous call |
| One service's outage cascades to many others | Tight synchronous coupling with no resilience patterns | Add circuit breakers and fallback logic to limit cascading failures |
| Thread pool exhaustion under load | Blocking synchronous calls tying up too many threads | Consider non blocking calls or scale thread pool capacity |
| Intermittent failures from transient network issues | No retry logic configured around the synchronous call | Add a bounded retry policy for transient failures |

> **Note**
> 
> Synchronous communication without a timeout can leave a caller blocked indefinitely on an unresponsive callee.

---

## 12. Testing Performance & Security

### Testing

Verify a synchronous call times out correctly when the callee is unresponsive.

### Performance

Synchronous communication's blocking nature can compound latency across chained calls under high load.

### Security

Synchronous calls require proper authentication propagation covered later in this module.

---

## 13. Best Practices

- Always configure an explicit timeout on every synchronous call
- Pair synchronous communication with resilience patterns like circuit breakers
- Reserve synchronous communication for immediate need cases
- Monitor synchronous call latency as a signal of downstream health
- Consider non blocking clients for high throughput scenarios

### Key Takeaway

1. Synchronous communication blocks the caller until a response arrives
2. Failure of the callee directly propagates to the caller
3. Timeouts are essential to bound how long a caller will wait
4. It suits use cases requiring an immediate answer

