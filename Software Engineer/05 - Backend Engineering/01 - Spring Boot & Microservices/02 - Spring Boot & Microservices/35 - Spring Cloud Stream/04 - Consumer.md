# Consumer

*Spring Boot & Microservices › Spring Cloud Stream*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-35-spring-cloud-stream/spring-boot-microservices-a-to-z-consumer-m35

*A consumer in Spring Cloud Stream is the bean that receives each message off a destination and performs whatever business action the message calls for.*

![A Kafka topic delivering a message through an input binding to a Consumer bean that performs a business action](../images/spring-boot-microservices-a-to-z-consumer-m35/1788447194927-979386754.png)

---

## 1. What is a Consumer?

A consumer is a functional bean shaped as java.util.function.Consumer that receives a message from an input binding.

It performs a side effect such as updating a database or calling another service and does not return anything to publish further.

Spring Cloud Stream calls the bean automatically every time a new message arrives on its bound destination.

> 💡 **Definition**
> 
> A consumer is a bean of type Consumer that Spring Cloud Stream invokes for every message delivered to its input binding. It differs from a Function bean because it never produces an outbound message of its own. Its whole job is to react to what arrives.

---

## 2. Why Consumer Matters

Every event driven microservice needs a clean way to react to events it did not produce itself.

Wiring a raw Kafka or RabbitMQ client by hand means writing polling loops deserialization and offset management manually.

### What a Consumer Bean Prevents

- Hand written polling loops duplicated in every service that reacts to events
- Manual offset or acknowledgment management scattered through business code
- Inconsistent error handling for a message that fails to process
- Tight coupling between business logic and a specific broker client API

---

## 3. Analogy: The Homeowner Checking The Mailbox

A homeowner checks the mailbox every day. Each letter that arrives gets opened and acted on.

> 💡 **Analogy**
> 
> A homeowner does not chase the postal service asking whether mail exists. Letters simply arrive in the mailbox and the homeowner checks it reads each letter and reacts. A consumer bean plays the same passive role. Messages arrive on the bound destination and the consumer reacts to each one without polling the broker by hand.

![A homeowner checking a mailbox daily opening each letter and acting on its contents](../images/spring-boot-microservices-a-to-z-consumer-m35/1788447195828-859181482.png)

---

## 4. Core Concepts

Two functional shapes both react to incoming messages but differ in whether they produce output.

### 4.1 Pure Consumer

A Consumer bean receives a message and performs a side effect with no return value and no further publishing.

### 4.2 Function As A Consumer That Also Produces

A Function bean also reacts to an incoming message but returns a transformed value that gets published onward.

![An incoming message routed to a Consumer function with no return value or to a Function that both consumes and returns a transformed value](../images/spring-boot-microservices-a-to-z-consumer-m35/1788447196744-258733676.png)

---

## 5. How It Works

A consumer bean moves through a fixed cycle every time a message lands on its bound topic.

1. A message arrives on the destination the consumer is bound to
2. The binder deserializes the payload according to the configured content type
3. The Consumer bean's accept method is called with the deserialized payload
4. Once the method returns without error the offset or acknowledgment is committed

![A message arriving on a topic being deserialized by the binder calling the Consumer bean and committing the offset once processing succeeds](../images/spring-boot-microservices-a-to-z-consumer-m35/1788447197713-366275163.png)

---

## 6. Architecture & Components

A consumer relies on the same binding and binder machinery as a producer but in the opposite direction.

- The Consumer bean holding the reaction logic for an incoming message
- The input binding tying that bean to a destination and consumer group
- A message converter deserializing the raw payload into the bean's parameter type
- The binder managing offset commits or acknowledgments after successful processing

| Bean Type | Produces Output |
|---|---|
| Consumer | No further message is published after processing |
| Function | A transformed value is published to an output binding |

---

## 7. Setup & Configuration

A Consumer bean needs a function definition entry and an input binding destination just like any other binding.

**yaml**

