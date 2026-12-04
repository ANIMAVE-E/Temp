# Event Publishing after Transaction

*Spring Boot & Microservices › Event-Driven Architecture with Spring*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-34-event-driven-architecture-with-spring/spring-boot-microservices-a-to-z-event-publishing-after-transaction

*Publishing an event only after the transaction that produced it commits is what stops downstream services from reacting to a change that later gets rolled back.*

![A service method committing a transaction which then fires an afterCommit callback that publishes an event to the broker](../images/spring-boot-microservices-a-to-z-event-publishing-after-transaction/1788446826803-910097001.png)

---

## 1. What is Event Publishing after Transaction?

Event publishing after transaction is the practice of sending an event to a broker only once the local database transaction that caused it has committed successfully.

The event is raised inside the transactional method but the actual send to Kafka or RabbitMQ is deferred until the commit finishes.

If the transaction rolls back the deferred publish never runs and no event goes out.

> 💡 **Definition**
> 
> Event publishing after transaction means an event raised inside a transactional method is only sent to the broker once that transaction commits. Spring achieves this with a transaction synchronization callback registered on the current transaction. A rollback simply discards the pending publish instead of sending it.

---

## 2. Why Event Publishing after Transaction Matters

A naive implementation calls the Kafka template directly inside the same method that saves to the database.

If that method's transaction later rolls back for any reason the event has already left the process and downstream services act on a change that never took effect in the source of truth.

### What This Discipline Prevents

- Downstream services reacting to a row that got rolled back and no longer exists
- Inventory or shipping actions triggered for an order that failed to save
- Data drift between the producing service and every consumer of its events
- Hard to reproduce bugs that only show up when a save fails after the publish call

---

## 3. Analogy: The Kitchen Pass Window

A waiter only serves a dish once the chef passes it through the kitchen window. A half cooked dish never reaches a table.

> 💡 **Analogy**
> 
> A busy kitchen has a strict rule. A waiter never carries a dish to a table until the chef physically passes it through the window. A dish still on the stove or sent back for rework never reaches a customer. Publishing after commit works the same way. The event only leaves the kitchen once the transaction has fully finished cooking.

![A chef cooking a dish and passing it through the kitchen window before a waiter serves it to a customer](../images/spring-boot-microservices-a-to-z-event-publishing-after-transaction/1788446827869-711215012.png)

---

## 4. Core Concepts

The difference between publishing early and publishing after commit shows up only when a rollback happens.

### 4.1 Publish Before Commit

Sending the event inside the same method before the transaction finishes risks a ghost event if the surrounding transaction rolls back afterward.

### 4.2 Publish After Commit

Deferring the send until the transaction has committed guarantees the event only goes out for a change that is permanently visible in the database.

![Publishing before commit risking a ghost event on rollback compared against publishing after commit sending nothing on rollback](../images/spring-boot-microservices-a-to-z-event-publishing-after-transaction/1788446828664-556547143.png)

---

## 5. How It Works

Spring ties the deferred publish to the current transaction using its synchronization mechanism.

1. A transactional method calls ApplicationEventPublisher to raise a domain event
2. TransactionSynchronizationManager registers the listener as an afterCommit callback instead of running it immediately
3. The method finishes and the surrounding transaction commits
4. Only then does the afterCommit listener run and send the event to the broker

![A transactional method raising an event through ApplicationEventPublisher which registers an afterCommit callback that fires only once the transaction commits](../images/spring-boot-microservices-a-to-z-event-publishing-after-transaction/1788446829365-125004661.png)

---

## 6. Architecture & Components

Two Spring building blocks cooperate to make deferred publishing possible without any manual bookkeeping.

- ApplicationEventPublisher to raise an in process domain event from inside the transactional method
- An event listener annotated with TransactionalEventListener bound to the AFTER_COMMIT phase
- The broker client such as KafkaTemplate invoked from inside that listener
- The active PlatformTransactionManager whose commit triggers the deferred callback

| Approach | Tradeoff |
|---|---|
| TransactionalEventListener AFTER_COMMIT | Simple and built into Spring but the event is lost if the process crashes between commit and send |
| Transactional outbox table | Survives a crash between commit and send at the cost of extra infrastructure |

---

## 7. Setup & Configuration

No special configuration is required beyond enabling Spring's standard event infrastructure which is active by default in any Spring Boot application.

**java**

```java
public class OrderPlacedEvent {
    private final Long orderId;

    public OrderPlacedEvent(Long orderId) {
        this.orderId = orderId;
    }

    public Long getOrderId() {
        return orderId;
    }
}
```

This plain event class carries only the data a listener needs to build the outbound message.

---

