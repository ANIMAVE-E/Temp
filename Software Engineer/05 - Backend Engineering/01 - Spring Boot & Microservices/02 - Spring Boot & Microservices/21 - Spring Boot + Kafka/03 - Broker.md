# Broker

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-broker-m21

*A Kafka broker is a single server process identified by its own broker id holding a specific subset of partitions and participating in replication as either a leader or a follower.*

![The general broker concept narrowed to a single Kafka server process holding a subset of partitions identified by a broker id](../images/spring-boot-microservices-a-to-z-broker-m21/1788152692383-452667210.png)

---

## 1. What is a Broker in Kafka?

A Kafka broker is a single Kafka server process which narrows the general broker concept in the earlier messaging module into a specific concrete implementation.

Each broker is identified by its own unique broker id within the cluster.

A broker holds a specific subset of the partitions covered as their own dedicated topic right after this one for whichever topics it is responsible for.

It also participates in replication acting as a leader for some partitions and a follower for others which is covered fully in the leader and follower topics later in this module.

> 💡 **Definition**
> 
> A Kafka broker is a single server process identified by a broker id holding a subset of partitions and participating in replication as a leader or follower.

---

## 2. Why Understanding The Kafka Broker Matters

Every request a producer or consumer sends ultimately reaches whichever specific broker owns the relevant partition.

Understanding exactly what a broker holds and does clarifies how the cluster achieves both scalability and fault tolerance.

### What Understanding The Kafka Broker Provides

- Clarity on how individual servers combine into the cluster
- Understanding of exactly which broker handles a given request
- Awareness of a broker's dual role as both leader and follower for different partitions
- The foundation for partition covered as the very next topic in this module

---

## 3. Analogy: One Specific Sorting Depot

Continuing the postal network think of a Kafka broker like one specific sorting depot in the chain handling only the routes assigned specifically to it rather than every route across the entire network.

> 💡 **Analogy**
> 
> No single depot in the postal network handles every route across the whole region. Each depot handles only its own assigned routes while working together with every other depot as one coordinated network. A Kafka broker plays that exact same focused role within its cluster.

![A postal network with one specific sorting depot handling only the routes assigned to it rather than every route](../images/spring-boot-microservices-a-to-z-broker-m21/1788152692933-200646965.png)

---

## 4. Core Concepts

A few core ideas define exactly what a Kafka broker does.

### 4.1 Identified By A Broker Id

Every broker has a unique broker id distinguishing it from every other broker in the same cluster.

### 4.2 Owns A Subset Of Partitions

A broker holds and directly serves requests only for the specific partitions covered in the next topic that it owns.

### 4.3 Participates In Replication

A broker can act as a leader for some partitions and a follower for others simultaneously as part of Kafka's overall replication design.

![Core Kafka broker ideas including identified by a broker id owns a subset of partitions and participates in replication as a leader or follower](../images/spring-boot-microservices-a-to-z-broker-m21/1788152693484-210627849.png)

---

## 5. How It Works

Requests are handled by whichever specific broker owns the relevant partition.

1. A request arrives for a specific partition
2. The broker that owns that partition handles it directly
3. Every other broker in the cluster handles its own separate set of partitions
4. Together all of these brokers form the cluster

![A request arriving for a specific partition handled by the broker owning it while other brokers handle their own partitions together forming the cluster](../images/spring-boot-microservices-a-to-z-broker-m21/1788152694052-872548682.png)

---

## 6. Architecture & Components

A broker is the concrete unit the cluster architecture is built from.

- The cluster as the collection of every broker working together
- Partition covered in the next topic as the unit a broker owns and serves
- Leader and follower covered later in this module as the two replication roles a broker plays
- Producer and consumer as what sends requests to a specific broker

| Concept | Scope |
|---|---|
| Cluster | The entire collection of brokers working together |
| Broker | One single server process holding a subset of partitions |

---

## 7. Setup & Configuration

Each broker is configured with its own unique id as part of the overall server configuration.

**properties**

```properties
broker.id=0
listeners=PLAINTEXT://:9092
```

This configures a specific broker with the unique id zero distinguishing it from every other broker in the same cluster.

---

## 8. Basic Implementation

A Spring Boot application interacts with brokers transparently through its bootstrap servers configuration.

**yaml**

```yaml
spring: kafka: bootstrap-servers: broker-0:9092,broker-1:9092
```

This client never needs to know which specific broker owns which partition since that routing happens transparently underneath.

---

## 9. Advanced Concepts

A single broker often plays two different roles simultaneously for different partitions.

### 9.1 Acting As Leader

A broker acts as leader for a specific partition handling every read and write request for that partition directly.

### 9.2 Acting As Follower

That exact same broker can simultaneously act as a follower for a different partition simply replicating data for that one rather than serving requests directly.

![A broker acting as leader handling all reads and writes for one partition while the same broker acts as follower just replicating data for a different partition](../images/spring-boot-microservices-a-to-z-broker-m21/1788152694637-415954292.png)

---

## 10. Practical / Real-World Usage

A specific broker in a three broker cluster shows exactly how partition ownership works in practice.

- Broker zero in a three broker cluster is assigned specific partitions
- It owns partitions zero and one of the order topic
- It handles every request for those specific partitions directly
- Requests for other partitions of that same topic go to whichever broker owns them

![Broker zero in a three broker cluster owning partitions zero and one of the order topic handling every request for those specific partitions directly](../images/spring-boot-microservices-a-to-z-broker-m21/1788152695233-423822266.png)

---

## 11. Error Handling & Troubleshooting

Most broker related problems come from confusing individual broker capacity with the cluster as a whole.

| Problem | Likely Cause | Fix |
|---|---|---|
| One specific broker becomes overloaded while others sit idle | Partition ownership is unevenly distributed | Rebalance partitions across brokers more evenly |
| A broker going down causes data loss for its partitions | No replication configured for those specific partitions | Configure appropriate replication as covered in the leader and follower topics later |
| A team assumes every broker holds a full copy of every topic | The partition ownership model was not understood | Review how partitions are distributed rather than fully duplicated per broker |
| Adding a new broker id conflicts with an existing one | Broker ids were not assigned uniquely across the cluster | Ensure every broker id is unique within the cluster |

> **Note**
> 
> A Kafka broker owns only a subset of a topic's partitions rather than the entire topic. Losing one broker without replication can mean losing data for its owned partitions.

---

## 12. Testing Performance & Security

### Testing

Verify a client can still reach every partition even when a specific broker temporarily becomes unavailable.

### Performance

Evenly distributing partitions across brokers directly determines how well load spreads across the cluster.

### Security

Every broker needs consistent authentication configuration since a client can potentially connect to any one of them.

---

## 13. Best Practices

- Assign every broker a unique id within its cluster
- Distribute partitions evenly across brokers to balance load
- Configure appropriate replication so losing one broker does not lose data
- Apply consistent security configuration across every broker
- Monitor individual broker load rather than only cluster wide metrics

### Key Takeaway

1. A Kafka broker is a single server process identified by its own broker id
2. It owns and serves requests for a specific subset of partitions covered next
3. It can act as leader for some partitions and follower for others simultaneously
4. Multiple brokers together form the cluster

