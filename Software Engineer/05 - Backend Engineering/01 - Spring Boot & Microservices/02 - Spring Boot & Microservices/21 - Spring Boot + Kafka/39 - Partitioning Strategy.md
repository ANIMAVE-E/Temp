# Partitioning Strategy

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-partitioning-strategy

*Partitioning strategy zooms out further than Kafka keys's single level of choice into topic level design decisions about exactly how many partitions a topic should have.*

![Kafka keys drive one level of choice with partitioning strategy zooming out further into topic level design decisions about partition count](../images/spring-boot-microservices-a-to-z-partitioning-strategy/1788156583751-447281770.png)

---

## 1. What is Partitioning Strategy?

Partitioning strategy is the topic level design decision of exactly how many partitions a topic should be created with.

This count bounds the maximum consumer parallelism ever achievable for that topic.

Unlike a key's per record scope this decision applies once at the whole topic level.

> 💡 **Definition**
> 
> Partitioning strategy is the topic level decision of how many partitions to create balancing maximum consumer parallelism against broker overhead.

---

## 2. Why Partitioning Strategy Matters

Too few partitions caps how far a consumer group can ever scale regardless of demand.

Too many partitions instead adds broker overhead and slows rebalances without any real benefit.

### What Partitioning Strategy Provides

- A ceiling on maximum achievable consumer parallelism
- A balance point between scaling headroom and broker overhead
- A foundation that later scaling decisions must work within
- A deliberate design choice rather than an accidental default

---

## 3. Analogy: Designing Checkout Lanes

Picture designing how many checkout lanes a store needs where too few lanes creates long lines at peak hours and too many lanes wastes staff on quiet days.

> 💡 **Analogy**
> 
> Designing how many checkout lanes a store needs is a genuine balancing act. Too few lanes creates long lines at peak hours while too many lanes wastes staff on quiet days. Partitioning strategy balances that exact same tradeoff for a Kafka topic.

![Designing how many checkout lanes a store needs with too few lanes creating long lines at peak hours and too many lanes wasting staff on quiet days](../images/spring-boot-microservices-a-to-z-partitioning-strategy/1788156584312-662188360.png)

---

## 4. Core Concepts

A few core ideas define exactly how partitioning strategy decisions play out.

### 4.1 Partition Count Bounds Parallelism

Partition count bounds the maximum consumer parallelism a group can ever achieve.

### 4.2 More Partitions Means More Overhead

More partitions means more open file handles and metadata on brokers.

### 4.3 Partition Count Can Only Grow

Partition count can only grow never shrink once a topic is created.

![Core partitioning strategy ideas including partition count bounds maximum consumer parallelism more partitions means more open file handles on brokers and partition count can only grow never shrink](../images/spring-boot-microservices-a-to-z-partitioning-strategy/1788156584862-31206472.png)

---

## 5. How It Works

A team estimates expected load and chooses a partition count with reasonable headroom before creating a topic.

1. A team estimates expected throughput and consumer count
2. A partition count is chosen with headroom for growth
3. The topic is created with that fixed partition count
4. Scaling beyond it later requires adding partitions

![Team estimating expected throughput and consumer count with partition count chosen with headroom for growth topic created with that fixed partition count and scaling beyond it later requiring adding partitions](../images/spring-boot-microservices-a-to-z-partitioning-strategy/1788156585446-97419228.png)

---

## 6. Architecture & Components

Partitioning strategy sits above the per record key decisions elsewhere in this module.

- Partition count as the actual topic creation parameter
- Broker file handles as the resource cost of more partitions
- Consumer group size as what a partition count ultimately bounds
- Admin tooling as what applies a later partition increase

| Partition Count Choice | Tradeoff |
|---|---|
| Too few partitions | Caps consumer scaling early leaving idle consumer instances without work |
| Too many partitions | Increased broker overhead and slower rebalances |

---

## 7. Setup & Configuration

A topic's partition count is set explicitly at creation time.

**java**

```java
@Bean
public NewTopic orderEventsTopic() { return TopicBuilder.name("order.events").partitions(12).replicas(3).build();
}
```

This exact bean creates the order events topic with twelve partitions giving room for future consumer scaling.

---

## 8. Basic Implementation

Adding partitions later is a one time administrative operation rather than an application code change.

**bash**

```bash
kafka-topics.sh --alter --topic order.events --partitions 24 --bootstrap-server localhost:9092
```

This exact command increases the order events topic's partition count from twelve to twenty four.

---

## 9. Advanced Concepts

Choosing the right partition count means balancing two opposing failure modes.

### 9.1 Too Few Partitions

Too few partitions caps consumer scaling early leaving idle consumer instances sitting without work assigned.

### 9.2 Too Many Partitions

Too many partitions instead adds increased broker overhead and slower rebalances.

![Too few partitions capping consumer scaling early with idle consumer instances sitting without work compared to too many partitions instead increasing broker overhead and slowing rebalances](../images/spring-boot-microservices-a-to-z-partitioning-strategy/1788156586015-871109337.png)

---

## 10. Practical / Real-World Usage

The order events topic sized for peak load shows exactly how a deliberate partition count decision pays off.

- The order events topic was sized for peak load
- Twelve partitions were chosen with growth headroom
- The service scales to twelve instances without repartitioning
- No emergency repartitioning was needed during a traffic spike

![Order events topic sized for peak load with twelve partitions chosen with growth headroom so service scales to twelve instances without repartitioning](../images/spring-boot-microservices-a-to-z-partitioning-strategy/1788156586579-296253746.png)

---

## 11. Error Handling & Troubleshooting

Most partitioning strategy related issues trace back to an under provisioned partition count discovered too late.

| Problem | Likely Cause | Fix |
|---|---|---|
| Consumer scaling stalls despite adding more instances | Partition count already at its ceiling | Increase partition count with the appropriate admin tooling |
| Ordering breaks after increasing partition count | Existing keys now hash to different partitions | Plan partition increases carefully around ordering sensitive keys |
| Broker performance degrades under a very high partition count | Excessive partitions created without genuine need | Right size partition count based on realistic throughput needs |
| Repartitioning required urgently during an incident | No headroom was planned for at topic creation time | Always provision reasonable headroom when creating a new topic |

> **Note**
> 
> Partition count can only ever grow never shrink so under provisioning is far easier to recover from than over provisioning.

---

## 12. Testing Performance & Security

### Testing

Verify a topic's chosen partition count supports the target consumer scaling ceiling under load testing.

### Performance

Partition count directly bounds achievable throughput through parallel consumption across a group.

### Security

Partitioning strategy itself introduces no new security surface beyond the standard topic access controls.

---

## 13. Best Practices

- Provision reasonable headroom above current expected consumer scaling needs
- Avoid dramatically over provisioning partitions without genuine justification
- Remember that partition count can only grow never shrink
- Plan partition increases carefully around any ordering sensitive keys
- Document the reasoning behind a chosen partition count for future reference

### Key Takeaway

1. Partitioning strategy is a topic level decision about partition count
2. It bounds the maximum consumer parallelism a group can ever achieve
3. Both too few and too many partitions carry real costs
4. Partition count can only grow never shrink so headroom matters at creation time

