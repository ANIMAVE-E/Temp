# Bulkhead

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-bulkhead

*Bulkhead limits how many concurrent calls one dependency can consume so one slow dependency can never exhaust resources meant for others sharing the same service.*

![Circuit breaker covered stopping calls to a struggling dependency while bulkhead limits how many concurrent calls one dependency can consume since one slow dependency can never exhaust resources meant for others](../images/spring-boot-microservices-a-to-z-bulkhead/1788243490215-641943555.png)

---

## 1. What is a Bulkhead?

A max concurrent calls limit bounds one dependency's resource use.

Calls beyond that limit are rejected or queued rather than consuming more.

Separate bulkheads can isolate different dependencies from each other.

> 💡 **Definition**
> 
> A bulkhead is a bounded resource pool that limits how many concurrent calls to one dependency can run at once so calls beyond that limit are rejected or queued instead of consuming unlimited shared resources.

---

## 2. Why Bulkhead Matters

Letting every dependency share one common thread pool freely lets one slow dependency starve threads away from every other call.

Giving each dependency its own bounded resource pool instead contains resource exhaustion to only the struggling dependency.

### What Bulkhead Isolation Provides

- Containment of resource exhaustion to a single struggling dependency
- Continued normal operation for unrelated calls sharing the same service
- A bounded limit instead of an unlimited shared resource pool
- Clearer capacity planning per dependency rather than one shared unknown

---

## 3. Analogy: A Ship's Watertight Compartments

Picture a ship's hull divided into separate watertight compartments where water flooding one compartment cannot spread into the others and the rest of the ship stays dry and operational.

> 💡 **Analogy**
> 
> A ship's hull divided into separate watertight compartments has water flooding one compartment unable to spread into the others. The rest of the ship stays dry and operational despite the damage in one section. A bulkhead isolates a struggling dependency that same contained way.

