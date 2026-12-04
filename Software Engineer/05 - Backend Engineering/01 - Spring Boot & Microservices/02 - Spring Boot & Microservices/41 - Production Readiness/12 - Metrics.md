# Metrics

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-metrics

*Metrics are the numeric measurements a Spring Boot application continuously records about its own behavior.*

![An event occurring which Micrometer records as a value that becomes an exposed metric](../images/spring-boot-microservices-a-to-z-metrics/1788694578646-590685979.png)

---

## 1. What is Metrics?

Spring Boot uses Micrometer as its metrics facade the same way it uses SLF4J for logging.

A metric captures something countable or measurable such as request count or response time.

Micrometer exposes those measurements to monitoring systems like Prometheus through the Actuator.

Metrics complement the health checks covered earlier in this module by adding numeric trend data rather than a simple up or down status.

Together with logging and the tracing covered next metrics form one of the three foundational pillars of observability.

> 💡 **Definition**
> 
> A metric is a numeric measurement such as a count a duration or a gauge that Micrometer records and exposes for monitoring a Spring Boot application.

---

## 2. Why Metrics Matter

Logs describe individual events while metrics describe overall trends across thousands of events at once.

Without metrics a team can only react to problems that were already logged rather than watching for warning signs building up over time.

### What Metrics Provide

- Aggregated visibility across an entire fleet of instances at once
- Early warning through dashboards and alerts before a full outage happens
- A consistent way to compare behavior before and after a deployment
- Data that scales far better than reading through raw log lines

---

## 3. Analogy: A Car's Dashboard Gauges

Think of metrics like the gauges on a car's dashboard rather than the glovebox full of service receipts.

> 💡 **Analogy**
> 
> A car's dashboard does not show every mechanical event that ever happened inside the engine. Instead it shows a handful of live gauges such as speed fuel level and engine temperature. A driver glances at those gauges constantly and immediately notices when the temperature needle creeps toward the red zone. Metrics give a Spring Boot application that same kind of glanceable live signal instead of forcing anyone to read through detailed logs just to notice a trend.

![An engine running with a temperature gauge that lets the driver notice a trend](../images/spring-boot-microservices-a-to-z-metrics/1788694579227-583092753.png)

---

## 4. Core Concepts

Micrometer organizes every measurement around a small set of metric types.

### 4.1 Counter

A counter only ever goes up and tracks something like the total number of orders placed.

### 4.2 Timer

A timer records both how often an operation happens and how long each occurrence takes.

### 4.3 Gauge

A gauge reports a current value that can go up or down such as the number of active connections right now.

### 4.4 Tags

Tags attach dimensions like a status code or an endpoint name to a metric so it can be sliced and filtered later.

---

## 5. How It Works

Micrometer sits between application code and whatever monitoring backend actually stores the data.

1. Application code or Spring Boot's own instrumentation records a measurement through Micrometer
2. Micrometer stores that measurement against a MeterRegistry along with its tags
3. The Actuator exposes accumulated measurements at an endpoint such as /actuator/prometheus
4. A monitoring system scrapes that endpoint on a regular interval
5. Dashboards and alerts read from the monitoring system rather than the application directly

---

## 6. Architecture & Components

A handful of pieces cooperate to turn a raw event into a queryable metric.

- Micrometer as the vendor neutral metrics facade
- A MeterRegistry implementation such as PrometheusMeterRegistry
- The Actuator endpoint exposing accumulated metrics for scraping
- A monitoring backend like Prometheus storing and querying the data over time

| Metric Type | Question It Answers | Example |
|---|---|---|
| Counter | How many times did this happen | Total orders placed |
| Timer | How long did this take and how often | Checkout request duration |
| Gauge | What is the current value right now | Active database connections |

---

## 7. Setup & Configuration

Exposing metrics for Prometheus requires adding the dependency and enabling the endpoint.

**yaml**

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics,prometheus
  metrics:
    tags:
      application: order-service
    export:
      prometheus:
        enabled: true
```

---

## 8. Basic Implementation

A service can record a custom counter and timer around a specific business operation.

**java**

```java
@Service
public class OrderService {

    private final Counter ordersPlaced;
    private final Timer checkoutTimer;

    public OrderService(MeterRegistry registry) {
        this.ordersPlaced = Counter.builder("orders.placed").register(registry);
        this.checkoutTimer = Timer.builder("orders.checkout.duration").register(registry);
    }

    public void placeOrder(String orderId) {
        checkoutTimer.record(() -> {
            // checkout processing logic
        });
        ordersPlaced.increment();
    }
}
```

Both measurements now appear automatically at the metrics endpoint alongside every other registered metric.

---

## 9. Advanced Concepts

Two refinements matter once metrics need to hold up at real production scale.

### 9.1 Tag Cardinality

Adding a high cardinality tag such as a raw user id can overwhelm a monitoring backend. Tags should stay limited to a bounded set of meaningful values.

### 9.2 The @Timed Annotation

Micrometer's @Timed annotation can wrap a method automatically without manually building a Timer bean for every single operation.

---

## 10. Practical / Real-World Usage

A team notices a slow creeping performance regression purely through metrics dashboards.

- A dashboard tracks checkout duration percentiles across every instance
- The ninety fifth percentile begins climbing steadily after a recent deployment
- An alert fires before any customer files a complaint
- The team rolls back the deployment and the metric returns to its normal baseline

---

## 11. Error Handling & Troubleshooting

Metrics problems usually come down to missing data or data that cannot scale in a monitoring backend.

| Problem | Likely Cause | Fix |
|---|---|---|
| No metrics appear at the endpoint | The prometheus endpoint was never added to the exposure list | Add prometheus to management.endpoints.web.exposure.include |
| The monitoring backend struggles under high cardinality | A tag carries an unbounded number of distinct values | Remove or bucket the high cardinality tag |
| A custom metric never shows expected values | The Counter or Timer bean was never actually invoked in code | Confirm the measurement call sits on the real execution path |

> **Note**
> 
> Treat tag cardinality with real caution. A single careless tag like a raw email address can silently overwhelm an entire monitoring backend.

---

## 12. Testing Performance & Security

### Testing

Use a SimpleMeterRegistry in a test to assert that a counter increments or a timer records the expected number of calls.

### Performance

Recording a metric is designed to be extremely cheap so it can sit safely on even the hottest code path without meaningful overhead.

### Security

Never expose the metrics endpoint publicly without authentication since it can reveal internal operational detail about the system.

---

## 13. Best Practices

- Prefer Counter Timer and Gauge over ad hoc manual measurement code
- Keep tag values bounded and low cardinality
- Expose metrics only to trusted internal monitoring infrastructure
- Build dashboards and alerts around metrics rather than only reacting to logs
- Name metrics consistently across services to make cross service dashboards easier

### Key Takeaway

1. Metrics capture numeric trends about an application's behavior over time
2. Micrometer provides a vendor neutral facade over the underlying monitoring backend
3. Counters timers and gauges cover the vast majority of real world measurement needs
4. Careful tag design keeps metrics useful without overwhelming the monitoring system

