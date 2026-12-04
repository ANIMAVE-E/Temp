# Loggers Endpoint

*Spring Boot & Microservices › Spring Boot Actuator*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-15-spring-boot-actuator/spring-boot-microservices-a-to-z-loggers-endpoint

*The loggers endpoint lists every logger's configured and effective level and lets an operator change that level at runtime without restarting the application.*

![Every logger in the application exposed through the loggers endpoint with runtime level changes possible without a restart](../images/spring-boot-microservices-a-to-z-loggers-endpoint/1788095867842-549106627.png)

---

## 1. What is the Loggers Endpoint?

The loggers endpoint exposes every logger in the running application along with its currently configured and effective logging level.

It also accepts a POST request to change a specific logger's level immediately without requiring any application restart.

This is one of the few Actuator endpoints that changes runtime behavior rather than only reporting information.

This topic connects directly to the deeper log level coverage in the next module which explains exactly what DEBUG INFO WARN and ERROR each represent.

> 💡 **Definition**
> 
> The loggers endpoint exposes every logger's configured and effective level and lets an operator change a logger's level at runtime through a POST request with no restart required.

---

## 2. Why the Loggers Endpoint Matters

An elusive production bug often needs more detailed logging exactly at the moment it is happening rather than after a slow redeploy.

The loggers endpoint lets an operator turn up logging detail for one specific package instantly and turn it back down once the investigation finishes.

### What the Loggers Endpoint Provides

- Instant runtime logging level changes with no application restart required
- Precise targeting of one specific package or class rather than the whole application
- A clear view of both configured and effective logging levels
- A fast way to gather detailed logs during an active production investigation

---

## 3. Analogy: A Live Mixing Board Adjusting One Channel Without Stopping The Show

Think of the loggers endpoint like a sound engineer's live mixing board letting them turn up one specific channel's volume mid concert without ever stopping the show.

> 💡 **Analogy**
> 
> A sound engineer does not need to stop the entire concert to adjust one instrument's volume. They simply reach for that one channel on the mixing board and adjust it live. The loggers endpoint gives an operator that exact same live adjustment for one specific logger without touching the rest of the running application.

![A sound engineer adjusting one specific channel on a live mixing board without stopping the concert](../images/spring-boot-microservices-a-to-z-loggers-endpoint/1788095868523-780239597.png)

---

## 4. Core Concepts

A few ideas describe exactly how the loggers endpoint reports and changes logging behavior.

### 4.1 Configured Level

This is the level explicitly set for a specific logger either through configuration or a previous runtime change.

### 4.2 Effective Level

This is the level applied at runtime which may be inherited from a parent logger when no explicit configuration exists.

### 4.3 Runtime Update Via POST

Sending a POST request to a specific logger's path immediately changes its level for the currently running application.

![Loggers endpoint concepts including configured level effective level and runtime update via POST](../images/spring-boot-microservices-a-to-z-loggers-endpoint/1788095869139-836409642.png)

---

## 5. How It Works

A POST request against a specific logger changes its behavior for every subsequent log statement immediately.

1. An operator sends a POST request specifying a logger name and desired level
2. That logger's level is updated immediately inside the running application
3. No application restart is required for this change to take effect
4. Every subsequent log statement from that logger reflects the new level immediately

