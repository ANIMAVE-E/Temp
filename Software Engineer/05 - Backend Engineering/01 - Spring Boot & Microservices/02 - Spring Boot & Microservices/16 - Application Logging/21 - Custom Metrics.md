# Custom Metrics

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-custom-metrics

*Custom metrics let a team track business specific signals that the built in metrics Spring Boot provides out of the box simply cannot capture.*

![Built in metrics covering generic system signals with a custom metric defined to fill a business specific gap](../images/spring-boot-microservices-a-to-z-custom-metrics/1788105121140-371978455.png)

---

## 1. What are Custom Metrics?

Custom metrics are meters a team defines explicitly through Micrometer to track a business specific signal.

Spring Boot automatically provides many built in metrics such as JVM memory usage and HTTP request counts but these are inherently generic.

A custom metric captures something specific to the business domain such as orders placed or checkouts completed by payment method.

The specific meter types used to build custom metrics counters gauges and timers are covered as dedicated topics right after this one.

> 💡 **Definition**
> 
> Custom metrics are meters a team defines explicitly to track a business specific signal that built in generic metrics do not capture.

---

## 2. Why Custom Metrics Matter

Generic built in metrics tell you how the system is performing technically but say nothing about business outcomes.

Custom metrics bridge that gap by letting business specific signals be tracked with the exact same tooling as everything else.

### What Custom Metrics Provide

- Visibility into business specific signals that built in metrics never capture
- The same dashboard and alerting tooling used for every other metric
- Dimensions through tags that let a signal be filtered and broken down
- A direct application of Micrometer to real business needs

---

## 3. Analogy: A Custom Factory Gauge

Think of custom metrics like a plant manager installing a custom gauge to track units of one specific product coming off a particular line rather than relying only on the factory's default temperature and pressure gauges.

> 💡 **Analogy**
> 
> The default gauges tell a plant manager the general operating conditions of the factory. A custom gauge installed for one specific product line tells them exactly what they care about. Custom metrics play that exact same tailored role in a Spring Boot application.

![A manufacturing plant with default gauges for temperature and pressure alongside a custom gauge installed for one specific product line](../images/spring-boot-microservices-a-to-z-custom-metrics/1788105121740-779295512.png)

---

## 4. Core Concepts

A few core ideas apply consistently across every custom metric.

### 4.1 Consistent Naming Convention

Using a consistent dot separated naming convention such as checkout.completed keeps custom metrics easy to find and compare.

### 4.2 Tags Add Filterable Dimensions

Tags let one metric be broken down and filtered by a dimension such as payment method or region.

### 4.3 Builder API Registers The Meter

Micrometer's builder API is the standard way to register a new custom meter with its name and tags.

![Core custom metric ideas including consistent dot separated naming tags for filterable dimensions and the builder API registering the meter](../images/spring-boot-microservices-a-to-z-custom-metrics/1788105122306-212205610.png)

---

## 5. How It Works

A custom metric is registered once and then updated wherever the relevant business event occurs.

1. A business event occurs somewhere in the application code
2. The custom meter registered earlier is updated at that point
3. The updated value is exposed alongside every built in metric
4. Dashboards and alerts can use it exactly like any other metric

![A business event occurring in code updating a custom meter registered earlier exposed alongside every built in metric](../images/spring-boot-microservices-a-to-z-custom-metrics/1788105122872-220976923.png)

---

## 6. Architecture & Components

Custom metrics build directly on the Micrometer facade earlier in this module.

- The MeterRegistry as the entry point for every custom meter
- Counters gauges and timers covered as dedicated topics right after this one
- The Actuator metrics endpoint exposing custom values alongside built in ones
- Tags providing the filterable dimensions covered in the core concepts section

| Metric Type | Example |
|---|---|
| Built in | JVM heap memory usage |
| Custom | checkout.completed tagged by payment method |

---

## 7. Setup & Configuration

No special configuration beyond the Micrometer setup is required for custom metrics.

**yaml**

```yaml
management: endpoints: web: exposure: include: metrics,prometheus
```

This configuration exposes both built in and custom metrics through the same endpoints without any additional setup.

---

## 8. Basic Implementation

A custom counter is registered once using the builder API and a tag for payment method.

**java**

```java
Counter.builder("checkout.completed").tag("paymentMethod", "card").register(registry).increment();
```

The builder API creates the meter with its name and tag then registers it with the MeterRegistry before immediately incrementing it.

---

## 9. Advanced Concepts

Choosing appropriate tag values is the single most important decision when designing a custom metric.

### 9.1 Avoiding Cardinality Explosion

Using a unique value such as a customer id as a tag creates an enormous number of distinct series and quickly overwhelms the metrics backend.

### 9.2 Preferring Bounded Categories

Using a bounded category such as a payment method type keeps the number of distinct series stable and manageable.

![A tag set to a unique customer id causing cardinality explosion compared to a bounded category tag keeping series count stable](../images/spring-boot-microservices-a-to-z-custom-metrics/1788105123456-226867939.png)

---

## 10. Practical / Real-World Usage

A checkout completion event shows a custom metric delivering genuine business visibility.

- A customer completes checkout using a specific payment method
- The custom counter checkout.completed is incremented
- The event is tagged by payment method category rather than any unique identifier
- A business dashboard tracks checkout volume broken down by payment method

![A customer completing checkout incrementing a custom counter tagged by payment method feeding a business dashboard](../images/spring-boot-microservices-a-to-z-custom-metrics/1788105124075-584076594.png)

---

## 11. Error Handling & Troubleshooting

Most custom metric problems come from cardinality mistakes or inconsistent naming.

| Problem | Likely Cause | Fix |
|---|---|---|
| The metrics backend struggles under load | A tag used a unique value per request creating excessive series | Use a bounded category tag as covered in the advanced section |
| A custom metric cannot be found on a dashboard | The naming convention was inconsistent with other metrics | Follow the dot separated naming convention as covered earlier |
| A counter never seems to update | The meter was registered more than once creating separate instances | Register the meter once and reuse the same reference |
| Business context is missing from a metric | No tag was added to capture the relevant dimension | Add a bounded tag as shown in the basic implementation |

> **Note**
> 
> Never use a unique identifier such as a customer id or order id as a tag value. This creates a distinct series for every single occurrence and overwhelms most metrics backends.

---

## 12. Testing Performance & Security

### Testing

Verify a custom meter updates correctly in response to the specific business event it is meant to track.

### Performance

Updating a custom meter is as lightweight as any built in meter but excessive tag cardinality can meaningfully strain the backend.

### Security

Avoid tag values that could expose sensitive business data since tag values commonly end up visible on shared dashboards.

---

## 13. Best Practices

- Follow a consistent dot separated naming convention
- Keep tag values bounded and low cardinality
- Register each meter once rather than repeatedly
- Use custom metrics for genuine business signals not covered by built in metrics
- Avoid sensitive data in tag values

### Key Takeaway

1. Custom metrics capture business specific signals built in metrics cannot
2. They build directly on the MeterRegistry and Micrometer
3. Consistent naming and bounded tags keep custom metrics manageable at scale
4. Counters gauges and timers covered next are the concrete tools for building them

