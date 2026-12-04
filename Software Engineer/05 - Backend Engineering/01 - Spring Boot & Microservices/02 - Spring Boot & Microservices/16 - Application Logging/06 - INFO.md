# INFO

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-info

*INFO is the log level reserved for routine operational events worth recording without drowning the log in noise.*

![A meaningful application event producing a routine operational record through an INFO level statement](../images/spring-boot-microservices-a-to-z-info/1788102115169-604538201.png)

---

## 1. What is INFO?

INFO sits directly above DEBUG in the severity hierarchy and records routine events worth knowing about during normal operation.

It captures meaningful milestones rather than every internal detail that DEBUG would capture.

INFO is typically the default threshold in production giving visibility into normal operation without excessive volume.

Choosing INFO correctly means picking events an operator would want to see during normal operation.

> 💡 **Definition**
> 
> INFO is the log level recording routine operational events worth knowing about during normal application operation typically the production default threshold.

---

## 2. Why INFO Matters

A production system running quietly still needs some visibility into what it is doing.

INFO provides that baseline visibility without the overwhelming volume that DEBUG would produce.

### What INFO Provides

- A running record of meaningful application milestones
- Confidence that a service started up and configured itself correctly
- Enough context to reconstruct the normal sequence of business events
- A manageable volume suitable for the default production threshold

---

## 3. Analogy: A Ship Captain Daily Log

Think of INFO like a ship captain's daily log entry recording that the port was departed on schedule and the course was changed as planned rather than recording every single wave the ship encountered.

> 💡 **Analogy**
> 
> A captain does not record every wave or gust of wind in the daily log. Only meaningful milestones like departures course changes and arrivals earn an entry. INFO level logging plays that exact same role recording meaningful application events rather than every internal detail.

![A ship captain daily log recording meaningful voyage milestones like port departure and course changes](../images/spring-boot-microservices-a-to-z-info/1788102115754-819188095.png)

---

## 4. Core Concepts

A few recurring patterns cover most genuine INFO level use cases.

### 4.1 Application Startup

Recording that the application started successfully and is ready to serve traffic gives an operator immediate confidence.

### 4.2 Business Milestones

Recording meaningful business events such as an order being placed or a payment completing gives visibility into normal operation.

### 4.3 Configuration Loaded

Recording that configuration loaded successfully helps confirm the application started with the expected settings.

![Typical INFO use cases including application startup business milestones and configuration loaded](../images/spring-boot-microservices-a-to-z-info/1788102116320-641883485.png)

---

## 5. How It Works

INFO's role as the typical production default threshold shapes exactly what gets recorded.

1. The production threshold is commonly set to INFO by default
2. INFO WARN and ERROR statements are all recorded at this threshold
3. DEBUG statements remain suppressed unless explicitly enabled as covered in the previous topic
4. This balance keeps production logs informative without excessive volume

![A typical production default threshold recording INFO WARN and ERROR while DEBUG remains suppressed](../images/spring-boot-microservices-a-to-z-info/1788102116870-249132549.png)

---

## 6. Architecture & Components

INFO integrates with the same level configuration mechanisms for DEBUG.

- The log level hierarchy placing INFO above DEBUG
- Per package overrides for adjusting individual components
- The runtime adjustable loggers endpoint in an earlier module
- Appenders in the Logback topic that route INFO output to console or file

| Level | Typical Production Default |
|---|---|
| DEBUG | Suppressed unless explicitly enabled |
| INFO | Recorded as the common default threshold |

---

## 7. Setup & Configuration

Setting the root threshold to INFO uses the same configuration style for DEBUG.

**yaml**

```yaml
logging: level: root: INFO
```

This sets INFO as the baseline threshold across the application unless a specific package overrides it.

---

## 8. Basic Implementation

A basic INFO statement records a meaningful business event.

**java**

```java
log.info("Order {} placed successfully for customer {}", orderId, customerId);
```

This statement records a meaningful milestone that an operator would want visible during normal operation.

---

## 9. Advanced Concepts

Avoiding overuse and keeping INFO statements meaningful both matter for keeping this level useful.

### 9.1 Avoiding INFO Overuse

Logging at INFO inside a tight loop or for every minor internal step quickly buries meaningful events in noise.

### 9.2 Keeping Statements Meaningful

Each INFO statement should represent something an operator would want to know rather than routine internal bookkeeping.

![Logging inside a tight loop at INFO causing log volume to grow rapidly and burying meaningful signal in noise](../images/spring-boot-microservices-a-to-z-info/1788102117420-277659400.png)

---

## 10. Practical / Real-World Usage

A service startup sequence shows INFO delivering exactly the milestone visibility an operator needs.

- The order service begins its startup sequence
- INFO statements record configuration loaded and ready to serve traffic
- An operator watching the logs confirms a healthy startup
- No DEBUG level detail is needed for this routine confirmation

![An order service starting up with INFO statements recording key milestones giving an operator confidence in a healthy startup](../images/spring-boot-microservices-a-to-z-info/1788102118004-117979217.png)

---

## 11. Error Handling & Troubleshooting

Most INFO related problems come from either overusing it or under using it.

| Problem | Likely Cause | Fix |
|---|---|---|
| Production logs grow noisy and hard to scan | Too many routine internal steps logged at INFO | Move internal bookkeeping detail down to DEBUG |
| A meaningful business event is missing from the logs | The event was never logged or was logged below the INFO threshold | Add an explicit INFO statement for that meaningful milestone |
| Startup confirmation is unclear from the logs | No INFO statement marks successful startup completion | Add a clear INFO statement once startup finishes successfully |
| INFO statements are hard to correlate across a request | No shared identifier links related INFO statements together | Use the correlation approach covered later in this module |

> **Note**
> 
> Keep INFO reserved for meaningful events. Overusing it for routine internal steps defeats its purpose as a manageable production default.

---

## 12. Testing Performance & Security

### Testing

Verify INFO statements appear for the meaningful events they are meant to record during normal operation.

### Performance

INFO's moderate volume is generally not a performance concern but avoid placing it inside tight loops as shown earlier.

### Security

Even routine INFO statements can accidentally capture sensitive data which the dedicated sensitive data topic later in this module addresses directly.

---

## 13. Best Practices

- Reserve INFO for meaningful operational events
- Keep INFO as the sensible production default threshold
- Avoid placing INFO statements inside tight loops
- Record startup completion and key business milestones at INFO
- Review INFO statements for accidentally capturing sensitive data

### Key Takeaway

1. INFO records routine operational events worth knowing about
2. It is typically the sensible default threshold in production
3. Common uses include startup completion business milestones and configuration loaded
4. Meaningful selective use keeps INFO manageable and informative

