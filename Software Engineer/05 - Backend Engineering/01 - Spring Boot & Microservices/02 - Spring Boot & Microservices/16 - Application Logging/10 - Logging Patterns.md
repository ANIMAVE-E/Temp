# Logging Patterns

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-logging-patterns

*Logging patterns are the recurring conventions that keep log output consistent readable and free of duplicate noisy entries across an entire codebase.*

![Inconsistent ad hoc logging becoming a recurring logging pattern producing predictable consistent output](../images/spring-boot-microservices-a-to-z-logging-patterns/1788104274163-676743580.png)

---

## 1. What are Logging Patterns?

Logging patterns are established conventions for where what and how to log rather than leaving every developer to improvise independently.

They build directly on the levels across DEBUG INFO WARN and ERROR earlier in this module.

Consistent patterns matter even more once logs are structured as covered in the previous topic since structure alone does not guarantee consistency.

A shared set of patterns across a team keeps logs equally useful regardless of which developer wrote a given piece of code.

> 💡 **Definition**
> 
> Logging patterns are the established team wide conventions for where and how logging happens keeping output consistent predictable and free of duplication.

---

## 2. Why Logging Patterns Matter

Without shared patterns every developer logs differently and the resulting output becomes unpredictable and hard to trust.

Consistent patterns make logs equally readable regardless of which part of the codebase produced them.

### What Logging Patterns Provide

- A predictable consistent shape to log output across the codebase
- Fewer duplicate or missing log entries for the same event
- Lower runtime overhead through guarded and parameterized statements
- A foundation that pairs naturally with structured logging

---

## 3. Analogy: A Restaurant Kitchen Recipe

Think of logging patterns like a standard recipe followed by every cook in a restaurant kitchen producing a consistent dish every time rather than each cook improvising their own version.

> 💡 **Analogy**
> 
> A kitchen where every cook improvises produces a wildly inconsistent dish depending on who is cooking. A shared standard recipe produces the same reliable result every time. Logging patterns play that exact same role across a development team.

![A restaurant kitchen comparing cooks improvising independently to all cooks following a standard recipe for a consistent dish](../images/spring-boot-microservices-a-to-z-logging-patterns/1788104275108-395179471.png)

---

## 4. Core Concepts

A few patterns recur across nearly every well maintained codebase.

### 4.1 Log Once At The Boundary

Logging once at a clear entry or exit boundary such as a controller keeps the trail clean rather than scattering entries across every internal method.

### 4.2 Parameterized Message Templates

Using a message template with placeholders rather than string concatenation avoids building the message unless the level is enabled.

### 4.3 Guarded Expensive Log Statements

Checking whether a level is enabled before building an expensive argument avoids wasted work when that level is disabled.

![Common logging patterns including log once at the boundary parameterized message templates and guarded expensive log statements](../images/spring-boot-microservices-a-to-z-logging-patterns/1788104275825-270089096.png)

---

## 5. How It Works

The log and rethrow anti pattern shows exactly why a shared convention matters.

1. An exception is caught deep in the call stack
2. It gets logged at that point and then rethrown up the stack
3. It gets logged again once it reaches the boundary
4. The result is duplicate noisy entries describing the exact same single failure

![An exception caught deep in the call stack logged and rethrown then logged again at the boundary producing duplicate noisy entries](../images/spring-boot-microservices-a-to-z-logging-patterns/1788104276571-921363568.png)

---

## 6. Architecture & Components

Logging patterns tie together several mechanisms or covered later in this module.

- The severity levels across DEBUG INFO WARN and ERROR
- Structured fields
- MDC covered in the next topic supplying shared contextual fields
- Global exception handlers that naturally implement the boundary logging pattern

| Pattern | Benefit |
|---|---|
| Log once at the boundary | Avoids duplicate entries for one failure |
| Parameterized messages | Avoids wasted string building when disabled |
| Guarded expensive statements | Avoids wasted computation when disabled |

---

## 7. Setup & Configuration

No special configuration is required beyond the level configuration earlier in this module.

**yaml**

```yaml
logging: level: root: INFO
```

Logging patterns are a coding convention layered on top of this existing configuration rather than a separate configuration mechanism.

---

## 8. Basic Implementation

A parameterized log statement avoids building the message string unless the level is enabled.

**java**

```java
log.debug("Computed discount {} for order {}", discount, orderId);
```

The placeholder arguments are only formatted into the final string when DEBUG is enabled avoiding wasted work otherwise.

---

## 9. Advanced Concepts

Guarding expensive log arguments takes the parameterized pattern one step further.

### 9.1 Guarding Expensive Arguments

When building a log argument itself requires real computation checking the level first avoids that computation entirely when the level is disabled.

**java**

```java
if (log.isDebugEnabled()) { log.debug("Order snapshot {}", buildExpensiveSnapshot(order));
}
```

### 9.2 Avoiding The Log And Rethrow Anti Pattern

Catching an exception only to log it and immediately rethrow it produces duplicate entries as shown earlier and should be avoided in favor of a single boundary log.

![String concatenation always evaluated even when the level is disabled compared to a parameterized form only evaluated when the level is enabled](../images/spring-boot-microservices-a-to-z-logging-patterns/1788104277252-922748597.png)

---

## 10. Practical / Real-World Usage

A controller boundary shows the log once pattern delivering a clean readable trail.

- An incoming request arrives at the controller boundary
- A single log entry records the request at entry and another at exit
- Internal service and repository calls stay silent unless something fails
- The resulting trail stays clean and easy to follow end to end

![An incoming request logged once at the controller entry and exit boundary while internal calls stay silent for a clean readable trail](../images/spring-boot-microservices-a-to-z-logging-patterns/1788104277869-458539658.png)

---

## 11. Error Handling & Troubleshooting

Most logging pattern problems come from duplicate entries or inconsistent conventions across a team.

| Problem | Likely Cause | Fix |
|---|---|---|
| The same failure appears many times in the logs | The log and rethrow anti pattern was used at multiple layers | Log once at a clear boundary as covered earlier |
| Logs are inconsistent across different parts of the codebase | No shared team convention exists | Document and enforce the patterns covered in this topic |
| DEBUG logging causes a noticeable performance hit | Expensive arguments are built without a guard check | Guard expensive statements as shown earlier |
| A meaningful event is missing from the trail | No boundary log exists for that entry point | Add a boundary log as covered earlier in this topic |

> **Note**
> 
> Log once at the point with the most context rather than at every layer an exception passes through. This single habit eliminates most duplicate log noise.

---

## 12. Testing Performance & Security

### Testing

Review log output during testing to confirm no duplicate entries appear for the same underlying event.

### Performance

Parameterized and guarded statements as covered earlier keep logging overhead low even at high volume.

### Security

Consistent patterns make it easier to enforce the sensitive data rules covered in a later topic across the entire codebase uniformly.

---

## 13. Best Practices

- Log once at a clear boundary rather than at every layer
- Always use parameterized message templates over string concatenation
- Guard expensive log arguments with a level check
- Avoid the log and rethrow anti pattern
- Document shared logging conventions for the whole team to follow

### Key Takeaway

1. Logging patterns are shared conventions that keep log output consistent
2. Logging once at a clear boundary avoids duplicate noisy entries
3. Parameterized and guarded statements keep logging overhead low
4. Shared patterns pair naturally with the structured logging covered earlier

