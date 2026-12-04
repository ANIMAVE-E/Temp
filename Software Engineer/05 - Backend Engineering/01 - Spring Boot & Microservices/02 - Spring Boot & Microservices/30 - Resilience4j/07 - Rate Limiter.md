# Rate Limiter

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-rate-limiter

*Rate Limiter as a Resilience4j module bounds calls over time instead of at once so it protects a method from being called faster than it can handle regardless of how many callers are involved.*

![Bulkhead covered limiting concurrent calls to a dependency while rate limiter as a resilience4j module bounds calls over time instead of at once since it protects a method from being called faster than it can handle](../images/spring-boot-microservices-a-to-z-rate-limiter/1788243604627-691382228.png)

---

## 1. What is the Rate Limiter Module?

A limit for period caps how many calls are allowed in a window.

Calls beyond that cap wait or get rejected until the next window.

The limit applies regardless of how many callers are involved.

> 💡 **Definition**
> 
> The Resilience4j Rate Limiter module caps how many calls a protected method can accept within a defined time window so calls beyond that cap wait or get rejected until the next window opens.

---

## 2. Why the Rate Limiter Module Matters

Leaving an expensive operation callable at unlimited frequency lets a workload spike overwhelm a downstream system in seconds.

Capping call frequency with a rate limiter instead keeps load on the downstream system predictable regardless of demand.

### What The Rate Limiter Module Provides

- Predictable call frequency regardless of caller demand
- Compliance with third party api rate restrictions
- Protection for expensive operations from sudden spikes
- A configurable window rather than an unbounded call rate

---

## 3. Analogy: A Turnstile

Picture a turnstile allowing only one person through every few seconds where a crowd cannot all rush through at once no matter how many arrive and the pace stays steady and predictable regardless of demand.

> 💡 **Analogy**
> 
> A turnstile allowing only one person through every few seconds has a crowd unable to all rush through at once no matter how many arrive. The pace stays steady and predictable regardless of demand at the entrance. A rate limiter paces calls to a method that same steady way.

![A turnstile allowing only one person through every few seconds where a crowd cannot all rush through at once no matter how many arrive and the pace stays steady and predictable regardless of demand](../images/spring-boot-microservices-a-to-z-rate-limiter/1788243605257-841932953.png)

---

## 4. Core Concepts

A few core ideas define exactly how the Rate Limiter module behaves.

### 4.1 Limit For Period

A limit for period caps how many calls are allowed in a window.

### 4.2 Waiting Or Rejection

Calls beyond that cap wait or get rejected until the next window.

### 4.3 A Shared Limit

The limit applies regardless of how many callers are involved.

![Core rate limiter module ideas including a limit for period caps how many calls are allowed in a window calls beyond that cap wait or get rejected until the next window and the limit applies regardless of how many callers are involved](../images/spring-boot-microservices-a-to-z-rate-limiter/1788243605845-416549927.png)

---

## 5. How It Works

Every call checks the remaining permits for the current window before proceeding.

1. A call enters a method protected by a rate limiter
2. The limiter checks how many permits remain in the current window
3. A call with available permits proceeds immediately
4. A call with no permits left waits or is rejected until the next window

![Call entering a method protected by a rate limiter the limiter checking how many permits remain in the current window a call with available permits proceeding immediately and a call with no permits left waiting or being rejected until the next window](../images/spring-boot-microservices-a-to-z-rate-limiter/1788243606441-625939740.png)

---

## 6. Architecture & Components

Resilience4j implements the Rate Limiter as a permit counter reset on a fixed refresh period.

- A limit for period setting the number of allowed calls per window
- A limit refresh period defining how often the counter resets
- A timeout duration for how long a call waits for a permit
- A fallback method invoked when a permit cannot be obtained

| Call Frequency Control | Tradeoff |
|---|---|
| Leaving an expensive operation callable at unlimited frequency | Lets a workload spike overwhelm a downstream system in seconds |
| Capping call frequency with a rate limiter instead | Keeps load on the downstream system predictable regardless of demand |

