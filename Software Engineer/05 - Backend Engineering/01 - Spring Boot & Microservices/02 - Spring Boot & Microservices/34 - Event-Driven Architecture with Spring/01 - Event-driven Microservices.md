# Event-driven Microservices

*Spring Boot & Microservices › Event-Driven Architecture with Spring*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-34-event-driven-architecture-with-spring/spring-boot-microservices-a-to-z-event-driven-microservices

*Event driven microservices communicate by publishing facts rather than calling directly since a service that publishes an event never knows or cares who consumes it.*

![Module 33 covered sagas outboxes and safe retries built on events while event driven microservices communicate by publishing facts rather than calling directly since a service that publishes an event never knows or cares who consumes it](../images/spring-boot-microservices-a-to-z-event-driven-microservices/1788418650192-21121537.png)

---

## 1. What are Event-driven Microservices?

A producer publishes an event describing something that already happened.

An event broker holds and distributes that event to interested consumers.

Consumers react independently without the producer waiting on them.

> 💡 **Definition**
> 
> Event driven microservices are services where a producer publishes an event describing something that already happened an event broker holds and distributes that event to interested consumers and consumers react independently without the producer waiting on them.

---

## 2. Why Event-driven Microservices Matter

Having a service call every interested party directly over HTTP forces the producer to know about and depend on every consumer it serves.

Publishing an event to a broker and letting consumers subscribe instead lets new consumers join without the producer ever changing any code.

### What Event Driven Design Provides

- New consumers that can join without touching the producer at all
- Loose coupling since services depend on events not each other directly
- Independent scaling since producers and consumers never block each other
- A natural fit for the saga and outbox patterns covered earlier

---

## 3. Analogy: A Radio Station Broadcasting News

Picture a radio station broadcasting news rather than calling each listener one by one where the station has no idea how many people are tuned in at any given moment and anyone with a radio can tune in without the station changing anything it does.

> 💡 **Analogy**
> 
> A radio station broadcasting news rather than calling each listener one by one has the station have no idea how many people are tuned in at any given moment. Anyone with a radio can tune in without the station changing anything it does to broadcast. Event driven microservices publish that same way regardless of who is listening.

![A radio station broadcasting news rather than calling each listener one by one where the station has no idea how many people are tuned in at any given moment and anyone with a radio can tune in without the station changing anything it does](../images/spring-boot-microservices-a-to-z-event-driven-microservices/1788418651270-946516861.png)

---

## 4. Core Concepts

A few core ideas define exactly how event driven microservices behave.

### 4.1 Publishing Facts

A producer publishes an event describing something that already happened.

### 4.2 The Broker's Role

An event broker holds and distributes that event to interested consumers.

### 4.3 Independent Reaction

Consumers react independently without the producer waiting on them.

![Core event driven ideas including a producer publishes an event describing something that already happened an event broker holds and distributes that event to interested consumers and consumers react independently without the producer waiting on them](../images/spring-boot-microservices-a-to-z-event-driven-microservices/1788418651943-825056331.png)

---

## 5. How It Works

A published fact travels through a broker and reaches every interested consumer without the producer knowing who is listening.

1. A service completes an action such as creating an order
2. It publishes an event describing what just happened to the broker
3. The broker holds the event and makes it available to any subscriber
4. Each interested consumer reacts on its own schedule and in its own way

![Service completing an action such as creating an order it publishing an event describing what just happened to the broker the broker holding the event and making it available to any subscriber and each interested consumer reacting on its own schedule and in its own way](../images/spring-boot-microservices-a-to-z-event-driven-microservices/1788418652603-677449053.png)

---

## 6. Architecture & Components

Event driven microservices need a broker producers that publish facts and consumers that subscribe independently.

- A message broker such as Kafka or RabbitMQ distributing events
- Producers that publish events describing completed actions
- Consumers that subscribe to the events relevant to their own logic
- Event contracts defining the shape of what gets published

