# RabbitMQ-based Events

*Spring Boot & Microservices › Event-Driven Architecture with Spring*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-34-event-driven-architecture-with-spring/spring-boot-microservices-a-to-z-rabbitmq-based-events

*RabbitMQ takes a different approach built around exchanges and routing rules since messages are routed to queues based on rules rather than stored as a long log.*

![Kafka covered an ordered durable log model for events while rabbitmq takes a different approach built around exchanges and routing rules since messages are routed to queues based on rules rather than stored as a long log](../images/spring-boot-microservices-a-to-z-rabbitmq-based-events/1788419744915-152077336.png)

---

## 1. What are RabbitMQ-based Events?

A producer publishes to an exchange rather than directly to a queue.

Bindings and routing keys determine which queues receive each message.

A message is removed from the queue once a consumer acknowledges it.

> 💡 **Definition**
> 
> RabbitMQ based events are messages where a producer publishes to an exchange rather than directly to a queue bindings and routing keys determine which queues receive each message and a message is removed from the queue once a consumer acknowledges it.

---

## 2. Why RabbitMQ Based Events Matter

Choosing RabbitMQ when the use case really needs long term event replay leaves the system without the durable log that replay scenarios depend on.

Choosing RabbitMQ for flexible routing and Kafka for durable replay instead matches each broker to the problem it is strongest at.

### What Matching Broker To Use Case Provides

- Flexible routing patterns that fit complex fan out scenarios naturally
- A broker well suited to work queues and task distribution
- Correct expectations about what each broker is and is not good at
- Avoiding a mismatch that surfaces only after a scenario needs replay

---

## 3. Analogy: A Post Office Sorting Room

Picture a post office sorting room that routes mail to the right box by address rules where each piece of mail goes to exactly the boxes its routing rule matches and once delivered the sorting room does not keep a copy for later rereading.

> 💡 **Analogy**
> 
> A post office sorting room that routes mail to the right box by address rules has each piece of mail go to exactly the boxes its routing rule matches. Once delivered the sorting room does not keep a copy for later rereading like an archive would. RabbitMQ gives events that same rule based routing rather than a long lived durable log.

![A post office sorting room that routes mail to the right box by address rules where each piece of mail goes to exactly the boxes its routing rule matches and once delivered the sorting room does not keep a copy for later rereading](../images/spring-boot-microservices-a-to-z-rabbitmq-based-events/1788419745552-230922976.png)

---

## 4. Core Concepts

A few core ideas define exactly how RabbitMQ based events behave.

### 4.1 Publishing To Exchanges

A producer publishes to an exchange rather than directly to a queue.

### 4.2 Bindings And Routing Keys

Bindings and routing keys determine which queues receive each message.

### 4.3 Removal On Acknowledgment

A message is removed from the queue once a consumer acknowledges it.

![Core rabbitmq ideas including a producer publishes to an exchange rather than directly to a queue bindings and routing keys determine which queues receive each message and a message is removed from the queue once a consumer acknowledges it](../images/spring-boot-microservices-a-to-z-rabbitmq-based-events/1788419746168-798561194.png)

---

## 5. How It Works

A routing key checked against binding rules decides which queues a message reaches before any consumer sees it.

1. A producer publishes a message to an exchange with a routing key
2. The exchange applies its binding rules to decide which queues should receive it
3. The message is copied into every matching queue
4. A consumer reads from its queue and acknowledges to remove the message

![Producer publishing a message to an exchange with a routing key the exchange applying its binding rules to decide which queues should receive it the message being copied into every matching queue and a consumer reading from its queue and acknowledging to remove the message](../images/spring-boot-microservices-a-to-z-rabbitmq-based-events/1788419746804-427297783.png)

---

## 6. Architecture & Components

RabbitMQ based events depend on exchanges bindings queues and acknowledgment based delivery tracking.

- Exchanges such as direct topic and fanout for different routing needs
- Bindings connecting exchanges to queues with matching rules
- Queues holding messages until a consumer acknowledges them
- Dead letter exchanges catching messages that fail repeatedly

| Broker Selection Choice | Tradeoff |
|---|---|
| Choosing RabbitMQ when the use case really needs long term event replay | Leaves the system without the durable log that replay scenarios depend on |
| Choosing RabbitMQ for flexible routing and Kafka for durable replay instead | Matches each broker to the problem it is strongest at |

