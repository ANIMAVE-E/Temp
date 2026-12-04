# ERROR

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-error

*ERROR is the log level reserved for genuine failures where an operation could not complete and immediate attention is warranted.*

![An operation that could not complete producing a signal needing immediate attention through an ERROR level statement](../images/spring-boot-microservices-a-to-z-error/1788104122092-419566118.png)

---

## 1. What is ERROR?

ERROR sits at the top of the severity hierarchy across the previous three topics and marks a genuine failure rather than a recovered condition.

Unlike WARN covered in the previous topic where the application recovered on its own ERROR means the operation did not complete.

ERROR statements typically accompany an exception and its full stack trace to support immediate investigation.

Choosing ERROR correctly means reserving it for genuine failures rather than every unexpected but recoverable condition as WARN.

> 💡 **Definition**
> 
> ERROR is the log level marking a genuine failure where an operation could not complete typically warranting immediate attention.

---

## 2. Why ERROR Matters

A genuine failure left unnoticed can affect real users and real business outcomes.

ERROR gives operators and on call engineers the clearest possible signal that something needs immediate investigation.

### What ERROR Provides

- A clear unambiguous signal that an operation failed
- A full stack trace supporting immediate root cause investigation
- The strongest possible input for alerting and paging on call engineers
- A clean separation from the recoverable conditions as WARN

---

## 3. Analogy: A Fire Alarm

Think of ERROR like a fire alarm sounding in an office building which means everyone evacuates immediately and the fire department is called right away rather than a yellow warning light that can wait.

> 💡 **Analogy**
> 
> A yellow dashboard light in the WARN topic means attention is needed soon. A fire alarm means immediate action right now. ERROR level logging plays that exact same urgent role reserved for genuine failures rather than recoverable hiccups.

![A fire alarm sounding in an office building causing immediate evacuation and an immediate call to the fire department](../images/spring-boot-microservices-a-to-z-error/1788104122794-12619870.png)

---

## 4. Core Concepts

A few recurring patterns cover most genuine ERROR level use cases.

### 4.1 Unhandled Exception Propagated

An exception that propagates all the way up without being handled represents a genuine failure worth logging at ERROR.

### 4.2 Operation Could Not Complete

Any operation that fails to finish its intended work belongs at ERROR regardless of the specific cause.

### 4.3 Critical Dependency Unavailable

A required downstream dependency being completely unavailable represents a genuine failure condition.

![Typical ERROR use cases including unhandled exception propagated operation could not complete and critical dependency unavailable](../images/spring-boot-microservices-a-to-z-error/1788104123532-254994292.png)

---

## 5. How It Works

A typical ERROR sequence begins with an exception and ends with a failed request.

1. An exception is thrown during request processing
2. No recovery path is available unlike the fallback pattern as WARN
3. An ERROR statement is logged with the full stack trace
4. The request ultimately fails and the caller receives a failure response

![An exception thrown during processing with no recovery path available leading to ERROR logged with a full stack trace and the request failing](../images/spring-boot-microservices-a-to-z-error/1788104124346-221302686.png)

---

## 6. Architecture & Components

ERROR integrates with the same level configuration mechanisms for the earlier levels.

- The log level hierarchy placing ERROR at the top
- Global exception handlers that naturally pair with ERROR logging
- Alerting systems that page on call engineers based on ERROR rate
- The dedicated exception logging topic later in this module covering stack trace detail

| Level | Meaning | Typical Response |
|---|---|---|
| WARN | Recovered from an unexpected condition | Investigate soon |
| ERROR | Genuine failure occurred | Investigate immediately |

---

## 7. Setup & Configuration

ERROR uses the same configuration style for the earlier levels.

**yaml**

```yaml
logging: level: root: INFO com.example.payment: WARN
```

ERROR statements remain visible at any threshold at or below ERROR itself since it sits at the top of the hierarchy.

---

## 8. Basic Implementation

A basic ERROR statement records a genuine failure along with its exception.

**java**

```java
try { orderRepository.save(order);
} catch (DataAccessException ex) { log.error("Failed to save order {}", order.getId(), ex); throw ex;
}
```

Passing the exception as the final argument ensures the full stack trace is captured alongside the message.

---

## 9. Advanced Concepts

Alerting on ERROR rate and avoiding duplicate logging both matter for using this level well.

### 9.1 Alerting On ERROR Rate

A sudden spike in ERROR rate is one of the strongest signals available for paging an on call engineer and opening an incident.

### 9.2 Avoiding Duplicate ERROR Logging

Logging the same exception at ERROR both where it is caught and again where it is rethrown produces confusing duplicate entries for the same failure.

![An ERROR rate spike paging an on call engineer and opening an incident response](../images/spring-boot-microservices-a-to-z-error/1788104125098-530723094.png)

---

## 10. Practical / Real-World Usage

A database outage shows ERROR delivering exactly the urgent visibility an on call engineer needs.

- The database becomes completely unreachable
- A query throws a connection exception with no fallback available
- ERROR is logged with the full stack trace and relevant order context
- The order request fails and the ERROR spike pages the on call engineer

![A database becoming unreachable causing a query to throw a connection exception logged at ERROR with the order request failing](../images/spring-boot-microservices-a-to-z-error/1788104125789-98507720.png)

---

## 11. Error Handling & Troubleshooting

Most ERROR related problems come from either underusing it or logging it without enough context.

| Problem | Likely Cause | Fix |
|---|---|---|
| A genuine failure never reaches the on call engineer | The failure was logged at WARN instead of ERROR | Reserve ERROR strictly for genuine failures as covered earlier |
| ERROR entries are hard to investigate | The exception was not passed to the logging call | Always pass the exception as the final argument as shown earlier |
| The same failure appears twice in the logs | The exception was logged both where caught and where rethrown | Log once at the point with the most context and avoid duplicate entries |
| Alerting never fires despite real failures | No alerting rule watches ERROR rate | Configure alerting on ERROR rate as covered earlier in this topic |

> **Note**
> 
> Always pass the exception object itself to the logging call rather than only its message. This is what gives ERROR entries their full stack trace.

---

## 12. Testing Performance & Security

### Testing

Verify ERROR statements fire and include a full stack trace when a genuine failure occurs.

### Performance

ERROR volume should normally be low so performance is rarely a concern unless a systemic outage causes a large spike.

### Security

Exception messages and stack traces logged at ERROR can accidentally capture sensitive data which the dedicated sensitive data topic later in this module addresses directly.

---

## 13. Best Practices

- Reserve ERROR strictly for genuine failures that could not be recovered
- Always pass the exception object to capture the full stack trace
- Log a failure once at the point with the most useful context
- Configure alerting on ERROR rate for immediate awareness
- Review ERROR statements for accidentally capturing sensitive data

### Key Takeaway

1. ERROR marks a genuine failure where an operation could not complete
2. It sits at the top of the severity hierarchy above WARN
3. Common uses include unhandled exceptions and unavailable dependencies
4. Full stack traces and alerting on ERROR rate support immediate investigation

