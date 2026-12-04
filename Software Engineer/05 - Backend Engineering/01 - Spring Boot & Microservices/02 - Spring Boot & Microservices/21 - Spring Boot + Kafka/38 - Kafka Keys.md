# Kafka Keys

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-kafka-keys

*Kafka keys are what drives the partition choice that message ordering depends on deserving a deep dive into key design rather than just ordering alone.*

![Message ordering depends on partition choice with Kafka keys as what drives that choice through a deep dive into key design rather than just ordering](../images/spring-boot-microservices-a-to-z-kafka-keys/1788156513937-112570975.png)

---

## 1. What are Kafka Keys?

A Kafka key is an optional byte payload attached to every record used by the default partitioner to pick a partition.

The key is hashed deterministically so the exact same key always maps to the exact same partition.

A null key instead falls back to round robin distribution across available partitions.

> 💡 **Definition**
> 
> A Kafka key is an optional per record value hashed deterministically by the default partitioner to pick a target partition ensuring the same key always lands on the same partition.

---

## 2. Why Kafka Keys Matter

Key choice directly determines both ordering guarantees and how evenly load spreads across a topic's partitions.

A poor key choice can create hot partitions while a good one balances load while preserving needed ordering.

### What Kafka Keys Provide

- Deterministic partition assignment for a given key
- The mechanism underlying message ordering guarantees
- A lever for controlling load distribution across partitions
- A meaningful grouping concept for related records

---

## 3. Analogy: A Library Catalog Number

Picture a library catalog number on each book where the same number always points to the same shelf and a different number could land anywhere else entirely.

> 💡 **Analogy**
> 
> A library catalog number on each book means the same number always points to the same shelf. A different number could land anywhere else entirely depending on how the catalog is organized. Kafka keys determine partition placement the exact same way.

![A library catalog number on each book with same number always pointing to the same shelf and a different number able to land anywhere else entirely](../images/spring-boot-microservices-a-to-z-kafka-keys/1788156514513-252404209.png)

---

## 4. Core Concepts

A few core ideas define exactly how Kafka keys behave.

### 4.1 Key Is Hashed Deterministically

A key is hashed to pick a partition deterministically ensuring consistent placement across every send.

### 4.2 Null Key Falls Back To Round Robin

A null key falls back to round robin distribution spreading records evenly with no ordering guarantee.

### 4.3 Key Cardinality Affects Distribution

Key cardinality affects how evenly load spreads across the available partitions.

![Core Kafka key ideas including key is hashed to pick a partition deterministically null key falls back to round robin distribution and key cardinality affects how evenly load spreads](../images/spring-boot-microservices-a-to-z-kafka-keys/1788156515196-896953550.png)

---

## 5. How It Works

The default partitioner's hash function is what determines a key's partition assignment.

1. A producer calls send with a key
2. The default partitioner hashes the key bytes
3. Hash modulo partition count picks the partition
4. Every future record with that key lands there

![Producer calling send with a key with default partitioner hashing the key bytes hash modulo partition count picking the partition and every future record with that key landing there](../images/spring-boot-microservices-a-to-z-kafka-keys/1788156515966-780856894.png)

---

## 6. Architecture & Components

Keys are a foundational piece of the partitioning mechanics elsewhere in this module.

- Default partitioner as what implements the hashing logic
- Key serializer as what converts a key into bytes
- Partition count as the modulus applied to the hash
- Custom partitioner as an alternative to the default hashing strategy

| Key Cardinality | Distribution Outcome |
|---|---|
| Low cardinality like region code | Risks a few hot partitions under load |
| High cardinality instead | Spreads load evenly but loses coarse grouping |

---

## 7. Setup & Configuration

No special configuration is needed beyond simply passing a meaningful key on every send call.

**java**

```java
kafkaTemplate.send("order.events", orderId, orderPlacedMessage);
```

This exact call uses orderId as the key giving deterministic partition placement per order.

---

## 8. Basic Implementation

A custom partitioner can override the default hashing strategy entirely if needed.

**java**

```java
public class RegionAwarePartitioner implements Partitioner { @Override public int partition(String topic, Object key, byte[] keyBytes, Object value, byte[] valueBytes, Cluster cluster) { return Math.abs(key.hashCode()) % cluster.partitionCountForTopic(topic); }
}
```

This exact custom partitioner implements the exact same style of hashing logic used by the default but is fully swappable for specialized needs.

---

## 9. Advanced Concepts

Choosing a key's cardinality directly trades even distribution against coarse grouping needs.

### 9.1 Low Cardinality Key

A low cardinality key like a region code risks a few hot partitions under load.

### 9.2 High Cardinality Key

A high cardinality key instead spreads load evenly but loses coarse grouping across related records.

![Low cardinality key like region code risking a few hot partitions under load compared to high cardinality key instead spreading load evenly but losing coarse grouping](../images/spring-boot-microservices-a-to-z-kafka-keys/1788156516598-166965966.png)

---

## 10. Practical / Real-World Usage

The order service evaluating key choices shows exactly how this tradeoff plays out in practice.

- The order service evaluates key choices
- Order id is chosen over customer id deliberately
- Even partition spread is achieved without sacrificing per order ordering
- Customer id would have grouped too many orders onto too few partitions

![Order service evaluating key choices with order id chosen over customer id deliberately for even partition spread without sacrificing per order ordering](../images/spring-boot-microservices-a-to-z-kafka-keys/1788156517163-178822726.png)

---

## 11. Error Handling & Troubleshooting

Most key related issues trace back to a poor cardinality choice or an unintended null key.

| Problem | Likely Cause | Fix |
|---|---|---|
| One or two partitions receive far more traffic than others | A low cardinality key like a region code or status flag | Choose a higher cardinality key such as an entity id |
| Ordering unexpectedly breaks for related records | A null key used where a consistent key was expected | Always set a meaningful key when ordering matters |
| A custom partitioner behaves inconsistently across restarts | Non deterministic logic inside the custom hashing implementation | Ensure the custom partitioner's logic is purely deterministic |
| Key based grouping seems to lose data downstream | A key chosen too broadly grouping unrelated records together | Reevaluate key granularity against actual grouping needs |

> **Note**
> 
> A key choice should balance even load distribution against whatever ordering guarantee an application needs.

---

## 12. Testing Performance & Security

### Testing

Verify actual partition distribution under a representative key's cardinality before relying on it in production.

### Performance

An uneven key distribution can silently limit the parallelism Kafka is otherwise designed to offer.

### Security

Keys should avoid containing sensitive data since they are visible in broker logs and monitoring tooling more casually than the payload.

---

## 13. Best Practices

- Choose a key representing the actual entity needing ordering
- Avoid low cardinality keys that risk creating hot partitions
- Never place sensitive data directly inside a key
- Monitor partition level throughput to catch skewed key distributions early
- Document the reasoning behind every non obvious key choice

### Key Takeaway

1. Kafka keys deterministically drive partition assignment through hashing
2. A null key falls back to round robin distribution with no ordering guarantee
3. Key cardinality directly trades even distribution against coarse grouping
4. Key choice should be made deliberately with both ordering and load in mind

