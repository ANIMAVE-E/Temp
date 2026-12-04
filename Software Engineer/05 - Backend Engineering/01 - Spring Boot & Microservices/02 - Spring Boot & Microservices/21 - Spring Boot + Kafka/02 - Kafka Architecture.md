# Kafka Architecture

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-kafka-architecture

*Kafka's architecture is a cluster of multiple broker nodes each holding partitioned topics coordinated together so any single broker can serve as an entry point for the whole cluster.*

![Kafka fundamentals giving way to a big picture structural map of a cluster of broker nodes holding partitioned topics](../images/spring-boot-microservices-a-to-z-kafka-architecture/1788152612635-79351790.png)

---

## 1. What is Kafka Architecture?

Kafka architecture is the overall structural picture of a Kafka deployment built on top of the fundamentals.

A Kafka cluster consists of multiple broker nodes each a single server instance generally in the earlier messaging module.

Every topic is split into partitions covered as their own dedicated topic right after this one and those partitions are distributed across the brokers in the cluster.

A coordination layer historically ZooKeeper and increasingly the newer built in KRaft mode keeps every broker's view of the cluster consistent.

> 💡 **Definition**
> 
> Kafka architecture is a cluster of multiple broker nodes holding partitioned topics coordinated together through ZooKeeper or the newer KRaft mode.

---

## 2. Why Kafka Architecture Matters

Understanding the overall shape of a Kafka deployment gives essential context before diving into each individual piece such as partition and offset covered as dedicated topics right after this one.

Knowing that a producer or consumer connects to the cluster as a whole rather than any single broker specifically clarifies how Kafka achieves both scalability and resilience.

### What Understanding Kafka Architecture Provides

- A big picture map before the remaining topics in this module dive into individual pieces
- Clarity on how a cluster of brokers works together as a single logical system
- Awareness of the coordination layer keeping every broker's view consistent
- The foundation for understanding partitioning and replication covered later in this module

---

## 3. Analogy: A Regional Postal Sorting Network

Think of a Kafka cluster like a chain of interconnected postal sorting depots spread across a region with each depot handling different mail routes rather than everyone handling everything while a coordination office keeps every depot's map consistent.

> 💡 **Analogy**
> 
> No single postal depot handles every route across an entire region alone. Each depot specializes in certain routes while a coordination office keeps every depot's map of the network consistent. A Kafka cluster plays that exact same distributed coordinated role with brokers instead of depots.

![A regional postal network with a chain of sorting depots each handling different routes and a coordination office keeping maps consistent](../images/spring-boot-microservices-a-to-z-kafka-architecture/1788152613298-794925438.png)

---

## 4. Core Concepts

A few core ideas define the overall shape of a Kafka deployment.

### 4.1 A Cluster Of Multiple Brokers

A Kafka deployment is a cluster made of multiple broker nodes working together as one logical system.

### 4.2 Topics Split Into Partitions Distributed Across Brokers

Every topic is split into partitions covered fully in the next topic which are then distributed across the brokers in the cluster.

### 4.3 A Coordination Layer

ZooKeeper historically and the newer built in KRaft mode both serve as the coordination layer keeping every broker's metadata consistent.

![Core Kafka architecture ideas including a cluster of multiple brokers topics split into partitions distributed across brokers and a coordination layer](../images/spring-boot-microservices-a-to-z-kafka-architecture/1788152613857-946958325.png)

---

## 5. How It Works

A producer or consumer does not need to know the entire cluster topology to use it.

1. A producer or consumer connects to any single broker in the cluster
2. That broker acts as an entry point into the cluster as a whole
3. The request is routed to whichever broker owns the relevant partition
4. The coordination layer keeps every broker in sync about this ownership

![A producer or consumer connecting to any broker which acts as an entry point routing the request to the correct partition owner kept in sync by the coordination layer](../images/spring-boot-microservices-a-to-z-kafka-architecture/1788152614504-768209337.png)

---

## 6. Architecture & Components

This topic gives the overall map that every remaining topic in this module fills in with more detail.

