# Asynchronous Communication

*Spring Boot & Microservices › Microservices Architecture*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-23-microservices-architecture/spring-boot-microservices-a-to-z-asynchronous-communication

*Asynchronous communication decouples timing completely from what synchronous communication blocks until a response for so the caller continues immediately without waiting for an answer.*

![Synchronous communication blocks until a response with asynchronous communication decoupling timing completely so caller continues immediately without waiting for an answer](../images/spring-boot-microservices-a-to-z-asynchronous-communication/1788163022769-686500527.png)

---

## 1. What is Asynchronous Communication?

Asynchronous communication has the publisher continue immediately after sending a message.

A broker buffers the message until it is consumed.

Loose coupling replaces the tight runtime dependency synchronous communication would have created.

> 💡 **Definition**
> 
> Asynchronous communication is a messaging pattern where a publisher continues execution immediately after sending a message while a broker buffers it until a consumer eventually processes it.

---

## 2. Why Asynchronous Communication Matters

Many operations do not need an immediate answer such as sending a confirmation email after an order.

Asynchronous communication removes unnecessary tight coupling letting services fail independently without cascading.

### What Asynchronous Communication Provides

- Loose coupling between producer and consumer
- Continued execution without waiting for a response
- Natural buffering absorbing traffic spikes
- Resilience against a temporarily unavailable consumer

---

## 3. Analogy: Dropping A Postcard In A Mailbox

Picture dropping a postcard into a mailbox and walking away where you do not wait by the mailbox for a round trip reply and the reply arrives whenever it arrives.

> 💡 **Analogy**
> 
> Dropping a postcard into a mailbox and walking away means you do not wait by the mailbox for a round trip reply. The reply arrives whenever it arrives without blocking your day. Asynchronous communication works that exact same detached way.

![Dropping a postcard into a mailbox and walking away with you not waiting by the mailbox for a round trip reply and the reply arriving whenever it arrives](../images/spring-boot-microservices-a-to-z-asynchronous-communication/1788163023360-133325710.png)

---

## 4. Core Concepts

A few core ideas define exactly how asynchronous communication behaves.

### 4.1 Publisher Continues Immediately

The publisher continues immediately after sending a message.

### 4.2 Broker Buffers The Message

The broker buffers the message until it is consumed.

### 4.3 Loose Coupling

Loose coupling replaces the tight runtime dependency synchronous communication would create.

![Core asynchronous communication ideas including publisher continues immediately after sending a message broker buffers the message until consumed and loose coupling replaces the tight runtime dependency](../images/spring-boot-microservices-a-to-z-asynchronous-communication/1788163023964-966763673.png)

---

## 5. How It Works

A message's actual processing happens fully decoupled from the producer's timeline.

1. A producer publishes a message to a broker
2. The producer continues execution immediately afterward
3. The broker holds the message until a consumer reads it
4. The consumer processes it whenever it becomes available

![Producer publishing a message to a broker with producer continuing execution immediately afterward broker holding the message until a consumer reads it and consumer processing it whenever it becomes available](../images/spring-boot-microservices-a-to-z-asynchronous-communication/1788163024560-760276806.png)

---

## 6. Architecture & Components

Asynchronous communication relies directly on the message broker infrastructure from earlier modules.

- Kafka or RabbitMQ as the underlying broker
- Producer and consumer as the two roles involved
- A message contract defining the payload's shape
- Correlation ids as an optional tracking mechanism for eventual responses

| Async Pattern | Tradeoff |
|---|---|
| Fire and forget publishing | The simplest approach but offers no completion guarantee |
| Request reply over messaging instead | Adds a correlation id to track an eventual response |

---

## 7. Setup & Configuration

A producer publishes to a broker exactly like the messaging modules configured earlier in this course.

**yaml**

```yaml
spring: kafka: bootstrap-servers: kafka-broker:9092 application: name: order-service
```

This exact configuration lets order-service publish asynchronous events to Kafka.

---

## 8. Basic Implementation

A publish call returns immediately letting the caller continue without waiting.

**java**

```java
public void placeOrder(CreateOrderRequest request) { Order order = orderRepository.save(new Order(request)); kafkaTemplate.send("order.events", order.getId(), new OrderPlacedMessage(order));
}
```

This exact method publishes an event and returns immediately without waiting for any downstream consumer to process it.

---

## 9. Advanced Concepts

Choosing fire and forget versus request reply patterns shapes exactly what guarantee asynchronous communication provides.

### 9.1 Fire And Forget

Fire and forget publishing is the simplest approach but offers no completion guarantee.

### 9.2 Request Reply Over Messaging

Request reply over messaging instead adds a correlation id to track an eventual response.

![Fire and forget publishing being the simplest approach but offering no completion guarantee compared to request reply over messaging instead adding a correlation id to track an eventual response](../images/spring-boot-microservices-a-to-z-asynchronous-communication/1788163025147-307127652.png)

---

## 10. Practical / Real-World Usage

An order placed event published after an order is created shows exactly how asynchronous communication plays out.

- An order placed event is published after an order is created
- The order service continues immediately without waiting
- The notification service eventually sends a confirmation email
- No coupling exists between order placement and email delivery timing

![Order placed event published after an order is created with order service continuing immediately without waiting so notification service eventually sends a confirmation email](../images/spring-boot-microservices-a-to-z-asynchronous-communication/1788163025710-699720174.png)

---

## 11. Error Handling & Troubleshooting

Most asynchronous communication related issues trace back to a lack of processing confirmation.

| Problem | Likely Cause | Fix |
|---|---|---|
| No way to know if a message was ever processed | Fire and forget publishing with no completion signal | Add processing status tracking or a request reply pattern |
| A consumer outage goes unnoticed for a long time | No monitoring on consumer lag or backlog | Monitor consumer lag and broker backlog |
| Data inconsistency appears between services temporarily | Eventual consistency was not accounted for in downstream logic | Design downstream consumers to tolerate eventual consistency explicitly |
| Messages pile up faster than they can be consumed | Consumer capacity does not match producer throughput | Scale consumer capacity or throttle producer throughput |

> **Note**
> 
> Asynchronous communication trades an immediate answer for loose coupling and resilience against downstream outages.

---

## 12. Testing Performance & Security

### Testing

Verify a published message is eventually processed even after a temporary consumer outage.

### Performance

Asynchronous communication's non blocking nature lets a producer achieve much higher throughput than synchronous communication would allow.

### Security

Asynchronous messages require the exact same authentication and authorization discipline as synchronous calls.

---

## 13. Best Practices

- Reserve asynchronous communication for operations that do not need an immediate answer
- Design downstream consumers to tolerate eventual consistency
- Monitor consumer lag and broker backlog continuously
- Add processing visibility where completion confirmation matters
- Document exactly which use cases are asynchronous versus synchronous

### Key Takeaway

1. Asynchronous communication decouples timing entirely between services
2. A producer continues immediately while a broker buffers the message
3. It trades an immediate answer for loose coupling and resilience
4. It suits use cases where eventual processing is acceptable

