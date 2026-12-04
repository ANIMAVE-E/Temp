# Circuit Breaker

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-circuit-breaker

*Circuit Breaker steps in when failures keep happening repeatedly and it stops sending calls to a dependency that is clearly struggling instead of letting every request keep hitting a broken target.*

![Retry covered resending an individual failed call while circuit breaker steps in when failures keep happening repeatedly since it stops sending calls to a dependency that is clearly struggling](../images/spring-boot-microservices-a-to-z-circuit-breaker/1788243374016-272735251.png)

---

## 1. What is a Circuit Breaker?

The breaker tracks the recent failure rate of calls through it.

Crossing a threshold opens the breaker and blocks further calls.

The breaker later tests recovery before fully closing again.

> 💡 **Definition**
> 
> A circuit breaker tracks the recent failure rate of calls through it and opens to block further calls once that rate crosses a threshold testing recovery later before fully closing again.

---

## 2. Why Circuit Breaker Matters

Letting every call keep hitting a failing dependency at full volume wastes resources on calls that are almost certain to fail anyway.

Opening the circuit to stop sending calls instead gives the struggling dependency room to recover without added load.

### What A Circuit Breaker Provides

- Fast failure instead of wasted resources on doomed calls
- Room for a struggling dependency to recover without added pressure
- Automatic testing of recovery without manual intervention
- Protection for the calling service's own resources during an outage

---

## 3. Analogy: An Electrical Breaker

Picture an electrical breaker that trips before wires overheat where it cuts power the moment current crosses a dangerous threshold and the household resets it only after the underlying issue is fixed.

> 💡 **Analogy**
> 
> An electrical breaker that trips before wires overheat cuts power the moment current crosses a dangerous threshold. The household resets it only after the underlying issue is fixed rather than immediately. A circuit breaker in software protects a dependency that same protective way.

![An electrical breaker that trips before wires overheat where it cuts power the moment current crosses a dangerous threshold and the household resets it only after the underlying issue is fixed](../images/spring-boot-microservices-a-to-z-circuit-breaker/1788243374657-541923058.png)

---

## 4. Core Concepts

A few core ideas define exactly how a circuit breaker behaves.

### 4.1 Tracking Failure Rate

The breaker tracks the recent failure rate of calls through it.

### 4.2 Opening On Threshold

Crossing a threshold opens the breaker and blocks further calls.

### 4.3 Testing Recovery

The breaker later tests recovery before fully closing again.

![Core circuit breaker ideas including the breaker tracks the recent failure rate of calls through it crossing a threshold opens the breaker and blocks further calls and the breaker later tests recovery before fully closing again](../images/spring-boot-microservices-a-to-z-circuit-breaker/1788243375226-524448786.png)

---

## 5. How It Works

A circuit breaker moves through distinct states as failure conditions change over time.

1. Calls flow through the breaker while it stays in its normal closed state
2. The failure rate among recent calls crosses the configured threshold
3. The breaker opens and immediately rejects further calls without trying them
4. After a wait period the breaker allows a limited number of test calls through

![Calls flowing through the breaker while it stays in its normal closed state the failure rate among recent calls crossing the configured threshold the breaker opening and immediately rejecting further calls without trying them and after a wait period the breaker allowing a limited number of test calls through](../images/spring-boot-microservices-a-to-z-circuit-breaker/1788243375825-445817410.png)

---

## 6. Architecture & Components

Resilience4j implements the circuit breaker as a state machine wrapped around a protected call.

- A sliding window tracking recent call outcomes
- A configured failure rate threshold triggering the open state
- A wait duration before the breaker attempts recovery
- A fallback method invoked while the breaker stays open

| Failure Response | Tradeoff |
|---|---|
| Letting every call keep hitting a failing dependency at full volume | Wastes resources on calls that are almost certain to fail anyway |
| Opening the circuit to stop sending calls instead | Gives the struggling dependency room to recover without added load |

---

## 7. Setup & Configuration

