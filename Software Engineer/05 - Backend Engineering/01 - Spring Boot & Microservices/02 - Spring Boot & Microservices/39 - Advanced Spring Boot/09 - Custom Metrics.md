# Custom Metrics

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-custom-metrics-m39

*Custom metrics let an application record its own business specific numbers such as orders placed alongside the built in JVM and HTTP metrics Spring Boot already provides.*

![A business event recorded through MeterRegistry as a counter timer or gauge forwarded to a monitoring backend](../images/spring-boot-microservices-a-to-z-custom-metrics-m39/1788508229439-450540749.png)

---

## 1. What are Custom Metrics?

Custom metrics are application defined measurements registered through Micrometer's MeterRegistry.

They capture business specific numbers that generic infrastructure metrics never see.

Once registered they flow through the same pipeline as every built in metric to whatever monitoring backend is configured.

> 💡 **Definition**
> 
> Custom metrics are measurements an application registers itself through Micrometer's MeterRegistry to capture business specific behavior. A Counter tracks how many times something happened a Gauge tracks a current value and a Timer tracks how long an operation takes. Tags attach dimensions to a metric letting the same measurement be broken down by category during analysis.

---

## 2. Why Custom Metrics Matter

Built in metrics cover JVM memory and HTTP request counts but say nothing about orders placed or cache effectiveness.

Custom metrics fill that gap with numbers that reflect how the business is performing in real time.

### What Custom Metrics Enable

- Business dashboards showing real activity like orders placed or signups completed
- SLA tracking around a specific critical operation's execution time
- Early warning when a business metric like cache hit rate starts trending in the wrong direction
- Alerting rules built on numbers that matter to the business rather than only infrastructure health

---

## 3. Analogy: The Factory Production Counter

A factory floor already has standard gauges for temperature and pressure but still needs a custom counter tracking units produced.

> 💡 **Analogy**
> 
> A factory floor comes with standard gauges monitoring temperature and pressure that every machine ships with. None of those gauges tell a manager how many finished units rolled off the line this hour so the factory adds its own custom production counter. Custom metrics work the same way inside an application. Standard metrics cover infrastructure health while a custom counter captures the specific business number that matters most.

![A factory floor with standard temperature and pressure gauges alongside a custom units produced counter both feeding one dashboard](../images/spring-boot-microservices-a-to-z-custom-metrics-m39/1788508230426-354006951.png)

---

## 4. Core Concepts

Every custom metric is built from a meter type plus optional tags describing its dimensions.

### 4.1 MeterRegistry And Meter Types

Counter Gauge Timer and DistributionSummary each capture a different shape of measurement through the shared MeterRegistry.

### 4.2 Tags For Dimensional Metrics

Tags attach a label such as a payment method or region letting one metric be broken down by category later.

![Different meter types and tags both combining into one registered meter tracked by the application](../images/spring-boot-microservices-a-to-z-custom-metrics-m39/1788508231095-801789748.png)

---

## 5. How It Works

A metric flows from the moment it is recorded through to a visualized trend on a dashboard.

1. A service injects MeterRegistry and records a value when a relevant business event happens
2. Micrometer forwards that recorded value through its internal pipeline
3. The configured monitoring backend periodically scrapes the current metric values
4. A dashboard visualizes the resulting trend over time for operators to review

![A recorded metric forwarded by Micrometer scraped by a backend and visualized as a trend on a dashboard](../images/spring-boot-microservices-a-to-z-custom-metrics-m39/1788508231825-931520995.png)

---

## 6. Architecture & Components

Each meter type suits a distinct shape of measurement.

- Counter tracking a value that only ever increases such as total orders placed
- Gauge tracking a value that can go up or down such as an active queue size
- Timer tracking how long an operation takes including count and total duration
- DistributionSummary tracking the statistical distribution of a recorded value such as payload size

| Meter Type | Best Fit |
|---|---|
| Counter | A value that only increases over time |
| Gauge | A current value that fluctuates up and down |
| Timer | Duration of an operation including call count |
| DistributionSummary | Statistical distribution of recorded values |