---

## 7. Setup & Configuration

Declaring an exchange and a bound queue needs only a short configuration in the Spring AMQP setup.

**java**

```java
@Bean
TopicExchange orderExchange() {
    return new TopicExchange("order-events");
}

@Bean
Binding binding(Queue shippingQueue, TopicExchange orderExchange) {
    return BindingBuilder.bind(shippingQueue).to(orderExchange).with("order.completed");
}
```

This exact configuration binds a shipping queue to the order events exchange for messages matching the order completed routing key.

---

## 8. Basic Implementation

Publishing with a routing key sends a message only to queues bound with a matching pattern.

**java**

```java
rabbitTemplate.convertAndSend("order-events", "order.completed", event);
```

This exact call publishes the event to the order events exchange using a routing key that determines which queues receive it.

---

## 9. Advanced Concepts

Choosing RabbitMQ for replay heavy scenarios versus matching each broker to its strength changes whether the system has the right capabilities.

### 9.1 RabbitMQ For Replay Heavy Scenarios

Choosing RabbitMQ when the use case really needs long term event replay leaves the system without the durable log that replay scenarios depend on.

### 9.2 Matching Each Broker To Its Strength

Choosing RabbitMQ for flexible routing and Kafka for durable replay instead matches each broker to the problem it is strongest at.

![Choosing rabbitmq when the use case really needs long term event replay leaving the system without the durable log that replay scenarios depend on compared to choosing rabbitmq for flexible routing and kafka for durable replay instead which matches each broker to the problem it is strongest at](../images/spring-boot-microservices-a-to-z-rabbitmq-based-events/1788419747436-784996082.png)

---

## 10. Practical / Real-World Usage

A regional priority based routing scenario shows exactly how RabbitMQ's flexible exchange model fits complex fan out needs.

- A notification service needs to route events to different queues by region and priority
- A topic exchange with routing keys like region us priority high sends each message to the right queue
- Each regional worker consumes only the messages relevant to its queue
- No custom routing logic had to be written inside any consumer

![Notification service needing to route events to different queues by region and priority a topic exchange with routing keys like region us priority high sending each message to the right queue and each regional worker consuming only the messages relevant to its queue](../images/spring-boot-microservices-a-to-z-rabbitmq-based-events/1788419748054-257242786.png)

---

## 11. Error Handling & Troubleshooting

Most RabbitMQ issues trace back to a missing binding an unacknowledged message pileup or a routing key that never matches any queue.

| Problem | Likely Cause | Fix |
|---|---|---|
| A published message never reaches any queue | No binding matches the routing key used to publish it | Verify a binding exists that matches the intended routing key |
| Messages pile up without being consumed | The consumer stopped acknowledging messages due to an error | Investigate and fix the consumer error blocking acknowledgment |
| Messages are lost after a broker restart | The queue or exchange was not declared as durable | Declare exchanges and queues as durable to survive restarts |
| A poison message blocks the whole queue | No dead letter exchange exists to catch repeatedly failing messages | Configure a dead letter exchange for messages that fail repeatedly |

> **Note**
> 
> RabbitMQ based events only stay reliable when bindings are correct and consumers acknowledge only after processing truly succeeds.

---

## 12. Testing Performance & Security

### Testing

Verify a message published with a given routing key arrives at exactly the queues that should receive it.

### Performance

RabbitMQ handles complex routing efficiently but is not designed for the long term replay throughput Kafka offers.

### Security

Restrict exchange and queue permissions since a compromised producer could otherwise publish to sensitive routing keys.

---

## 13. Best Practices

- Declare exchanges and queues as durable for production workloads
- Configure dead letter exchanges for messages that fail repeatedly
- Choose RabbitMQ for flexible routing not long term replay needs
- Restrict exchange and queue permissions to trusted services
- Monitor unacknowledged message counts as a health signal

### Key Takeaway

1. RabbitMQ routes messages through exchanges and binding rules
2. It excels at flexible routing rather than long term durable replay
3. Choosing the right broker for the use case avoids painful mismatches
4. The next topic covers event ordering across both broker types

