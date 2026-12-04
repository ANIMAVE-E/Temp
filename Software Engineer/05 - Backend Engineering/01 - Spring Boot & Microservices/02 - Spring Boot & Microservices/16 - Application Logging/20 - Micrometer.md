# Micrometer

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-micrometer

*Micrometer is the facade library Spring Boot uses to record metrics letting application code stay independent of whichever specific metrics backend a team eventually chooses.*

![Application code recording a metric through the Micrometer facade API working with any metrics backend underneath](../images/spring-boot-microservices-a-to-z-micrometer/1788105043694-114992640.png)

---

## 1. What is Micrometer?

Micrometer is the concrete library that implements the application metrics concept.

It plays the same facade role for metrics that SLF4J plays for logging providing one consistent API regardless of the underlying backend.

Spring Boot auto configures Micrometer out of the box making a MeterRegistry immediately available in any Spring Boot application.

The counters gauges and timers already introduced conceptually in the previous topic are the actual meter types Micrometer exposes.

> 💡 **Definition**
> 
> Micrometer is the facade library Spring Boot uses to record metrics providing one consistent API regardless of which metrics backend ultimately receives the data.

---

## 2. Why Micrometer Matters

Different teams and different environments often prefer different metrics backends such as Prometheus or a commercial monitoring platform.

Without a facade every backend choice would require rewriting all the metrics recording code throughout the application.

### What Micrometer Provides

- One consistent API regardless of which backend ultimately receives the data
- Automatic configuration through Spring Boot with almost no setup required
- Freedom to switch or add backends without touching application code
- The concrete implementation of the metric types conceptually

---

## 3. Analogy: A Universal Power Adapter

Think of Micrometer like a universal power adapter that lets the exact same appliance work in any country's electrical socket rather than needing a different appliance for every country visited.

> 💡 **Analogy**
> 
> A traveler with a universal adapter can plug the same appliance into any country's socket without buying new equipment. Micrometer plays that exact same role letting the same application code work with any metrics backend underneath.

![A traveler with a universal power adapter working in both country A and country B sockets with the same appliance](../images/spring-boot-microservices-a-to-z-micrometer/1788105044323-506130864.png)

---

## 4. Core Concepts

A few core ideas define how Micrometer fits into a Spring Boot application.

### 4.1 MeterRegistry

The MeterRegistry is the central access point application code uses to create and update every meter.

### 4.2 Facade Over Many Backends

Micrometer supports many backends behind the same consistent facade API.

### 4.3 Auto Configured By Spring Boot

Spring Boot automatically configures a MeterRegistry bean requiring almost no manual setup to get started.

![Core Micrometer ideas including MeterRegistry as the central access point facade over many backends and auto configuration by Spring Boot](../images/spring-boot-microservices-a-to-z-micrometer/1788105044890-158012117.png)

---

## 5. How It Works

Application code interacts only with the facade while a backend specific exporter handles the actual format.

1. Application code calls the MeterRegistry to record a value
2. Micrometer records that value internally using its own meter types
3. A backend specific exporter reads the recorded values
4. The output format matches whichever backend was chosen for this application

![Application code calling the MeterRegistry with Micrometer recording the value internally and a backend exporter producing output matching the chosen backend](../images/spring-boot-microservices-a-to-z-micrometer/1788105045491-880003367.png)

---

## 6. Architecture & Components

Micrometer sits at the center of the metrics story for the rest of this module.

- The MeterRegistry bean available throughout the application
- Counters gauges and timers covered as dedicated topics right after this one
- The Actuator metrics endpoint exposing Micrometer data
- A backend specific dependency such as a Prometheus registry implementation

| Layer | Role |
|---|---|
| Application code | Calls the consistent Micrometer facade API |
| Micrometer | Records meters independent of any specific backend |
| Backend exporter | Formats and exposes data for one specific backend |

---

## 7. Setup & Configuration

Adding a backend specific registry dependency is usually all that is required.

**xml**

```xml
<dependency> <groupId>io.micrometer</groupId> <artifactId>micrometer-registry-prometheus</artifactId>
</dependency>
```

Adding this single dependency is enough for Spring Boot to auto configure a Prometheus compatible registry without any further manual wiring.

---

## 8. Basic Implementation

The MeterRegistry is injected directly wherever a metric needs to be recorded.

**java**

```java
@Autowired
private MeterRegistry registry; void onOrderPlaced() { registry.counter("orders.placed").increment();
}
```

This creates and increments a counter through the exact same facade API regardless of which backend is ultimately configured.

---

## 9. Advanced Concepts

The real payoff of the facade approach shows up when a backend choice changes later.

### 9.1 Switching Backends Later

Swapping the backend dependency alone lets a team change metrics backends entirely without touching any application code that calls the MeterRegistry.

### 9.2 The @Timed Annotation

Micrometer also provides an annotation based approach for timing methods declaratively rather than manually wrapping code with a timer.

![A team switching metrics backends with only the backend dependency swapped while application code stays completely unchanged](../images/spring-boot-microservices-a-to-z-micrometer/1788105046056-462555378.png)

---

## 10. Practical / Real-World Usage

An order service recording a counter shows the full Micrometer flow end to end.

- The order service runs in production handling real customer traffic
- Micrometer records a counter every time an order is placed
- A Prometheus compatible endpoint exposes the current counter value
- Prometheus scrapes that value periodically building a trend over time

![An order service running in production with Micrometer recording a counter for placed orders scraped periodically by Prometheus](../images/spring-boot-microservices-a-to-z-micrometer/1788105046623-735916992.png)

---

## 11. Error Handling & Troubleshooting

Most Micrometer related problems come from missing dependencies or naming inconsistencies.

| Problem | Likely Cause | Fix |
|---|---|---|
| No metrics appear at the expected endpoint | A backend specific registry dependency is missing | Add the appropriate registry dependency as shown earlier |
| A metric name looks inconsistent across the codebase | No shared naming convention was established | Adopt a consistent dot separated naming convention |
| Metric values seem to reset unexpectedly | The wrong meter type was used for the situation | Choose the correct meter type as covered in the core concepts section |
| Switching backends requires code changes | Application code called a backend specific API directly instead of the facade | Always go through the MeterRegistry facade as shown earlier |

> **Note**
> 
> Always interact with metrics through the MeterRegistry facade rather than any backend specific API. This is exactly what keeps a backend swap free of application code changes.

---

## 12. Testing Performance & Security

### Testing

Verify a meter's value changes as expected using a simple in memory registry during tests.

### Performance

Updating a Micrometer meter is an extremely lightweight in memory operation with negligible overhead.

### Security

Avoid using sensitive values as meter tags since tag values commonly end up visible on shared dashboards.

---

## 13. Best Practices

- Always interact with metrics through the MeterRegistry facade
- Adopt a consistent naming convention across every meter
- Choose the correct meter type for what is being measured
- Keep tag values low cardinality and free of sensitive data
- Let Spring Boot's auto configuration handle wiring rather than manual setup

### Key Takeaway

1. Micrometer is the facade library implementing the application metrics concept
2. It plays the same role for metrics that SLF4J plays for logging
3. The MeterRegistry is the single consistent entry point for recording every meter
4. Backend choice can change freely without touching application code

