# Resilience4j Metrics

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-resilience4j-metrics

*Resilience4j Metrics expose what is happening inside each module so operators can see state failure rates and counts without reading code every time they need to understand current behavior.*

![Resilience4j configuration covered how settings are organized while resilience4j metrics expose what is happening inside each module since operators can see state failure rates and counts without reading code](../images/spring-boot-microservices-a-to-z-resilience4j-metrics/1788280748603-396921450.png)

---

## 1. What are Resilience4j Metrics?

Each module exposes its own set of named metrics automatically.

Metrics integrate directly with Micrometer and Actuator.

Dashboards and alerts can be built directly on top of those metrics.

> 💡 **Definition**
> 
> Resilience4j metrics are the named measurements each module exposes automatically through Micrometer and Actuator letting operators build dashboards and alerts on top of real time resilience behavior.

---

## 2. Why Resilience4j Metrics Matter

Running resilience mechanisms with no visibility into their behavior leaves operators blind to when a breaker opens or retries spike.

Exposing metrics and building dashboards around them instead gives operators early warning before a problem becomes a full outage.

### What Resilience4j Metrics Provide

- Early warning signals before a small issue becomes a full outage
- Visibility into circuit breaker state without reading application logs
- A foundation for alerting on abnormal retry or rejection rates
- Consistent operational insight across every protected call on a platform

---

## 3. Analogy: A Factory Control Room

Picture a dashboard of gauges in a factory control room where operators read pressure and temperature without opening any machine and problems surface on the dashboard long before a visible breakdown.

> 💡 **Analogy**
> 
> A dashboard of gauges in a factory control room lets operators read pressure and temperature without opening any machine. Problems surface on the dashboard long before a visible breakdown happens on the floor. Resilience4j metrics surface problems for a service that same early way.

![A dashboard of gauges in a factory control room where operators read pressure and temperature without opening any machine and problems surface on the dashboard long before a visible breakdown](../images/spring-boot-microservices-a-to-z-resilience4j-metrics/1788280749193-644162988.png)

---

## 4. Core Concepts

A few core ideas define exactly how Resilience4j metrics work.

### 4.1 Automatic Per Module Metrics

Each module exposes its own set of named metrics automatically.

### 4.2 Micrometer And Actuator Integration

Metrics integrate directly with Micrometer and Actuator.

### 4.3 Dashboards And Alerts

Dashboards and alerts can be built directly on top of those metrics.

![Core resilience4j metrics ideas including each module exposes its own set of named metrics automatically metrics integrate directly with micrometer and actuator and dashboards and alerts can be built directly on top of those metrics](../images/spring-boot-microservices-a-to-z-resilience4j-metrics/1788280749763-516870888.png)

---

## 5. How It Works

Every protected call outcome flows through the metrics registry on its way to a monitoring dashboard.

1. A protected call runs through a retry or circuit breaker instance
2. Resilience4j records the outcome into its internal metrics registry
3. Micrometer exposes those metrics through the actuator endpoint
4. A monitoring system scrapes and visualizes them on a dashboard

![Protected call running through a retry or circuit breaker instance resilience4j recording the outcome into its internal metrics registry micrometer exposing those metrics through the actuator endpoint and a monitoring system scraping and visualizing them on a dashboard](../images/spring-boot-microservices-a-to-z-resilience4j-metrics/1788280750358-993326172.png)

---

## 6. Architecture & Components

Resilience4j metrics are built on top of the Micrometer instrumentation library already used across this course.

- Per module metrics such as circuit breaker state and failure rate
- Micrometer meter registries collecting those measurements
- The Actuator metrics endpoint exposing them over HTTP
- External monitoring systems scraping and rendering dashboards

| Operational Visibility | Tradeoff |
|---|---|
| Running resilience mechanisms with no visibility into their behavior | Leaves operators blind to when a breaker opens or retries spike |
| Exposing metrics and building dashboards around them instead | Gives operators early warning before a problem becomes a full outage |

---

