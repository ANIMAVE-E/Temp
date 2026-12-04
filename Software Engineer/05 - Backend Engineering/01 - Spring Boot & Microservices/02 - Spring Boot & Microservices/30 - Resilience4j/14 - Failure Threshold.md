# Failure Threshold

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-failure-threshold

*Failure Threshold is the exact number that triggers the first transition since crossing it is what moves the breaker from closed into open once the sliding window shows enough trouble.*

![Half open covered how the breaker judges whether recovery holds up while failure threshold is the exact number that triggers the first transition since crossing it is what moves the breaker from closed into open](../images/spring-boot-microservices-a-to-z-failure-threshold/1788250439406-53891323.png)

---

## 1. What is a Failure Threshold?

Threshold is expressed as a percentage of calls within the window.

Crossing it only matters once the minimum call count is met.

A lower threshold reacts faster but risks more false alarms.

> 💡 **Definition**
> 
> A failure threshold is the percentage of calls within the sliding window that must fail before a circuit breaker transitions from closed into open once the minimum call count has been reached.

---

## 2. Why the Failure Threshold Matters

Picking a threshold without looking at real historical failure rates leads to either constant false trips or a breaker that never protects anything.

Setting the threshold from observed normal failure variance instead gives the breaker a meaningful line between normal and abnormal.

### What A Well Set Threshold Provides

- A meaningful line separating normal noise from a real outage
- Fewer false trips caused by ordinary statistical variance
- A breaker that protects during genuine failures
- Confidence that the threshold reflects the target service's real behavior

---

## 3. Analogy: A Fever Thermometer

Picture a fever thermometer with a marked line for when to see a doctor where crossing that specific line is what triggers an actual decision and a number just below it means wait and watch instead.

> 💡 **Analogy**
> 
> A fever thermometer with a marked line for when to see a doctor has crossing that specific line trigger an actual decision. A number just below it means wait and watch instead of acting immediately. A failure threshold draws that same clear decision line for a circuit breaker.

![A fever thermometer with a marked line for when to see a doctor where crossing that specific line is what triggers an actual decision and a number just below it means wait and watch instead](../images/spring-boot-microservices-a-to-z-failure-threshold/1788250440009-493329783.png)

---

## 4. Core Concepts

A few core ideas define exactly how the failure threshold behaves.

### 4.1 A Percentage Based Threshold

Threshold is expressed as a percentage of calls within the window.

### 4.2 The Minimum Call Count Gate

Crossing it only matters once the minimum call count is met.

### 4.3 Sensitivity Tradeoff

A lower threshold reacts faster but risks more false alarms.

![Core failure threshold ideas including threshold is expressed as a percentage of calls within the window crossing it only matters once the minimum call count is met and a lower threshold reacts faster but risks more false alarms](../images/spring-boot-microservices-a-to-z-failure-threshold/1788250440665-843983730.png)

---

## 5. How It Works

Every recorded call outcome updates the current failure percentage that gets compared against the threshold.

1. Each call outcome updates the failure percentage in the sliding window
2. The breaker compares that percentage against the configured threshold
3. A failure percentage below the threshold keeps the breaker closed
4. Crossing the threshold immediately transitions the breaker to open

![Each call outcome updating the failure percentage in the sliding window the breaker comparing that percentage against the configured threshold a failure percentage below the threshold keeping the breaker closed and crossing the threshold immediately transitioning the breaker to open](../images/spring-boot-microservices-a-to-z-failure-threshold/1788250441260-244540882.png)

---

## 6. Architecture & Components

The failure threshold works together with the sliding window and minimum call count to decide when a breaker trips.

- A configured failure rate threshold as a percentage
- A sliding window supplying the recent call outcomes
- A minimum number of calls gate preventing premature decisions
- Immediate transition logic once the threshold is crossed

| Threshold Selection | Tradeoff |
|---|---|
| Picking a threshold without looking at real historical failure rates | Leads to either constant false trips or a breaker that never protects anything |
| Setting the threshold from observed normal failure variance instead | Gives the breaker a meaningful line between normal and abnormal |