---

## 7. Setup & Configuration

A named rate limiter configuration sets the permit count and refresh period.

**yaml**

```yaml
resilience4j:
  ratelimiter:
    instances:
      geocodingApi:
        limit-for-period: 5
        limit-refresh-period: 1s
        timeout-duration: 0
```

This exact configuration allows five calls per second to the geocoding api and rejects excess calls immediately.

---

## 8. Basic Implementation

The RateLimiter annotation applies the named configuration to a protected method.

**java**

```java
@RateLimiter(name = "geocodingApi", fallbackMethod = "geocodingFallback")
public Coordinates geocode(String address) {
    return geocodingClient.lookup(address);
}

public Coordinates geocodingFallback(String address, Throwable t) {
    return Coordinates.unresolved(address);
}
```

This exact method never exceeds the third party api's allowed call frequency and falls back gracefully when the limit is reached.

---

## 9. Advanced Concepts

Choosing unlimited call frequency versus a capped rate dramatically affects how predictable load stays on a downstream dependency.

### 9.1 Unlimited Call Frequency

Leaving an expensive operation callable at unlimited frequency lets a workload spike overwhelm a downstream system in seconds.

### 9.2 A Capped Rate

Capping call frequency with a rate limiter instead keeps load on the downstream system predictable regardless of demand.

![Leaving an expensive operation callable at unlimited frequency letting a workload spike overwhelm a downstream system in seconds compared to capping call frequency with a rate limiter instead keeping load on the downstream system predictable regardless of demand](../images/spring-boot-microservices-a-to-z-rate-limiter/1788243607043-210739374.png)

---

## 10. Practical / Real-World Usage

A third party geocoding api with a strict limit shows exactly why a matching rate limiter keeps a platform compliant.

- A third party geocoding api allows only five calls per second
- The service wraps that call with a matching rate limiter configuration
- The platform never exceeds the provider's allowed call frequency
- No account suspension or throttling penalty was ever triggered

![Third party geocoding api allowing only five calls per second with the service wrapping that call with a matching rate limiter configuration so the platform never exceeds the provider's allowed call frequency](../images/spring-boot-microservices-a-to-z-rate-limiter/1788243607607-414541721.png)

---

## 11. Error Handling & Troubleshooting

Most rate limiter issues trace back to a limit that does not match the real call frequency needed or allowed.

| Problem | Likely Cause | Fix |
|---|---|---|
| Calls get rejected during normal expected traffic | The configured limit is lower than legitimate call volume | Raise the limit to match real legitimate traffic needs |
| A third party api still throttles the platform | The configured limit exceeds what the provider allows | Lower the limit to match the provider's documented rate restrictions |
| Callers experience unexpected delays | The timeout duration causes calls to wait rather than fail fast | Adjust timeout duration based on how calls should behave when limited |
| Rate limiting behaves inconsistently across instances | Each instance enforces its own separate local limit | Consider a distributed rate limiter if a shared global limit is required |

> **Note**
> 
> The Rate Limiter module only stays useful when its configured limit matches real traffic needs and any external provider restrictions.

---

## 12. Testing Performance & Security

### Testing

Verify calls beyond the configured limit are rejected or delayed exactly as expected within each time window.

### Performance

Permit checking is a lightweight operation adding negligible overhead compared to the call it protects.

### Security

Rate limiting an expensive or externally billed operation protects against both accidental overuse and deliberate abuse.

---

## 13. Best Practices

- Match rate limiter configuration to real traffic needs and provider limits
- Choose fail fast timeout behavior for latency sensitive call paths
- Consider a distributed rate limiter when a shared global limit matters
- Pair the rate limiter with a meaningful fallback for rejected calls
- Monitor rejection rates as a signal the limit may need adjustment

### Key Takeaway

1. The Rate Limiter module caps how many calls a method accepts per window
2. It protects both the calling service and external providers from overload
3. Its limit should be tuned against real traffic and any provider restrictions
4. It complements bulkhead by controlling frequency rather than concurrency

