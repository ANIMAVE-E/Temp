# Topic

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-topic-m21

*A Kafka topic is a named feed of messages physically implemented as a set of partitions with its own retention and replication settings.*

![The general topic concept narrowed to a named category feed specifically in Kafka physically implemented as a set of partitions](../images/spring-boot-microservices-a-to-z-topic-m21/1788152793641-952264387.png)

---

## 1. What is a Topic in Kafka?

A Kafka topic is the fundamental organizing unit within Kafka narrowing the general topic concept in the earlier messaging module into a specific concrete implementation.

Physically a topic is backed by a set of partitions already touched on in the broker topic and covered fully as its own dedicated topic right after this one.

Each topic carries its own retention policy tying directly back to the retention discussion in the Kafka fundamentals topic and its own replication factor covered fully in the replication topic later in this module.

A topic can be created automatically on first use or explicitly through admin tooling with each approach carrying its own trade offs.

> 💡 **Definition**
> 
> A Kafka topic is a named feed of messages physically implemented as a set of partitions carrying its own retention policy and replication factor.

---

## 2. Why Understanding The Kafka Topic Matters

A topic is the primary unit a producer or consumer interacts with day to day.

Understanding that it is physically backed by partitions with configurable retention and replication clarifies how scalability and durability work underneath.

### What Understanding The Kafka Topic Provides

- Clarity on the fundamental organizing unit within Kafka
- Understanding of exactly what a topic is physically backed by
- Awareness that retention and replication are configured per individual topic
- The foundation for partition covered as the very next topic in this module

---

## 3. Analogy: A Named Newspaper Section

Think of a Kafka topic like a specific named section of an ongoing newspaper such as sports or finance where each section keeps its own retained archive rather than everything being mixed together in one undifferentiated feed.

> 💡 **Analogy**
> 
> A newspaper's sports section and finance section each keep their own separate archive with their own retention rules for how far back readers can look. A Kafka topic plays that exact same named organizing role letting related messages be grouped and configured independently.

![An ongoing newspaper publication with a specific named section like sports or finance keeping its own retained archive](../images/spring-boot-microservices-a-to-z-topic-m21/1788152794203-925359616.png)

---

## 4. Core Concepts

A few core ideas define exactly what a Kafka topic is.

### 4.1 Fundamental Organizing Unit

A topic is the fundamental organizing unit within Kafka that producers and consumers interact with.

### 4.2 Physically Backed By Partitions

A topic is physically implemented as a set of partitions covered fully in the very next topic in this module.

### 4.3 Retention And Replication Configured Per Topic

Each individual topic carries its own retention policy and replication factor rather than sharing one setting across the entire cluster.

![Core Kafka topic ideas including fundamental organizing unit physically backed by a set of partitions and retention and replication configured per topic](../images/spring-boot-microservices-a-to-z-topic-m21/1788152794753-820062018.png)

---

## 5. How It Works

A producer interacts with a topic by name while Kafka handles the underlying partitioning transparently.

1. A producer sends a message to a named topic
2. Kafka resolves that topic to its underlying set of partitions
3. The message lands in one specific partition covered fully in the next topic
4. It is retained according to that specific topic's own retention policy

![A producer sending to a named topic resolved to its underlying partitions with the message landing in one partition retained according to that topic's policy](../images/spring-boot-microservices-a-to-z-topic-m21/1788152795317-1230268.png)

---

## 6. Architecture & Components

A topic sits at the center of everything a producer or consumer configures when working with Kafka.

- Partition covered in the next topic as the physical unit a topic is built from
- Broker as what physically holds and serves a topic's partitions
- Retention generally in the fundamentals topic configured per individual topic
- Replication factor covered fully in a later topic also configured per individual topic

| Setting | Configured At |
|---|---|
| Retention period | Per individual topic |
| Replication factor | Per individual topic |

---

## 7. Setup & Configuration

A topic can be explicitly declared as a Spring bean with specific settings rather than relying on auto creation.

**java**

```java
@Bean
public NewTopic orderEventsTopic() { return TopicBuilder.name("order.events").partitions(6).replicas(3).build();
}
```

This explicitly creates the order events topic with six partitions and a replication factor of three rather than letting Kafka create it automatically with default settings.

---

## 8. Basic Implementation

A producer simply sends to the topic by name once it exists.

**java**

```java
kafkaTemplate.send("order.events", orderPlacedMessage);
```

This call sends the message to the order events topic already configured above with Kafka handling the underlying partition assignment transparently.

---

## 9. Advanced Concepts

How a topic gets created has real consequences for predictability.

### 9.1 Auto Creation On First Use

A topic can be automatically created the first time a producer sends to a name that does not yet exist which is convenient but relies on potentially unpredictable default settings.

### 9.2 Explicit Creation Through Admin Tooling

Explicitly creating a topic through admin tooling or a declared bean instead gives deliberate control over its partitions and replication factor.

![A topic auto created on first use being convenient but relying on unpredictable defaults compared to explicit creation through admin tooling giving deliberate control](../images/spring-boot-microservices-a-to-z-topic-m21/1788152795884-309355690.png)

---

## 10. Practical / Real-World Usage

An order events topic created explicitly shows exactly how deliberate configuration pays off in production.

- The order events topic is created explicitly rather than relying on auto creation
- Six partitions and a replication factor of three are deliberately configured
- Seven day retention is configured to support replay needs for analytics
- Every setting is chosen deliberately rather than left to unpredictable defaults

![An order events topic created explicitly with six partitions a replication factor of three and seven day retention configured for replay needs](../images/spring-boot-microservices-a-to-z-topic-m21/1788152796433-931925491.png)

---

## 11. Error Handling & Troubleshooting

Most topic related problems come from relying on unpredictable auto creation defaults or misconfigured settings.

| Problem | Likely Cause | Fix |
|---|---|---|
| A topic ends up with far fewer partitions than needed | It was auto created with an unsuitable default partition count | Explicitly create the topic with a deliberate partition count as shown in the setup section |
| Data loss occurs when a single broker goes down | The topic's replication factor was set too low | Increase the replication factor for that specific topic |
| Older data disappears sooner than expected for replay purposes | The topic's retention policy was configured too short | Extend that specific topic's retention period |
| A new topic appears unexpectedly from a producer typo | Auto creation silently created a topic from a misspelled name | Disable auto creation in production and rely on explicit topic creation |

> **Note**
> 
> Prefer explicit topic creation over relying on auto creation in production. A misspelled topic name under auto creation silently creates an entirely new unintended topic.

---

## 12. Testing Performance & Security

### Testing

Verify a topic's actual configured partition count and replication factor match what was explicitly intended.

### Performance

The partition count directly bounds how much parallelism a topic can support across consumers.

### Security

Individual topics can carry their own access control lists restricting which clients are authorized to produce or consume from them.

---

## 13. Best Practices

- Prefer explicit topic creation over relying on auto creation in production
- Choose a partition count deliberately based on genuine parallelism needs
- Set a replication factor appropriate for how critical that topic's data is
- Configure retention deliberately based on actual replay requirements
- Disable auto creation in production environments to prevent accidental topics

### Key Takeaway

1. A Kafka topic is a named feed physically implemented as a set of partitions covered next
2. It carries its own retention policy and replication factor independently
3. It can be auto created or explicitly created with each carrying real trade offs
4. This is the fundamental organizing unit every producer and consumer works with