- Broker as the individual server instance forming the cluster
- Partition covered in the next topic as the unit topics are split into
- Offset covered soon as the position tracking mechanism within a partition
- Leader and follower covered later in this module as the replication roles within a partition

| Coordination Layer | Characteristic |
|---|---|
| ZooKeeper | Historically used and requires a separate external service |
| KRaft mode | The newer built in alternative with no separate service |

---

## 7. Setup & Configuration

A producer connects to the cluster through a list of bootstrap servers rather than a single fixed broker.

**yaml**

```yaml
spring: kafka: bootstrap-servers: broker1:9092,broker2:9092,broker3:9092
```

Listing several brokers gives the client multiple ways to discover the cluster even if any one specific broker happens to be unavailable at that moment.

---

## 8. Basic Implementation

Sending a message works exactly the same regardless of the cluster's actual internal topology.

**java**

```java
kafkaTemplate.send("order.events", orderPlacedMessage);
```

This call reaches whichever broker the client happens to be connected to which then transparently routes it to the correct partition owner within the cluster.

---

## 9. Advanced Concepts

The coordination layer has evolved significantly from Kafka's original design.

### 9.1 ZooKeeper's Historical Role

ZooKeeper was historically used for cluster coordination requiring a separate external dependency to operate alongside Kafka itself.

### 9.2 KRaft Mode As The Modern Direction

KRaft mode is Kafka's own built in consensus protocol increasingly replacing ZooKeeper and removing the need for that separate external coordination service.

![ZooKeeper historically used requiring a separate external dependency compared to KRaft mode the newer built in alternative needing no external coordination service](../images/spring-boot-microservices-a-to-z-kafka-architecture/1788152615104-847511641.png)

---

## 10. Practical / Real-World Usage

A three broker production cluster shows exactly how a producer's simple connection reaches a distributed system.

- A production Kafka cluster runs across three separate broker nodes
- An order topic is split into partitions spread across all three brokers
- A producer connects to any single broker to reach the entire cluster
- The internal routing stays completely transparent to that producer's own code

![A three broker production cluster with an order topic split across all three and a producer connecting to any single broker to reach the whole cluster](../images/spring-boot-microservices-a-to-z-kafka-architecture/1788152615653-470873880.png)

---

## 11. Error Handling & Troubleshooting

Most Kafka architecture related problems come from misunderstanding how the cluster's distributed nature works.

| Problem | Likely Cause | Fix |
|---|---|---|
| A client fails to connect when one specific broker is down | Only a single broker was listed in the bootstrap servers configuration | List multiple brokers as shown in the setup section |
| A team assumes every broker holds every topic entirely | The partition distribution was not understood | Review how topics are split into partitions across brokers |
| Cluster coordination breaks unexpectedly | The external ZooKeeper dependency became unavailable | Consider KRaft mode to remove that external dependency |
| A newly added broker never receives any load | New brokers do not automatically receive existing partition data | Explicitly rebalance partitions to include the new broker |

> **Note**
> 
> A client only needs to know about a handful of brokers to reach an entire cluster. Kafka's internal routing handles finding the correct partition owner transparently.

---

## 12. Testing Performance & Security

### Testing

Test client behavior when a specific broker becomes unavailable to confirm the cluster as a whole remains reachable.

### Performance

Distributing partitions across multiple brokers directly enables the horizontal scalability.

### Security

Every broker in the cluster needs consistent authentication configuration since a client can connect to any one of them as an entry point.

---

## 13. Best Practices

- List multiple brokers in client configuration for resilience
- Understand that topics are distributed as partitions rather than fully duplicated per broker
- Consider KRaft mode for new deployments to simplify operations
- Apply consistent security configuration across every broker in the cluster
- Plan for rebalancing when adding new brokers to an existing cluster

### Key Takeaway

1. A Kafka cluster consists of multiple broker nodes working together
2. Topics are split into partitions distributed across those brokers
3. A coordination layer either ZooKeeper or the newer KRaft mode keeps the cluster consistent
4. This big picture map sets up the individual pieces covered as dedicated topics right after this one