## 8. Basic Implementation

The service method raises the event through ApplicationEventPublisher without knowing anything about brokers or transaction phases.

**java**

```java
@Service
public class OrderService {

    private final OrderRepository orderRepository;
    private final ApplicationEventPublisher publisher;

    public OrderService(OrderRepository orderRepository, ApplicationEventPublisher publisher) {
        this.orderRepository = orderRepository;
        this.publisher = publisher;
    }

    @Transactional
    public void placeOrder(Order order) {
        orderRepository.save(order);
        publisher.publishEvent(new OrderPlacedEvent(order.getId()));
    }
}
```

A listener bound to AFTER_COMMIT does the actual send to Kafka once the transaction finishes.

**java**

```java
@Component
public class OrderEventListener {

    private final KafkaTemplate<String, OrderPlacedEvent> kafkaTemplate;

    public OrderEventListener(KafkaTemplate<String, OrderPlacedEvent> kafkaTemplate) {
        this.kafkaTemplate = kafkaTemplate;
    }

    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    public void onOrderPlaced(OrderPlacedEvent event) {
        kafkaTemplate.send("order-events", event.getOrderId().toString(), event);
    }
}
```

---

## 9. Advanced Concepts

AFTER_COMMIT is not the only phase and it is not the only failure mode worth planning for.

### 9.1 Other Transaction Phases

TransactionalEventListener also supports BEFORE_COMMIT AFTER_ROLLBACK and AFTER_COMPLETION phases for cases that need to react to a rollback rather than skip it.

### 9.2 The Gap Between Commit And Send

A crash right after commit but before the Kafka send still loses the event because nothing durable recorded the pending publish. A transactional outbox closes this gap by persisting the pending event in the same transaction as the business write.

![A business row and outbox row saved together in one transaction with a separate relay reading the outbox row and sending it to Kafka](../images/spring-boot-microservices-a-to-z-event-publishing-after-transaction/1788446830855-994995512.png)

---

## 10. Practical / Real-World Usage

An order checkout flow shows why deferring the publish to after commit protects every downstream consumer.

- A checkout request saves the order row inside a transaction
- The transaction commits successfully making the order permanently visible
- Only then does the OrderPlaced event fire and reach the broker
- Inventory and shipping services both react to an order that is guaranteed to exist

![A checkout request saving an order row committing the transaction then publishing an OrderPlaced event that inventory and shipping services react to](../images/spring-boot-microservices-a-to-z-event-publishing-after-transaction/1788446831794-125442147.png)

---

## 11. Error Handling & Troubleshooting

Most bugs in this area trace back to publishing at the wrong moment or losing the event between commit and send.

| Problem | Likely Cause | Fix |
|---|---|---|
| Event fires for a row that was rolled back | The publish call runs directly instead of through an AFTER_COMMIT listener | Move the broker call into a TransactionalEventListener bound to AFTER_COMMIT |
| Listener never runs at all | publishEvent was called outside any active transaction so there is nothing to commit | Wrap the call in a Transactional method or use phase AFTER_COMPLETION |
| Event lost after a crash right after commit | Nothing durable recorded the pending publish before the process died | Use a transactional outbox table instead of a pure in memory listener |
| Listener throws and rolls back an already committed transaction | A synchronous AFTER_COMMIT listener exception cannot roll anything back but can break other listeners | Catch and log exceptions inside the listener instead of letting them propagate |

> **Note**
> 
> AFTER_COMMIT listeners run in the same thread right after commit by default. A slow listener adds latency to the caller even though the transaction has already finished.

---

## 12. Testing Performance & Security

### Testing

Trigger a rollback in a test and assert the listener never fires. Trigger a successful commit and assert the broker send happens exactly once.

### Performance

A synchronous AFTER_COMMIT listener adds its own latency to the request thread so keep the broker send fast or move it to an async listener.

### Security

An event payload built from a persisted entity can leak internal fields if it is serialized directly so map it to a dedicated event class instead.

---

## 13. Best Practices

- Always bind broker publishing listeners to the AFTER_COMMIT phase not the default synchronous phase
- Keep the raised event a small plain object instead of the full persisted entity
- Catch exceptions inside AFTER_COMMIT listeners since they run after the transaction has already finished
- Move to a transactional outbox once losing an event between commit and send becomes unacceptable
- Never call the broker client directly from inside the transactional method body

### Key Takeaway

1. Publishing after transaction defers the broker send until the local commit succeeds
2. TransactionalEventListener with phase AFTER_COMMIT is the standard Spring mechanism for this
3. A rollback simply discards the pending event instead of sending a ghost update
4. A transactional outbox closes the remaining gap between commit and an actual crash proof send

