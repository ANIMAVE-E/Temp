# Eventual Consistency

*Spring Boot & Microservices › Microservices Architecture*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-23-microservices-architecture/spring-boot-microservices-a-to-z-eventual-consistency

*Eventual consistency goes deeper into the relaxed end of the general spectrum data consistency introduced and this closes out Module twenty three on microservices architecture.*

![Data consistency introduced the general spectrum with eventual consistency going deeper into that relaxed end of it and this closes out module twenty three on microservices architecture](../images/spring-boot-microservices-a-to-z-eventual-consistency/1788164256026-836928748.png)

---

## 1. What is Eventual Consistency?

Read models catch up asynchronously after a write happens.

A temporary stale window is accepted as a tradeoff.

Given enough time every replica converges to the same state.

> 💡 **Definition**
> 
> Eventual consistency is a data consistency model where a write's effects propagate asynchronously accepting a temporary stale window while guaranteeing every replica eventually converges to the same state.

---

## 2. Why Eventual Consistency Matters

Many use cases tolerate a brief delay before every service reflects the exact same state.

Accepting that brief delay lets a system scale far better than strong consistency would allow.

### What Eventual Consistency Provides

- Better scalability than strong consistency's synchronous coordination
- Resilience against a temporarily unavailable downstream consumer
- A natural fit for read models kept in sync through events
- A guaranteed eventual convergence even though not instant

---

## 3. Analogy: News Spreading Through Word Of Mouth

Picture news spreading gradually through a word of mouth network where not everyone hears it at the exact same instant and eventually everyone in the network knows the same thing.

> 💡 **Analogy**
> 
> News spreading gradually through a word of mouth network means not everyone hears it at the exact same instant. Eventually everyone in the network knows the same thing once it has fully spread. Eventual consistency propagates state the exact same gradual way.

![News spreading gradually through a word of mouth network with not everyone hearing it at the exact same instant and eventually everyone in the network knowing the same thing](../images/spring-boot-microservices-a-to-z-eventual-consistency/1788164256723-187761349.png)

---

## 4. Core Concepts

A few core ideas define exactly how eventual consistency behaves.

### 4.1 Read Models Catch Up Asynchronously

Read models catch up asynchronously after a write happens.

### 4.2 Temporary Stale Window

A temporary stale window is accepted as a tradeoff.

### 4.3 Eventual Convergence

Given enough time every replica converges to the same state.

![Core eventual consistency ideas including read models catch up asynchronously after a write happens a temporary stale window is accepted as a tradeoff and given enough time every replica converges to the same state](../images/spring-boot-microservices-a-to-z-eventual-consistency/1788164257827-649289757.png)

---

## 5. How It Works

A write's effect propagates through a published event until every consumer eventually reflects it.

1. A write commits in the owning service's database first
2. An event is published describing that change asynchronously
3. Other services consume the event on their own schedule
4. Every replica eventually reflects the exact same state

![Write committing in the owning services database first with an event published describing that change asynchronously other services consuming the event on their own schedule and every replica eventually reflecting the exact same state](../images/spring-boot-microservices-a-to-z-eventual-consistency/1788164258472-23428151.png)

---

## 6. Architecture & Components

Eventual consistency relies directly on the messaging communication infrastructure explored throughout this module.

- Event publishing as what propagates a write's effect
- Read model as the eventually consistent local copy
- Consumer lag as the metric measuring convergence delay
- Reconciliation checks as a safety net against drift

| Convergence Window | Tradeoff |
|---|---|
| Short convergence windows | Feel nearly immediate to users giving low risk of noticeable stale reads in practice |
| Long convergence windows instead | Noticeable staleness requires explicit user facing handling |

---

## 7. Setup & Configuration

A consumer maintains its own eventually consistent read model by subscribing to relevant events.

**yaml**

```yaml
spring: application: name: warehouse-dashboard-service kafka: bootstrap-servers: kafka-broker:9092
```

This exact configuration lets warehouse-dashboard-service consume inventory events to build its own eventually consistent view.

---

## 8. Basic Implementation

A listener updates a local read model whenever a relevant event arrives.

**java**

```java
@KafkaListener(topics = "inventory.updated", groupId = "warehouse-dashboard-group")
public void onInventoryUpdated(InventoryUpdatedMessage message) { warehouseDashboardRepository.updateStockDisplay(message.getProductId(), message.getStockCount());
}
```

This exact listener keeps the dashboard's local view eventually consistent with the actual inventory service.

---

## 9. Advanced Concepts

Choosing short versus long convergence windows shapes how noticeable staleness feels to users.

### 9.1 Short Convergence Windows

Short convergence windows feel nearly immediate to users giving low risk of noticeable stale reads in practice.

### 9.2 Long Convergence Windows

Long convergence windows instead have noticeable staleness require explicit user facing handling.

![Short convergence windows feeling nearly immediate to users giving low risk of noticeable stale reads in practice compared to long convergence windows instead having noticeable staleness require explicit user facing handling](../images/spring-boot-microservices-a-to-z-eventual-consistency/1788164259086-327384584.png)

---

## 10. Practical / Real-World Usage

Inventory count updating across a warehouse dashboard shows exactly how eventual consistency plays out acceptably in practice.

- The inventory count updates across a warehouse dashboard
- The dashboard consumes inventory events within a second or two
- Staff accept that brief delay as perfectly normal
- No synchronous coordination was ever needed for this view

![Inventory count updating across a warehouse dashboard with dashboard consuming inventory events within a second or two so staff accept that brief delay as perfectly normal](../images/spring-boot-microservices-a-to-z-eventual-consistency/1788164259658-511214236.png)

---

## 11. Error Handling & Troubleshooting

Most eventual consistency related issues trace back to an unmonitored convergence delay growing too large.

| Problem | Likely Cause | Fix |
|---|---|---|
| A read model feels noticeably stale to users | Consumer lag grew unnoticed beyond an acceptable threshold | Monitor consumer lag and scale consumer capacity accordingly |
| Two replicas never converge | An event was lost or a consumer permanently stalled | Add reconciliation checks detecting divergence proactively |
| Users are confused by inconsistent looking data across screens | No explicit staleness indicator shown to the user | Add a visible staleness indicator where convergence delay is meaningful |
| A business decision was made on stale data mistakenly | Eventual consistency was applied to a data type that needed strong consistency | Reclassify that data type and switch to strong consistency |

> **Note**
> 
> Eventual consistency guarantees convergence eventually but never guarantees any specific bound on how long that convergence takes.

---

## 12. Testing Performance & Security

### Testing

Verify a read model converges to the source of truth within an acceptable time window.

### Performance

Eventual consistency's asynchronous propagation lets a system scale far better than strong consistency's synchronous coordination.

### Security

Eventually consistent read models still need the exact same access controls as their source of truth.

---

## 13. Best Practices

- Monitor consumer lag continuously as the primary convergence health signal
- Add reconciliation checks to detect divergence proactively
- Show explicit staleness indicators where convergence delay is meaningful to users
- Reserve eventual consistency for data types that tolerate brief staleness
- Document accepted convergence windows explicitly for every eventually consistent read model

### Key Takeaway

1. Eventual consistency propagates a write's effect asynchronously accepting temporary staleness
2. Every replica eventually converges to the same state given enough time
3. It scales far better than strong consistency but requires designing for stale reads
4. This closes out Module twenty three's coverage of microservices architecture fundamentals

