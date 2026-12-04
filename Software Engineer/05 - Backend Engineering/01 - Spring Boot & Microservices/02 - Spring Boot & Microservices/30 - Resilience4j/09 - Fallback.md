# Fallback

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-fallback

*Fallback is what every other Resilience4j module reaches for when it gives up and it supplies an alternative result instead of letting an exception propagate straight to the caller.*

![Time limiter covered bounding how long an async call can run while fallback is what every other resilience4j module reaches for when it gives up since it supplies an alternative result instead of letting an exception propagate](../images/spring-boot-microservices-a-to-z-fallback/1788249902932-54407726.png)

---

## 1. What is Fallback?

A fallback method matches the signature of the protected method.

It receives the triggering exception as an extra parameter.

It can return a cached value a default or another computed result.

> 💡 **Definition**
> 
> Fallback is a method matching the signature of a protected call plus an exception parameter that Resilience4j invokes to supply an alternative result whenever the protected call fails or is rejected.

---

## 2. Why Fallback Matters

Letting a resilience mechanism fail with no fallback defined still propagates a raw exception up to the caller anyway.

Defining a thoughtful fallback for every protected call instead turns every failure into a usable response instead of an error.

### What A Thoughtful Fallback Provides

- A usable response instead of a raw exception reaching the caller
- The final piece that makes retry circuit breaker and other modules complete
- An opportunity to serve cached or default data during an outage
- A better user experience through degraded rather than broken functionality

---

## 3. Analogy: A Backup Generator

Picture a store keeping a backup generator for when the power goes out where customers inside never notice the grid failed at all and the lights and registers keep running on backup power.

> 💡 **Analogy**
> 
> A store keeping a backup generator for when the power goes out has customers inside never notice the grid failed at all. The lights and registers keep running on backup power without any visible disruption. A fallback keeps a service running that same seamless way.

![A store keeping a backup generator for when the power goes out where customers inside never notice the grid failed at all and the lights and registers keep running on backup power](../images/spring-boot-microservices-a-to-z-fallback/1788249903510-48248202.png)

---

## 4. Core Concepts

A few core ideas define exactly how a fallback method behaves.

### 4.1 Matching Signature

A fallback method matches the signature of the protected method.

### 4.2 The Exception Parameter

It receives the triggering exception as an extra parameter.

### 4.3 Flexible Return Value

It can return a cached value a default or another computed result.

![Core fallback ideas including a fallback method matches the signature of the protected method it receives the triggering exception as an extra parameter and it can return a cached value a default or another computed result](../images/spring-boot-microservices-a-to-z-fallback/1788249904076-554006165.png)

---

## 5. How It Works

Resilience4j automatically routes to a matching fallback whenever a protected call fails or is rejected.

1. A protected method fails for any reason covered by its resilience annotations
2. Resilience4j looks for a matching fallback method by name
3. The fallback method runs with the original arguments and the exception
4. Its return value becomes the result the caller receives

![Protected method failing for any reason covered by its resilience annotations resilience4j looking for a matching fallback method by name the fallback method running with the original arguments and the exception and its return value becoming the result the caller receives](../images/spring-boot-microservices-a-to-z-fallback/1788249904680-77296206.png)

---

## 6. Architecture & Components

A fallback method works consistently across every Resilience4j module covered so far in this course.

- A fallback method matching the protected method's return type
- An additional Throwable parameter capturing the triggering exception
- Automatic wiring through the fallbackMethod attribute on any resilience annotation
- Support for chaining fallbacks to handle different exception types differently

| Fallback Presence | Tradeoff |
|---|---|
| Letting a resilience mechanism fail with no fallback defined | Still propagates a raw exception up to the caller anyway |
| Defining a thoughtful fallback for every protected call instead | Turns every failure into a usable response instead of an error |

---

## 7. Setup & Configuration

The fallbackMethod attribute on any resilience annotation wires in a fallback by method name.

**java**

```java
@CircuitBreaker(name = "pricingService", fallbackMethod = "pricingFallback")
public Price getPrice(String sku) {
    return pricingClient.lookup(sku);
}
```

This exact annotation routes any circuit breaker triggered failure to a method named pricingFallback matching the same signature.

---

## 8. Basic Implementation

The fallback method returns cached data instead of letting the failure reach the caller.

**java**

```java
public Price pricingFallback(String sku, Throwable t) {
    return priceCache.getLastKnownPrice(sku)
        .orElse(Price.defaultFor(sku));
}
```

This exact fallback serves the last known cached price or a sensible default whenever the live pricing call fails.

---

## 9. Advanced Concepts

Choosing no fallback versus a thoughtful fallback dramatically affects what a caller experiences during a failure.

### 9.1 No Fallback Defined

Letting a resilience mechanism fail with no fallback defined still propagates a raw exception up to the caller anyway.

### 9.2 A Thoughtful Fallback

Defining a thoughtful fallback for every protected call instead turns every failure into a usable response instead of an error.

![Letting a resilience mechanism fail with no fallback defined still propagating a raw exception up to the caller anyway compared to defining a thoughtful fallback for every protected call instead turning every failure into a usable response instead of an error](../images/spring-boot-microservices-a-to-z-fallback/1788249905263-818920411.png)

---

## 10. Practical / Real-World Usage

A circuit breaker opening on pricing shows exactly how a fallback keeps customers shopping through an outage.

- A circuit breaker opens after the pricing service starts failing
- Its fallback returns the last known good price from a local cache
- Customers keep seeing reasonable prices instead of an error page
- The outage stays invisible to anyone browsing the store

![Circuit breaker opening after the pricing service starts failing with its fallback returning the last known good price from a local cache so customers keep seeing reasonable prices instead of an error page](../images/spring-boot-microservices-a-to-z-fallback/1788249905861-53589441.png)

---

## 11. Error Handling & Troubleshooting

Most fallback issues trace back to a signature mismatch or a fallback that provides little real value.

| Problem | Likely Cause | Fix |
|---|---|---|
| A fallback method is never invoked during a failure | Its method signature does not exactly match the protected method plus exception | Align the fallback signature precisely with the protected method |
| A fallback returns an unhelpful empty result | The fallback logic was never designed with real usefulness in mind | Design the fallback around what still provides value to the caller |
| Different exception types need different fallback behavior | Only one fallback method exists covering every exception type | Chain multiple fallback methods scoped to specific exception types |
| A fallback masks a serious underlying issue | Failures are silently absorbed without any visibility for operators | Log or emit metrics from the fallback path for operational visibility |

> **Note**
> 
> A fallback only delivers real value when it returns something the caller finds useful rather than simply avoiding a raw error.

---

## 12. Testing Performance & Security

### Testing

Verify each fallback triggers correctly and returns a sensible result for the specific failure it is meant to handle.

### Performance

Fallback logic runs only on the failure path so it adds no overhead to successful calls.

### Security

Fallback responses should avoid leaking internal error details even while providing a degraded but useful result.

---

## 13. Best Practices

- Define a fallback for every protected call rather than leaving gaps
- Design fallbacks around genuine usefulness not just avoiding an error
- Log or track fallback invocations for operational visibility
- Chain fallbacks when different exception types need different handling
- Never let a fallback silently mask a serious underlying issue

### Key Takeaway

1. Fallback supplies an alternative result whenever a protected call fails
2. It is what turns every other resilience module into a complete solution
3. A well designed fallback provides real value not just error avoidance
4. It completes the toolkit of timeout retry circuit breaker bulkhead and rate limiter

