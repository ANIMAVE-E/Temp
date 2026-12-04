# Failure Handling

*Spring Boot & Microservices › Load Balancing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-28-load-balancing/spring-boot-microservices-a-to-z-failure-handling-m28

*Failure handling in load balancing covers what happens when a chosen instance fails since a balanced selection alone does not guarantee that call succeeds without retry and circuit breaking working alongside it.*

![Gateway balancing covered how external traffic gets spread out while failure handling in load balancing covers what happens when a chosen instance fails since a balanced selection alone does not guarantee that call succeeds](../images/spring-boot-microservices-a-to-z-failure-handling-m28/1788239794294-727100042.png)

---

## 1. What is Failure Handling in Load Balancing?

A chosen instance can still fail after being selected.

Retrying against a different instance can recover the call.

Circuit breaking protects against repeatedly picking a failing instance.

> 💡 **Definition**
> 
> Failure handling in load balancing is the combination of retry and circuit breaking layered on top of instance selection so a failed call against one chosen instance can still recover through a different instance rather than simply failing outright.

---

## 2. Why Failure Handling Matters

Assuming balancing alone makes traffic resilient to failures leaves callers exposed the moment the chosen instance happens to fail.

Layering retry and circuit breaking on top of balancing instead gives callers a real chance to recover from any one failed attempt.

### What Layered Failure Handling Provides

- Real recovery from a single instance's transient failure
- Protection against repeatedly hammering a broken instance
- Higher overall success rates than balancing selection alone provides
- A natural pairing with the discovery and health filtering already in place

---

## 3. Analogy: A Dispatcher Whose Driver Calls In Sick

Picture a dispatcher whose assigned driver suddenly calls in sick where the dispatcher does not just cancel the ride on the spot and another available driver is assigned right away.

> 💡 **Analogy**
> 
> A dispatcher whose assigned driver suddenly calls in sick does not just cancel the ride on the spot. Another available driver is assigned right away so the passenger still gets where they are going. Failure handling in load balancing recovers a failed call that exact same responsive way.

![A dispatcher whose assigned driver suddenly calls in sick where the dispatcher does not just cancel the ride on the spot and another available driver is assigned right away](../images/spring-boot-microservices-a-to-z-failure-handling-m28/1788239794869-86209444.png)

---

## 4. Core Concepts

A few core ideas define exactly how failure handling layers onto balancing.

### 4.1 A Chosen Instance Can Still Fail

A chosen instance can still fail after being selected.

### 4.2 Retry To A Different Instance

Retrying against a different instance can recover the call.

### 4.3 Circuit Breaking

Circuit breaking protects against repeatedly picking a failing instance.

![Core load balancing failure handling ideas including a chosen instance can still fail after being selected retrying against a different instance can recover the call and circuit breaking protects against repeatedly picking a failing instance](../images/spring-boot-microservices-a-to-z-failure-handling-m28/1788239795439-433241458.png)

---

## 5. How It Works

A failed attempt against one instance triggers a retry and repeated failures eventually trip a circuit breaker.

1. The balancer selects one instance and the call is attempted
2. That call fails due to a timeout or connection error
3. A retry policy triggers a second attempt against a different instance
4. Repeated failures across attempts eventually open a circuit breaker

![Balancer selecting one instance and the call being attempted that call failing due to a timeout or connection error a retry policy triggering a second attempt against a different instance and repeated failures across attempts eventually opening a circuit breaker](../images/spring-boot-microservices-a-to-z-failure-handling-m28/1788239796018-378790747.png)

---

## 6. Architecture & Components

Failure handling combines the balancer with retry logic and circuit breaking as three cooperating layers.

- The balancer selecting a candidate instance per attempt
- A retry policy governing how many additional attempts are made
- A circuit breaker tracking failure rate per target service
- Health-aware selection reducing how often a failing instance gets picked

| Resilience Assumption | Tradeoff |
|---|---|
| Assuming balancing alone makes traffic resilient to failures | Leaves callers exposed the moment the chosen instance happens to fail |
| Layering retry and circuit breaking on top of balancing instead | Gives callers a real chance to recover from any one failed attempt |

