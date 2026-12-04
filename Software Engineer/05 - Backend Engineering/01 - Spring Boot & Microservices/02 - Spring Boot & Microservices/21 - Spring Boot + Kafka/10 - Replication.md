# Replication

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-replication

*Replication spreads multiple copies of each partition across different brokers giving Kafka genuine durability even when a single broker is lost.*

![A single partition copy risking data loss with replication spreading copies across different brokers for durability even if one broker is lost](../images/spring-boot-microservices-a-to-z-replication/1788153399143-575309110.png)

---

## 1. What is Replication?

Replication is Kafka's mechanism for keeping multiple copies of each partition spread across different brokers.

The number of copies is controlled by the replication factor already briefly introduced when the topic topic was first covered.

One replica acts as the leader handling all reads and writes while the others act as followers passively copying data covered fully as their own dedicated topics right after this one.

If the broker holding the leader replica goes down an in sync follower is promoted automatically to become the new leader without losing any data.

> 💡 **Definition**
> 
> Replication keeps multiple copies of each partition spread across different brokers giving Kafka durability against the loss of a single broker.

---

## 2. Why Replication Matters

A single unreplicated copy of a partition would be permanently lost the moment its holding broker failed.

Replication is precisely what protects against that scenario keeping a system's data durable even through genuine hardware failure.

### What Replication Provides

- Durability against the loss of any single broker
- Automatic promotion of an in sync follower when a leader is lost
- A deliberate trade off between durability and storage cost through the replication factor
- The foundation for the leader and follower topics covered right after this one

---

## 3. Analogy: An Important Ledger Kept In Multiple Buildings

Continuing the ledger analogy from an earlier module think of replication like keeping several identical copies of an important ledger in separate buildings rather than only one copy existing anywhere so losing any single building never loses the ledger itself.

> 💡 **Analogy**
> 
> An important ledger with only one copy anywhere is lost if that single location is destroyed. Keeping several identical copies in separate buildings means losing any one building never loses the ledger itself. Replication plays that exact same protective role for a partition.

![An important ledger with only one copy existing compared to several identical copies kept in separate buildings so losing one building never loses the ledger](../images/spring-boot-microservices-a-to-z-replication/1788153399740-708746404.png)

---

## 4. Core Concepts

A few core ideas define exactly how Kafka replication behaves.

### 4.1 Multiple Replicas Per Partition

Each partition has multiple identical replicas rather than existing as a single unprotected copy.

### 4.2 Controlled By The Replication Factor

The exact number of replicas is controlled by the replication factor already introduced when a topic is created.

### 4.3 Leader And Followers

One replica acts as the leader while the rest act as followers a distinction explored fully in the two dedicated topics right after this one.

![Core replication ideas including multiple replicas per partition controlled by the replication factor already introduced and leader and followers covered next](../images/spring-boot-microservices-a-to-z-replication/1788153400303-543995938.png)

---

## 5. How It Works

A configured replication factor determines exactly how many copies of a partition exist and where they live.

1. A partition is configured with a replication factor of three
2. Three replicas are spread across three different brokers
3. One replica acts as the leader covered fully in the next topic
4. The other two act as followers covered fully in the topic right after that

![A partition configured with a replication factor of three spread across three brokers with one replica acting as leader and the other two as followers](../images/spring-boot-microservices-a-to-z-replication/1788153400887-358588862.png)

---

## 6. Architecture & Components

Replication ties directly into the broker and partition concepts earlier in this module.

- Partition as what gets replicated across brokers
- Broker as what physically stores each individual replica
- Leader covered in the very next topic as the replica handling reads and writes
- Follower covered right after that as the replica passively copying data

| Replication Factor | Broker Loss Tolerance |
|---|---|
| One | No tolerance for losing any broker |
| Three | Can tolerate losing up to two brokers without data loss |

---

## 7. Setup & Configuration

The replication factor is set directly alongside partition count when a topic is created.

**java**

```java
@Bean
public NewTopic orderEventsTopic() { return TopicBuilder.name("order.events").partitions(6).replicas(3).build();
}
```

This creates the order events topic with six partitions and a replication factor of three protecting every partition against the loss of any one broker.

---

## 8. Basic Implementation

Application code interacts with Kafka exactly the same way regardless of the replication factor configured underneath.

**java**

```java
kafkaTemplate.send("order.events", orderId.toString(), orderPlacedMessage);
```

This send call works identically whether replication factor is one or three since replication is handled transparently by Kafka itself.

---

## 9. Advanced Concepts

Losing the broker holding a leader replica does not have to mean losing that partition's data.

### 9.1 Data Loss Without Replication

Without replication losing the broker holding a partition's only copy would mean losing that data entirely.

### 9.2 Automatic Follower Promotion

With replication an in sync follower is instead promoted automatically to become the new leader letting the partition continue serving without any data loss.

![A broker holding the leader going down risking data loss without replication compared to an in sync follower promoted instead continuing without any data loss](../images/spring-boot-microservices-a-to-z-replication/1788153401470-427982299.png)

---

## 10. Practical / Real-World Usage

An order events topic with a replication factor of three shows exactly why this setting matters during a real failure.

- The order events topic is configured with a replication factor of three
- One broker crashes unexpectedly during peak traffic
- The service continues uninterrupted from the remaining healthy replicas
- No customer facing impact occurs despite the underlying infrastructure failure

![An order events topic with replication factor three where one broker crashes during peak traffic but the service continues uninterrupted from remaining replicas](../images/spring-boot-microservices-a-to-z-replication/1788153402036-858109943.png)

---

## 11. Error Handling & Troubleshooting

Most replication related problems come from an undersized replication factor or misunderstanding its actual protection.

| Problem | Likely Cause | Fix |
|---|---|---|
| Data is lost when a single broker fails | The replication factor was set too low or left at one | Increase the replication factor for critical topics |
| Storage cost is higher than expected | A high replication factor was applied to low value data | Choose replication factor deliberately based on how critical that specific data is |
| A team assumes replication alone guarantees zero downtime | The leader promotion process still takes a small amount of time | Understand replication protects data while brief leader transition delay is still possible |
| Replication factor cannot exceed the number of brokers | A cluster has fewer brokers than the desired replication factor | Add more brokers or reduce the desired replication factor accordingly |

> **Note**
> 
> Choose replication factor deliberately based on how critical a specific topic's data is. Higher replication protects against more broker failures but also costs more storage across the cluster.

---

## 12. Testing Performance & Security

### Testing

Deliberately simulate a broker failure to verify data remains available through the remaining replicas.

### Performance

A higher replication factor adds write overhead since data must be copied to more followers before being considered fully replicated.

### Security

Every replica needs consistent authentication and access controls since data now physically exists on multiple brokers.

---

## 13. Best Practices

- Choose a replication factor deliberately based on how critical a specific topic's data is
- Use at least a replication factor of three for production critical topics
- Ensure a cluster has enough brokers to support the desired replication factor
- Test broker failure scenarios explicitly to verify replication behaves as expected
- Apply consistent security configuration across every broker holding a replica

### Key Takeaway

1. Replication keeps multiple copies of each partition across different brokers
2. The replication factor deliberately trades storage cost for durability
3. One replica acts as leader while the rest act as followers covered next
4. An in sync follower is promoted automatically if the broker holding the leader is lost

