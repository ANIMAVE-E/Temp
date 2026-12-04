# Logging

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-logging-m41

*Logging is the running record a Spring Boot application writes describing what it did and when it did it.*

![An event happening leading to a log statement being written and shipped as a log line](../images/spring-boot-microservices-a-to-z-logging-m41/1788694577498-241654232.png)

---

## 1. What is Logging?

Spring Boot uses Logback as its default logging implementation behind the SLF4J facade.

Every log line carries a level such as DEBUG INFO WARN or ERROR describing its importance.

Production logging needs to be structured and consistent so it can be searched and correlated later.

This connects directly to production configuration covered earlier in this module since logging levels are one of the first things that change between environments.

It also sets up the tracing topic covered later in this module which correlates log lines across services.

> 💡 **Definition**
> 
> Logging is the practice of writing timestamped leveled messages that record what a Spring Boot application did while it was running.

---

## 2. Why Logging Matters

A production incident without good logs turns into pure guesswork.

Clear structured logs let an engineer reconstruct exactly what happened without needing to reproduce the problem.

### What Logging Provides

- A durable record of application behavior over time
- A way to distinguish severity through log levels
- A foundation for searching and correlating events across many instances
- Early warning of problems through WARN and ERROR level messages

---

## 3. Analogy: A Ship's Captain Logbook

Think of application logging like a ship captain recording every notable event during a voyage.

> 💡 **Analogy**
> 
> A ship's captain keeps a logbook noting the time the weather and any notable event throughout a voyage. Routine entries record the ordinary passage of each day while urgent entries flag a storm or a mechanical failure the moment it happens. Months later that logbook lets anyone reconstruct exactly what occurred and when. Application logging serves that same purpose for a running service noting routine events at a low level and flagging real trouble clearly.

![A voyage event leading to a logbook entry that becomes a preserved record](../images/spring-boot-microservices-a-to-z-logging-m41/1788694578078-541686994.png)

---

## 4. Core Concepts

A handful of ideas shape how logging behaves in a Spring Boot application.

### 4.1 Log Levels

TRACE DEBUG INFO WARN and ERROR form an increasing scale of severity that logging.level properties control per package.

### 4.2 SLF4J And Logback

Application code logs against the SLF4J facade while Logback does the actual work of formatting and writing output underneath it.

### 4.3 Structured Logging

Recent Spring Boot versions support writing logs directly as structured JSON through logging.structured.format properties instead of plain text lines.

### 4.4 MDC And Correlation

The Mapped Diagnostic Context lets a request identifier attach to every log line produced while handling that request.

---

## 5. How It Works

A single log statement passes through a short pipeline before it reaches its destination.

1. Application code calls a logger method such as log.info with a message
2. SLF4J routes that call to the configured Logback implementation
3. Logback checks whether the configured level for that package allows the message through
4. If allowed the message is formatted according to the configured pattern or structured format
5. The formatted line is written to console a file or both depending on configuration

---

## 6. Architecture & Components

Several pieces work together to turn a single log call into a usable production record.

- SLF4J as the logging facade application code depends on
- Logback as the default underlying implementation
- logback-spring.xml or property based configuration controlling format and destination
- A log shipping agent forwarding output to a centralized log platform

| Level | Typical Use | Production Default |
|---|---|---|
| DEBUG | Detailed internal flow useful during development | Usually disabled |
| INFO | Notable application events worth recording normally | Usually enabled |
| WARN | A recoverable but concerning condition | Always enabled |
| ERROR | A failure that needs attention | Always enabled |

---

## 7. Setup & Configuration

Log levels and structured output can both be controlled entirely through properties.

**yaml**

```yaml
logging:
  level:
    root: WARN
    com.example.orders: INFO
  structured:
    format:
      console: ecs
  pattern:
    correlation: "[%X{traceId}] "
```

---

## 8. Basic Implementation

A service class logs its notable events at appropriate levels.

**java**

```java
@Service
public class OrderService {

    private static final Logger log = LoggerFactory.getLogger(OrderService.class);

    public void placeOrder(String orderId) {
        log.info("Placing order {}", orderId);
        try {
            // order processing logic
        } catch (PaymentException ex) {
            log.error("Payment failed for order {}", orderId, ex);
            throw ex;
        }
    }
}
```

This gives a clear trail of every order placement attempt and highlights failures with the full exception detail attached.

---

## 9. Advanced Concepts

Two refinements matter once logging needs to hold up in a busy production environment.

### 9.1 Correlation Across Requests

Placing a request id into MDC at the start of request handling lets every log line for that request be grouped together later even across a busy service.

### 9.2 Avoiding Sensitive Data

Logging a full request body or a raw credential is a common and dangerous mistake. Sensitive fields should be masked or excluded entirely before a message is logged.

---

## 10. Practical / Real-World Usage

A support team investigates a customer complaint using nothing but the application logs.

- The customer reports an order that appears stuck
- An engineer searches the centralized log platform for that order id
- Every log line from every service touching that order appears together
- The root cause turns out to be a WARN level message logged an hour earlier about a slow payment gateway

---

## 11. Error Handling & Troubleshooting

Logging problems tend to either drown useful signal in noise or hide it entirely.

| Problem | Likely Cause | Fix |
|---|---|---|
| Production logs are far too noisy | DEBUG level was left enabled broadly | Set root and package levels appropriately for production |
| An incident cannot be traced across services | No correlation id is being logged consistently | Add a request id to MDC and include it in the log pattern |
| Sensitive data appears in log output | Full objects are logged without masking sensitive fields | Exclude or mask sensitive fields before logging any request payload |

> **Note**
> 
> A log message with no context beyond a bare error string is nearly useless during an incident. Always include the identifier that lets someone trace the surrounding events.

---

## 12. Testing Performance & Security

### Testing

Capture log output in a test using a list appender to assert that a specific warning or error was actually logged.

### Performance

Logging at DEBUG or TRACE level in a hot path can noticeably slow down a busy service so guard expensive log statements appropriately.

### Security

Never log raw passwords tokens or full payment details even at DEBUG level since debug logging sometimes gets enabled temporarily in production.

---

## 13. Best Practices

- Keep production log levels at INFO or higher for most packages
- Attach a correlation identifier to every request through MDC
- Mask or exclude sensitive fields before logging any payload
- Prefer structured logging output once a centralized log platform is in place
- Log enough context around an error to make it actionable without reproducing the issue

### Key Takeaway

1. Logging is the durable record of what a running application actually did
2. SLF4J and Logback together handle the mechanics behind every log call
3. Correlation identifiers make logs from many services usable together
4. Careful level tuning and sensitive data handling keep logging safe and useful in production