---

## 7. Setup & Configuration

A registry specific dependency and an exposure setting are all that is needed to start publishing metrics.

**xml**

```xml
<dependency>
    <groupId>io.micrometer</groupId>
    <artifactId>micrometer-registry-prometheus</artifactId>
</dependency>
```

Adding this dependency alongside exposing the prometheus endpoint makes every registered metric scrapable immediately.

---

## 8. Basic Implementation

A service can increment a tagged counter every time an order is successfully placed.

**java**

```java
@Service
public class OrderService {

    private final Counter ordersPlaced;

    public OrderService(MeterRegistry registry) {
        this.ordersPlaced = Counter.builder("orders.placed")
                .tag("channel", "web")
                .register(registry);
    }

    public void placeOrder() {
        ordersPlaced.increment();
    }
}
```

Every call to placeOrder increments a counter tagged by channel visible immediately in the monitoring backend.

---

## 9. Advanced Concepts

Timing and live gauges add richer detail beyond a simple counter.

### 9.1 Timing With The Timed Annotation

Annotating a method with Timed automatically records how long it takes to execute without any manual timer code.

### 9.2 Gauges Bound To A Live Supplier

A Gauge can be bound to a supplier function so its value is read fresh from a live data structure on every scrape.

![A Timed annotation recording execution duration alongside a Gauge bound to a live queue size supplier both reported to the backend](../images/spring-boot-microservices-a-to-z-custom-metrics-m39/1788508232644-171895511.png)

---

## 10. Practical / Real-World Usage

Custom metrics show up wherever a business needs to track its own specific numbers.

- A business KPI dashboard tracking signups orders and revenue in real time
- An SLA timer wrapped around a critical checkout operation to catch slow degradation early
- A cache hit and miss ratio tracked to evaluate whether a caching strategy is working
- A queue depth gauge showing how much backlog a background worker currently has

![A microservice tracking a business KPI dashboard an SLA timer and a cache hit ratio all through MeterRegistry](../images/spring-boot-microservices-a-to-z-custom-metrics-m39/1788508233721-251617254.png)

---

## 11. Error Handling & Troubleshooting

Most custom metric problems come from uncontrolled tag values or a metric that silently never updates.

| Problem | Likely Cause | Fix |
|---|---|---|
| Metric storage grows explosively | A tag used a high cardinality value such as a raw user id | Use only bounded low cardinality values for tags such as a category or region |
| A gauge always reports the same stale value | It captured a snapshot value instead of binding to a live supplier | Bind the gauge to a supplier function so it reads current state on every scrape |
| A counter never increments in production | The counter bean was created with a mismatched scope or registered twice | Register the counter once and confirm the same instance is used everywhere it increments |
| Dashboards show no data for a new metric | The metric name was misspelled between the code and the dashboard query | Verify the exact metric name matches between the registration code and the query |

> **Note**
> 
> Tag values with unbounded cardinality such as a raw user id or a full request path can silently explode the number of unique time series a monitoring backend has to store. Keep tag values limited to a small bounded set of categories.

---

## 12. Testing Performance & Security

### Testing

Test that a metric's value changes as expected after triggering the business event it is meant to track.

### Performance

Recording a metric is extremely cheap but a very large number of unique tag combinations can still add real memory overhead.

### Security

Avoid exposing sensitive business figures through unauthenticated metrics endpoints reachable outside the internal network.

---

## 13. Best Practices

- Choose the meter type that matches the shape of the measurement being tracked
- Keep tag values to a small bounded set rather than high cardinality raw identifiers
- Bind a gauge to a live supplier rather than recording a one time snapshot
- Name metrics consistently using a clear dotted convention across the whole application
- Wrap only truly critical operations in a timer rather than instrumenting everything

### Key Takeaway

1. Custom metrics capture business specific numbers built in infrastructure metrics never see
2. Counter Gauge Timer and DistributionSummary each fit a different shape of measurement
3. Tags add dimensions to a metric but must stay bounded to avoid cardinality explosion
4. Well chosen custom metrics turn into dashboards and alerts that reflect real business health

