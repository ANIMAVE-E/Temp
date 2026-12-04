# Eventual Consistency

*Spring Boot & Microservices › Event-Driven Architecture with Spring*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-34-event-driven-architecture-with-spring/spring-boot-microservices-a-to-z-eventual-consistency-m34

*In an event driven system eventual consistency is what happens naturally once a state change spreads to other services through published events instead of a single synchronous write.*

![A producer publishing an event through a broker to two consumers that each update their own state at different times until they converge](../images/spring-boot-microservices-a-to-z-eventual-consistency-m34/1788432330237-574333181.png)

---

## 1. What is Eventual Consistency?

Eventual consistency in an event driven architecture means every service that consumes an event will eventually apply it and reach the same understanding of the world.

Each consumer applies an event at its own pace so a brief window exists where different services disagree about the current state.

That window closes once every consumer has caught up to the latest published event for the affected data.

> 💡 **Definition**
> 
> Eventual consistency in an event driven system means every consumer of an event will eventually apply it and converge on the same state. Each consumer processes events at its own pace so a temporary window of disagreement is expected. The window closes once every consumer has caught up.

---

## 2. Why Eventual Consistency Matters

Event driven services intentionally avoid a synchronous call chain because that chain ties every service's availability to every other service being up at the same instant.

Publishing an event and letting each consumer catch up independently keeps services decoupled and available even while one of them lags behind.

### What Eventual Consistency Trades Off

- A brief period where a downstream read model shows slightly stale data
- Higher availability since a slow consumer does not block the producer
- Looser coupling since services no longer need each other online at the same moment
- The need for consumers to tolerate and design around a temporary lag

---

## 3. Analogy: A News Broadcast Reaching Different Radio Stations

A news studio sends out a broadcast signal the instant a story breaks. One radio station airs it right away while another airs the exact same story a few minutes later.

> 💡 **Analogy**
> 
> A news studio broadcasts a story the moment it breaks. One radio station airs it immediately while a second station picks it up a few minutes later due to its own schedule. Listeners of both stations eventually hear the exact same news. Eventual consistency across event consumers works the same way.

![A news studio broadcasting a story that one radio station airs immediately while another airs the same story minutes later](../images/spring-boot-microservices-a-to-z-eventual-consistency-m34/1788432332083-117011744.png)

---

## 4. Core Concepts

Three ideas explain how and when consumers of an event stream converge.

### 4.1 Propagation Delay

Propagation delay is the time between an event being published and a given consumer finishing its processing of that event.

### 4.2 Convergence

Convergence is the point where every consumer has processed the same events in the same effective order and now agrees on the resulting state.

### 4.3 Per Key Ordering

Per key ordering guarantees events for the same entity such as one order are applied in the order they were published even while different entities may be processed out of sync with each other.

![Propagation delay and per key ordering feeding a convergence point that produces a temporary stale read followed by a final consistent state](../images/spring-boot-microservices-a-to-z-eventual-consistency-m34/1788432333448-741865182.png)

---

## 5. How It Works

A single order event shows exactly how a downstream service catches up to a change it did not make itself.

1. The order service publishes an order created event the moment an order is placed
2. The event lands on a topic that the inventory service consumes
3. The inventory service processes the event whenever its consumer next reaches it
4. The inventory service's local view of stock updates once processing finishes

![An order service publishing an order created event to a topic that an inventory service consumer processes with some lag before updating its local stock view](../images/spring-boot-microservices-a-to-z-eventual-consistency-m34/1788432334273-785213519.png)

---

## 6. Architecture & Components

Event driven eventual consistency relies on the same building blocks as any Kafka based architecture applied with a consistency mindset.

- A durable event broker such as Kafka that holds published events until every consumer catches up
- A partition key that keeps events for the same entity in strict order
- A local read model per service built purely from consumed events
- Consumer lag metrics that show how far behind a service currently is

