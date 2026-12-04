# Exception Logging

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-exception-logging

*Exception logging is the discipline of recording a failure once with its full stack trace and relevant context rather than scattering fragments of it across multiple log entries.*

![An exception thrown somewhere in the code logged once with full context producing a complete diagnostic record](../images/spring-boot-microservices-a-to-z-exception-logging/1788104571760-391459129.png)

---

## 1. What is Exception Logging?

Exception logging is the specific practice of recording a thrown exception along with its full stack trace and any relevant context needed to diagnose it.

It builds directly on the ERROR level earlier in this module and the log once at the boundary pattern in the logging patterns topic.

Done well it produces one complete diagnostic record per failure. Done poorly it produces scattered fragments across multiple confusing entries.

Context already gathered through MDC and correlation identifiers earlier in this module makes an exception log entry far more useful for diagnosis.

> 💡 **Definition**
> 
> Exception logging is the practice of recording a thrown exception once with its full stack trace and relevant context producing a complete diagnostic record.

---

## 2. Why Exception Logging Matters

A poorly logged exception can be nearly useless during an incident even though something clearly went wrong.

A well logged exception gives an engineer everything needed to understand and fix the underlying problem quickly.

### What Good Exception Logging Provides

- A complete stack trace pinpointing exactly where the failure occurred
- Relevant business context such as an order or customer identifier
- A single clear entry rather than duplicate fragments across layers
- A clean separation between expected and unexpected failures

---

## 3. Analogy: A Single Complete Accident Report

Think of exception logging like a police officer filing one complete report at the scene of a car accident rather than piecing together scattered fragments from several different witnesses after the fact.

> 💡 **Analogy**
> 
> Scattered witness notes each capture a partial fragment making the full picture hard to reconstruct. One complete officer report captures everything needed in a single record. Exception logging plays that exact same role for a failure in running code.

![A car accident with one complete officer report filed at the scene compared to scattered fragments from different witnesses](../images/spring-boot-microservices-a-to-z-exception-logging/1788104572330-538805328.png)

---

## 4. Core Concepts

A few core ideas separate useful exception logging from noisy fragmented logging.

### 4.1 Pass The Exception Object Itself

Passing the exception object as the final logging argument rather than only its message captures the full stack trace automatically.

### 4.2 Log Once With Full Context

Logging at a single clear boundary in the logging patterns topic avoids duplicate fragmented entries for the same failure.

### 4.3 Distinguish Expected From Unexpected

An expected business failure and a unexpected technical failure deserve different treatment and different levels.

![Core exception logging ideas including pass the exception object log once with full context and distinguish expected from unexpected](../images/spring-boot-microservices-a-to-z-exception-logging/1788104572896-885906942.png)

---

## 5. How It Works

A global exception handler is the natural single point for exception logging in a Spring Boot application.

1. An exception propagates up the call stack without being caught earlier
2. A global exception handler catches it at the boundary
3. The full stack trace is logged once with any available context
4. The client receives a clean error response without internal detail leaking

![An exception propagating up the call stack caught by a global exception handler logged once with a full stack trace and a clean client response](../images/spring-boot-microservices-a-to-z-exception-logging/1788104573518-752343735.png)

---

## 6. Architecture & Components

Exception logging ties together several mechanisms earlier in this module.

- ERROR and WARN levels choosing the right severity per failure
- The log once at the boundary pattern avoiding duplication
- MDC and correlation identifiers enriching each entry with context
- A global exception handler that centralizes where logging happens

| Exception Type | Typical Level |
|---|---|
| Expected business exception | WARN |
| Unexpected exception | ERROR |

---

## 7. Setup & Configuration

A global exception handler centralizes exception logging in one place.

**java**

```java
@RestControllerAdvice
public class GlobalExceptionHandler { @ExceptionHandler(Exception.class) public ResponseEntity<ErrorResponse> handleUnexpected(Exception ex) { log.error("Unhandled exception processing request", ex); return ResponseEntity.status(500).body(new ErrorResponse("Internal error")); }
}
```

This single handler catches unexpected failures across the entire application ensuring consistent logging without repeating logic everywhere.

---

## 8. Basic Implementation

Passing the exception object captures the full stack trace automatically.

**java**

```java
catch (DataAccessException ex) { log.error("Failed to save order {}", orderId, ex); throw ex;
}
```

The exception is passed as the final argument rather than calling getMessage which would discard the valuable stack trace entirely.

---

## 9. Advanced Concepts

Separating expected business exceptions from unexpected ones keeps ERROR meaningful as earlier in this module.

### 9.1 Expected Business Exceptions

A business exception such as insufficient funds represents an expected outcome and typically belongs at WARN rather than ERROR.

### 9.2 Unexpected Exceptions

A unexpected technical failure such as a database connection error belongs at ERROR with its full stack trace.

![An expected business exception logged at WARN compared to a unexpected exception logged at ERROR with a full stack trace](../images/spring-boot-microservices-a-to-z-exception-logging/1788104574112-701943585.png)

---

## 10. Practical / Real-World Usage

A failed payment shows the global handler pattern delivering exactly the diagnostic record needed.

- Payment processing fails unexpectedly during checkout
- The global exception handler catches the failure at the boundary
- It logs once with the order context already carried through MDC
- A clean generic error is returned to the client without leaking internal detail

![A payment processing failure caught by a global exception handler logged once with order context and a clean error returned to the client](../images/spring-boot-microservices-a-to-z-exception-logging/1788104574699-473163609.png)

---

## 11. Error Handling & Troubleshooting

Most exception logging problems come from missing context or duplicate entries.

| Problem | Likely Cause | Fix |
|---|---|---|
| A logged exception has no stack trace | Only getMessage was logged instead of the exception object | Pass the exception object itself as shown earlier |
| The same failure appears multiple times in the logs | The exception was logged both where caught and again at the boundary | Log once at the boundary as covered earlier |
| Every failure looks equally urgent | Expected and unexpected exceptions are logged at the same level | Separate levels as covered in the advanced section |
| A stack trace lacks useful business context | MDC context was not populated before the exception occurred | Populate MDC early as covered in the MDC topic earlier |

> **Note**
> 
> Always pass the exception object to the logging call. A message alone discards the stack trace which is often the most valuable diagnostic detail available.

---

## 12. Testing Performance & Security

### Testing

Verify that thrown exceptions are logged exactly once with a complete stack trace and available context.

### Performance

Exception logging should be rare enough in a healthy system that its overhead is not a meaningful performance concern.

### Security

Stack traces can accidentally reveal internal implementation detail or sensitive data which the dedicated sensitive data topic later in this module addresses directly.

---

## 13. Best Practices

- Always pass the exception object to capture the full stack trace
- Log each failure once at a single clear boundary
- Separate expected business exceptions from unexpected ones
- Enrich exception entries with MDC context earlier
- Never leak internal stack trace detail directly into a client response

### Key Takeaway

1. Exception logging records a failure once with a full stack trace and context
2. A global exception handler is the natural single point for this logging
3. Expected business failures and unexpected technical failures deserve different levels
4. Rich context from MDC and correlation identifiers make entries useful