## 7. Setup & Configuration

Exposing the metrics endpoint and enabling Resilience4j's Micrometer integration surfaces every module's measurements.

**yaml**

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,metrics
resilience4j:
  circuitbreaker:
    metrics:
      enabled: true
```

This exact configuration exposes circuit breaker metrics through the actuator metrics endpoint for any monitoring system to scrape.

---

## 8. Basic Implementation

Reading a specific metric programmatically is useful for custom dashboards or health checks.

**java**

```java
CircuitBreaker breaker = circuitBreakerRegistry.circuitBreaker("inventoryDatabase");
CircuitBreaker.Metrics metrics = breaker.getMetrics();
System.out.println("Failure rate: " + metrics.getFailureRate());
System.out.println("Successful calls: " + metrics.getNumberOfSuccessfulCalls());
```

This exact code reads live circuit breaker metrics directly from the registry for use in custom monitoring logic.

---

## 9. Advanced Concepts

Choosing no visibility versus exposed metrics dramatically affects how early a team detects a developing problem.

### 9.1 No Visibility

Running resilience mechanisms with no visibility into their behavior leaves operators blind to when a breaker opens or retries spike.

### 9.2 Exposed Metrics And Dashboards

Exposing metrics and building dashboards around them instead gives operators early warning before a problem becomes a full outage.

![Running resilience mechanisms with no visibility into their behavior leaving operators blind to when a breaker opens or retries spike compared to exposing metrics and building dashboards around them instead giving operators early warning before a problem becomes a full outage](../images/spring-boot-microservices-a-to-z-resilience4j-metrics/1788280750944-933343718.png)

---

## 10. Practical / Real-World Usage

A rising failure rate caught before an outage shows exactly how metrics deliver early warning.

- A dashboard shows the inventory database circuit breaker's failure rate climbing
- An alert fires before the breaker trips into the open state
- The on call engineer investigates minutes before customers notice anything
- The issue is resolved before it ever became a visible outage

![Dashboard showing the inventory database circuit breaker's failure rate climbing with an alert firing before the breaker trips into the open state so the on call engineer investigates minutes before customers notice anything](../images/spring-boot-microservices-a-to-z-resilience4j-metrics/1788280751566-898070092.png)

---

## 11. Error Handling & Troubleshooting

Most Resilience4j metrics issues trace back to metrics never being exposed or scraped in the first place.

| Problem | Likely Cause | Fix |
|---|---|---|
| Circuit breaker metrics never appear on a dashboard | The metrics actuator endpoint was never exposed | Include metrics in the exposed management endpoints |
| Metrics show stale or missing data | The monitoring system is not scraping the endpoint | Verify the monitoring system's scrape configuration and connectivity |
| Alerts never fire before an outage | No alert rules were built on top of the exposed metrics | Define alert thresholds based on real observed metric baselines |
| Metrics are inconsistent across instances | Only some instances had metrics enabled in their configuration | Enable metrics consistently across every instance and module |

> **Note**
> 
> Resilience4j metrics only deliver early warning value when they are exposed scraped and connected to real alert rules rather than left unused.

---

## 12. Testing Performance & Security

### Testing

Verify each module's metrics update correctly as calls succeed fail or trigger a state transition.

### Performance

Metrics collection adds negligible overhead since it simply records outcomes already being tracked internally.

### Security

The metrics endpoint should stay restricted to trusted monitoring systems since it can reveal internal operational patterns.

---

## 13. Best Practices

- Expose and scrape metrics for every resilience mechanism in production
- Build dashboards covering state failure rate and rejection counts
- Define alert thresholds based on real observed metric baselines
- Restrict the metrics endpoint to trusted internal monitoring systems
- Review dashboards regularly rather than only during an incident

### Key Takeaway

1. Resilience4j metrics expose real time behavior for every module
2. Micrometer and Actuator integration make metrics easy to collect
3. Dashboards and alerts built on metrics give operators early warning
4. This closes out Module 30 by making every resilience mechanism observable

