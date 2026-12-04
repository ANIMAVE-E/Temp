# Consumer Groups

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-consumer-groups-m21

*Consumer groups at a basic identity level here go deeper into how a group coordinates work across its members through rebalancing and assignment strategy.*

![Consumer group basic identity with consumer groups here going deeper on coordination through rebalancing and assignment strategy focus](../images/spring-boot-microservices-a-to-z-consumer-groups-m21/1788154810344-311185272.png)

---

## 1. What are Consumer Groups?

A consumer group at a basic level is simply an identity shared by multiple consumer instances.

This topic goes deeper into exactly how that shared identity drives coordination through rebalancing and assignment strategy.

Every partition of a subscribed topic is owned by exactly one member of the group at any given moment.

When membership changes a rebalance redistributes ownership across the members that remain active.

> 💡 **Definition**
> 
> A consumer group is a set of consumer instances that coordinate to split ownership of a topic's partitions redistributing that ownership automatically whenever membership changes through a rebalance.

---

## 2. Why Consumer Group Coordination Matters

Without coordination two instances sharing a group id could accidentally process the exact same partition redundantly.

Coordination guarantees each partition has exactly one owner within a group at any given moment enabling safe horizontal scaling.

### What Coordination Provides

- Exactly one owner per partition within a group at any moment
- Automatic redistribution when a member joins or leaves
- A configurable assignment strategy controlling exactly how partitions are split
- Safe horizontal scaling of consumers sharing one group id

---

## 3. Analogy: A Warehouse Team Sharing One Order Queue

Picture a warehouse team sharing one big order queue where each worker handles a different slice of orders and a worker leaving means others automatically pick up their slice.

> 💡 **Analogy**
> 
> A warehouse team sharing one big order queue divides that queue so each worker handles a different slice of orders. If a worker leaves the remaining workers automatically pick up their slice so nothing goes unhandled. A consumer group rebalances its partitions the exact same way.

![A warehouse team sharing one big order queue with each worker handling a different slice of orders and a worker leaving meaning others automatically pick up their slice](../images/spring-boot-microservices-a-to-z-consumer-groups-m21/1788154810909-482569173.png)

---

## 4. Core Concepts

A few core ideas define exactly how a consumer group coordinates.

### 4.1 Partitions Split Across Active Members

A topic's partitions are split across whichever members are currently active within the group.

### 4.2 Rebalance Triggered On Membership Change

Any membership change joining or leaving triggers a rebalance redistributing ownership across the members that remain.

### 4.3 Assignment Strategy Decides The Exact Split

An assignment strategy determines exactly how partitions are divided among the active members during a rebalance.

![Core consumer group ideas including partitions split across active group members rebalance triggered on membership change and assignment strategy deciding the exact split](../images/spring-boot-microservices-a-to-z-consumer-groups-m21/1788154811544-266103797.png)

---

## 5. How It Works

A group coordinator manages the rebalance lifecycle whenever membership changes.

1. A new consumer joins the group or an existing one leaves
2. A group coordinator detects the membership change
3. A rebalance redistributes partitions across the members that remain
4. Each member resumes consuming its newly assigned slice

![A new consumer joining or leaving the group with a group coordinator detecting the membership change triggering a rebalance and each member resuming its new assigned slice](../images/spring-boot-microservices-a-to-z-consumer-groups-m21/1788154812489-169327865.png)

---

## 6. Architecture & Components

Coordination relies on a small set of moving pieces beyond the group id itself.

- Group coordinator as the broker role managing membership and rebalances
- Assignment strategy as the pluggable logic deciding exactly how partitions split
- Session timeout configuration influencing how quickly a departed member is detected
- Offset tracking continuing correctly across a rebalance

| Assignment Strategy | Behavior |
|---|---|
| Range | Splits each topic's partitions independently which can leave some members slightly imbalanced |
| Sticky | Minimizes partition movement across rebalances keeping prior assignments where possible |

---

## 7. Setup & Configuration

An assignment strategy is configured alongside the standard group id settings.

**yaml**

```yaml
spring: kafka: consumer: group-id: inventory-service-group properties: partition.assignment.strategy: org.apache.kafka.clients.consumer.StickyAssignor
```

This exact configuration opts into the sticky assignor instead of the default range assignor.

---

## 8. Basic Implementation

Scaling a listener horizontally is as simple as running multiple instances sharing one group id.

**java**

```java
@KafkaListener(topics = "order.events", groupId = "inventory-service-group")
public void onOrderEvent(OrderPlacedMessage message) { inventoryService.reserveStock(message.getOrderId());
}
```

Running three instances of this exact same listener with the exact same group id automatically splits the topic's partitions across them.

---

## 9. Advanced Concepts

Choosing the right assignment strategy depends on exactly how disruptive rebalances are for a given workload.

### 9.1 Range Assignor

The range assignor splits each topic's partitions independently which can leave some members slightly imbalanced.

### 9.2 Sticky Assignor

The sticky assignor instead minimizes partition movement across rebalances keeping prior assignments where possible.

![Range assignor splitting by topic independently and being able to leave some members slightly imbalanced compared to sticky assignor instead minimizing partition movement across rebalances](../images/spring-boot-microservices-a-to-z-consumer-groups-m21/1788154813267-264209649.png)

---

## 10. Practical / Real-World Usage

Scaling the inventory service shows exactly how a group automatically splits work.

- The inventory service is scaled to three instances
- All three share one group id
- Partitions automatically split across the three
- Each instance only processes the partitions it currently owns

![Inventory service scaled to three instances with all three sharing one group id and partitions automatically splitting across the three](../images/spring-boot-microservices-a-to-z-consumer-groups-m21/1788154813842-746769529.png)

---

## 11. Error Handling & Troubleshooting

Most consumer group issues come from unexpected rebalances or an unsuitable assignment strategy.

| Problem | Likely Cause | Fix |
|---|---|---|
| Frequent unwanted rebalances | A session timeout too short for actual processing time | Increase the session timeout or reduce per record processing time |
| One instance appears to get most of the partitions | The default range assignor's independent per topic split | Switch to the sticky assignor for more balanced distribution |
| Duplicate processing right after a rebalance | Offset commits lagging behind actual processing | Review commit timing relative to processing completion |
| A new instance never receives any partitions | It joined with a mismatched group id | Verify the group id matches exactly across all instances |

> **Note**
> 
> A sticky assignor generally causes less disruption than the default range assignor during frequent scaling.

---

## 12. Testing Performance & Security

### Testing

Verify that scaling a consumer up or down correctly redistributes partitions without any gaps.

### Performance

Rebalances pause consumption briefly so minimizing their frequency and disruption directly benefits throughput.

### Security

Group coordination relies on the same broker authentication already applied elsewhere in this module.

---

## 13. Best Practices

- Prefer the sticky assignor for workloads sensitive to partition movement
- Keep session timeout aligned with actual per record processing time
- Never run more consumer instances than a topic has partitions
- Monitor rebalance frequency as a signal of instability
- Keep group id consistent across every instance meant to share the same work

### Key Takeaway

1. A consumer group coordinates ownership of a topic's partitions across its members
2. A rebalance redistributes that ownership whenever membership changes
3. An assignment strategy decides exactly how the split happens
4. Sticky assignment minimizes disruption compared to the default range assignor