A named circuit breaker configuration sets the failure threshold and wait duration.

**yaml**

```yaml
resilience4j:
  circuitbreaker:
    instances:
      inventoryDatabase:
        failure-rate-threshold: 50
        wait-duration-in-open-state: 10s
        sliding-window-size: 20
```

This exact configuration opens the breaker once half of the last twenty calls fail and waits ten seconds before testing recovery.

---

## 8. Basic Implementation

The CircuitBreaker annotation applies the named configuration to a protected method.

**java**

```java
@CircuitBreaker(name = "inventoryDatabase", fallbackMethod = "inventoryFallback")
public InventoryStatus checkInventory(String sku) {
    return inventoryRepository.findStatus(sku);
}

public InventoryStatus inventoryFallback(String sku, Throwable t) {
    return InventoryStatus.unknown(sku);
}
```

This exact method stops calling the database once the breaker opens and returns the fallback status instead.

---

## 9. Advanced Concepts

Choosing to keep calling a failing dependency versus opening the circuit dramatically affects both resource use and recovery speed.

### 9.1 Continuing To Call

Letting every call keep hitting a failing dependency at full volume wastes resources on calls that are almost certain to fail anyway.

### 9.2 Opening The Circuit

Opening the circuit to stop sending calls instead gives the struggling dependency room to recover without added load.

![Letting every call keep hitting a failing dependency at full volume wasting resources on calls that are almost certain to fail anyway compared to opening the circuit to stop sending calls instead giving the struggling dependency room to recover without added load](../images/spring-boot-microservices-a-to-z-circuit-breaker/1788243376424-395634957.png)

---

## 10. Practical / Real-World Usage

A struggling database shows exactly how a circuit breaker prevents further pressure during an outage.

- A database behind a service starts rejecting most connection attempts
- The circuit breaker opens after the failure rate crosses fifty percent
- Further calls fail fast with a fallback instead of piling up on the database
- The database gets a chance to recover without added connection pressure

![Database behind a service starting to reject most connection attempts with the circuit breaker opening after the failure rate crosses fifty percent so further calls fail fast with a fallback instead of piling up on the database](../images/spring-boot-microservices-a-to-z-circuit-breaker/1788243377007-562054586.png)

---

## 11. Error Handling & Troubleshooting

Most circuit breaker issues trace back to thresholds that do not match a dependency's real failure behavior.

| Problem | Likely Cause | Fix |
|---|---|---|
| The breaker opens too easily during normal traffic spikes | The failure rate threshold is too sensitive for real variance | Widen the threshold or increase the sliding window size |
| The breaker never opens during a real outage | The threshold is set too high for the actual failure pattern | Lower the threshold to match observed failure behavior |
| The breaker flaps between open and closed repeatedly | The wait duration is too short for the dependency to stabilize | Increase the wait duration before testing recovery |
| Fallback responses feel unhelpful during an open circuit | The fallback method was not designed with real usefulness in mind | Design fallbacks that provide genuine value during an outage |

> **Note**
> 
> A circuit breaker only helps when its thresholds are tuned against real observed failure patterns rather than arbitrary default values.

---

## 12. Testing Performance & Security

### Testing

Simulate a sustained failure and verify the breaker opens closes and recovers according to its configured thresholds.

### Performance

An open circuit fails fast which protects overall system performance far more than letting every call keep timing out.

### Security

A circuit breaker can also protect against a struggling dependency being exploited under sustained abusive traffic.

---

## 13. Best Practices

- Tune failure rate thresholds against real observed dependency behavior
- Set wait duration long enough for a dependency to fully stabilize
- Design fallback methods around real usefulness during an open circuit
- Monitor circuit breaker state transitions as an operational signal
- Test open half open and closed transitions deliberately

### Key Takeaway

1. A circuit breaker stops sending calls to a dependency that is clearly failing
2. It protects both the failing dependency and the calling service's own resources
3. It automatically tests recovery before fully resuming normal traffic
4. The next several topics explore its states and configuration in depth

