# Fixed Delay

*Spring Boot & Microservices › Asynchronous Processing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-18-asynchronous-processing/spring-boot-microservices-a-to-z-fixed-delay

*Fixed delay schedules the next execution of a Scheduled method based on when the previous execution completed guaranteeing a real gap between every run.*

![The previous execution completing with the next execution timed from that completion producing a guaranteed gap between runs](../images/spring-boot-microservices-a-to-z-fixed-delay/1788108348329-560749161.png)

---

## 1. What is Fixed Delay?

Fixed delay is the second of the three timing attributes already introduced conceptually in the Scheduled topic earlier in this module.

It schedules the next execution at a fixed interval measured from when the previous execution finished rather than when it started.

This differs directly from fixed rate which measures its interval from the previous start time instead.

Because the wait always begins only after completion fixed delay can never back up or overlap the way fixed rate risks doing.

> 💡 **Definition**
> 
> Fixed delay schedules the next execution at a fixed interval measured from when the previous execution completed guaranteeing a real gap between runs.

---

## 2. Why Fixed Delay Matters

Some work needs a guaranteed breathing room between runs regardless of how long each individual run takes.

Fixed delay delivers exactly that guarantee unlike fixed rate which can let executions back up if a run runs long.

### What Fixed Delay Provides

- A guaranteed cooldown period between every consecutive run
- Complete protection against back to back overlapping executions
- A natural fit for polling work that should never hammer an external system
- A clear contrast with fixed rate which measures from start instead

---

## 3. Analogy: A Cleaning Crew's Guaranteed Break

Think of fixed delay like a cleaning crew that waits exactly thirty minutes after finishing one room before starting the next rather than starting the next room thirty minutes after they started the last one the way fixed rate would.

> 💡 **Analogy**
> 
> A train departing on a fixed schedule for fixed rate does not care how long boarding took. A cleaning crew waiting exactly thirty minutes after finishing a room guarantees a real break regardless of how long that room took to clean. Fixed delay plays that exact same guaranteed breathing room role.

![A cleaning crew finishing one room waiting exactly thirty minutes after finishing before starting the next room](../images/spring-boot-microservices-a-to-z-fixed-delay/1788108348890-263275917.png)

---

## 4. Core Concepts

A few core ideas define exactly how fixed delay behaves.

### 4.1 Measured From Completion

Fixed delay measures its interval from when the previous run completed rather than when it started.

### 4.2 Guaranteed Cooldown

This guarantees a real cooldown period between every consecutive run no matter how long each individual run takes.

### 4.3 Start Times Can Drift

Because the wait counts from completion the actual gap between consecutive start times can drift depending on how long each run happened to take.

![Core fixed delay ideas including measured from when the previous run completed guaranteed cooldown between every run and start times can drift depending on duration](../images/spring-boot-microservices-a-to-z-fixed-delay/1788108349463-647703220.png)

---

## 5. How It Works

The configured delay only begins counting once the task finishes running.

1. A task finishes running
2. The configured delay counts from that exact completion moment
3. The next run is scheduled only after that delay elapses
4. No backup or overlap is ever possible since the wait always starts fresh after completion

![A task finishing running with the configured delay counting from that completion scheduling the next run after the delay elapses with no backup ever possible](../images/spring-boot-microservices-a-to-z-fixed-delay/1788108350047-491967035.png)

---

## 6. Architecture & Components

Fixed delay is the direct counterpart to fixed rate on the same Scheduled annotation.

- Scheduled as the annotation this attribute is configured on
- Fixed rate as the contrasting start time based alternative
- The single default thread still executing each individual run
- Cron expression covered in the next topic as the third and most flexible timing attribute

| Attribute | Guarantees |
|---|---|
| Fixed rate | A strict interval between start times |
| Fixed delay | A guaranteed gap between completion and the next start |

---

## 7. Setup & Configuration

The fixedDelay attribute is set directly on the Scheduled annotation.

**java**

```java
@Scheduled(fixedDelay = 30000)
public void pollExternalApi() { externalApiClient.checkForUpdates();
}
```

This waits thirty seconds after each poll finishes before starting the next one guaranteeing that breathing room regardless of how long any individual poll took.

---

## 8. Basic Implementation

Fixed delay combined with an initial delay offsets when the very first run begins.

**java**

```java
@Scheduled(fixedDelay = 30000, initialDelay = 5000)
public void pollExternalApi() { externalApiClient.checkForUpdates();
}
```

This waits five seconds before the very first poll and then guarantees a thirty second gap after every completion from that point onward.

---

## 9. Advanced Concepts

A task's own varying duration directly affects the real spacing between consecutive start times under fixed delay.

### 9.1 Consistent Duration Keeps A Steady Cadence

When each run takes roughly the same amount of time the overall cadence between start times stays reasonably predictable.

### 9.2 Variable Duration Causes Drift

When run duration varies significantly the actual time between consecutive start times drifts accordingly since the delay only ever counts from completion.

![Consistent task duration keeping steady spacing under fixed delay compared to variable duration causing the actual start time gap to drift](../images/spring-boot-microservices-a-to-z-fixed-delay/1788108350630-603306801.png)

---

## 10. Practical / Real-World Usage

Polling an external API shows exactly why a guaranteed cooldown matters more than a strict start time cadence here.

- An external API is polled periodically for updates
- Fixed delay is configured for thirty seconds
- A guaranteed breathing room exists between every single call to that external API
- This avoids hammering the external system regardless of how long any individual poll call takes

![Polling an external API with fixed delay configured for thirty seconds guaranteeing breathing room between every call](../images/spring-boot-microservices-a-to-z-fixed-delay/1788108351196-885615470.png)

---

## 11. Error Handling & Troubleshooting

Most fixed delay related problems come from confusing it with fixed rate or misunderstanding its drift behavior.

| Problem | Likely Cause | Fix |
|---|---|---|
| Start times are less predictable than expected | This is expected behavior since fixed delay measures from completion rather than start | Use fixed rate instead if strict start time alignment is needed |
| An external service still feels overwhelmed by calls | The configured delay is too short for what that external service can tolerate | Increase the fixed delay interval |
| Runs appear to overlap despite fixed delay being configured | Fixed rate was accidentally used instead of fixed delay | Verify the correct attribute name is used on the Scheduled annotation |
| The very first poll fires too early during startup | No initial delay was configured for the first execution | Add an initial delay as shown in the basic implementation |

> **Note**
> 
> Fixed delay guarantees a real gap after completion but never guarantees a strict start time cadence. Use fixed rate instead when strict start time alignment matters.

---

## 12. Testing Performance & Security

### Testing

Verify that the configured delay elapses after each run's completion before the next run begins.

### Performance

Fixed delay's guaranteed gap is specifically useful for protecting a downstream system such as an external API from being called too frequently.

### Security

The same authorization considerations for Scheduled methods in general apply equally to a fixed delay configured method.

---

## 13. Best Practices

- Use fixed delay when a guaranteed cooldown between runs matters more than a strict cadence
- Choose fixed rate instead when start times need to stay strictly aligned
- Size the delay appropriately for whatever downstream system the task interacts with
- Use an initial delay when the first execution should not fire immediately at startup
- Expect some drift in actual start times whenever task duration varies

### Key Takeaway

1. Fixed delay schedules the next execution from when the previous one completed
2. It guarantees a real gap between runs and can never back up or overlap
3. Actual start times can drift depending on how long each run takes
4. It contrasts directly with fixed rate which measures from start instead

