# Fault Tolerance

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-fault-tolerance

*Fault tolerance is the goal every Resilience4j mechanism works toward so a service keeps functioning even when parts of its environment fail instead of collapsing the moment one dependency struggles.*

![Distributed failure covered how remote calls go wrong while fault tolerance is the goal every resilience4j mechanism works toward since a service keeps functioning even when parts of its environment fail](../images/spring-boot-microservices-a-to-z-fault-tolerance/1788242959005-45975011.png)

---

## 1. What is Fault Tolerance?

Failures are expected rather than treated as exceptional surprises.

Degraded service is preferred over a complete outage.

Recovery happens automatically without manual intervention.

> 💡 **Definition**
> 
> Fault tolerance is the ability of a service to keep functioning when a dependency fails by expecting failure preferring degraded service over a full outage and recovering automatically without manual intervention.

---

## 2. Why Fault Tolerance Matters

Aiming for zero failures across every dependency always working is unrealistic in a distributed system with many moving parts.

Aiming for graceful degradation when failures happen instead keeps most functionality available even during partial outages.

### What Fault Tolerance Provides

- Continued service during a partial dependency outage
- A realistic engineering goal instead of an unattainable zero failure target
- Automatic recovery without requiring manual operator intervention
- A better user experience through degraded rather than broken functionality

---

## 3. Analogy: A Ship With Sealed Compartments

Picture a ship with sealed compartments that stays afloat after one floods where damage to one compartment does not sink the whole vessel and the ship continues its voyage despite partial damage.

> 💡 **Analogy**
> 
> A ship with sealed compartments that stays afloat after one floods has damage to one compartment not sink the whole vessel. The ship continues its voyage despite partial damage to part of its structure. Fault tolerance keeps a service running that same resilient way.

![A ship with sealed compartments that stays afloat after one floods where damage to one compartment does not sink the whole vessel and the ship continues its voyage despite partial damage](../images/spring-boot-microservices-a-to-z-fault-tolerance/1788242959668-828512477.png)

---

## 4. Core Concepts

A few core ideas define exactly what fault tolerance means as an engineering goal.

### 4.1 Expecting Failure

Failures are expected rather than treated as exceptional surprises.

### 4.2 Preferring Degradation Over Outage

Degraded service is preferred over a complete outage.

### 4.3 Automatic Recovery

Recovery happens automatically without manual intervention.

![Core fault tolerance ideas including failures are expected rather than treated as exceptional surprises degraded service is preferred over a complete outage and recovery happens automatically without manual intervention](../images/spring-boot-microservices-a-to-z-fault-tolerance/1788242960285-243600950.png)

---

## 5. How It Works

A fault tolerant call detects trouble quickly and substitutes a fallback instead of failing outright.

1. A dependency that a service relies on becomes unavailable
2. A fault tolerant call detects the failure quickly rather than hanging
3. A fallback or degraded response is returned instead of an error
4. The service continues serving other requests without interruption

![Dependency that a service relies on becoming unavailable a fault tolerant call detecting the failure quickly rather than hanging a fallback or degraded response being returned instead of an error and the service continuing serving other requests without interruption](../images/spring-boot-microservices-a-to-z-fault-tolerance/1788242960918-982054957.png)

---

## 6. Architecture & Components

Fault tolerance is the umbrella goal every specific Resilience4j module contributes toward.

- Timeouts bounding how long a fault tolerant call waits
- Circuit breakers stopping repeated calls to a failing dependency
- Fallbacks providing a degraded response instead of an error
- Bulkheads isolating resource pools so one failure stays contained

| Reliability Goal | Tradeoff |
|---|---|
| Aiming for zero failures across every dependency always working | Is unrealistic in a distributed system with many moving parts |
| Aiming for graceful degradation when failures happen instead | Keeps most functionality available even during partial outages |

---

## 7. Setup & Configuration

A CircuitBreaker annotation is one of the simplest ways to add fault tolerance to an existing call.

