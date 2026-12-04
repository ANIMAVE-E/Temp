# Application Metrics

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-application-metrics-m16

*Application metrics turn repeated events into compact numeric time series giving an instant at a glance view of a system's behavior that raw logs alone cannot provide efficiently.*

![A raw application event happening repeatedly aggregated into a numeric metric shown as a trend on a dashboard](../images/spring-boot-microservices-a-to-z-application-metrics-m16/1788104969177-975421294.png)

---

## 1. What are Application Metrics?

Application metrics are numeric measurements collected over time such as a count of requests a current queue depth or the duration of an operation.

This is distinct from the Application Metrics coverage in the actuator module earlier which focused on the metrics endpoint exposed by Actuator. Here the focus shifts to the underlying concept of what a metric is before the next topic introduces Micrometer as the concrete library that implements it.

Unlike a log entry which records full detail about one specific event a metric aggregates many events into a single evolving number.

This aggregation is exactly what makes metrics scale so well even under very high traffic volume.

> 💡 **Definition**
> 
> Application metrics are numeric time series measurements that aggregate many events into compact evolving values suitable for dashboards and alerting.

---

## 2. Why Application Metrics Matter

Reading through thousands of individual log lines to understand a general trend is slow and impractical.

A single metric can summarize millions of underlying events into one number that instantly shows the current state.

### What Application Metrics Provide

- An instant at a glance summary of system behavior over time
- Storage that stays compact regardless of how much underlying traffic occurred
- A natural foundation for dashboards and automated alerting
- A complement to the detailed logs

---

## 3. Analogy: A Car Dashboard Versus A Glovebox Of Receipts

Think of application metrics like a car's speed gauge showing the current value instantly at a glance rather than digging through a glovebox full of detailed fuel receipts to reconstruct the same information.

> 💡 **Analogy**
> 
> The glovebox receipts hold complete detail about every single fill up just like logs hold complete detail about every single event. The speed gauge gives an instant summary without needing to dig through anything. Metrics play that exact same instant summary role for a running application.

![A car dashboard speed gauge showing current value instantly compared to a glovebox full of detailed fuel receipts](../images/spring-boot-microservices-a-to-z-application-metrics-m16/1788104969739-899697529.png)

---

## 4. Core Concepts

Nearly every metric fits into one of a small number of core types.

### 4.1 Counter

A counter only ever increases such as a running total of requests handled since startup.

### 4.2 Gauge

A gauge can move up or down such as the current number of active connections.

### 4.3 Timer

A timer measures how long an operation took typically summarized as an average or a percentile.

![Core metric types including counter only ever increases gauge moves up or down and timer measures duration](../images/spring-boot-microservices-a-to-z-application-metrics-m16/1788104970328-32508623.png)

---

## 5. How It Works

A metric is updated in memory continuously rather than writing a new entry for every single occurrence.

1. The same kind of event happens many times during normal operation
2. A number is incremented in memory rather than logging each individual occurrence
3. The current value is scraped or exported periodically
4. The resulting trend becomes visible over time on a dashboard

![The same kind of event happening many times with a number incremented in memory then scraped periodically to show a trend over time](../images/spring-boot-microservices-a-to-z-application-metrics-m16/1788104971029-463009428.png)

---

## 6. Architecture & Components

Metrics complement rather than replace the logging concepts.

- Micrometer covered in the next topic providing the concrete implementation
- Counters gauges and timers covered as dedicated topics later in this module
- The Actuator metrics endpoint exposing collected values
- Dashboards and alerting systems that consume metrics rather than raw logs

| Signal | Best For |
|---|---|
| Logs | Detailed investigation of one specific event |
| Metrics | Trends and alerting across huge volumes of events |

---

## 7. Setup & Configuration

Metrics collection is typically enabled through Actuator earlier in this course.

**yaml**

```yaml
management: endpoints: web: exposure: include: metrics
```

This exposes the metrics endpoint making collected values available for scraping or direct inspection.

---

## 8. Basic Implementation

A simple example shows a counter conceptually before Micrometer's actual API is introduced in the next topic.

**java**

```java
long ordersPlaced = 0; void onOrderPlaced() { ordersPlaced++;
}
```

This simplified example captures the core idea of a counter before the next topic replaces it with the real Micrometer API used across Spring Boot applications.

---

## 9. Advanced Concepts

The contrast between logs and metrics becomes clearer at high traffic volume.

### 9.1 Aggregation At Scale

Logging every single event as produces storage that grows with traffic while a metric aggregates millions of events into one compact number.

### 9.2 Complementary Rather Than Competing

Metrics and logs are complementary. A metric shows that something is wrong while the correlation identifiers help find the specific logs explaining why.

![Logs recording full detail per event compared to metrics aggregating millions of events into one number with storage staying small regardless of traffic](../images/spring-boot-microservices-a-to-z-application-metrics-m16/1788104971607-853953200.png)

---

## 10. Practical / Real-World Usage

A checkout traffic spike shows exactly how a metric delivers instant awareness.

- Checkout traffic suddenly spikes during a promotional event
- A request counter metric rises sharply and immediately
- A dashboard alert notifies the team instantly without anyone searching logs
- The team then dives into correlated logs to investigate further if needed

![Checkout traffic suddenly spiking with a request counter metric rising sharply and a dashboard alert notifying the team instantly](../images/spring-boot-microservices-a-to-z-application-metrics-m16/1788104972207-465053660.png)

---

## 11. Error Handling & Troubleshooting

Most application metrics problems come from confusing metrics with logs or misusing a metric type.

| Problem | Likely Cause | Fix |
|---|---|---|
| A metric never decreases when it logically should | A gauge was implemented as a counter by mistake | Use the correct metric type as covered in the core concepts section |
| Metrics storage grows unexpectedly large | Too many unique label combinations create excessive distinct series | Keep label values low cardinality rather than unique per request |
| A trend cannot be explained from metrics alone | Metrics intentionally discard individual event detail | Use correlated logs for detailed investigation |
| Dashboards show stale values | The scrape interval is too long for the need at hand | Adjust the scrape interval appropriate to the use case |

> **Note**
> 
> Metrics and logs answer different questions. A metric tells you something changed while a correlated log tells you exactly why it changed.

---

## 12. Testing Performance & Security

### Testing

Verify that a metric's value changes correctly in response to the events it is meant to track.

### Performance

Updating an in memory metric is extremely lightweight making metrics far cheaper at scale than logging every individual event.

### Security

Avoid using sensitive values as metric labels since label values often end up visible on shared dashboards.

---

## 13. Best Practices

- Choose the correct metric type for what is being measured
- Keep label values low cardinality to avoid excessive distinct series
- Use metrics for trends and alerting and logs for detailed investigation
- Build dashboards and alerts on metrics rather than parsing raw logs
- Avoid sensitive values in metric labels

### Key Takeaway

1. Application metrics aggregate many events into compact numeric time series
2. Counters gauges and timers are the core metric types covered next in this module
3. Metrics scale far better than logs for high volume trend visibility
4. Metrics and logs work together rather than replacing one another

