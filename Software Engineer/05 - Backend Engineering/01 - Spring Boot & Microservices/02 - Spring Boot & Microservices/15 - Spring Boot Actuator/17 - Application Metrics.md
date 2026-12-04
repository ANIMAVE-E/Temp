# Application Metrics

*Spring Boot & Microservices › Spring Boot Actuator*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-15-spring-boot-actuator/spring-boot-microservices-a-to-z-application-metrics

*Application metrics let a team record business specific measurements like orders placed or payment failures alongside the built in technical metrics.*

![A business event recorded through MeterRegistry producing a custom application metric](../images/spring-boot-microservices-a-to-z-application-metrics/1788101327988-976898260.png)

---

## 1. What is Application Metrics?

Application metrics are custom measurements a team records to track business specific concerns rather than only general purpose technical signals.

This extends directly beyond the metrics endpoint topic covered earlier in this module which focused on the HTTP interface for reading metrics rather than defining new ones.

MeterRegistry is the central Micrometer component applications use to register and record custom counters gauges and timers.

This topic sets up the fuller Micrometer coverage in the next module which explores this library in much greater depth.

> 💡 **Definition**
> 
> Application metrics are custom business specific measurements recorded through MeterRegistry alongside the built in technical metrics Actuator already exposes.

---

## 2. Why Application Metrics Matter

Technical metrics like JVM memory tell an operator about infrastructure health but say nothing about actual business activity.

Custom application metrics fill that exact gap letting a team track meaningful business signals in the same consistent monitoring system.

### What Application Metrics Provide

- Direct visibility into genuine business activity rather than only infrastructure health
- The same consistent monitoring interface already covering built in technical metrics
- Support for counters gauges and timers depending on the actual measurement need
- A foundation the deeper Micrometer coverage in the next module builds on

---

## 3. Analogy: A Factory Adding Its Own Custom Production Counters

Think of application metrics like a factory adding its own custom production counters beyond the standard gauges already present on the control room dial board.

> 💡 **Analogy**
> 
> A standard dial board tracks temperature and pressure automatically for any factory. A specific factory might add its own custom counter tracking units produced today which is a business relevant measurement the standard gauges never anticipated. Application metrics let a team add that exact same kind of custom business specific measurement.

![A standard dial board with standard gauges plus a custom production counter added specifically for this factory](../images/spring-boot-microservices-a-to-z-application-metrics/1788101328544-164059801.png)

---

## 4. Core Concepts

Three metric types cover almost every custom application measurement need.

### 4.1 Counter

A counter tracks a cumulative count that only ever increases such as the total number of orders placed.

### 4.2 Gauge

A gauge tracks a current value that can go up or down such as the number of items currently in an active shopping cart.

### 4.3 Timer

A timer measures how long a specific operation takes and automatically tracks count total time and distribution statistics.

![Custom metric types including counter for cumulative counts gauge for a current value and timer for duration measurements](../images/spring-boot-microservices-a-to-z-application-metrics/1788101329109-554515286.png)

---

## 5. How It Works

A custom metric is recorded directly in application code and automatically becomes part of the same metrics system.

1. Application code reaches a point representing a meaningful business event
2. MeterRegistry's increment or record method is called for the relevant metric
3. That value is stored inside the meter registry alongside every built in metric
4. The metrics endpoint earlier in this module exposes it identically to any technical metric

![Application code recording a metric through MeterRegistry which stores it and exposes it through the metrics endpoint](../images/spring-boot-microservices-a-to-z-application-metrics/1788101329658-20942763.png)

---

## 6. Architecture & Components

Custom metrics integrate directly into the same infrastructure already covering built in technical metrics.

- MeterRegistry as the central component for registering and recording metrics
- Counter Gauge and Timer as the three primary metric types
- Tags attached to a custom metric for dimensional filtering just like built in metrics
- The metrics endpoint exposing custom metrics identically to built in ones

| Metric Type | Typical Business Use |
|---|---|
| Counter | Total orders placed or total payment failures |
| Gauge | Current number of active user sessions |
| Timer | Duration of a checkout or payment processing operation |