**java**

```java
@CircuitBreaker(name = "recommendationService", fallbackMethod = "fallbackRecommendations")
public List<Product> fetchRecommendations(String userId) {
    return restClient.get()
        .uri("http://recommendation-service/users/" + userId)
        .retrieve()
        .body(new ParameterizedTypeReference<List<Product>>() {});
}
```

This exact annotation makes the call fault tolerant by falling back to an alternative method when the dependency struggles.

---

## 8. Basic Implementation

The fallback method returns a degraded but useful response instead of propagating an error.

**java**

```java
public List<Product> fallbackRecommendations(String userId, Throwable t) {
    return productCatalog.getBestSellers();
}
```

This exact fallback keeps the product page useful by showing best sellers when personalized recommendations are unavailable.

---

## 9. Advanced Concepts

Choosing a zero failure goal versus graceful degradation dramatically affects how realistic a platform's reliability target stays.

### 9.1 A Zero Failure Goal

Aiming for zero failures across every dependency always working is unrealistic in a distributed system with many moving parts.

### 9.2 Graceful Degradation

Aiming for graceful degradation when failures happen instead keeps most functionality available even during partial outages.

![Aiming for zero failures across every dependency always working being unrealistic in a distributed system with many moving parts compared to aiming for graceful degradation when failures happen instead keeping most functionality available even during partial outages](../images/spring-boot-microservices-a-to-z-fault-tolerance/1788242961708-357730105.png)

---

## 10. Practical / Real-World Usage

A product page falling back to best sellers shows exactly how fault tolerance keeps a feature useful during an outage.

- A product page normally shows personalized recommendations
- The recommendation service becomes unavailable for ten minutes
- The page falls back to generic best sellers instead of failing entirely
- Customers keep shopping without ever seeing a broken page

![Product page normally showing personalized recommendations with the recommendation service becoming unavailable for ten minutes so the page falls back to generic best sellers instead of failing entirely](../images/spring-boot-microservices-a-to-z-fault-tolerance/1788242962399-65182530.png)

---

## 11. Error Handling & Troubleshooting

Most fault tolerance gaps trace back to a call with no fallback or a fallback that provides little use.

| Problem | Likely Cause | Fix |
|---|---|---|
| A dependency failure still produces a visible error to users | No fallback was configured for that call | Add a fallback that returns a degraded but useful response |
| A fallback returns an empty or unhelpful result | The fallback logic was never designed with real usefulness in mind | Design fallbacks around what still provides value to the user |
| Fault tolerance mechanisms never trigger during a real outage | They were configured but never wired into the actual call path | Verify annotations or wrappers are applied to the real remote calls |
| Recovery after an outage requires a manual restart | No automatic mechanism resumes normal calls once the dependency heals | Use a circuit breaker that automatically tests recovery over time |

> **Note**
> 
> Fault tolerance only delivers real value when fallbacks provide a response users find useful rather than simply avoiding a raw error.

---

## 12. Testing Performance & Security

### Testing

Simulate a failing dependency and verify the service degrades gracefully rather than failing outright.

### Performance

Fault tolerant calls detect failure faster than an unprotected call would hang so overall responsiveness improves during an incident.

### Security

Fallback responses should avoid leaking internal error details even while providing a degraded but useful result.

---

## 13. Best Practices

- Design fallbacks around genuine usefulness not just avoiding an error
- Treat failure as an expected case rather than an exceptional surprise
- Prefer graceful degradation over an all or nothing outcome
- Test fault tolerance mechanisms against simulated real failures
- Build automatic recovery into every fault tolerant mechanism

### Key Takeaway

1. Fault tolerance is the overall goal Resilience4j mechanisms work toward together
2. Expecting failure and preferring degradation over outage are its core principles
3. Automatic recovery removes the need for manual intervention during an incident
4. The rest of this module covers the specific tools that deliver fault tolerance in practice

