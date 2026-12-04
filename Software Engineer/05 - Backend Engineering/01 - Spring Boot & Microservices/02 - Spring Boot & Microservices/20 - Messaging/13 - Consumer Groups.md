# Consumer Groups

*Spring Boot & Microservices › Messaging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-20-messaging/spring-boot-microservices-a-to-z-consumer-groups

*A consumer group unifies the queue and topic patterns letting each named group receive its own full copy of a message while distributing it point to point among the members inside that group.*

![Queue and topic seeming mutually exclusive unified by a consumer group giving one copy per group load balanced within it](../images/spring-boot-microservices-a-to-z-consumer-groups/1788113266451-850061638.png)

---

## 1. What are Consumer Groups?

A consumer group is a named collection of consumer instances that together receive and process messages from the same source.

Across different groups each group receives its own independent full copy of every message exactly like the topic's broadcast behavior.

Within a single group each individual message is delivered to only one member exactly like the queue's point to point behavior.

This reconciles the queue versus topic distinction showing that many modern brokers implement both behaviors simultaneously through this one mechanism.

> 💡 **Definition**
> 
> A consumer group is a named collection of consumers where each distinct group gets its own copy of a message like a topic but distributes it point to point within the group like a queue.

---

## 2. Why Consumer Groups Matter

Many real systems need both behaviors at once such as every independent service seeing an event while also scaling out multiple instances of any single service.

A consumer group delivers exactly that combination without requiring two separate mechanisms.

### What Consumer Groups Provide

- Independent broadcast to every distinct group exactly like a topic
- Load balanced distribution within a group exactly like a queue
- A natural fit for scaling out multiple instances of the same service
- A single unified mechanism replacing the need for two separate destination types

---

## 3. Analogy: Company Departments And Individual Staff

Think of consumer groups like several separate departments in an office each needing to see today's company memo with every department getting its own full copy while within the customer support department specifically only one staff member handles each individual ticket rather than everyone in that department redundantly.

> 💡 **Analogy**
> 
> Every department needs to see the same company memo independently exactly like the topic. But within one department multiple staff members share the actual workload so each ticket only needs one person exactly like the queue. A consumer group plays both of these roles at once.

![A company memo with every department getting its own full copy while within support only one staff member handles each individual ticket](../images/spring-boot-microservices-a-to-z-consumer-groups/1788113267015-448118566.png)

---

## 4. Core Concepts

A few core ideas define exactly how a consumer group blends the two earlier patterns.

### 4.1 Across Groups Behaves Like A Topic

Each distinct consumer group receives its own independent copy of every message exactly like the topic.

### 4.2 Within A Group Behaves Like A Queue

Members inside one group compete for each individual message exactly like the queue's point to point delivery.

### 4.3 Natural For Scaled Out Service Replicas

Multiple instances of the same service naturally join the exact same group letting them share the workload without duplicating processing.

![Core consumer group ideas including across groups behaves like a topic within a group behaves like a queue and natural for scaled out replicas](../images/spring-boot-microservices-a-to-z-consumer-groups/1788113267599-92477648.png)

---

## 5. How It Works

A single published message reaches every distinct group but only one member within each of them.

1. A message is published
2. Each distinct consumer group receives its own independent copy
3. Within that specific group only one member handles it
4. Every other consumer group remains completely unaffected by that choice

![A message published with each distinct consumer group receiving its own copy but only one member within each group handling it](../images/spring-boot-microservices-a-to-z-consumer-groups/1788113268182-541402332.png)

---

## 6. Architecture & Components

Consumer groups unify everything about queue and topic destinations.

- Queue's point to point pattern reflected within one group
- Topic's broadcast pattern reflected across distinct groups
- Consumer as the individual member instance joining a specific group
- Message ordering covered in the next topic which interacts closely with group membership

| Scope | Behavior |
|---|---|
| Across distinct groups | Each gets its own copy like a topic |
| Within one group | Members compete for each message like a queue |

---

## 7. Setup & Configuration

A consumer joins a specific named group through its own configuration.

**yaml**

```yaml
spring: kafka: consumer: group-id: inventory-service-group
```

This joins every instance of this service to the same named group letting them share the workload for any topic they consume from together.

---

## 8. Basic Implementation

Multiple deployed instances of the exact same consumer class automatically share work once configured with the same group id.

**java**

```java
@GroupListener(topic = "order.placed.topic", groupId = "inventory-service-group")
public void onOrderPlaced(OrderPlacedMessage message) { inventoryService.reserveStock(message.getOrderId());
}
```

Running several instances of this exact listener each configured with the same group id lets the broker distribute incoming messages across all of them automatically.

---

## 9. Advanced Concepts

A consumer group's exact composition determines which earlier pattern it effectively mirrors.

### 9.1 A Single Consumer Alone In A Group

A group containing exactly one consumer behaves just like a pure topic subscription since nothing competes for the message within it.

### 9.2 Many Consumers Sharing One Group

A group containing several consumers instead behaves just like pure queue distribution since members compete for each message.

![A single consumer alone in its own group behaving like a pure topic subscription compared to many consumers sharing one group behaving like pure queue distribution](../images/spring-boot-microservices-a-to-z-consumer-groups/1788113268765-592116957.png)

---

## 10. Practical / Real-World Usage

The order placed scenario repeatedly throughout this course shows exactly how consumer groups combine both behaviors.

- An OrderPlacedMessage is published
- The email service consumer group gets its own single copy
- The inventory service consumer group is scaled out to three instances sharing the same group
- Only one of those three inventory instances processes any given message

![An OrderPlacedMessage published with the email service consumer group getting one copy and the inventory service consumer group scaled to three instances](../images/spring-boot-microservices-a-to-z-consumer-groups/1788113269329-787346224.png)

---

## 11. Error Handling & Troubleshooting

Most consumer group related problems come from misconfigured group ids or misunderstanding the dual behavior.

| Problem | Likely Cause | Fix |
|---|---|---|
| Every instance of a scaled out service processes the same message redundantly | Each instance was accidentally configured with a different group id | Give every instance of the same service the exact same group id |
| A service never receives a message another independent service already got | Both services were accidentally configured with the same group id | Use a distinct group id per independent service |
| Scaling out a service does not distribute more load | All instances share a group but something else limits parallelism | Verify partitioning or the specific broker's parallelism model supports the desired scale |
| A newly added consumer never receives any prior messages | This is expected topic like behavior for a fresh group | Configure appropriate offset handling if catching up on history matters |

> **Note**
> 
> Every instance of the same logical service should share the exact same group id. A mismatched group id silently turns intended load balancing into unintended duplication or vice versa.

---

## 12. Testing Performance & Security

### Testing

Verify that scaling a service's instance count within one group distributes load rather than duplicating processing.

### Performance

Consumer groups let a system scale throughput for one logical service without affecting the independent processing for every other service.

### Security

Every member of a consumer group needs the same proper authentication to the broker as any individual consumer.

---

## 13. Best Practices

- Give every instance of the same logical service the exact same group id
- Use a distinct group id for each independent service
- Scale a service's throughput by adding instances to its existing group
- Understand a group's composition determines whether it behaves like a queue or topic
- Document which services belong to which consumer group for future discoverability

### Key Takeaway

1. A consumer group unifies the queue and topic patterns into one mechanism
2. Each distinct group gets its own copy of a message like a topic
3. Within a group members compete for each message like a queue
4. It naturally fits scaling out multiple instances of the same logical service

