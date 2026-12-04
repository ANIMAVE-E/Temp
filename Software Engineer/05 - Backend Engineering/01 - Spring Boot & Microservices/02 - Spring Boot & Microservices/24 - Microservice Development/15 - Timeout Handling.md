# Timeout Handling

*Spring Boot & Microservices › Microservice Development*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-24-microservice-development/spring-boot-microservices-a-to-z-timeout-handling

*Timeout handling goes deeper into tuning timeouts correctly beyond what failure handling mentioned briefly since connect and read timeouts serve different purposes.*

![Failure handling mentioned timeouts briefly with timeout handling going deeper into tuning them correctly since connect and read timeouts serve different purposes](../images/spring-boot-microservices-a-to-z-timeout-handling/1788171563416-718761137.png)

---

## 1. What is Timeout Handling?

A connect timeout bounds how long establishing a TCP link can take.

A read timeout bounds how long waiting for a response body can take.

Timeout budgets must shrink across a nested call chain.

> 💡 **Definition**
> 
> Timeout handling is the discipline of tuning connect and read timeouts per dependency and shrinking the overall budget as calls nest deeper across a chain.

---

## 2. Why Timeout Handling Matters

An untuned or missing timeout can leave a caller waiting indefinitely on an unresponsive dependency.

Correctly shrinking timeout budgets across nested calls keeps an entire request chain bounded by the original caller's deadline.

### What Correct Timeout Handling Provides

- Bounded wait times for every dependency call
- Protection against a single slow dependency blowing the overall response budget
- Distinct control over connection establishment versus response waiting
- A predictable ceiling on total request latency across a call chain

---

## 3. Analogy: A Parking Meter

Picture a parking meter that expires after a fixed amount of time where the space is released automatically once time runs out and no car is ever allowed to occupy the spot indefinitely.

> 💡 **Analogy**
> 
> A parking meter that expires after a fixed amount of time has the space released automatically once time runs out. No car is ever allowed to occupy the spot indefinitely regardless of how long the driver wanted to stay. A timeout bounds a call's wait the exact same firm way.

![A parking meter that expires after a fixed amount of time with the space released automatically once time runs out and no car ever allowed to occupy the spot indefinitely](../images/spring-boot-microservices-a-to-z-timeout-handling/1788171564037-163574252.png)

---

## 4. Core Concepts

A few core ideas define exactly how timeout handling should be tuned.

### 4.1 Connect Timeout

A connect timeout bounds how long establishing a TCP link can take.

### 4.2 Read Timeout

A read timeout bounds how long waiting for a response body can take.

### 4.3 Shrinking Budgets

Timeout budgets must shrink across a nested call chain.

![Core timeout handling ideas including connect timeout bounds how long establishing a tcp link can take read timeout bounds how long waiting for a response body can take and timeout budgets must shrink across a nested call chain](../images/spring-boot-microservices-a-to-z-timeout-handling/1788171564606-384577149.png)

---

## 5. How It Works

A configured timeout budget aborts a call the moment it is exceeded.

1. A caller issues a request with a configured timeout budget
2. The clock starts the moment the request is sent
3. A response arriving within budget completes normally
4. Exceeding the budget aborts the call and raises a timeout error

![Caller issuing a request with a configured timeout budget with the clock starting the moment the request is sent a response arriving within budget completing normally and exceeding the budget aborting the call and raising a timeout error](../images/spring-boot-microservices-a-to-z-timeout-handling/1788171565205-423288483.png)

---

## 6. Architecture & Components

Timeout handling configuration plugs directly into every client from earlier in this module.

- Connect timeout as the TCP handshake bound
- Read timeout as the response waiting bound
- Per client configuration from Spring Cloud OpenFeign for individual overrides
- A shrinking budget strategy across nested call chains