| Component | Role |
|---|---|
| Event broker | Holds and delivers events to every interested consumer |
| Partition key | Keeps ordering correct for events belonging to the same entity |
| Local read model | The consumer's own view of state built from events it has processed |

---

## 7. Setup & Configuration

Keying every event by the entity id it describes is the single most important setup decision for correct convergence.

**java**

```java
kafkaTemplate.send("order-events", order.getOrderId(), new OrderCreatedEvent(order));
```

This exact call uses the order id as the partition key so every event about the same order lands on the same partition in publish order.

---

## 8. Basic Implementation

A consumer builds its own eventually consistent view purely by reacting to incoming events.

**java**

```java
@KafkaListener(topics = "order-events")
public void onOrderCreated(OrderCreatedEvent event) {
    InventorySummary summary = inventoryRepository.findByProductId(event.getProductId());
    summary.decrementStock(event.getQuantity());
    inventoryRepository.save(summary);
}
```

The inventory summary here reflects the order only once this listener has run for that specific event.

---

## 9. Advanced Concepts

Real systems need explicit handling for the two hardest parts of eventual consistency across services.

### 9.1 Handling Out Of Order Delivery

Events for the same entity should share a partition key so Kafka preserves their order. Consumers should still check an event version or timestamp before applying it defensively.

### 9.2 Read Your Own Writes

A user who just placed an order may query a read model that has not yet processed that order's event. A common fix returns the just written value directly from the write path instead of the lagging read model.

![Events keyed by order id landing on the same partition so ordered delivery per key results in state being applied in the correct sequence](../images/spring-boot-microservices-a-to-z-eventual-consistency-m34/1788432335132-468455674.png)

---

## 10. Practical / Real-World Usage

An inventory view that lags slightly behind actual sales is a normal and accepted tradeoff in event driven retail systems.

- A customer completes a purchase and the order service publishes an order placed event
- The inventory service consumer has not yet processed the event
- For a brief window the inventory dashboard still shows the pre sale stock count
- Once the consumer catches up the dashboard reflects the decremented stock

![An item being sold and an order placed event flowing to an inventory consumer that decrements stock count until the inventory view converges](../images/spring-boot-microservices-a-to-z-eventual-consistency-m34/1788432335934-366427885.png)

---

## 11. Error Handling & Troubleshooting

Most eventual consistency complaints trace back to consumer lag or missing ordering guarantees rather than a broken event itself.

| Problem | Likely Cause | Fix |
|---|---|---|
| Read model shows very stale data | Consumer lag has grown far beyond normal levels | Scale consumer instances or investigate a slow downstream call in the listener |
| Events applied in the wrong order | Events for the same entity were not keyed consistently | Always key events by the entity id they describe |
| User cannot see their own just made change | The read model has not processed the user's own event yet | Serve the just written value directly on the write path when needed |
| Two services disagree indefinitely | A consumer is stuck or has stopped processing entirely | Check consumer health and lag alerts for a stalled instance |

> **Note**
> 
> Eventual consistency is not a bug to eliminate. It is a deliberate tradeoff that buys availability and decoupling in exchange for a temporary lag.

---

## 12. Testing Performance & Security

### Testing

Publish an event in a test and poll the downstream read model until it reflects the change instead of asserting immediately after publish.

### Performance

Consumer lag is the direct measure of how far a service currently sits from full consistency so track it as a first class metric.

### Security

A stale read model should never leak more permissive access than the fully converged state would allow.

---

## 13. Best Practices

- Key every event by the entity id it describes to preserve per entity ordering
- Design UI and API consumers to tolerate a brief consistency window
- Monitor consumer lag as a direct signal of how stale a read model currently is
- Serve just written values from the write path when a user needs to see their own change
- Document which reads are eventually consistent so callers set correct expectations

### Key Takeaway

1. Eventual consistency in an event driven system comes from consumers processing events at their own pace
2. Per key ordering keeps events for the same entity applying in the correct sequence
3. Consumer lag is the direct measure of how far behind a service currently is
4. The tradeoff buys availability and decoupling in exchange for a temporary stale window

