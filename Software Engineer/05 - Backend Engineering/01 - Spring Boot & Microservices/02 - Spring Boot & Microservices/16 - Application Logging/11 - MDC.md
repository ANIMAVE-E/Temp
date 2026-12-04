# MDC

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-mdc

*MDC lets a value be attached once to the current thread so every log statement on that thread automatically includes it without being passed explicitly to every call.*

![A thread local key value map where a value put into MDC once is automatically included by every log statement on that thread](../images/spring-boot-microservices-a-to-z-mdc/1788104349902-783369867.png)

---

## 1. What is MDC?

MDC stands for Mapped Diagnostic Context and is a thread local key value map provided by the logging framework in the Logback and SLF4J topics earlier in this module.

Once a value is placed into MDC every subsequent log statement on that same thread automatically includes it.

This avoids the tedious and error prone approach of passing the same context value as an explicit argument to every single log call.

MDC becomes the foundation for both correlation identifiers and request identifiers covered in the next two topics.

> 💡 **Definition**
> 
> MDC is a thread local key value map that once populated is automatically included by every log statement executed on that same thread.

---

## 2. Why MDC Matters

Passing the same context value manually to every log call across an entire request is tedious and easy to forget.

MDC solves this by attaching context once and letting the logging framework automatically include it everywhere.

### What MDC Provides

- Automatic inclusion of shared context without repeating arguments
- A natural way to tag every log statement within a single request
- The foundation for correlation identifiers covered in the next topic
- A clean pairing with the structured fields earlier

---

## 3. Analogy: A Visitor Name Badge

Think of MDC like a name badge attached once at the front desk of an office building so every room the visitor enters afterward already knows who they are without needing to reintroduce themselves.

> 💡 **Analogy**
> 
> A visitor without a badge has to reintroduce themselves in every single room they enter. A visitor with a badge attached once at the front desk is instantly recognized everywhere they go. MDC plays that exact same role for context flowing through log statements.

![A visitor at an office building given a name badge once at the front desk that every room afterward automatically shows](../images/spring-boot-microservices-a-to-z-mdc/1788104350545-613453204.png)

---

## 4. Core Concepts

MDC exposes a small set of operations covering nearly every use case.

### 4.1 Put A Key Value Pair

Placing a value into MDC under a given key makes it available to every subsequent log statement on the current thread.

### 4.2 Get A Value By Key

Reading a value back out by its key allows application code to inspect the current context when needed.

### 4.3 Clear The Entire Context

Clearing the entire context removes every key preventing stale values from leaking into unrelated work.

![Core MDC operations including put a key value pair get a value by key and clear the entire context](../images/spring-boot-microservices-a-to-z-mdc/1788104351171-438987273.png)

---

## 5. How It Works

A servlet filter is the most common place to populate MDC at the very start of request processing.

1. A servlet filter runs first before the controller receives the request
2. MDC is populated with request scoped context such as a user identifier
3. The controller and service code run normally without touching MDC directly
4. The Logback pattern automatically reads and includes the MDC values

![A servlet filter populating MDC before the controller runs with the log pattern automatically reading the MDC values](../images/spring-boot-microservices-a-to-z-mdc/1788104351784-947271243.png)

---

## 6. Architecture & Components

MDC integrates directly with the logging pipeline across earlier topics in this module.

- SLF4J exposing the MDC API used across the codebase
- Logback rendering MDC values through its pattern layout
- Servlet filters that populate MDC at the start of each request
- Structured JSON fields that MDC values naturally map onto

| Approach | Effort Per Log Call |
|---|---|
| Explicit argument every call | High and error prone |
| MDC populated once | None after the initial put |

---

## 7. Setup & Configuration

The Logback pattern needs a placeholder to render an MDC value in the output.

**xml**

```xml
<pattern>%d{ISO8601} [%thread] %-5level %logger{36} [userId=%X{userId}] - %msg%n</pattern>
```

The %X placeholder reads a specific key directly out of the MDC map for every log statement rendered through this pattern.

---

## 8. Basic Implementation

Populating MDC in a filter makes the value available for the rest of the request.

**java**

```java
MDC.put("userId", currentUserId);
try { filterChain.doFilter(request, response);
} finally { MDC.clear();
}
```

Every log statement executed while processing this request now automatically includes the userId without any extra argument.

---

## 9. Advanced Concepts

Thread pool reuse introduces a subtle risk that MDC usage must account for.

### 9.1 Stale Context Leaking Across Requests

Because application servers reuse threads from a pool a value left in MDC from one request can leak into the next request handled by that same thread.

### 9.2 Always Clear In A Finally Block

Clearing MDC in a finally block as shown in the basic implementation guarantees cleanup even when an exception occurs during request processing.

![A thread returned to the pool after a request risking stale MDC values leaking into the next request unless cleared in a finally block](../images/spring-boot-microservices-a-to-z-mdc/1788104352368-474598763.png)

---

## 10. Practical / Real-World Usage

A user identifier tagged through MDC shows the automatic tagging benefit directly.

- An HTTP request arrives and a filter identifies the current user
- The userId is put into MDC once at the start of the filter
- Every downstream log statement across controllers and services is automatically tagged
- No individual log call needs to pass the userId explicitly

![An incoming HTTP request with userId put into MDC by a filter and all downstream logs automatically tagged](../images/spring-boot-microservices-a-to-z-mdc/1788104352951-120842645.png)

---

## 11. Error Handling & Troubleshooting

Most MDC related problems come from stale values or missing cleanup.

| Problem | Likely Cause | Fix |
|---|---|---|
| A log entry shows the wrong userId | MDC was not cleared after the previous request on a reused thread | Always clear MDC in a finally block as shown earlier |
| MDC values are missing from log output | The log pattern lacks the placeholder for that key | Add the placeholder to the pattern as covered earlier |
| MDC values disappear inside an async task | MDC is thread local and does not automatically cross thread boundaries | Explicitly copy the needed values into the async thread |
| Memory grows slowly over time under load | MDC keys accumulate without ever being cleared | Clear the full context after each request as shown earlier |

> **Note**
> 
> MDC is thread local. It never automatically follows work handed off to a different thread such as an async task or a separate thread pool.

---

## 12. Testing Performance & Security

### Testing

Verify MDC values appear correctly in log output and are fully cleared once a request finishes.

### Performance

MDC operations are lightweight thread local map operations and add negligible overhead to request processing.

### Security

Avoid putting sensitive data such as raw passwords into MDC since it becomes part of every subsequent log entry automatically.

---

## 13. Best Practices

- Populate MDC as early as possible in request processing
- Always clear MDC in a finally block to prevent leaking across requests
- Never put sensitive data directly into MDC
- Explicitly propagate MDC values when handing work to another thread
- Keep MDC keys consistent across services for reliable correlation

### Key Takeaway

1. MDC is a thread local map automatically included in every log statement
2. It removes the need to pass shared context to every individual log call
3. It must always be cleared in a finally block to avoid leaking across requests
4. It forms the direct foundation for correlation identifiers covered next

