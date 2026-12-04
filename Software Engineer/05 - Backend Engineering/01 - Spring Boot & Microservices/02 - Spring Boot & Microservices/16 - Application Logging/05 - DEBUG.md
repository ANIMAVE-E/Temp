# DEBUG

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-debug

*DEBUG is the log level reserved for detailed diagnostic information useful while developing or actively troubleshooting rather than during normal operation.*

![Application code under investigation producing detailed diagnostic detail through a DEBUG level statement](../images/spring-boot-microservices-a-to-z-debug/1788102039439-212646640.png)

---

## 1. What is DEBUG?

DEBUG sits below INFO in the severity hierarchy and captures fine grained detail about internal application behavior.

It is meant for information useful while actively developing or troubleshooting rather than routine operational visibility.

This level is typically disabled by default in production specifically because of the volume and detail it produces.

Understanding exactly when DEBUG is the right choice sets up the contrast with INFO WARN and ERROR covered in the next few topics.

> 💡 **Definition**
> 
> DEBUG is the log level capturing detailed diagnostic information useful for active development or troubleshooting typically disabled by default in production.

---

## 2. Why DEBUG Matters

Some bugs only reveal themselves through detailed intermediate state that INFO level logging would never capture.

DEBUG gives a developer that exact fine grained visibility precisely when it is needed.

### What DEBUG Provides

- Fine grained visibility into internal application state and decision making
- A natural fit for tracing exactly how a specific bug occurs
- The ability to be enabled temporarily and precisely scoped as covered in earlier modules
- A clear signal that this detail is not meant for everyday production noise

---

## 3. Analogy: A Detailed Diagnostic Printout Useful In The Shop

Think of DEBUG like a mechanic's detailed diagnostic printout showing every single sensor reading which is useful in the repair shop but overkill for the everyday driving dashboard.

> 💡 **Analogy**
> 
> A driver never needs to see every raw sensor reading during a normal commute. A mechanic diagnosing a specific problem absolutely does need that same detailed printout. DEBUG level logging plays that exact same specialized diagnostic role reserved for active troubleshooting rather than everyday operation.

![A detailed diagnostic printout showing every sensor reading useful in a repair shop but not on an everyday dashboard](../images/spring-boot-microservices-a-to-z-debug/1788102039989-811072178.png)

---

## 4. Core Concepts

A few common patterns cover most genuine DEBUG level use cases.

### 4.1 Variable Values

Logging the actual value of a key variable at a critical point helps trace exactly what data flowed through a specific code path.

### 4.2 Method Entry And Exit

Recording when a method is entered and what it returns helps trace the exact sequence of calls leading to a bug.

### 4.3 Decision Branches Taken

Logging which branch of a conditional executed clarifies exactly why the code behaved the way it did.

![Typical DEBUG use cases including variable values method entry and exit and decision branches taken](../images/spring-boot-microservices-a-to-z-debug/1788102040556-70237983.png)

---

## 5. How It Works

DEBUG's default enablement typically differs sharply between development and production environments.

1. A local development environment commonly enables DEBUG by default for easy visibility
2. A production environment typically disables DEBUG by default to control volume
3. A DEBUG statement in disabled production code is simply suppressed with no output
4. The same statement in a development environment produces full detailed output

![DEBUG enabled by default in a development environment while disabled by default in a production environment](../images/spring-boot-microservices-a-to-z-debug/1788102041141-228566634.png)

---

## 6. Architecture & Components

DEBUG integrates directly with the level configuration mechanisms.

- The log level hierarchy placing DEBUG below INFO
- Per package overrides for scoping DEBUG narrowly
- The runtime adjustable loggers endpoint
- SLF4J's isDebugEnabled guard already available for expensive statement construction

| Environment | Typical DEBUG Default |
|---|---|
| Local development | Often enabled for easy visibility |
| Production | Typically disabled to control volume |

---

## 7. Setup & Configuration

Enabling DEBUG for a specific package uses the same per package configuration.

**yaml**

```yaml
logging: level: com.example.service.OrderService: DEBUG
```

This enables detailed DEBUG output specifically for OrderService while leaving the rest of the application at its default level.

---

## 8. Basic Implementation

A basic DEBUG statement traces an intermediate calculation value.

**java**

```java
log.debug("Calculated discount rate {} for order {}", discountRate, orderId);
```

This statement provides fine grained visibility into a specific calculation without adding noise at the production default level.

---

## 9. Advanced Concepts

Guarding expensive statement construction and combining DEBUG with narrow scoping both matter for using this level well.

### 9.1 Guarding Expensive Construction

**java**

```java
if (log.isDebugEnabled()) { log.debug("Full order snapshot: {}", buildExpensiveOrderSnapshot(order));
}
```

This guard avoids paying the cost of building an expensive snapshot when DEBUG is disabled which parameterized logging earlier helps with but does not fully solve for expensive argument construction.

### 9.2 Combining With Narrow Package Scoping

Enabling DEBUG only for the specific package under active investigation rather than the entire application keeps output focused and manageable.

![Expensive string construction guarded by an isDebugEnabled check so it is skipped entirely when DEBUG is disabled](../images/spring-boot-microservices-a-to-z-debug/1788102041706-746366093.png)

---

## 10. Practical / Real-World Usage

Tracing an order calculation bug shows DEBUG delivering exactly the detail needed to find a root cause.

- A bug is reported in the order total calculation logic
- DEBUG is enabled locally specifically for OrderService
- Every intermediate calculation value becomes visible in the logs
- The exact step producing the incorrect result is identified quickly

![A reported bug investigated by enabling DEBUG locally for OrderService revealing every intermediate calculation value](../images/spring-boot-microservices-a-to-z-debug/1788102042271-732844858.png)

---

## 11. Error Handling & Troubleshooting

Most DEBUG related problems come from leaving it enabled too broadly or forgetting to disable it afterward.

| Problem | Likely Cause | Fix |
|---|---|---|
| Production log volume grows unexpectedly large | DEBUG was left enabled broadly rather than scoped narrowly and temporarily | Restrict DEBUG to the specific package under investigation |
| A DEBUG statement never appears despite being reached | The relevant package's threshold is still set above DEBUG | Verify the exact package level configuration matches the intended scope |
| Expensive DEBUG statement construction slows the application | No guard was used and construction always runs regardless of the enabled level | Guard expensive construction with isDebugEnabled as shown earlier |
| DEBUG output overwhelms the search for a specific issue | DEBUG was enabled application wide rather than for one specific package | Narrow the scope to exactly the package relevant to the investigation |

> **Note**
> 
> Always scope DEBUG narrowly to the specific package under investigation. Enabling it broadly across an entire busy application quickly becomes overwhelming.

---

## 12. Testing Performance & Security

### Testing

Verify DEBUG statements capture the intended diagnostic detail by temporarily enabling that level in a test environment.

### Performance

Guard expensive DEBUG statement construction with isDebugEnabled to avoid unnecessary cost when the level is disabled.

### Security

DEBUG's fine grained detail can easily capture sensitive data unintentionally which the dedicated sensitive data topic later in this module addresses directly.

---

## 13. Best Practices

- Reserve DEBUG for genuine development and active troubleshooting needs
- Keep DEBUG disabled by default in production
- Scope temporary DEBUG activation narrowly to the relevant package
- Guard expensive statement construction with isDebugEnabled
- Review DEBUG statements for accidentally capturing sensitive data

### Key Takeaway

1. DEBUG captures fine grained detail useful for development and troubleshooting
2. It is typically disabled by default in production to control volume
3. Common uses include variable values method tracing and decision branches
4. Narrow scoping and guarded construction keep DEBUG usage manageable

