# Counters

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-counters

*A counter is the simplest and most common meter type tracking a running total that only ever increases for as long as the application keeps running.*

![An event occurring in the application incrementing a counter by a fixed amount producing a monotonically increasing total](../images/spring-boot-microservices-a-to-z-counters/1788105192366-228781779.png)

---

## 1. What is a Counter?

A counter is a Micrometer meter type that only ever increases and never decreases on its own.

It is the natural fit for tracking things like a total number of requests handled or a total number of orders placed since startup.

This differs directly from a gauge covered in the next topic which can move both up and down.

A counter resets only when the application itself restarts rather than through any explicit reset operation.

> 💡 **Definition**
> 
> A counter is a meter type that tracks a running total which only ever increases for as long as the application keeps running.

---

## 2. Why Counters Matter

Many of the most useful business and operational signals are naturally cumulative totals rather than fluctuating values.

A counter captures exactly that cumulative nature with the simplest possible meter type available.

### What Counters Provide

- A simple reliable way to track cumulative totals over time
- The most common building block for both built in and custom metrics
- A foundation dashboards use to compute rates such as requests per second
- An extremely lightweight operation with negligible performance cost

---

## 3. Analogy: A Car Odometer

Think of a counter like a car odometer which only ever increases as the car drives and never decreases or resets on its own no matter how the car is driven.

> 💡 **Analogy**
> 
> An odometer never ticks backward even if the car reverses. It simply accumulates total distance traveled over the life of the vehicle. A counter plays that exact same accumulating role for any event tracked in an application.

![A car odometer that only ever increases while driving and never decreases or resets on its own](../images/spring-boot-microservices-a-to-z-counters/1788105193163-774026609.png)

---

## 4. Core Concepts

A few core ideas define exactly how a counter behaves.

### 4.1 Only Ever Increases

A counter's defining property is that it can only move upward once created.

### 4.2 Increment By Any Positive Amount

A counter can be incremented by a fixed amount such as one or by a variable positive amount depending on the situation.

### 4.3 Common Use Cases

Totals such as requests handled errors encountered and orders placed are all natural fits for a counter.

![Core counter ideas including only ever increases increment by any positive amount and common use cases for totals](../images/spring-boot-microservices-a-to-z-counters/1788105194046-219114276.png)

---

## 5. How It Works

A counter is registered once and then incremented repeatedly for the life of the application.

1. A counter is registered once with a name as in the custom metrics topic
2. The increment method is called every time the relevant event happens
3. The running total grows continuously over the application's lifetime
4. The current total is exposed alongside every other metric

![A counter registered once with increment called every time the event happens and the running total growing over the application lifetime](../images/spring-boot-microservices-a-to-z-counters/1788105194950-878551021.png)

---

## 6. Architecture & Components

Counters integrate directly with the Micrometer facade earlier in this module.

- The MeterRegistry as the entry point for creating a counter
- Tags adding filterable dimensions to a counter
- The Actuator metrics endpoint exposing the current total
- Backend systems that compute a rate of change from the raw counter value

| Meter Type | Direction |
|---|---|
| Counter | Only ever increases |
| Gauge | Moves up or down freely |

---

## 7. Setup & Configuration

No special configuration beyond the Micrometer setup is required for a counter.

**yaml**

```yaml
management: endpoints: web: exposure: include: metrics
```

This same configuration is sufficient to expose any counter created through the MeterRegistry.

---

## 8. Basic Implementation

A counter is created once and incremented directly using the builder API.

**java**

```java
Counter ordersPlaced = Counter.builder("orders.placed").register(registry); void onOrderPlaced() { ordersPlaced.increment();
}
```

Registering the counter once and reusing the returned reference avoids creating a new instance on every single call.

---

## 9. Advanced Concepts

The raw total is rarely the most interesting number on a dashboard by itself.

### 9.1 Deriving A Rate From A Counter

A metrics backend commonly computes a rate of change such as requests per second directly from the raw ever increasing counter value.

### 9.2 Weighted Increments

A counter can be incremented by a variable positive amount such as the dollar value of an order rather than always incrementing by exactly one.

![A rate of change mattering more than the raw total with the backend computing requests per second from the raw counter](../images/spring-boot-microservices-a-to-z-counters/1788105196440-761965288.png)

---

## 10. Practical / Real-World Usage

An order placement event shows a counter accumulating steadily throughout the day.

- An order is successfully placed by a customer
- The orders.placed counter is incremented by one
- The total grows steadily throughout the day as more orders are placed
- A dashboard shows both the raw total and the derived rate of orders per hour

![An order successfully placed incrementing the orders placed counter by one with the total growing steadily throughout the day](../images/spring-boot-microservices-a-to-z-counters/1788105198005-888753265.png)

---

## 11. Error Handling & Troubleshooting

Most counter related problems come from re-registration or confusing it with a gauge.

| Problem | Likely Cause | Fix |
|---|---|---|
| A counter appears to reset unexpectedly | The application itself restarted resetting the in memory value | This is expected behavior since counters reset only on restart |
| Multiple separate counters appear for the same name | The counter was registered more than once with different tag values | Register the counter once and reuse the same reference |
| A value that can decrease was implemented as a counter | A gauge would have been the correct meter type instead | Use a gauge as covered in the next topic for values that can decrease |
| Dashboards show a raw total instead of a useful rate | No rate calculation was configured on top of the counter | Configure the backend to derive a rate as covered in the advanced section |

> **Note**
> 
> A counter can only increase. If a value needs to decrease at any point a gauge covered in the next topic is the correct meter type instead.

---

## 12. Testing Performance & Security

### Testing

Verify a counter increases by the expected amount each time the relevant event is triggered.

### Performance

Incrementing a counter is an extremely lightweight in memory operation with negligible overhead even at very high call volume.

### Security

Keep any tags attached to a counter free of sensitive data as in the custom metrics topic.

---

## 13. Best Practices

- Register a counter once and reuse the returned reference
- Use a counter only for values that never decrease
- Let the backend derive a rate rather than tracking rate manually
- Follow the naming and tagging conventions
- Reach for a gauge instead when a value can move both up and down

### Key Takeaway

1. A counter tracks a running total that only ever increases
2. It is the natural fit for cumulative totals like requests or orders
3. It resets only when the application itself restarts
4. It is the simplest and most common meter type in Micrometer

