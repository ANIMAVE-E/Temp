# Retry Topics

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-retry-topics

*Retry topics instead offload retrying elsewhere from the blocking retry approach giving non blocking backoff through a chain of separate dedicated topics.*

![Blocking retry pauses the partition with retry topics instead offloading retrying elsewhere through non blocking backoff through separate topics](../images/spring-boot-microservices-a-to-z-retry-topics/1788155443188-922870121.png)

---

## 1. What are Retry Topics?

Retry topics are a chain of dedicated Kafka topics each holding records awaiting one specific retry attempt.

A failure routes a record into the next retry topic in the chain rather than blocking the main partition.

Delay grows across successive retry topics mirroring the exponential backoff idea but without pausing consumption.

> 💡 **Definition**
> 
> Retry topics are a chain of dedicated Kafka topics used to implement non blocking retry where each topic represents one retry attempt with a growing delay.

---

## 2. Why Retry Topics Matter

Blocking retry pauses an entire partition while waiting on a single failing record hurting throughput for every other record behind it.

Retry topics avoid that penalty letting the main partition keep moving while a failed record waits elsewhere.

### What Retry Topics Provide

- Non blocking backoff that never pauses the main partition
- A clear chain of dedicated topics representing each attempt
- Automatic routing to a dlt once the chain is exhausted
- High throughput even while some records are actively retrying

---

## 3. Analogy: A Customer Service Callback Queue

Picture a customer service line with a separate callback queue where callers do not block the main line while waiting and they are called back later once their turn comes up.

> 💡 **Analogy**
> 
> A customer service line with a separate callback queue keeps the main line free. Callers do not block the main line while waiting and they are called back later once their turn comes up. Retry topics handle a failed record the exact same way.

![A customer service line with a separate callback queue where callers do not block the main line while waiting and they are called back later once their turn comes up](../images/spring-boot-microservices-a-to-z-retry-topics/1788155443747-834430682.png)

---

## 4. Core Concepts

A few core ideas define exactly how retry topics behave.

### 4.1 Each Attempt Gets Its Own Dedicated Topic

Each retry attempt gets its own dedicated retry topic rather than sharing one queue.

### 4.2 Delay Grows Across Successive Topics

Delay grows across successive retry topics mirroring an exponential backoff pattern.

### 4.3 Main Partition Never Pauses

The main partition never pauses for retrying since failed records move entirely to a separate topic.

![Core retry topics ideas including each attempt getting its own dedicated retry topic delay growing across successive retry topics and main partition never pausing for retrying](../images/spring-boot-microservices-a-to-z-retry-topics/1788155444298-851277337.png)

---

## 5. How It Works

The RetryableTopic annotation drives this entire chain automatically.

1. A listener is annotated with RetryableTopic
2. A failure routes to a retry-0 topic
3. Successive failures move through later retry topics
4. Final exhaustion routes to the dlt

![Listener annotated with RetryableTopic with failure routing to a retry zero topic successive failures moving through later retry topics and final exhaustion routing to the dlt](../images/spring-boot-microservices-a-to-z-retry-topics/1788155444898-470961268.png)

---

## 6. Architecture & Components

Retry topics rely on Spring Kafka's dedicated non blocking retry infrastructure.

- RetryableTopic annotation as the entry point configuration
- A chain of automatically created retry topics
- RetryTopicConfiguration bean for finer control
- The exact same dlt as the final destination

| Retry Style | Tradeoff |
|---|---|
| Blocking retry | Keeps ordering strict but pauses the whole partition |
| Non blocking retry topics | Higher throughput but ordering becomes looser across attempts |

---

## 7. Setup & Configuration

The RetryableTopic annotation configures the attempt count and growing backoff directly.

**java**

```java
@RetryableTopic(attempts = "4", backoff = @Backoff(delay = 1000, multiplier = 2.0))
@KafkaListener(topics = "order.events", groupId = "inventory-service-group")
public void onOrderEvent(OrderPlacedMessage message) { inventoryService.reserveStock(message.getOrderId());
}
```

This exact configuration creates a chain of retry topics with an exponentially growing delay across four total attempts.

---

## 8. Basic Implementation

A dedicated DltHandler method can process fully exhausted records explicitly.

**java**

```java
@DltHandler
public void onDltRecord(OrderPlacedMessage message) { log.error("Order event exhausted retries orderId=" + message.getOrderId());
}
```

This exact handler runs only for records that have fully exhausted every retry topic in the chain.

---

## 9. Advanced Concepts

Choosing blocking versus non blocking retry depends on how strictly a workload needs ordering preserved.

### 9.1 Blocking Retry

Blocking retry keeps ordering strict but pauses the whole partition while waiting.

### 9.2 Non Blocking Retry Topics

Non blocking retry topics instead give higher throughput but ordering becomes looser across attempts since records move between topics.

![Blocking retry keeping ordering strict but pausing the whole partition compared to non blocking retry topics instead giving higher throughput but looser ordering](../images/spring-boot-microservices-a-to-z-retry-topics/1788155445481-342011328.png)

---

## 10. Practical / Real-World Usage

A high volume order topic that cannot afford blocking shows exactly why retry topics matter.

- A high volume order topic cannot afford blocking
- Retry topics are used instead of blocking retry
- Main partition throughput stays high during failures
- Failed records still eventually reach a dlt if they never recover

![High volume order topic cannot afford blocking with retry topics used instead of blocking retry so main partition throughput stays high during failures](../images/spring-boot-microservices-a-to-z-retry-topics/1788155446047-177958609.png)

---

## 11. Error Handling & Troubleshooting

Most retry topics related issues trace back to unexpected topic proliferation or ordering surprises.

| Problem | Likely Cause | Fix |
|---|---|---|
| Too many auto created topics clutter the cluster | A very high attempts count on RetryableTopic | Reduce the attempts count or consolidate retry configuration |
| Records appear out of order after a retry | Non blocking retry topics's inherent looser ordering | Switch to blocking retry if strict ordering is required |
| DltHandler never fires | The retry chain was never fully exhausted for that record | Verify the attempts count and backoff configuration |
| Retry topics accumulate unbounded backlog | Consumers for retry topics not scaled appropriately | Scale consumer instances for the retry topics |

> **Note**
> 
> Non blocking retry topics trade strict ordering for higher overall throughput during failures.

---

## 12. Testing Performance & Security

### Testing

Verify a deliberately failing record progresses through the expected retry topic chain before reaching a dlt.

### Performance

Retry topics meaningfully improve throughput compared to blocking retry under sustained partial failure conditions.

### Security

Every auto created retry topic should carry the exact same access controls as its source topic.

---

## 13. Best Practices

- Prefer retry topics for high volume workloads sensitive to blocking
- Reserve blocking retry for workloads that truly need strict ordering
- Keep the attempts count reasonable to avoid topic proliferation
- Apply consistent access controls across the whole retry chain
- Monitor every retry topic's backlog just like the main topic

### Key Takeaway

1. Retry topics implement non blocking retry through a chain of dedicated topics
2. Delay grows across successive topics mirroring exponential backoff
3. The main partition never pauses while a record retries elsewhere
4. Exhausted records still eventually route to the same dlt