![A POST request updating a logger's level immediately with subsequent log statements reflecting the new level](../images/spring-boot-microservices-a-to-z-loggers-endpoint/1788095869755-494982056.png)

---

## 6. Architecture & Components

The loggers endpoint integrates directly with the underlying logging framework configured for the application.

- The underlying logging framework such as Logback covered in the next module
- Every registered logger and its current configured level
- Logger level inheritance from parent packages when no explicit level is set
- The loggers endpoint itself exposing both read and write access through HTTP

| Field | Meaning |
|---|---|
| configuredLevel | The explicitly set level for this specific logger |
| effectiveLevel | The level applied considering inheritance |

---

## 7. Setup & Configuration

The loggers endpoint is available once the Actuator starter is added as covered earlier in this module though it may need explicit exposure.

**bash**

```bash
curl http://localhost:8080/actuator/loggers/com.example.service.OrderService
```

This returns the configured and effective level for that exact logger.

---

## 8. Basic Implementation

Changing a logger's level at runtime is a simple POST request.

**bash**

```bash
curl -X POST http://localhost:8080/actuator/loggers/com.example.service.OrderService \ -H "Content-Type: application/json" \ -d '{"configuredLevel": "DEBUG"}'
```

This immediately raises the OrderService logger's level to DEBUG without any application restart needed.

---

## 9. Advanced Concepts

Temporary debugging and understanding logger inheritance both matter for using this endpoint effectively.

### 9.1 Temporarily Enabling DEBUG For One Package

Raising a specific package's level to DEBUG during an active investigation and reverting it once the issue is diagnosed avoids leaving noisy logging enabled indefinitely.

### 9.2 Logger Level Inheritance

A logger with no explicit configured level inherits its effective level from its parent package logger which itself may inherit further up the package hierarchy.

![A parent package logger and a child class logger with effective level inherited when not explicitly set](../images/spring-boot-microservices-a-to-z-loggers-endpoint/1788095870376-146500057.png)

---

## 10. Practical / Real-World Usage

Diagnosing an elusive production issue shows the loggers endpoint delivering real operational value.

- An elusive intermittent production issue is reported
- An engineer raises the relevant package's logger level to DEBUG through the loggers endpoint
- The issue is reproduced naturally with much more detailed log output available
- The logger level is reverted back to its normal setting once the investigation finishes

![An engineer enabling DEBUG for one package during a production issue investigation and reverting it once diagnosed](../images/spring-boot-microservices-a-to-z-loggers-endpoint/1788095870989-219393299.png)

---

## 11. Error Handling & Troubleshooting

Most loggers endpoint problems come from it not being exposed or forgetting to revert a temporary change.

| Problem | Likely Cause | Fix |
|---|---|---|
| The loggers endpoint returns 404 | It was never explicitly exposed or write access was restricted | Explicitly expose the loggers endpoint as covered in the endpoint exposure topic |
| A logger level change appears to have no effect | The wrong logger name was targeted or effective level inheritance masked the change | Verify the exact logger name and check its resulting effective level |
| Excessive DEBUG logging is left running indefinitely | A temporary debugging change was never reverted afterward | Always revert a temporary logger level change once the investigation completes |
| A logger level change does not persist across a restart | This endpoint changes runtime state only rather than the underlying configuration file | Update the actual configuration file separately for a permanent change |

> **Note**
> 
> A logger level change through this endpoint is temporary and lasts only until the next restart. Update the actual configuration file for a permanent change.

---

## 12. Testing Performance & Security

### Testing

Test that a logger level change through this endpoint results in the expected log verbosity change during an active investigation.

### Performance

Temporarily enabling DEBUG logging for a busy package can meaningfully increase log volume so revert it promptly once the investigation is done.

### Security

Write access to this endpoint should be restricted since it lets a caller change application behavior and potentially increase log verbosity to reveal more internal detail.

---

## 13. Best Practices

- Use the loggers endpoint for temporary targeted debugging rather than permanent configuration changes
- Always revert a temporary logger level change once the investigation completes
- Restrict write access to this endpoint given its ability to change runtime behavior
- Target the narrowest specific package or class rather than raising verbosity broadly
- Update the actual configuration file for any change meant to persist across restarts

### Key Takeaway

1. The loggers endpoint reports and changes logger levels at runtime with no restart needed
2. Configured and effective levels distinguish an explicit setting from an inherited one
3. This is one of the few Actuator endpoints that changes runtime behavior
4. Temporary changes should always be reverted once an investigation is complete

