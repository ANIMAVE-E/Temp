# Producer

*Spring Boot & Microservices › Spring Cloud Stream*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-35-spring-cloud-stream/spring-boot-microservices-a-to-z-producer-m35

*A producer in Spring Cloud Stream is any component that pushes a message out onto a destination for consumers to pick up.*

![A business event triggering a Supplier bean that writes to an output binding delivering a message to a Kafka topic and its consumers](../images/spring-boot-microservices-a-to-z-producer-m35/1788447112921-772322540.png)

---

## 1. What is a Producer?

A producer is the role a component plays when it sends a message onto an output binding for a broker to deliver.

In Spring Cloud Stream a producer is most often a Supplier bean polled on a schedule or an explicit call through StreamBridge.

Either way the producer never talks to the broker client directly since the binder handles delivery underneath.

> 💡 **Definition**
> 
> A producer is a component that publishes a message to a destination through an output binding. Spring Cloud Stream exposes two producer styles. A Supplier bean returns a value on a fixed schedule and StreamBridge sends a message from imperative code at any point in time.

---

## 2. Why Producer Matters

Every event driven pipeline starts with something that decides a message needs to exist and pushes it out.

Without a clear producer abstraction that decision point tends to scatter broker client calls across controllers services and schedulers.

### What a Clean Producer Model Prevents

- Broker client calls duplicated across controllers services and background jobs
- Inconsistent serialization applied differently depending on which class sends the message
- Difficulty testing message creation without a live broker connection
- No single place to add cross cutting concerns like tracing headers

---

## 3. Analogy: The Radio Station

A radio station broadcasts a signal through its tower. Any listener with a tuned radio picks it up without the station knowing who is listening.

> 💡 **Analogy**
> 
> A radio station does not call each listener individually. It broadcasts one signal through its transmission tower and every tuned radio in range receives it at the same time. A producer works the same way. It pushes one message onto a destination and every interested consumer picks it up on its own.

![A radio station broadcasting through a transmission tower reaching two separate listeners tuned to the same signal](../images/spring-boot-microservices-a-to-z-producer-m35/1788447113945-478375408.png)

---

## 4. Core Concepts

Spring Cloud Stream offers two distinct ways for a component to act as a producer.

### 4.1 Scheduled Supplier

A Supplier bean is polled on a fixed interval and whatever it returns becomes the next outbound message.

### 4.2 StreamBridge For Imperative Sends

StreamBridge lets any Spring bean send a message to a named destination at the exact moment application code decides to.

![A scheduled poll invoking a Supplier bean and a manual StreamBridge call both producing a value that gets serialized and sent to a destination topic](../images/spring-boot-microservices-a-to-z-producer-m35/1788447114644-647517336.png)

---

## 5. How It Works

A scheduled Supplier moves through a fixed cycle every time its poll interval elapses.

1. The configured poll interval elapses and Spring Cloud Stream calls the Supplier get method
2. Whatever value the Supplier returns is treated as the next outbound payload
3. The payload is wrapped as a Message and serialized according to the binding content type
4. The binder sends the serialized message onto the destination for the broker to store

![A fixed poll interval elapsing and calling a Supplier bean whose return value is wrapped as a message and sent to the broker](../images/spring-boot-microservices-a-to-z-producer-m35/1788447115398-769723905.png)

---

## 6. Architecture & Components

A handful of pieces cooperate whenever a producer sends a message.

- The Supplier bean or the calling code that invokes StreamBridge
- The output binding tying that producer to a named destination
- A message converter serializing the payload according to the configured content type
- The binder delivering the serialized message to the broker

| Producer Style | When To Use It |
|---|---|
| Supplier bean | A steady stream of values generated on a predictable schedule |
| StreamBridge | An event raised at an unpredictable moment such as a user request |

---

## 7. Setup & Configuration

A Supplier needs a function definition entry while StreamBridge needs no upfront registration at all.

**yaml**