![A ship's hull divided into separate watertight compartments where water flooding one compartment cannot spread into the others and the rest of the ship stays dry and operational](../images/spring-boot-microservices-a-to-z-bulkhead/1788243491133-575972447.png)

---

## 4. Core Concepts

A few core ideas define exactly how a bulkhead behaves.

### 4.1 A Concurrency Limit

A max concurrent calls limit bounds one dependency's resource use.

### 4.2 Rejection Or Queuing

Calls beyond that limit are rejected or queued rather than consuming more.

### 4.3 Isolation Between Dependencies

Separate bulkheads can isolate different dependencies from each other.

![Core bulkhead ideas including a max concurrent calls limit bounds one dependency's resource use calls beyond that limit are rejected or queued rather than consuming more and separate bulkheads can isolate different dependencies from each other](../images/spring-boot-microservices-a-to-z-bulkhead/1788243491892-794549106.png)

---

## 5. How It Works

Every call checks against the bulkhead's current slot usage before proceeding.

1. A call enters a method protected by a bulkhead limit
2. The bulkhead checks how many calls are currently in progress
3. A call within the limit proceeds and occupies one slot
4. A call over the limit is rejected or queued instead

![Call entering a method protected by a bulkhead limit the bulkhead checking how many calls are currently in progress a call within the limit proceeding and occupying one slot and a call over the limit being rejected or queued instead](../images/spring-boot-microservices-a-to-z-bulkhead/1788243493656-333459503.png)

---

## 6. Architecture & Components

Resilience4j offers two bulkhead implementations covering different isolation needs.

- A semaphore bulkhead limiting concurrent permits for lightweight isolation
- A thread pool bulkhead running calls on a dedicated bounded pool
- A queue capacity setting bounding how many calls wait rather than fail immediately
- Per dependency bulkhead configuration for independent isolation

| Resource Sharing | Tradeoff |
|---|---|
| Letting every dependency share one common thread pool freely | Lets one slow dependency starve threads away from every other call |
| Giving each dependency its own bounded resource pool instead | Contains resource exhaustion to only the struggling dependency |

---

## 7. Setup & Configuration

A named bulkhead configuration sets the concurrent call limit for one dependency.

**yaml**

```yaml
resilience4j:
  bulkhead:
    instances:
      reportingIntegration:
        max-concurrent-calls: 10
        max-wait-duration: 0
```

This exact configuration limits the reporting integration to ten concurrent calls and rejects anything beyond that limit immediately.

---

## 8. Basic Implementation

The Bulkhead annotation applies the named configuration to a protected method.

**java**

```java
@Bulkhead(name = "reportingIntegration", fallbackMethod = "reportingFallback")
public Report generateReport(String reportId) {
    return reportingClient.generate(reportId);
}

public Report reportingFallback(String reportId, Throwable t) {
    return Report.deferred(reportId);
}
```

This exact method limits reporting calls to a bounded pool so a slow reporting integration cannot exhaust resources needed elsewhere.

---

## 9. Advanced Concepts

Choosing a shared resource pool versus per dependency isolation dramatically affects how far one failure can spread.

### 9.1 A Shared Resource Pool

Letting every dependency share one common thread pool freely lets one slow dependency starve threads away from every other call.

### 9.2 Per Dependency Isolation

Giving each dependency its own bounded resource pool instead contains resource exhaustion to only the struggling dependency.

![Letting every dependency share one common thread pool freely letting one slow dependency starve threads away from every other call compared to giving each dependency its own bounded resource pool instead containing resource exhaustion to only the struggling dependency](../images/spring-boot-microservices-a-to-z-bulkhead/1788243495146-106354299.png)

---

## 10. Practical / Real-World Usage

A slow reporting integration shows exactly how bulkhead isolation protects unrelated features.

- A reporting integration starts responding extremely slowly
- Its calls are bounded by a dedicated bulkhead of ten concurrent slots
- Checkout and search keep running normally on their own separate pools
- Only reporting related requests experience any slowdown

![Reporting integration starting to respond extremely slowly with its calls bounded by a dedicated bulkhead of ten concurrent slots so checkout and search keep running normally on their own separate pools](../images/spring-boot-microservices-a-to-z-bulkhead/1788243496507-448638467.png)

---

## 11. Error Handling & Troubleshooting

Most bulkhead issues trace back to a limit that does not match real concurrency needs.

| Problem | Likely Cause | Fix |
|---|---|---|
| Calls get rejected even under normal traffic | The concurrent call limit is set too low for real usage | Raise the limit based on observed normal concurrency |
| One dependency still affects others despite a bulkhead | Multiple dependencies were mistakenly grouped under one bulkhead | Give each dependency its own separate bulkhead configuration |
| Thread pool bulkhead calls add unexpected latency | Queue capacity causes calls to wait longer than expected | Tune queue capacity and pool size to match real traffic patterns |
| Rejected calls surface as confusing errors to users | No fallback method was defined for the bulkhead rejection case | Add a fallback method returning a clear degraded response |

> **Note**
> 
> A bulkhead only isolates failure effectively when its limit is sized against real concurrency patterns rather than an arbitrary guess.

---

## 12. Testing Performance & Security

### Testing

Simulate a saturated dependency and verify unrelated calls to other dependencies stay unaffected.

### Performance

A well sized bulkhead protects overall throughput by preventing one dependency from starving resources needed elsewhere.

### Security

Bulkheads also limit the blast radius of a dependency being deliberately overwhelmed by abusive traffic.

---

## 13. Best Practices

- Give each independent dependency its own bulkhead configuration
- Size concurrent call limits against real observed usage patterns
- Pair bulkhead with a meaningful fallback for rejected calls
- Choose thread pool bulkheads when true isolation from shared threads matters
- Monitor bulkhead rejection rates as a signal of undersized limits

### Key Takeaway

1. A bulkhead bounds concurrent calls to one dependency independently
2. It contains resource exhaustion to only the struggling dependency
3. Separate bulkheads per dependency prevent one failure from spreading
4. It complements circuit breaker and retry as a distinct resilience mechanism