| Communication Style Choice | Tradeoff |
|---|---|
| Having a service call every interested party directly over HTTP | Forces the producer to know about and depend on every consumer it serves |
| Publishing an event to a broker and letting consumers subscribe instead | Lets new consumers join without the producer ever changing any code |

---

## 7. Setup & Configuration

Publishing an event to Kafka needs only a producer template and a topic name configured in the service.

**yaml**

```yaml
spring:
  kafka:
    producer:
      bootstrap-servers: localhost:9092
      value-serializer: org.springframework.kafka.support.serializer.JsonSerializer
```

This exact configuration lets a service publish JSON serialized events to Kafka without any consumer needing to be known in advance.

---

## 8. Basic Implementation

Publishing an event right after completing a business action is the core pattern behind an event driven service.

**java**

```java
public void createOrder(Order order) {
    orderRepository.save(order);
    kafkaTemplate.send("order-completed", order.toEventPayload());
}
```

This exact method publishes an order completed event immediately after saving the order without knowing which services will consume it.

---

## 9. Advanced Concepts

Choosing direct calls versus published events changes how tightly a producer stays coupled to every consumer it serves.

### 9.1 Direct Calls

Having a service call every interested party directly over HTTP forces the producer to know about and depend on every consumer it serves.

### 9.2 Published Events

Publishing an event to a broker and letting consumers subscribe instead lets new consumers join without the producer ever changing any code.

![Having a service call every interested party directly over http forcing the producer to know about and depend on every consumer it serves compared to publishing an event to a broker and letting consumers subscribe instead which lets new consumers join without the producer ever changing any code](../images/spring-boot-microservices-a-to-z-event-driven-microservices/1788418653246-12336074.png)

---

## 10. Practical / Real-World Usage

An analytics team joining an existing event flow shows exactly how event driven design supports painless growth.

- An analytics team wants to track every completed order for reporting
- They add a new consumer subscribed to the existing order completed event
- The order service never changes and has no idea the new consumer exists
- The new reporting capability ships without touching production order code

![Analytics team wanting to track every completed order for reporting them adding a new consumer subscribed to the existing order completed event and the order service never changing and having no idea the new consumer exists](../images/spring-boot-microservices-a-to-z-event-driven-microservices/1788418653892-765634944.png)

---

## 11. Error Handling & Troubleshooting

Most event driven issues trace back to a missing subscriber a broker outage or an event schema that changed without warning.

| Problem | Likely Cause | Fix |
|---|---|---|
| A consumer never receives expected events | The consumer is not subscribed to the correct topic | Verify the consumer subscribes to the exact topic the producer publishes |
| Events stop flowing entirely | The broker is unavailable or unreachable | Monitor broker health and alert on connectivity issues |
| A consumer breaks after a producer change | The event schema changed without any compatibility plan | Coordinate schema changes with all known consumers in advance |
| Debugging a flow is difficult since nothing calls anything directly | There is no tracing across the asynchronous event chain | Add distributed tracing that follows events across services |

> **Note**
> 
> Event driven microservices only stay maintainable when event contracts are documented and changed with real care.

---

## 12. Testing Performance & Security

### Testing

Verify a published event is correctly consumed and acted on by every subscribed consumer in an integration test.

### Performance

Event driven communication scales well since producers never block waiting for consumers to finish processing.

### Security

Restrict who can publish to sensitive topics since a forged event can trigger real side effects in every subscriber.

---

## 13. Best Practices

- Document event contracts clearly for every published event
- Coordinate schema changes with known consumers before shipping them
- Add distributed tracing across the asynchronous event chain
- Restrict publishing access to sensitive topics
- Monitor broker health as a critical shared dependency

### Key Takeaway

1. Event driven microservices communicate by publishing facts not calls
2. Producers stay decoupled from consumers through a shared broker
3. New consumers can join without any change to the producing service
4. The next topic covers domain events as a specific event category

