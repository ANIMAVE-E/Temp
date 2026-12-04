# WARN

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-warn

*WARN is the log level reserved for unexpected but recoverable conditions that deserve attention without necessarily meaning something has already broken.*

![An unexpected but recoverable condition producing a signal worth investigating soon through a WARN level statement](../images/spring-boot-microservices-a-to-z-warn/1788102186214-534146233.png)

---

## 1. What is WARN?

WARN sits directly above INFO in the severity hierarchy and flags conditions that are unexpected but not yet a genuine failure.

It signals that something deserves attention soon even though the application recovered and kept running.

WARN differs from ERROR covered in the next topic precisely because the operation still ultimately succeeded despite the unexpected condition.

Choosing WARN correctly means picking conditions that are worth investigating without crying wolf on every minor deviation.

> 💡 **Definition**
> 
> WARN is the log level flagging unexpected but recoverable conditions that deserve attention even though the application continued operating successfully.

---

## 2. Why WARN Matters

Small recoverable problems often precede larger genuine failures if left unaddressed.

WARN surfaces those early signals while the system is still functioning correctly overall.

### What WARN Provides

- Early visibility into conditions that could worsen over time
- A record of fallback behavior being triggered instead of silent recovery
- A clear distinction from ERROR reserved for genuine failures
- A signal that an operator should investigate soon rather than immediately

---

## 3. Analogy: A Yellow Dashboard Warning Light

Think of WARN like a yellow warning light on a car dashboard which means the car still drives fine right now but something needs attention before it gets worse.

> 💡 **Analogy**
> 
> A red warning light means stop the car immediately. A yellow warning light means the car still runs fine but a driver should get it checked soon. WARN level logging plays that exact same role sitting between routine INFO and a genuine ERROR.

![A car dashboard yellow warning light meaning the car still drives fine but needs attention soon](../images/spring-boot-microservices-a-to-z-warn/1788102186775-587521735.png)

---

## 4. Core Concepts

A few recurring patterns cover most genuine WARN level use cases.

### 4.1 Deprecated Usage

Detecting that a deprecated method or configuration is still being used warns a developer before it is eventually removed.

### 4.2 Fallback Behavior Triggered

Recording that a fallback path was used instead of the primary path flags a condition worth investigating even though the request still succeeded.

### 4.3 Approaching A Known Limit

Recording that a resource is approaching a known limit such as a connection pool nearing capacity gives an early warning before it runs out.

![Typical WARN use cases including deprecated usage fallback behavior triggered and approaching a known limit](../images/spring-boot-microservices-a-to-z-warn/1788102187342-194902680.png)

---

## 5. How It Works

A common WARN pattern involves a primary path failing while a fallback path still delivers a successful result.

1. A primary operation fails unexpectedly
2. A fallback path is used successfully instead
3. A WARN statement flags that the fallback was needed
4. The overall request still succeeds despite the underlying hiccup

![A primary path failing unexpectedly with a fallback path used successfully and WARN logged to flag the fallback](../images/spring-boot-microservices-a-to-z-warn/1788102187924-839065247.png)

---

## 6. Architecture & Components

WARN integrates with the same level configuration mechanisms for DEBUG and INFO.

- The log level hierarchy placing WARN above INFO
- Alerting systems that watch WARN rate as an early warning signal
- Fallback mechanisms in resilient service calls that naturally pair with WARN
- The runtime adjustable loggers endpoint in an earlier module

| Level | Meaning |
|---|---|
| INFO | Routine expected event |
| WARN | Unexpected but recoverable condition |
| ERROR | Genuine failure covered in the next topic |

---

## 7. Setup & Configuration

WARN uses the same configuration style for the earlier levels.

**yaml**

```yaml
logging: level: com.example.payment.PaymentGateway: WARN
```

This ensures WARN and above statements are recorded for the payment gateway package regardless of the root threshold.

---

## 8. Basic Implementation

A basic WARN statement flags a fallback decision.

**java**

```java
log.warn("Primary payment gateway timed out for order {} falling back to secondary gateway", orderId);
```

This statement flags a condition worth investigating even though the fallback ultimately delivered a successful payment.

---

## 9. Advanced Concepts

Watching WARN rate over time and distinguishing genuine warnings from noise both matter for using this level well.

### 9.1 Alerting On WARN Rate

A sudden burst of the same WARN statement repeated rapidly often signals a growing problem worth escalating before it becomes a genuine failure.

### 9.2 Avoiding WARN Fatigue

Overusing WARN for conditions that are not worth investigating trains operators to ignore it entirely.

![The same WARN statement repeated rapidly watched by an alerting rule so the team is notified before a real failure](../images/spring-boot-microservices-a-to-z-warn/1788102188540-99141955.png)

---

## 10. Practical / Real-World Usage

A payment gateway fallback shows WARN delivering exactly the early visibility an operator needs.

- The primary payment gateway times out unexpectedly
- A secondary gateway is used instead and the payment succeeds
- A WARN statement records exactly which order triggered the fallback
- An operator later reviews the WARN volume to decide whether the primary gateway needs attention

![A primary payment gateway timing out with a secondary gateway used instead and WARN recording the fallback decision](../images/spring-boot-microservices-a-to-z-warn/1788102189108-932647125.png)

---

## 11. Error Handling & Troubleshooting

Most WARN related problems come from either overusing it or treating it as equivalent to ERROR.

| Problem | Likely Cause | Fix |
|---|---|---|
| Operators start ignoring WARN entirely | WARN is used too often for conditions that are not worth investigating | Reserve WARN for conditions that deserve attention soon |
| A genuine early warning sign is missed | The condition was logged at INFO instead of WARN | Promote concerning conditions to WARN |
| WARN and ERROR are treated the same by the team | No clear team convention distinguishes the two levels | Document that WARN means recovered while ERROR means failed |
| Fallback usage grows silently over time | No alerting watches the WARN rate for the fallback path | Add alerting on WARN rate as covered earlier in this topic |

> **Note**
> 
> WARN means the application recovered on its own. If the operation failed use ERROR instead which is covered in the next topic.

---

## 12. Testing Performance & Security

### Testing

Verify WARN statements fire when a fallback path or deprecated usage is triggered.

### Performance

WARN volume is normally low enough that performance is rarely a concern unless a fallback path is triggered excessively.

### Security

WARN statements around fallback behavior can still capture sensitive data which the dedicated sensitive data topic later in this module addresses directly.

---

## 13. Best Practices

- Reserve WARN for conditions that deserve attention soon
- Use WARN when the application recovered rather than failed
- Watch WARN rate over time to catch growing problems early
- Avoid overusing WARN for conditions that are not concerning
- Distinguish WARN clearly from ERROR across the team

### Key Takeaway

1. WARN flags unexpected but recoverable conditions worth investigating soon
2. It sits between routine INFO and a genuine ERROR
3. Common uses include deprecated usage fallback behavior and approaching limits
4. Selective genuine use keeps WARN meaningful rather than ignored

