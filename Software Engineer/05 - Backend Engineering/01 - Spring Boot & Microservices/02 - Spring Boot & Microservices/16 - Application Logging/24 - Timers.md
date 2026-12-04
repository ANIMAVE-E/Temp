# Timers

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-timers

*A timer measures both how often an operation runs and how long it takes giving a full duration distribution rather than a single logged value for one request.*

![An operation running and completing with a timer recording its duration producing count and full duration distribution](../images/spring-boot-microservices-a-to-z-timers/1788105349019-861512983.png)

---

## 1. What is a Timer?

A timer is a Micrometer meter type that combines a count as a counter with a full distribution of how long each occurrence took.

This differs from the raw per request duration logged in the logging HTTP requests topic earlier in this module which records one value per individual log line.

A timer instead aggregates every measured duration into a statistical distribution viewable as percentiles.

This makes a timer the natural fit for measuring the latency of a specific operation such as a payment gateway call or a database query.

> 💡 **Definition**
> 
> A timer is a meter type that tracks both how many times an operation ran and the full statistical distribution of how long each run took.

---

## 2. Why Timers Matter

An average duration alone can hide serious problems affecting a smaller but important slice of requests.

A timer's percentile view reveals exactly how bad the slowest requests are rather than smoothing them into one misleading average.

### What Timers Provide

- Both a count and a full duration distribution for one measured operation
- Percentile visibility that an average duration alone cannot provide
- The precise tool for spotting slow outliers that hurt real users
- A natural complement to the raw HTTP request logging

---

## 3. Analogy: A Race Stopwatch

Think of a timer like a stopwatch timing every single runner in a race producing a full distribution of finishing times rather than just noting one runner's individual time the way a single log line would.

> 💡 **Analogy**
> 
> Knowing one runner's finishing time alone tells you very little about the race as a whole. Timing every runner and looking at the full distribution reveals the real picture including the slowest finishers. A timer plays that exact same role for a measured operation.

![A race with a stopwatch timing every runner producing a full distribution rather than one runner's time alone](../images/spring-boot-microservices-a-to-z-timers/1788105349753-196458193.png)

---

## 4. Core Concepts

A few core ideas define exactly how a timer behaves.

### 4.1 Tracks Both Count And Duration

A timer combines a count of occurrences with a full record of each occurrence's duration in a single meter.

### 4.2 Distribution Viewed As Percentiles

A timer's recorded durations are commonly viewed as percentiles such as p50 p95 and p99 rather than a single average.

### 4.3 Wraps A Specific Operation

A timer is typically scoped tightly around one specific operation such as one external call or one database query.

![Core timer ideas including tracks both count and duration distribution viewed as percentiles and wraps a specific operation](../images/spring-boot-microservices-a-to-z-timers/1788105350387-358263100.png)

---

## 5. How It Works

A timer sample is started before an operation and stopped immediately after it completes.

1. A timer sample is started right before the operation begins
2. The operation executes normally without any change to its logic
3. The sample is stopped immediately after the operation completes
4. The resulting duration is recorded into the timer's distribution

![A timer sample started before the operation stopped after completion recording the duration into the timer](../images/spring-boot-microservices-a-to-z-timers/1788105350987-182713899.png)

---

## 6. Architecture & Components

Timers integrate directly with the Micrometer facade earlier in this module.

- The MeterRegistry as the entry point for creating a timer
- Timer.Sample for the manual start and stop pattern shown in this topic
- The @Timed annotation as a declarative alternative to manual sampling
- The Actuator metrics endpoint exposing the recorded distribution

| Meter Type | What It Captures |
|---|---|
| Counter | A running total of occurrences |
| Gauge | The current value of something that fluctuates |
| Timer | Both count and full duration distribution of an operation |

---

## 7. Setup & Configuration

Percentile publishing can be enabled directly through configuration for a specific timer name.

**yaml**

```yaml
management: metrics: distribution: percentiles: payment.gateway.call: 0.5, 0.95, 0.99
```

This configuration ensures the specific percentiles a team cares about are published alongside the timer's basic count and total.

---

## 8. Basic Implementation

A timer sample wraps a call to an external payment gateway.

**java**

```java
Timer.Sample sample = Timer.start(registry);
try { paymentGateway.charge(order);
} finally { sample.stop(registry.timer("payment.gateway.call"));
}
```

Stopping the sample in a finally block ensures the duration is recorded even if the payment gateway call throws an exception.

---

## 9. Advanced Concepts

Percentiles are what separate a useful timer from a simple average.

### 9.1 Why Average Alone Is Misleading

An average duration can look perfectly healthy even while a meaningful slice of requests take far longer than acceptable.

### 9.2 The p99 Signal

Tracking the p99 percentile separately makes slow outliers clearly visible rather than hidden inside a comfortable looking average.

![Average duration alone hiding outliers compared to the p99 percentile tracked separately making slow outliers clearly visible](../images/spring-boot-microservices-a-to-z-timers/1788105351569-443395259.png)

---

## 10. Practical / Real-World Usage

A payment gateway call shows a timer revealing exactly what an average alone would hide.

- A call is made to an external payment gateway during checkout
- A timer wraps the entire call measuring both count and duration
- Most calls complete quickly and register comfortably fast durations
- A few calls take noticeably longer and stand out clearly in the p99 percentile

![A call to an external payment gateway wrapped by a timer with most calls completing quickly and a few calls taking noticeably longer](../images/spring-boot-microservices-a-to-z-timers/1788105352138-700827113.png)

---

## 11. Error Handling & Troubleshooting

Most timer related problems come from forgetting to stop a sample or relying on average alone.

| Problem | Likely Cause | Fix |
|---|---|---|
| A timer never records any duration | The sample was never stopped after the operation completed | Stop the sample in a finally block as shown earlier |
| Slow outliers go unnoticed despite a healthy average | Only the average duration was being monitored | Track percentiles as covered in the advanced section |
| Duration recorded includes unrelated work | The sample was started too early or stopped too late | Scope the sample tightly around the specific operation as covered earlier |
| Percentiles are missing from the exposed metric | Percentile publishing was not configured for that timer name | Configure percentile publishing as shown in the setup section |

> **Note**
> 
> Always stop a timer sample in a finally block. An exception thrown by the wrapped operation must never skip recording the duration.

---

## 12. Testing Performance & Security

### Testing

Verify a timer records a duration for both successful and failing invocations of the wrapped operation.

### Performance

Starting and stopping a timer sample is lightweight but should still be scoped tightly around only the operation being measured.

### Security

Keep any tags attached to a timer free of sensitive data as in the custom metrics topic.

---

## 13. Best Practices

- Always stop a timer sample in a finally block
- Scope a timer tightly around the specific operation being measured
- Track meaningful percentiles rather than relying on average alone
- Use the @Timed annotation for a simple declarative alternative when appropriate
- Follow the same naming and tagging conventions

### Key Takeaway

1. A timer captures both count and a full duration distribution for an operation
2. Percentiles reveal slow outliers that an average alone would hide
3. Stopping a sample in a finally block guarantees accurate recording
4. Together with counters and gauges it completes the core Micrometer meter types