```yaml
spring:
  cloud:
    function:
      definition: orderStatusPing
    stream:
      bindings:
        orderStatusPing-out-0:
          destination: order-status
      poller:
        fixed-delay: 5000
```

StreamBridge sends only need a destination name passed at the call site with no function definition entry required.

---

## 8. Basic Implementation

A Supplier bean generates a periodic status ping without needing any inbound trigger.

**java**

```java
@Bean
public Supplier<OrderStatusPing> orderStatusPing() {
    return () -> new OrderStatusPing(Instant.now(), "HEALTHY");
}
```

StreamBridge sends a message from a controller the moment a checkout request completes.

**java**

```java
@RestController
public class CheckoutController {

    private final StreamBridge streamBridge;

    public CheckoutController(StreamBridge streamBridge) {
        this.streamBridge = streamBridge;
    }

    @PostMapping("/checkout")
    public void checkout(@RequestBody Order order) {
        streamBridge.send("orders", order);
    }
}
```

---

## 9. Advanced Concepts

StreamBridge decouples the destination name from any function definition so the same call site can target different topics dynamically.

### 9.1 Dynamic Destination Selection

A StreamBridge send can choose its destination string at runtime letting the same code route to different topics based on business rules.

### 9.2 Partition Key Selection

Both producer styles support setting a partition key header so related messages land on the same partition and preserve their relative order.

![A web controller calling StreamBridge with a destination name chosen at call time routing to either topic A or topic B](../images/spring-boot-microservices-a-to-z-producer-m35/1788447116096-664735650.png)

---

## 10. Practical / Real-World Usage

An order checkout endpoint shows StreamBridge producing a message the instant a request completes.

- A checkout request finishes and the controller calls StreamBridge send
- The message lands on the orders topic through the active binder
- An inventory service consumer reacts by reserving stock
- A billing service consumer reacts independently by generating an invoice

![A checkout controller calling StreamBridge send to publish onto the orders topic with inventory and billing services reacting independently](../images/spring-boot-microservices-a-to-z-producer-m35/1788447116776-169536742.png)

---

## 11. Error Handling & Troubleshooting

Producer issues usually trace back to a missing destination binding or a StreamBridge call using the wrong name.

| Problem | Likely Cause | Fix |
|---|---|---|
| Supplier never gets polled | The bean is not listed in spring.cloud.function.definition | Add the Supplier bean name to the definition property |
| StreamBridge send silently does nothing visible | The destination name has no matching binder configuration | Confirm the destination resolves through the active binder before assuming failure |
| Messages arrive out of order for related events | No partition key is set so related messages land on different partitions | Set a partition key header so related messages stay on one partition |
| Serialization exception on send | The payload type has no matching message converter for the configured content type | Register a converter or change the content type to match the payload |

> **Note**
> 
> StreamBridge caches resolved bindings after the first send to a given destination so repeated sends to the same name stay cheap.

---

## 12. Testing Performance & Security

### Testing

Use the test binder OutputDestination to capture messages sent by a Supplier or StreamBridge without a real broker running.

### Performance

A tight Supplier poll interval increases throughput but also increases load so tune fixed-delay to match real event frequency.

### Security

Never place sensitive fields directly in a produced payload without checking what downstream consumers are allowed to see.

---

## 13. Best Practices

- Use a Supplier for steady scheduled output and StreamBridge for request driven output
- Set partition keys on related messages so ordering stays predictable within a partition
- Keep producer payloads as small dedicated event classes instead of raw entities
- Centralize StreamBridge calls in a small service rather than scattering them across controllers
- Monitor producer throughput separately from consumer lag to catch backpressure early

### Key Takeaway

1. A producer pushes a message onto a destination through an output binding
2. A Supplier bean produces on a fixed schedule while StreamBridge produces on demand
3. The binder handles serialization and delivery so producer code stays broker agnostic
4. Partition keys and dedicated event classes keep produced messages ordered and lean

