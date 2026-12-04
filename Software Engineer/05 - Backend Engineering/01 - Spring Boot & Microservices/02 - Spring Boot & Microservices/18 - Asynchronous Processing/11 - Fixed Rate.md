# Fixed Rate

*Spring Boot & Microservices › Asynchronous Processing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-18-asynchronous-processing/spring-boot-microservices-a-to-z-fixed-rate

*Fixed rate schedules the next execution of a Scheduled method based on when the previous execution started keeping a strict interval regardless of how long that run took.*

![The previous execution starting with the next execution timed from that start producing a fixed interval regardless of how long it took](../images/spring-boot-microservices-a-to-z-fixed-rate/1788108264241-213416770.png)

---

## 1. What is Fixed Rate?

Fixed rate is one of the three timing attributes already introduced conceptually in the previous Scheduled topic.

It schedules the next execution at a fixed interval measured from when the previous execution started rather than when it finished.

This keeps a strict cadence between start times which is exactly what makes fixed rate different from fixed delay covered in the next topic.

If a run takes longer than the configured interval the next execution can back up behind it since Spring's default single thread serializes everything.

> 💡 **Definition**
> 
> Fixed rate schedules the next execution at a fixed interval measured from when the previous execution started regardless of how long that execution took.

---

## 2. Why Fixed Rate Matters

Some work needs its start times to stay aligned to a strict predictable cadence.

Fixed rate delivers exactly that predictability as long as each execution finishes well within its configured interval.

### What Fixed Rate Provides

- A strict predictable cadence between consecutive start times
- A natural fit for work that other systems expect to align to a fixed schedule
- A clear contrast with fixed delay covered in the next topic
- A visible warning sign when a task takes longer than its interval since runs will back up

---

## 3. Analogy: A Train Departing Every Ten Minutes

Think of fixed rate like a train scheduled to depart every ten minutes on the dot regardless of whether the previous train finished boarding passengers in time meaning a slow boarding process leaves the next departure already overdue.

> 💡 **Analogy**
> 
> A train schedule board sticks to its fixed ten minute cadence no matter what happened with the previous train. If boarding runs long the next departure simply becomes overdue rather than shifting later to compensate. Fixed rate plays that exact same strict cadence role for a scheduled method.

![A train schedule board departing every ten minutes with boarding running long leaving the next departure already overdue](../images/spring-boot-microservices-a-to-z-fixed-rate/1788108264812-292923130.png)

---

## 4. Core Concepts

A few core ideas define exactly how fixed rate behaves.

### 4.1 Measured From Start

Fixed rate measures its interval from when the previous run started rather than when it finished.

### 4.2 Strict Cadence

This produces a strict cadence between start times as long as each run finishes well within that interval.

### 4.3 Can Back Up If Slow

If a run exceeds its interval the next scheduled execution can back up on the single default thread.

![Core fixed rate ideas including measured from when the previous run started strict cadence between start times and can back up if a run takes too long](../images/spring-boot-microservices-a-to-z-fixed-rate/1788108265378-527863858.png)

---

## 5. How It Works

The interval counts from the moment a run starts rather than the moment it finishes.

1. A task starts at some point in time
2. The configured interval counts from that exact start moment
3. The next run is scheduled at that start time plus the configured interval
4. If the previous run is still going it queues on the single default thread

![A task starting with the configured interval counting from that start scheduling the next run which queues on the single default thread if still running](../images/spring-boot-microservices-a-to-z-fixed-rate/1788108265958-70087893.png)

---

## 6. Architecture & Components

Fixed rate is one specific attribute on the Scheduled annotation.

- Scheduled as the annotation this attribute is configured on
- The single default thread serializing back to back executions
- Fixed delay covered in the next topic as the direct contrasting alternative
- A configured TaskScheduler pool as a way to reduce the backup risk

| Attribute | Measured From |
|---|---|
| Fixed rate | When the previous execution started |
| Fixed delay covered next | When the previous execution finished |

---

## 7. Setup & Configuration

The fixedRate attribute is set directly on the Scheduled annotation.

**java**

```java
@Scheduled(fixedRate = 60000)
public void takeMetricsSnapshot() { metricsService.captureSnapshot();
}
```

This schedules the metrics snapshot to start every sixty seconds measured from when each previous run started.

---

## 8. Basic Implementation

Fixed rate combined with an initial delay offsets when the first run begins.

**java**

```java
@Scheduled(fixedRate = 60000, initialDelay = 10000)
public void takeMetricsSnapshot() { metricsService.captureSnapshot();
}
```

This waits ten seconds before the very first run and then continues on the sixty second fixed rate interval measured from each start.

---

## 9. Advanced Concepts

A task that takes longer than its configured interval reveals fixed rate's real risk.

### 9.1 Duration Exceeding The Interval

When a task's duration exceeds its configured interval executions start backing up back to back rather than staying evenly spaced.

### 9.2 Drift Accumulating Over Time

The single default thread serializes those backed up executions letting drift accumulate the longer this imbalance continues.

![A task duration exceeding the configured interval causing executions to back up serialized by the single default thread with drift accumulating over time](../images/spring-boot-microservices-a-to-z-fixed-rate/1788108266525-74697318.png)

---

## 10. Practical / Real-World Usage

A metrics snapshot job shows exactly why a strict start time cadence matters.

- A metrics snapshot job needs consistent start times for dashboard alignment
- Fixed rate is configured to fire every minute
- Dashboards built on this data expect points aligned to that consistent one minute cadence
- As long as each snapshot finishes quickly the cadence stays reliable

![A metrics snapshot job with fixed rate configured for every minute needing consistent start times for dashboard alignment](../images/spring-boot-microservices-a-to-z-fixed-rate/1788108267079-159442087.png)

---

## 11. Error Handling & Troubleshooting

Most fixed rate related problems come from a task duration that exceeds its configured interval.

| Problem | Likely Cause | Fix |
|---|---|---|
| Executions appear to run back to back with no gap | The task duration exceeds the configured fixed rate interval | Increase the interval or optimize the task as covered in the advanced section |
| Start times drift later and later over time | Repeated overruns accumulate on the single default thread | Configure a TaskScheduler pool or reduce the task's own duration |
| A task meant to align to a strict cadence uses fixed delay instead | Fixed delay measures from completion rather than start | Switch to fixed rate as covered in this topic for strict start time alignment |
| The very first run fires before the application is ready | No initial delay was configured for the first execution | Add an initial delay as shown in the basic implementation |

> **Note**
> 
> Fixed rate only delivers a strict cadence when each run finishes comfortably within its configured interval. A consistently slow task will back up over time.

---

## 12. Testing Performance & Security

### Testing

Verify that consecutive executions start at the expected fixed interval under normal conditions.

### Performance

A task whose duration approaches or exceeds its fixed rate interval risks the backup and drift in the advanced section.

### Security

The same authorization considerations for Scheduled methods in general apply equally to a fixed rate configured method.

---

## 13. Best Practices

- Use fixed rate when start times need to stay aligned to a strict cadence
- Keep the task's own duration comfortably shorter than its configured interval
- Monitor for backed up executions as an early warning sign of a task running too slow
- Use an initial delay when the first execution should not fire immediately at startup
- Reach for fixed delay covered next when completion based timing fits better

### Key Takeaway

1. Fixed rate schedules the next execution from when the previous one started
2. It keeps a strict start time cadence as long as each run stays within its interval
3. A task exceeding its interval causes executions to back up and drift over time
4. This contrasts directly with fixed delay which measures from completion instead

