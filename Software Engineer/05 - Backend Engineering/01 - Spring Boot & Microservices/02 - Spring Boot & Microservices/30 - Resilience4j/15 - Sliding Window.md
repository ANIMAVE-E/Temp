# Sliding Window

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-sliding-window

*Sliding Window is where that percentage gets calculated from and it holds only the most recent call outcomes rather than all history so a breaker always judges a dependency by its current behavior.*

![Failure threshold covered the percentage that trips the breaker while sliding window is where that percentage gets calculated from since it holds only the most recent call outcomes rather than all history](../images/spring-boot-microservices-a-to-z-sliding-window/1788250596976-250616152.png)

---

## 1. What is a Sliding Window?

A count based window tracks a fixed number of recent calls.

A time based window tracks calls within a recent time span instead.

Old entries drop off as new calls push in from the other end.

> 💡 **Definition**
> 
> A sliding window is the recent record of call outcomes a circuit breaker uses to calculate its failure percentage either counting a fixed number of calls or spanning a fixed recent time period with old entries continually dropping off.

---

## 2. Why the Sliding Window Matters

Calculating failure rate from every call ever made since startup lets old historical data mask a problem that is happening right now.

Calculating it only from a recent sliding window instead keeps the measurement focused on current real time behavior.

### What A Sliding Window Provides

- A failure rate that reflects current behavior not old history
- Fast detection of a fresh problem regardless of past reliability
- A choice between count based and time based windowing
- Automatic aging out of stale data without any manual reset

---

## 3. Analogy: A Dashcam

Picture a dashcam that only keeps the last few minutes of footage where older recordings are overwritten as new footage comes in and what matters is what happened recently not years ago.

> 💡 **Analogy**
> 
> A dashcam that only keeps the last few minutes of footage has older recordings overwritten as new footage comes in. What matters is what happened recently not years ago sitting unused in storage. A sliding window tracks call outcomes that same recent focused way.

![A dashcam that only keeps the last few minutes of footage where older recordings are overwritten as new footage comes in and what matters is what happened recently not years ago](../images/spring-boot-microservices-a-to-z-sliding-window/1788250597642-658155562.png)

---

## 4. Core Concepts

A few core ideas define exactly how a sliding window behaves.

### 4.1 Count Based Windows

A count based window tracks a fixed number of recent calls.

### 4.2 Time Based Windows

A time based window tracks calls within a recent time span instead.

### 4.3 Aging Out Old Data

Old entries drop off as new calls push in from the other end.

![Core sliding window ideas including a count based window tracks a fixed number of recent calls a time based window tracks calls within a recent time span instead and old entries drop off as new calls push in from the other end](../images/spring-boot-microservices-a-to-z-sliding-window/1788250598279-174438330.png)

---

## 5. How It Works

Every completed call refreshes the window and the failure percentage it produces.

1. A new call completes and its outcome enters the sliding window
2. If the window is full the oldest recorded outcome is dropped
3. The failure percentage is recalculated from the current window contents
4. That fresh percentage is what gets compared against the threshold

![New call completing and its outcome entering the sliding window if the window is full the oldest recorded outcome being dropped the failure percentage being recalculated from the current window contents and that fresh percentage being what gets compared against the threshold](../images/spring-boot-microservices-a-to-z-sliding-window/1788250598909-338078478.png)

---

## 6. Architecture & Components

Resilience4j supports two sliding window types suited to different traffic patterns.

- A COUNT_BASED window sized by a fixed number of calls
- A TIME_BASED window sized by a fixed number of seconds
- A ring buffer style structure holding the window's entries
- Continuous recalculation of failure percentage as entries change

| Calculation Scope | Tradeoff |
|---|---|
| Calculating failure rate from every call ever made since startup | Lets old historical data mask a problem that is happening right now |
| Calculating it only from a recent sliding window instead | Keeps the measurement focused on current real time behavior |

---

## 7. Setup & Configuration

The sliding window type and size are both configurable per circuit breaker instance.

**yaml**

```yaml
resilience4j:
  circuitbreaker:
    instances:
      checkoutService:
        sliding-window-type: COUNT_BASED
        sliding-window-size: 50
```

This exact configuration tracks the last fifty calls using a count based window to calculate the current failure rate.

---

## 8. Basic Implementation

A time based window is configured the same way but spans a duration instead of a fixed call count.

**yaml**

```yaml
resilience4j:
  circuitbreaker:
    instances:
      checkoutService:
        sliding-window-type: TIME_BASED
        sliding-window-size: 60
```

This exact configuration calculates the failure rate from calls observed over the last sixty seconds regardless of how many calls that includes.

---

## 9. Advanced Concepts

Choosing all time history versus a recent sliding window dramatically affects how quickly a breaker reacts to fresh problems.

### 9.1 All Time History

Calculating failure rate from every call ever made since startup lets old historical data mask a problem that is happening right now.

### 9.2 A Recent Sliding Window

Calculating it only from a recent sliding window instead keeps the measurement focused on current real time behavior.

![Calculating failure rate from every call ever made since startup letting old historical data mask a problem that is happening right now compared to calculating it only from a recent sliding window instead keeping the measurement focused on current real time behavior](../images/spring-boot-microservices-a-to-z-sliding-window/1788250599627-981686891.png)

---

## 10. Practical / Real-World Usage

A service with months of reliability followed by a bad deployment shows exactly why a sliding window reacts quickly regardless of past history.

- A service ran flawlessly for months before a deployment introduced a bug
- A count based window of fifty calls quickly reflects the new failure pattern
- Months of past success never delay the breaker from reacting now
- The circuit breaker trips based purely on recent real behavior

![Service running flawlessly for months before a deployment introduced a bug with a count based window of fifty calls quickly reflecting the new failure pattern so months of past success never delay the breaker from reacting now](../images/spring-boot-microservices-a-to-z-sliding-window/1788250600273-858285959.png)

---

## 11. Error Handling & Troubleshooting

Most sliding window issues trace back to a window type or size mismatched with real traffic patterns.

| Problem | Likely Cause | Fix |
|---|---|---|
| The breaker reacts too slowly to a real problem | The window is too large for how quickly the traffic pattern changes | Reduce the window size for faster reaction |
| The breaker reacts too sensitively to brief blips | The window is too small to smooth out normal variance | Increase the window size to average out normal noise |
| A low traffic service takes too long to fill its window | A count based window does not fit sparse traffic well | Switch to a time based window better suited to low traffic services |
| Failure rate seems inconsistent across restarts | The window resets and starts empty after every restart | Understand this as expected behavior since history does not persist across restarts |

> **Note**
> 
> A sliding window only measures a dependency's real current health when its type and size are matched to that dependency's actual traffic pattern.

---

## 12. Testing Performance & Security

### Testing

Verify failure rate calculation updates correctly as new calls push older entries out of the window.

### Performance

The sliding window's ring buffer structure keeps recalculation cheap even under high call volume.

### Security

A properly sized window helps a breaker detect an attack pattern quickly rather than letting it blend into long term averages.

---

## 13. Best Practices

- Choose count based windows for services with steady predictable traffic
- Choose time based windows for services with sparse or bursty traffic
- Size the window to balance reaction speed against noise smoothing
- Remember the window resets on restart since history does not persist
- Monitor live window contents alongside the failure rate for context

### Key Takeaway

1. A sliding window holds only recent call outcomes for failure rate calculation
2. Count based and time based windows suit different traffic patterns
3. Old data automatically ages out as new calls arrive
4. It is the data source the failure threshold covered earlier measures against