---

## 7. Setup & Configuration

Retry configuration for load balanced calls can be applied directly at the client level.

**yaml**

```yaml
spring: cloud: loadbalancer: retry: enabled: true max-retries-on-next-service-instance: 2
```

This exact configuration lets a failed call automatically retry against up to two different instances before giving up.

---

## 8. Basic Implementation

A circuit breaker wraps the load balanced call to protect against a persistently failing target service.

**java**

```java
@CircuitBreaker(name = "orderService", fallbackMethod = "orderFallback")
public Order fetchOrder(String id) { return restClientBuilder.build().get().uri("http://order-service/orders/" + id).retrieve().body(Order.class);
} public Order orderFallback(String id, Throwable t) { return Order.unavailable(id);
}
```

This exact code stops sending traffic to order-service once its failure rate crosses the configured threshold and falls back gracefully instead.

---

## 9. Advanced Concepts

Choosing balancing alone versus layered failure handling dramatically affects real world success rates during partial outages.

### 9.1 Balancing Alone

Assuming balancing alone makes traffic resilient to failures leaves callers exposed the moment the chosen instance happens to fail.

### 9.2 Layered Retry And Circuit Breaking

Layering retry and circuit breaking on top of balancing instead gives callers a real chance to recover from any one failed attempt.

![Assuming balancing alone makes traffic resilient to failures leaving callers exposed the moment the chosen instance happens to fail compared to layering retry and circuit breaking on top of balancing instead giving callers a real chance to recover from any one failed attempt](../images/spring-boot-microservices-a-to-z-failure-handling-m28/1788239796601-97844731.png)

---

## 10. Practical / Real-World Usage

A balancer picking a just crashed instance shows exactly how retry recovers a call that would otherwise fail.

- A balancer picks an order service instance that just crashed
- The retry policy immediately tries a different healthy instance
- The caller receives a successful response despite the crash
- The caller never even noticed the first instance had failed

![Balancer picking an order service instance that just crashed with the retry policy immediately trying a different healthy instance so the caller receives a successful response despite the crash](../images/spring-boot-microservices-a-to-z-failure-handling-m28/1788239797168-457859522.png)

---

## 11. Error Handling & Troubleshooting

Most failure handling gaps trace back to retry never being configured or circuit breaking never being wired in.

| Problem | Likely Cause | Fix |
|---|---|---|
| A single instance failure causes a visible caller error | Retry was never enabled for that load balanced client | Enable load balancer retry configuration for the affected client |
| Retries keep hammering the same struggling instance | Retry was not configured to target a different instance | Set the retry policy to attempt a different instance on each retry |
| A persistently failing service keeps receiving full traffic | No circuit breaker was wrapped around calls to that service | Add a circuit breaker with an appropriate failure threshold |
| Retries and circuit breaking together add too much latency | Retry attempts and timeouts were not tuned together | Coordinate retry count and timeout budget to bound total latency |

> **Note**
> 
> Failure handling only closes the gap balancing leaves open when retry and circuit breaking are configured together rather than assuming selection alone is enough.

---

## 12. Testing Performance & Security

### Testing

Simulate a chosen instance failing mid call and verify retry recovers the request against a different instance.

### Performance

Retry attempts add latency on the failure path so total retry time should stay bounded within an acceptable budget.

### Security

Retry should stay scoped to idempotent operations to avoid duplicate side effects during recovery attempts.

---

## 13. Best Practices

- Enable retry against a different instance for load balanced calls
- Wrap calls to any service in a circuit breaker with a sensible threshold
- Coordinate retry attempts and timeouts to bound total latency
- Scope retry to idempotent operations to avoid duplicate side effects
- Test failure scenarios directly rather than assuming resilience by default

### Key Takeaway

1. Failure handling layers retry and circuit breaking on top of instance selection
2. A chosen instance can still fail so recovery logic matters just as much as selection
3. Retry targeting a different instance is what recovers a failed call
4. This closes out Module 28 by making load balancing resilient in practice