| Budget Strategy | Tradeoff |
|---|---|
| A flat timeout applied identically at every hop | Can let a nested chain exceed the outer caller's own budget |
| A decreasing timeout budget per hop instead | Keeps the entire chain bounded by the original caller's deadline |

---

## 7. Setup & Configuration

Connect and read timeouts are configured independently per client.

**yaml**

```yaml
spring: cloud: openfeign: client: config: inventory-service: connect-timeout: 1000 read-timeout: 2000
```

This exact configuration gives the inventory-service client one second to establish a connection and two seconds to wait for a response.

---

## 8. Basic Implementation

An outer API's own budget informs exactly how each inner call's timeout should be tuned.

**java**

```java
@GetMapping("/checkout")
public CheckoutResponse checkout(@RequestBody CheckoutRequest request) { inventoryClient.checkAvailability(request.getProductId()); paymentClient.charge(request.getPaymentDetails()); return checkoutService.complete(request);
}
```

This exact endpoint's overall response promise depends directly on how tightly each inner client's timeout is tuned.

---

## 9. Advanced Concepts

Choosing a flat timeout versus a shrinking budget strategy shapes exactly how reliably an outer promise can be kept.

### 9.1 Flat Timeout

A flat timeout applied identically at every hop can let a nested chain exceed the outer caller's own budget.

### 9.2 Decreasing Timeout Budget

A decreasing timeout budget per hop instead keeps the entire chain bounded by the original caller's deadline.

![Flat timeout applied identically at every hop being able to let a nested chain exceed the outer callers own budget compared to decreasing timeout budget per hop instead keeping the entire chain bounded by the original callers deadline](../images/spring-boot-microservices-a-to-z-timeout-handling/1788171565826-137680552.png)

---

## 10. Practical / Real-World Usage

The checkout API promising a three second response shows exactly why budget shrinking matters.

- The checkout API promises a three second response
- Inventory and payment calls each get a fraction of that budget
- The outer promise is never broken by a slow inner dependency
- Customers experience predictable response times even under partial slowness

![Checkout api promising a three second response with inventory and payment calls each getting a fraction of that budget so the outer promise is never broken by a slow inner dependency](../images/spring-boot-microservices-a-to-z-timeout-handling/1788171566389-506960727.png)

---

## 11. Error Handling & Troubleshooting

Most timeout handling related issues trace back to a poorly tuned or unbudgeted timeout value.

| Problem | Likely Cause | Fix |
|---|---|---|
| An outer API's response promise is broken by a slow dependency | Inner timeouts were not shrunk relative to the outer budget | Tune inner timeouts to fit within the outer caller's own budget |
| A caller hangs far longer than expected | No connect timeout was ever configured leaving the default too generous | Configure an explicit connect timeout appropriate for the dependency |
| A fast dependency still occasionally times out | The read timeout was tuned too aggressively relative to actual latency | Loosen the read timeout based on observed actual latency |
| Timeout values are inconsistent across similar clients | No shared convention guided timeout tuning | Establish a documented convention for timeout budgeting across the team |

> **Note**
> 
> A missing or overly generous timeout is functionally equivalent to having no timeout protection at all.

---

## 12. Testing Performance & Security

### Testing

Verify a call aborts and raises a timeout error once its configured budget is exceeded.

### Performance

Well tuned timeouts directly bound worst case response latency for every dependent API.

### Security

Timeouts also protect against certain denial of service scenarios where a slow dependency could otherwise exhaust resources.

---

## 13. Best Practices

- Always configure explicit connect and read timeouts per client
- Shrink inner timeouts relative to an outer API's own response budget
- Base timeout values on observed actual latency rather than arbitrary guesses
- Document timeout budgeting conventions for the whole team
- Monitor timeout occurrences as a signal of downstream health

### Key Takeaway

1. Timeout handling distinguishes connect and read timeouts for different purposes
2. Timeout budgets must shrink across nested call chains
3. Well tuned timeouts keep an outer API's response promise reliable
4. A missing timeout is effectively no protection at all

