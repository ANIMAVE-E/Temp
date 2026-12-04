# Supplier

*Spring Boot & Microservices › Spring Cloud Stream*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-35-spring-cloud-stream/spring-boot-microservices-a-to-z-supplier

*A Supplier bean is the simplest way to make Spring Cloud Stream emit a message without waiting for any inbound trigger.*

![A fixed delay poller calling a Supplier bean's get method whose return value is delivered to an output topic](../images/spring-boot-microservices-a-to-z-supplier/1788447702707-190900602.png)

---

## 1. What is a Supplier?

A Supplier is a bean of type java.util.function.Supplier that Spring Cloud Stream polls to generate outbound messages.

Each poll calls the bean's get method and whatever value comes back becomes the payload of the next outbound message.

A Supplier is the only one of the three functional shapes with no input binding since it never reads a message.

> 💡 **Definition**
> 
> A Supplier is a functional bean with no input that Spring Cloud Stream invokes on a schedule to produce outbound messages. Its get method returns a value with no argument required. Spring Cloud Stream wraps that return value as a message and sends it to the bean's output binding.

---

## 2. Why Supplier Matters

Some events have no trigger message to react to at all such as a periodic health signal or a scheduled report.

Without a Supplier abstraction a developer would need to write a manual scheduled task and call the broker client directly.

### What Supplier Simplifies

- Periodic events with no natural inbound trigger to react to
- Consistent scheduling behavior shared with every other Supplier in the application
- No manual broker client code needed inside the scheduled logic itself
- Simple unit testing by calling get directly without any scheduler running

---

## 3. Analogy: The Water Well Bucket

A bucket is lowered into a well on a fixed schedule. Each trip draws water into a storage tank.

> 💡 **Analogy**
> 
> Nobody waits for the well to signal that water is ready. A worker lowers the bucket on a fixed schedule and draws whatever water is available each time filling the tank steadily. A Supplier works the same way. It gets polled on a fixed schedule and whatever value it produces fills the outbound stream.

![A bucket lowered into a water well on a schedule drawing water each time to fill a storage tank steadily](../images/spring-boot-microservices-a-to-z-supplier/1788447703808-664247315.png)

---

## 4. Core Concepts

A Supplier can be written in a simple imperative style or a reactive streaming style.

### 4.1 Imperative Supplier

A plain Supplier returning a single value gets polled once per configured interval producing one message per poll.

### 4.2 Reactive Supplier

A Supplier returning a Flux emits messages continuously as events occur instead of waiting on a fixed poll interval.

![A plain Supplier returning one value per poll interval compared against a reactive Supplier returning a Flux with continuous emission](../images/spring-boot-microservices-a-to-z-supplier/1788447704607-302198034.png)

---

## 5. How It Works

An imperative Supplier goes through the same cycle on every poll interval.

1. The configured poller interval elapses
2. Spring Cloud Stream invokes the Supplier bean's get method
3. A null return value causes no message to be sent for that cycle
4. A non null value is wrapped as a message and sent to the output binding

![A poller interval elapsing invoking get checking for a null return value and either skipping the cycle or wrapping the value as a message](../images/spring-boot-microservices-a-to-z-supplier/1788447705542-632138047.png)

---

## 6. Architecture & Components

A Supplier relies on the poller configuration and the same binding machinery every producer uses.

- The Supplier bean itself holding the logic that produces each value
- Poller configuration controlling fixed-delay and max-messages-per-poll
- The output binding tying the Supplier to a destination
- The binder serializing and delivering the produced message

| Style | Trigger |
|---|---|
| Imperative Supplier | A fixed delay poller configured on the binding |
| Reactive Supplier returning Flux | Continuous emission driven by the reactive source itself |

---

## 7. Setup & Configuration

The poller interval is configured under spring.cloud.stream.poller for imperative Supplier beans.

**yaml**

```yaml
spring:
  cloud:
    function:
      definition: healthPing
    stream:
      bindings:
        healthPing-out-0:
          destination: monitoring
      poller:
        fixed-delay: 300000
```

A reactive Supplier needs no poller configuration since its emission is driven by the Flux itself rather than a fixed schedule.

---

## 8. Basic Implementation

An imperative health ping Supplier produces one event every five minutes.

**java**

```java
@Bean
public Supplier<HealthPingEvent> healthPing() {
    return () -> new HealthPingEvent(Instant.now(), "HEALTHY");
}
```

A reactive Supplier instead streams events continuously from an underlying Flux source.

**java**

```java
@Bean
public Supplier<Flux<OrderEvent>> orderEventStream() {
    return () -> orderEventPublisher.asFlux();
}
```

---

## 9. Advanced Concepts

A reactive Supplier changes how backpressure and emission timing behave compared to a polled Supplier.

### 9.1 Backpressure With Reactive Suppliers

A Flux returning Supplier lets the reactive streams specification apply backpressure automatically instead of relying on a fixed poll rate.

### 9.2 Limiting Messages Per Poll

The max-messages-per-poll poller property caps how many messages an imperative Supplier can emit in a single polling cycle.

![A reactive Supplier returning a Flux emitting as events occur with no fixed delay polling and backpressure applied automatically](../images/spring-boot-microservices-a-to-z-supplier/1788447706359-318396060.png)

---

## 10. Practical / Real-World Usage

A scheduled health ping shows a Supplier producing a lightweight monitoring signal with zero manual scheduling code.

- The healthPing Supplier is configured with a five minute fixed delay
- Every five minutes a HealthPingEvent is created and sent to the monitoring topic
- A monitoring dashboard consumes that topic to confirm the service is alive
- No manual scheduled task or broker client code was written for this signal

![A five minute schedule invoking a health ping Supplier that publishes to a monitoring topic feeding a dashboard showing the service alive](../images/spring-boot-microservices-a-to-z-supplier/1788447707056-65892443.png)

---

## 11. Error Handling & Troubleshooting

Supplier issues usually come from a misconfigured poller or an exception thrown inside get.

| Problem | Likely Cause | Fix |
|---|---|---|
| Supplier never produces anything | It is missing from spring.cloud.function.definition | Add the Supplier bean name to the definition property |
| Messages arrive far less often than expected | The fixed-delay poller property is set too high | Lower fixed-delay to match the intended emission rate |
| get throws and the application keeps polling anyway | An unhandled exception inside get is caught and logged by the poller by default | Wrap risky logic in a try catch and return null on failure instead |
| A reactive Supplier never emits anything | The underlying Flux source never publishes any values | Verify the Flux source itself is producing events independent of Spring Cloud Stream |

> **Note**
> 
> A polled Supplier that throws an exception does not crash the application. The poller logs the failure and tries again on the next interval.

---

## 12. Testing Performance & Security

### Testing

Call get directly in a unit test to verify the returned value without needing the poller or a broker running.

### Performance

A tight fixed-delay increases message volume and broker load so tune it against real downstream capacity.

### Security

A Supplier producing periodic system data should avoid leaking internal state that downstream consumers should not see.

---

## 13. Best Practices

- Use an imperative Supplier for steady low frequency signals and a reactive Supplier for high frequency event streams
- Return null from get instead of throwing when there is truly nothing to send this cycle
- Keep fixed-delay aligned with how often the produced data truly changes
- Test get directly as plain Java before wiring the full poller configuration
- Keep Supplier payloads small and purpose built rather than reusing large internal objects

### Key Takeaway

1. A Supplier bean produces outbound messages with no inbound trigger required
2. An imperative Supplier is polled on a fixed schedule while a reactive Supplier streams continuously
3. A null return value from an imperative Supplier simply skips that polling cycle
4. Poller configuration and payload design both shape how a Supplier behaves in production