---

## 7. Setup & Configuration

The failure rate threshold setting directly controls the percentage that triggers a transition to open.

**yaml**

```yaml
resilience4j:
  circuitbreaker:
    instances:
      checkoutService:
        failure-rate-threshold: 20
        minimum-number-of-calls: 30
```

This exact configuration opens the breaker once twenty percent of at least thirty recent calls fail.

---

## 8. Basic Implementation

Reading the current failure rate directly is useful for dashboards tracking a breaker's proximity to its threshold.

**java**

```java
CircuitBreaker breaker = circuitBreakerRegistry.circuitBreaker("checkoutService");
float failureRate = breaker.getMetrics().getFailureRate();
System.out.println("Current failure rate: " + failureRate + "%");
```

This exact code exposes the live failure rate so operators can see how close a breaker is to its configured threshold.

---

## 9. Advanced Concepts

Choosing an arbitrary threshold versus one grounded in observed data dramatically affects how meaningful the breaker's protection stays.

### 9.1 An Arbitrary Threshold

Picking a threshold without looking at real historical failure rates leads to either constant false trips or a breaker that never protects anything.

### 9.2 A Data Grounded Threshold

Setting the threshold from observed normal failure variance instead gives the breaker a meaningful line between normal and abnormal.

![Picking a threshold without looking at real historical failure rates leading to either constant false trips or a breaker that never protects anything compared to setting the threshold from observed normal failure variance instead giving the breaker a meaningful line between normal and abnormal](../images/spring-boot-microservices-a-to-z-failure-threshold/1788250441934-399018586.png)

---

## 10. Practical / Real-World Usage

A checkout service with known normal variance shows exactly how a well set threshold avoids false trips.

- A service normally runs with a failure rate under two percent
- The team sets the breaker threshold at twenty percent with good margin
- Normal noise never trips the breaker but real outages still do
- Operators trust the breaker since it only fires on genuine problems

![Service normally running with a failure rate under two percent with the team setting the breaker threshold at twenty percent with good margin so normal noise never trips the breaker but real outages still do](../images/spring-boot-microservices-a-to-z-failure-threshold/1788250442544-353259326.png)

---

## 11. Error Handling & Troubleshooting

Most failure threshold issues trace back to a value picked without reference to real observed behavior.

| Problem | Likely Cause | Fix |
|---|---|---|
| The breaker trips during normal traffic variance | The threshold is too close to typical background failure rate | Raise the threshold with more margin above normal variance |
| The breaker never trips during a real outage | The threshold is set too high for the actual failure pattern | Lower the threshold to match genuine outage failure rates |
| The threshold seems to react inconsistently | The minimum call count was not accounted for | Confirm enough calls have occurred before expecting a reaction |
| Different services need very different thresholds | One threshold was applied uniformly across unrelated services | Set thresholds independently based on each service's own baseline |

> **Note**
> 
> A failure threshold only protects a service meaningfully when it is set against that service's own real observed failure baseline rather than copied from an unrelated default.

---

## 12. Testing Performance & Security

### Testing

Verify the breaker trips exactly at the configured percentage under simulated failure conditions.

### Performance

Threshold evaluation happens as part of the existing sliding window tracking so it adds no measurable overhead of its own.

### Security

An appropriately tuned threshold helps a breaker react correctly to failures caused by an attack as well as ordinary outages.

---

## 13. Best Practices

- Base thresholds on real observed baseline failure rates
- Set thresholds independently per service rather than one shared default
- Leave meaningful margin above normal variance to avoid false trips
- Revisit thresholds as a service's real traffic patterns evolve
- Track live failure rate alongside the configured threshold on dashboards

### Key Takeaway

1. The failure threshold is the percentage that trips a breaker from closed to open
2. It should be grounded in real observed baseline behavior for that service
3. The minimum call count gate prevents premature decisions on too little data
4. Well tuned thresholds are what make a circuit breaker trustworthy in practice