---

## 7. Setup & Configuration

MeterRegistry is automatically available for injection once the Actuator starter is present.

**java**

```java
@Service
public class OrderService { private final Counter ordersPlacedCounter; OrderService(MeterRegistry meterRegistry) { this.ordersPlacedCounter = meterRegistry.counter("orders.placed"); }
}
```

This registers a counter named orders.placed ready to be incremented wherever an order is placed.

---

## 8. Basic Implementation

Incrementing the counter at the exact moment an order is placed records the business event.

**java**

```java
public Order placeOrder(OrderRequest request) { Order order = orderRepository.save(new Order(request)); ordersPlacedCounter.increment(); return order;
}
```

This single line tracks every successful order placement as a genuine business metric right alongside the technical metrics already exposed.

---

## 9. Advanced Concepts

The Timed annotation and tagging both add real convenience and precision to custom metrics.

### 9.1 The Timed Annotation

**java**

```java
@Timed(value = "checkout.duration", description = "Time to complete checkout")
public Order completeCheckout(CheckoutRequest request) { // checkout logic
}
```

### 9.2 Tagging Custom Metrics

**java**

```java
meterRegistry.counter("payment.failures", "reason", "declined").increment();
```

Tagging a metric with a specific dimension like the failure reason lets an operator filter and analyze results precisely just like the tag based filtering in the metrics endpoint topic.

![The Timed annotation automatically timing a method's execution and tagging the result for dimensional analysis](../images/spring-boot-microservices-a-to-z-application-metrics/1788101330191-956237016.png)

---

## 10. Practical / Real-World Usage

Tracking both successful orders and payment failures shows custom metrics feeding a genuine business dashboard.

- Every successful order placement increments an orders placed counter
- Every payment failure increments a separate payment failures counter
- Both metrics feed into a real time business dashboard alongside technical metrics
- The business team can watch order volume and failure rate without needing custom instrumentation built from scratch

![Order placement and payment failure events each incrementing their own counter and feeding a real time business dashboard](../images/spring-boot-microservices-a-to-z-application-metrics/1788101330758-977334028.png)

---

## 11. Error Handling & Troubleshooting

Most application metrics problems come from a metric never being recorded or an unbounded tag value.

| Problem | Likely Cause | Fix |
|---|---|---|
| A custom metric never appears in the metrics endpoint | The increment or record call was never reached in application code | Verify the code path recording the metric executes |
| A metric explodes into an unmanageable number of distinct series | A tag value used something unbounded like a raw user id | Use only bounded low cardinality values as tag values |
| A Timed annotated method never records timing | AOP proxying limitations earlier in this course prevented the annotation from applying | Ensure the method is called externally through the proxy rather than internally |
| Business metrics appear inconsistent across instances | Metrics are per instance and were never aggregated centrally | Use a centralized metrics backend to aggregate across every instance |

> **Note**
> 
> Never use an unbounded value like a raw user id as a metric tag. This can create an enormous number of distinct metric series and overwhelm the underlying metrics system.

---

## 12. Testing Performance & Security

### Testing

Test that a custom counter or timer correctly increments or records when the relevant business code path executes.

### Performance

Recording a custom metric is an extremely lightweight in memory operation adding negligible overhead to the code path it instruments.

### Security

Avoid embedding sensitive business data directly into a metric name or tag value since metrics are exposed through the same endpoints.

---

## 13. Best Practices

- Use counters gauges and timers for exactly the measurement type each one fits
- Keep tag values bounded and low cardinality to avoid overwhelming the metrics system
- Name custom metrics consistently following the same convention as built in metrics
- Track meaningful business events rather than instrumenting everything indiscriminately
- Never expose sensitive business data through a metric name or tag

### Key Takeaway

1. Application metrics let a team track business specific measurements alongside technical ones
2. MeterRegistry provides Counter Gauge and Timer for different measurement needs
3. Custom metrics integrate directly into the same metrics endpoint
4. The next module covers Micrometer the underlying library in much greater depth