```yaml
spring:
  cloud:
    function:
      definition: reserveStock
    stream:
      bindings:
        reserveStock-in-0:
          destination: orders
          group: inventory-service
```

The group property is what lets multiple instances of the same service share partitioned load correctly.

---

## 8. Basic Implementation

A Consumer bean reserves stock the instant an order event arrives.

**java**

```java
@Bean
public Consumer<OrderEvent> reserveStock() {
    return order -> {
        inventoryService.reserve(order.getOrderId(), order.getItems());
    };
}
```

The dependency the bean needs is injected through the surrounding configuration class exactly like any other Spring bean.

**java**

```java
@Configuration
public class InventoryStreamConfig {

    private final InventoryService inventoryService;

    public InventoryStreamConfig(InventoryService inventoryService) {
        this.inventoryService = inventoryService;
    }

    @Bean
    public Consumer<OrderEvent> reserveStock() {
        return order -> inventoryService.reserve(order.getOrderId(), order.getItems());
    }
}
```

---

## 9. Advanced Concepts

Consumer groups let multiple deployed instances split load without duplicating processing.

### 9.1 Shared Load Within One Group

Instances sharing the same group name split partitions between them so each message is processed exactly once within that group.

### 9.2 Independent Groups Per Service

A separate service with its own group name receives its own full copy of every message regardless of how the first group split its load.

![Two instances of consumer group A splitting partitions between them while a separate consumer group B reads all partitions independently](../images/spring-boot-microservices-a-to-z-consumer-m35/1788447198509-857550951.png)

---

## 10. Practical / Real-World Usage

An orders topic feeding two unrelated consumer beans shows how consumers stay decoupled from one another.

- An OrderEvent lands on the orders topic when checkout completes
- An inventory Consumer bean reserves stock for the order
- A billing Consumer bean independently generates an invoice from the same event
- Neither consumer bean knows the other exists or waits on it

![An orders topic feeding both an inventory consumer that reserves stock and a billing consumer that generates an invoice independently](../images/spring-boot-microservices-a-to-z-consumer-m35/1788447199249-711436175.png)

---

## 11. Error Handling & Troubleshooting

Consumer bugs usually come from a missing group property or an exception thrown inside the bean body.

| Problem | Likely Cause | Fix |
|---|---|---|
| Multiple instances all process every message | No group property is set so each instance gets its own default group | Set the same group name on every instance sharing the load |
| One bad message blocks all further processing | An unhandled exception keeps the offset from committing and the same message keeps retrying | Add an error channel handler or a dead letter destination for the binding |
| Consumer never gets invoked | The bean is missing from spring.cloud.function.definition | Add the Consumer bean name to the definition property |
| Deserialization exception on a valid looking payload | The declared parameter type does not match the actual message schema | Align the consumer parameter type with the producer's payload schema |

> **Note**
> 
> An exception thrown inside a Consumer bean prevents the offset from committing by default so the same message can be redelivered until it succeeds or is routed to a dead letter destination.

---

## 12. Testing Performance & Security

### Testing

Use the test binder InputDestination to push a message directly into a Consumer bean and assert the resulting side effect.

### Performance

Concurrency and prefetch settings on the input binding control how many messages a consumer processes in parallel.

### Security

Validate deserialized payloads before acting on them since a consumer trusts whatever the producer sent by default.

---

## 13. Best Practices

- Always set an explicit group name so scaling one service never duplicates another's work
- Keep consumer bean logic focused on one clear side effect per bean
- Route messages that repeatedly fail to a dead letter destination instead of retrying forever
- Validate incoming payloads rather than trusting them blindly
- Keep consumer beans free of direct broker client calls so they stay easy to test

### Key Takeaway

1. A consumer bean reacts to a message from an input binding without producing further output
2. Consumer groups let multiple instances share load while independent groups still see every message
3. A committed offset only happens after the consumer bean processes a message without error
4. Dead letter destinations and validation keep a bad message from blocking an entire partition

