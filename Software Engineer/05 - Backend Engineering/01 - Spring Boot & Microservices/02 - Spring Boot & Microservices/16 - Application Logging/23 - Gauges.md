# Gauges

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-gauges

*A gauge reflects the current value of something that can freely rise or fall unlike the counter which only ever increases.*

![The current state of something right now read as a live snapshot by a gauge with the value moving up or down freely](../images/spring-boot-microservices-a-to-z-gauges/1788105269864-642080094.png)

---

## 1. What is a Gauge?

A gauge is a Micrometer meter type that reflects the current value of something at the exact moment it is read.

This differs directly from a counter which only ever moves upward.

A gauge is the natural fit for values like the current number of active connections or the current size of a queue.

Rather than storing an accumulated value a gauge typically reads a live snapshot straight from whatever it is measuring.

> 💡 **Definition**
> 
> A gauge is a meter type that reflects the current value of something at the moment it is read able to move freely up or down.

---

## 2. Why Gauges Matter

Many important operational signals are not cumulative totals but current states that change constantly in both directions.

A gauge captures that fluctuating nature directly which a counter cannot represent correctly.

### What Gauges Provide

- An accurate live view of a value that can rise and fall
- A natural fit for resource states like connections or queue depth
- Freedom from the only ever increasing constraint of a counter
- A live snapshot rather than a value the application must manually update

---

## 3. Analogy: A Car Fuel Gauge

Think of a gauge like a car's fuel gauge which shows the current fuel level rising when refueling and falling while driving rather than accumulating a running total the way an odometer does.

> 💡 **Analogy**
> 
> An odometer only ever climbs. A fuel gauge instead shows whatever the current level is at this exact moment rising and falling naturally. A gauge in Micrometer plays that exact same live reflecting role.

![A car fuel gauge showing the current level rising when refueling and falling while driving](../images/spring-boot-microservices-a-to-z-gauges/1788105270562-463318918.png)

---

## 4. Core Concepts

A few core ideas define exactly how a gauge behaves.

### 4.1 Moves Both Up And Down

A gauge's defining property is that its value can rise or fall freely unlike a counter.

### 4.2 Reflects A Snapshot Not An Accumulation

A gauge typically reflects a live snapshot rather than accumulating a stored running value.

### 4.3 Bound To A Live Data Source

A gauge is commonly bound to a live function or object property rather than being manually pushed by application code.

![Core gauge ideas including moves both up and down reflects a snapshot not an accumulation and bound to a live data source](../images/spring-boot-microservices-a-to-z-gauges/1788105271156-655111129.png)

---

## 5. How It Works

A gauge is registered once with a supplier function and read live whenever needed.

1. A gauge is registered once with a value supplier function
2. A scrape or read of the metric happens at some later point
3. The supplier function is called live at that exact moment
4. The current value is returned directly without any separately stored state

![A gauge registered with a value supplier function called live at scrape time returning the current value without stored state](../images/spring-boot-microservices-a-to-z-gauges/1788105271784-827975751.png)

---

## 6. Architecture & Components

Gauges integrate directly with the Micrometer facade earlier in this module.

- The MeterRegistry as the entry point for creating a gauge
- A supplier function or object reference that provides the live current value
- Weak references used internally to avoid unintended memory retention
- The Actuator metrics endpoint exposing the current snapshot

| Meter Type | Behavior |
|---|---|
| Counter | Accumulates and only ever increases |
| Gauge | Reflects a live snapshot that moves up or down |

---

## 7. Setup & Configuration

No special configuration beyond the Micrometer setup is required for a gauge.

**yaml**

```yaml
management: endpoints: web: exposure: include: metrics
```

This same configuration is sufficient to expose any gauge created through the MeterRegistry.

---

## 8. Basic Implementation

A gauge is registered with a supplier that reads the queue's live size.

**java**

```java
Gauge.builder("orders.queue.size", orderQueue, Queue::size).register(registry);
```

This binds the gauge directly to the queue's live size method so every read reflects the exact current state without any manual updates.

---

## 9. Advanced Concepts

How a gauge holds its reference to the measured object matters more than it first appears.

### 9.1 The Memory Leak Risk

If a gauge held a strong reference to the measured object that object could never be garbage collected for as long as the gauge exists.

### 9.2 Weak References By Default

Micrometer's gauge builder holds a weak reference by default so the measured object can still be collected normally when it is no longer needed.

![A gauge holding a strong reference preventing garbage collection compared to Micrometer using a weak reference by default allowing normal collection](../images/spring-boot-microservices-a-to-z-gauges/1788105272440-116577317.png)

---

## 10. Practical / Real-World Usage

A connection pool shows a gauge tracking a value that fluctuates in both directions.

- A connection pool is actively used to serve incoming traffic
- A gauge tracks the number of active connections live at every read
- The value rises sharply under heavy load
- The value falls again as requests complete and connections are released

![A connection pool in active use with a gauge tracking active connections live rising under heavy load and falling as requests complete](../images/spring-boot-microservices-a-to-z-gauges/1788105273088-127905718.png)

---

## 11. Error Handling & Troubleshooting

Most gauge related problems come from confusing it with a counter or misunderstanding its reference behavior.

| Problem | Likely Cause | Fix |
|---|---|---|
| A gauge value seems frozen and never updates | The supplier function does not reflect live current state | Bind the gauge to a live data source as shown earlier |
| A cumulative total was implemented as a gauge | A counter would have been the correct meter type | Use a counter for values that only ever increase |
| Memory usage grows unexpectedly around gauges | A custom gauge implementation held a strong reference manually | Rely on Micrometer's default weak reference behavior as covered earlier |
| A gauge disappears from the dashboard unexpectedly | The measured object was garbage collected and the gauge was removed with it | This is expected behavior tied to the weak reference design |

> **Note**
> 
> Use a counter for values that only ever accumulate and a gauge for values that rise and fall. Mixing up the two produces misleading dashboards.

---

## 12. Testing Performance & Security

### Testing

Verify a gauge reflects the correct current value both when it rises and when it falls.

### Performance

Reading a gauge's supplier function should stay lightweight since it may be called frequently during scraping.

### Security

Keep any tags attached to a gauge free of sensitive data as in the custom metrics topic.

---

## 13. Best Practices

- Use a gauge only for values that can move both up and down
- Bind a gauge to a live data source rather than manually pushed values
- Keep the supplier function lightweight since it may be called frequently
- Rely on Micrometer's default weak reference behavior rather than overriding it
- Reach for a counter instead when a value only ever accumulates

### Key Takeaway

1. A gauge reflects the current value of something that can rise or fall freely
2. It differs from a counter which only ever increases
3. It typically binds to a live supplier function rather than a stored value
4. Micrometer's default weak reference avoids unintended memory retention

