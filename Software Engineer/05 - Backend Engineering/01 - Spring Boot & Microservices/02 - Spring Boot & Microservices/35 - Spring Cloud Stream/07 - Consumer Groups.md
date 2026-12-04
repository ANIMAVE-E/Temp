# Consumer Groups

*Spring Boot & Microservices › Spring Cloud Stream*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-35-spring-cloud-stream/spring-boot-microservices-a-to-z-consumer-groups-m35

*A consumer group is the name that decides whether two instances share the same work or each independently see the full stream of messages.*

![An orders topic feeding two consumer groups where the inventory group reserves stock and the billing group generates an invoice independently](../images/spring-boot-microservices-a-to-z-consumer-groups-m35/1788447467360-207911406.png)

---

## 1. What is a Consumer Group?

A consumer group is a named set of consumer instances that share the work of reading from a destination.

Every partition on a Kafka topic is delivered to exactly one instance within a given group at a time.

A different group reading the same destination gets its own independent full copy of the stream.

> 💡 **Definition**
> 
> A consumer group is the group property set on an input binding that names which logical service is consuming a destination. Instances sharing the same group name split the destination's partitions between them. Instances in a different group receive a completely separate copy of every message.

---

## 2. Why Consumer Groups Matter

A single instance of a service quickly becomes a bottleneck once message volume grows past what one process can handle.

Without consumer groups scaling out would mean every new instance reprocessing the exact same messages the others already handled.

### What Consumer Groups Make Possible

- Horizontal scaling of a service by adding instances that automatically share partitions
- Multiple unrelated services reading the same destination without interfering with each other
- No duplicate processing within one logical service as instances come and go
- Automatic rebalancing when an instance crashes or a new one joins

---

## 3. Analogy: The Newspaper Subscription

One newspaper gets printed once. Every subscribing household still receives its own full copy to read.

> 💡 **Analogy**
> 
> A print shop does not print a separate newspaper article per household. It prints one edition and every subscribing household receives its own full copy through delivery. Consumer groups work the same way at the group level. Each group receives its own full copy of the stream while instances inside one group split the delivery workload.

![A newspaper printed once with two separate households each subscribing and receiving their own full copy to read](../images/spring-boot-microservices-a-to-z-consumer-groups-m35/1788447468357-325303371.png)

---

## 4. Core Concepts

Whether two instances share work or duplicate it depends entirely on their group name.

### 4.1 Same Group Shares Partitions

Instances configured with the same group name each get assigned a distinct subset of the destination's partitions.

### 4.2 Different Group Sees Everything

An instance configured with a different group name is treated as a separate consumer altogether and receives every partition on its own.

![Two instances sharing one group name each getting a separate partition while a third instance in a different group receives every partition](../images/spring-boot-microservices-a-to-z-consumer-groups-m35/1788447469357-16674087.png)

---

## 5. How It Works

Joining a group triggers a rebalance that assigns partitions fairly across every active instance.

1. An instance starts up and joins the group name configured on its input binding
2. The broker or binder triggers a rebalance across every instance currently in that group
3. Partitions are assigned so each instance owns a distinct non overlapping subset
4. Each instance consumes only the partitions it was assigned

![An instance joining a configured group name triggering a rebalance that assigns partitions per instance so each consumes its own share](../images/spring-boot-microservices-a-to-z-consumer-groups-m35/1788447470108-675173042.png)

---

## 6. Architecture & Components

Consumer group behavior sits entirely on the input binding side of a functional bean.

- The group property set per input binding naming the logical consumer service
- The broker's partition assignment or rebalance protocol underneath the binder
- Offset tracking scoped to each group so groups progress through the stream independently
- Instance identity used by the broker to detect when rebalancing is needed

| Scenario | Result |
|---|---|
| Two instances same group | Partitions split between them with no duplicate processing |
| Two instances different groups | Each receives a full independent copy of every message |

---

## 7. Setup & Configuration

Setting a group is one property on the input binding next to its destination.

**yaml**

```yaml
spring:
  cloud:
    stream:
      bindings:
        reserveStock-in-0:
          destination: orders
          group: inventory-service
```

Every instance of the inventory service deployed anywhere should carry this exact same group name for correct load sharing.

---

## 8. Basic Implementation

The Consumer bean itself needs no awareness of grouping since the property alone controls the behavior.

**java**

```java
@Bean
public Consumer<OrderEvent> reserveStock() {
    return order -> inventoryService.reserve(order.getOrderId(), order.getItems());
}
```

Deploying three replicas of this same service with the same group configuration automatically splits the orders topic between them.

---

## 9. Advanced Concepts

Group size and partition count together decide the real ceiling on how far a service can scale.

### 9.1 Partition Count As A Scaling Ceiling

A group can never have more actively consuming instances than the destination has partitions since an idle instance gets no partition assigned.

### 9.2 Rebalancing On Scale Events

Adding or removing an instance from a group triggers a rebalance that briefly pauses consumption while partitions are reassigned.

![A fourth instance added to a group triggering a rebalance that redistributes partitions so each instance handles a smaller share](../images/spring-boot-microservices-a-to-z-consumer-groups-m35/1788447470924-60946662.png)

---

## 10. Practical / Real-World Usage

An orders topic consumed by two separate scaled services shows consumer groups working at production scale.

- The inventory service runs three instances all sharing group inventory-service
- The billing service runs two instances all sharing group billing-service
- Each order event is processed exactly once by the inventory group and exactly once by the billing group
- Scaling the inventory service to five instances never affects billing's independent processing

![An orders topic consumed by a three instance inventory group and a two instance billing group each processing every order exactly once](../images/spring-boot-microservices-a-to-z-consumer-groups-m35/1788447471640-333593006.png)

---

## 11. Error Handling & Troubleshooting

Group related bugs almost always come down to a mismatched or missing group name across instances.

| Problem | Likely Cause | Fix |
|---|---|---|
| Same message processed multiple times by one logical service | Instances of the service were deployed with different group names | Align every instance of the same service on one identical group name |
| Some instances sit idle doing nothing | The group has more instances than the destination has partitions | Increase partition count or reduce instance count to match |
| Frequent brief processing pauses | Instances keep joining and leaving the group causing repeated rebalances | Stabilize instance count and avoid unnecessary restarts |
| A second service never sees any messages | It reused the same group name as an existing service instead of its own | Give each independent logical service its own unique group name |

> **Note**
> 
> Leaving the group property unset gives every instance a unique generated group by default. That means every instance sees every message which is rarely the intended behavior in production.

---

## 12. Testing Performance & Security

### Testing

Run two instances against a test topic and assert messages split between them rather than both processing everything.

### Performance

Instance count within a group should track partition count closely to avoid idle instances or an under provisioned group.

### Security

Group names sometimes appear in broker access control rules so keep naming consistent with any topic level permission policy.

---

## 13. Best Practices

- Always set an explicit group name matching the logical service rather than relying on a generated default
- Size partition count to the maximum number of instances the group will ever need
- Give every independent consuming service its own unique group name
- Avoid frequent scale up and scale down cycles that trigger repeated rebalances
- Document which group names exist per destination so teams do not collide on names

### Key Takeaway

1. A consumer group's name decides whether instances share partitions or duplicate the full stream
2. Instances sharing a group name split a destination's partitions with no duplicate processing
3. Different groups on the same destination each receive their own independent full copy
4. Partition count sets the real limit on how many instances one group can usefully scale to

