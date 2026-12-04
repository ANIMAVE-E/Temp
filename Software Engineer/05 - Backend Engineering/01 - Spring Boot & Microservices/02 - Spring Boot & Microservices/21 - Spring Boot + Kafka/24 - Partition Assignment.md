# Partition Assignment

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-partition-assignment

*Partition assignment is the actual outcome that consumer groups's rebalance mechanism produces deciding exactly which member owns which partition.*

![Consumer groups rebalance mechanism with partition assignment deciding the actual outcome of which member owns which partition exactly](../images/spring-boot-microservices-a-to-z-partition-assignment/1788154879031-607973187.png)

---

## 1. What is Partition Assignment?

Partition assignment is exactly which partition each member of a consumer group ends up owning after a rebalance.

An assignor implementation runs an algorithm deciding that exact split among the currently active members.

Every partition is owned by exactly one member ensuring no duplicate or missed processing across the group.

> 💡 **Definition**
> 
> Partition assignment is the concrete mapping produced during a rebalance specifying exactly which partition each active group member owns.

---

## 2. Why Partition Assignment Matters

A poor assignment can leave some members overloaded while others sit mostly idle.

How disruptive a rebalance feels to a running application depends heavily on which assignor strategy is chosen.

### What Assignment Determines

- Exactly which partition each member owns after a rebalance
- How evenly load is spread across active members
- How much movement occurs across a rebalance
- Whether processing pauses briefly or continues incrementally during reassignment

---

## 3. Analogy: A Dealer Handing Out Cards

Picture a dealer handing out cards around a table where each seat gets a clear and distinct hand and no card ever goes to two seats at once.

> 💡 **Analogy**
> 
> A dealer handing out cards around a table gives each seat a clear and distinct hand ensuring no card ever goes to two seats at once. Partition assignment plays that exact same dealing role handing each partition to exactly one consumer.

![A dealer handing out cards around a table with each seat getting a clear and distinct hand and no card ever going to two seats at once](../images/spring-boot-microservices-a-to-z-partition-assignment/1788154879594-111169838.png)

---

## 4. Core Concepts

A few core ideas define exactly how partition assignment behaves.

### 4.1 Every Partition Owned By Exactly One Member

The assignment guarantees exactly one owning member per partition at any given moment.

### 4.2 Assignor Implementation Controls The Algorithm

A pluggable assignor implementation controls exactly how the split algorithm decides ownership.

### 4.3 Reassignment Happens On Every Rebalance

A fresh assignment is computed on every rebalance triggered by any membership change.

![Core partition assignment ideas including every partition owned by exactly one member assignor implementation controlling the algorithm and reassignment happening on every rebalance](../images/spring-boot-microservices-a-to-z-partition-assignment/1788154880142-391694771.png)

---

## 5. How It Works

One elected member computes the assignment on behalf of the whole group.

1. The group coordinator collects every member's subscriptions
2. One member is elected as the group leader
3. The leader runs the assignor algorithm locally
4. The computed assignment is distributed back to all members

![Group coordinator collecting member subscriptions with one member elected as group leader running the assignor algorithm locally and distributing the assignment back to all members](../images/spring-boot-microservices-a-to-z-partition-assignment/1788154880726-87404660.png)

---

## 6. Architecture & Components

Assignment sits directly between rebalance detection and actual consumption resuming.

- Group coordinator as what detects membership and drives the rebalance
- Group leader as the single member computing the assignment locally
- Assignor implementation as the pluggable algorithm itself
- Consumer client library applying the received assignment locally

| Assignor Family | Rebalance Style |
|---|---|
| Eager assignors | Revoke every partition before any reassignment causing a brief full stop |
| Cooperative sticky assignor | Incremental rebalance without a full stop |

---

## 7. Setup & Configuration

The assignor is configured the same way any other consumer property is set.

**yaml**

```yaml
spring: kafka: consumer: group-id: inventory-service-group properties: partition.assignment.strategy: org.apache.kafka.clients.consumer.CooperativeStickyAssignor
```

This exact configuration opts into the cooperative sticky assignor for incremental rebalancing.

---

## 8. Basic Implementation

No listener code changes when switching assignors since the change is purely configuration.

**java**

```java
@KafkaListener(topics = "order.events", groupId = "inventory-service-group")
public void onOrderEvent(OrderPlacedMessage message) { inventoryService.reserveStock(message.getOrderId());
}
```

This exact same listener receives whatever partitions the configured assignor ultimately grants it.

---

## 9. Advanced Concepts

The choice between eager and cooperative assignors shapes exactly how disruptive rebalances feel.

### 9.1 Cooperative Sticky Assignor

The cooperative sticky assignor instead enables incremental rebalance without a full stop across the whole group.

### 9.2 Eager Assignors

Eager assignors instead revoke every partition before any reassignment causing a brief full stop across the group.

![Cooperative sticky assignor instead enabling incremental rebalance without full stop compared to eager assignors instead revoking every partition before any reassignment](../images/spring-boot-microservices-a-to-z-partition-assignment/1788154881293-624240628.png)

---

## 10. Practical / Real-World Usage

A six partition topic with three consumers shows exactly how an even split looks.

- A six partition topic runs with three consumers
- The assignor splits them two partitions each
- Each consumer processes only its owned two partitions
- No partition is ever left unowned

![Six partition topic with three consumers with the assignor splitting them two partitions each and each consumer processing only its owned two partitions](../images/spring-boot-microservices-a-to-z-partition-assignment/1788154881855-426982748.png)

---

## 11. Error Handling & Troubleshooting

Most assignment issues come from mismatched assignor configuration or uneven partition counts.

| Problem | Likely Cause | Fix |
|---|---|---|
| One consumer ends up with far more partitions than others | The default range assignor's independent per topic split | Switch to a sticky or cooperative sticky assignor instead |
| Every consumer stops briefly during scaling | An eager assignor revoking every partition first | Switch to the cooperative sticky assignor for incremental rebalancing |
| Assignment mismatch errors across members | Members configured with different assignor implementations | Ensure every member in the group uses the exact same assignor configuration |
| Some partitions never get assigned | More partitions than active consumer instances is fine but a stalled member can appear this way | Verify every expected member is alive and has joined the group |

> **Note**
> 
> Every member of a consumer group must use the exact same assignor configuration or assignment can fail entirely.

---

## 12. Testing Performance & Security

### Testing

Verify that scaling a group up or down produces the expected balanced assignment across members.

### Performance

A cooperative sticky assignor meaningfully reduces the throughput dip caused by frequent rebalances.

### Security

Partition assignment itself introduces no new security surface beyond the broker authentication elsewhere in this module.

---

## 13. Best Practices

- Prefer the cooperative sticky assignor for production workloads
- Keep assignor configuration identical across every member of a group
- Size a topic's partition count with future scaling headroom in mind
- Monitor assignment balance as a signal of consumer health
- Avoid mixing assignor families within the exact same group

### Key Takeaway

1. Partition assignment decides exactly which member owns which partition
2. A group leader computes the assignment locally using a pluggable assignor
3. Cooperative sticky assignment avoids the full stop that eager assignors cause
4. Consistent assignor configuration across a group is required for correct assignment

