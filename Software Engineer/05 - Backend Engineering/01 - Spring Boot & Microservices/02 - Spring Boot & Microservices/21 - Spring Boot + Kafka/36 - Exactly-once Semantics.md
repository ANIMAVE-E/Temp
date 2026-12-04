# Exactly-once Semantics

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-exactly-once-semantics

*Exactly once semantics is what idempotence and transactions together achieve as building blocks giving no duplicate and no lost processing end to end.*

![Idempotence and transactions are the building blocks with exactly once semantics as what they together achieve for no duplicate and no lost processing end to end](../images/spring-boot-microservices-a-to-z-exactly-once-semantics/1788156377584-925698319.png)

---

## 1. What is Exactly-once Semantics?

Exactly once semantics is the end to end guarantee that a record is processed precisely once neither duplicated nor lost.

It combines producer side idempotence and transactions with a consumer side offset commit joined atomically with any output write.

Its scope covers the full read process write cycle rather than any single step in isolation.

> 💡 **Definition**
> 
> Exactly once semantics is the combined guarantee across a full read process write cycle that a record's effects are applied precisely once with no duplication and no loss.

---

## 2. Why Exactly-once Semantics Matters

Some workflows cannot tolerate even occasional duplicates such as financial transaction processing.

Exactly once semantics removes the need for custom application level deduplication logic that at least once processing would otherwise require.

### What Exactly-once Semantics Provides

- No duplicate processing across the full read process write cycle
- No lost processing even across a crash mid pipeline
- Reduced need for custom deduplication logic downstream
- A precise well defined delivery guarantee for sensitive workflows

---

## 3. Analogy: A Ticket That Is Scanned And Invalidated

Picture a ticket that is scanned and invalidated instantly where no one can enter twice on the same ticket and the holder is never turned away incorrectly.

> 💡 **Analogy**
> 
> A ticket that is scanned and invalidated instantly ensures no one can enter twice on the same ticket. And the holder is never turned away incorrectly if their entry was valid. Exactly once semantics guarantees that exact same precision for Kafka processing.

![A ticket that is scanned and invalidated instantly with no one able to enter twice on the same ticket and the holder never turned away incorrectly](../images/spring-boot-microservices-a-to-z-exactly-once-semantics/1788156378132-800106352.png)

---

## 4. Core Concepts

A few core ideas define exactly how exactly once semantics is achieved.

### 4.1 Producer Side Guarantees

Producer side idempotence and transactions together prevent duplicate writes on the output side.

### 4.2 Consumer Side Atomic Offset Commit

Consumer side offset commits must be atomic with the output write itself for the guarantee to hold end to end.

### 4.3 End To End Scope

The end to end scope covers the full read process write cycle rather than just the producer or consumer alone.

![Core exactly once ideas including producer side idempotence and transactions preventing duplicate writes consumer side offset commits being atomic with output and end to end scope covering the full read process write cycle](../images/spring-boot-microservices-a-to-z-exactly-once-semantics/1788156378682-326350504.png)

---

## 5. How It Works

A transaction ties together the input offset commit and the output write into one atomic unit.

1. A consumer reads a record from a source topic
2. Processing produces an output write to another topic
3. The offset commit and output write are joined in one transaction
4. Both succeed together or both roll back together

![Consumer reading a record from a source topic with processing producing an output write to another topic offset commit and output write joined in one transaction and both succeeding or rolling back together](../images/spring-boot-microservices-a-to-z-exactly-once-semantics/1788156379247-747421637.png)

---

## 6. Architecture & Components

Exactly once semantics sits on top of every producer and consumer mechanism elsewhere in this module.

- Idempotent producer as the foundational duplicate protection
- Transactions as what joins offset commits with output writes
- Read committed isolation as the consumer side visibility guarantee
- sendOffsetsToTransaction as the API tying consumption to production atomically

| Delivery Guarantee | Tradeoff |
|---|---|
| At least once | Simpler but requires idempotent downstream handling to tolerate occasional duplicates |
| Exactly once | A stronger guarantee but with more coordination overhead across the pipeline |

---

## 7. Setup & Configuration

A consume transform produce pipeline ties offset commits to the same transaction as the output write.

**yaml**

```yaml
spring: kafka: producer: transaction-id-prefix: fraud-detection-tx- consumer: properties: isolation.level: read_committed
```

This exact configuration enables transactional production while ensuring the consumer only observes fully committed state.

---

## 8. Basic Implementation

sendOffsetsToTransaction joins the consumer's offset commit into the exact same transaction as the output write.

**java**

```java
kafkaTemplate.executeInTransaction(operations -> { operations.send("fraud.alerts", transactionId, alertMessage); operations.sendOffsetsToTransaction(offsets, consumerGroupMetadata); return true;
});
```

This exact call guarantees the alert publish and the input offset commit succeed or fail together as one atomic unit.

---

## 9. Advanced Concepts

Choosing exactly once semantics over at least once depends entirely on how sensitive a workflow is to duplicates.

### 9.1 At Least Once

At least once allows occasional duplicates which is simpler but requires idempotent downstream handling to tolerate them.

### 9.2 Exactly Once

Exactly once instead gives a stronger guarantee but with more coordination overhead across the whole pipeline.

![At least once allowing occasional duplicates being simpler but requiring idempotent downstream handling compared to exactly once instead giving a stronger guarantee but more coordination overhead](../images/spring-boot-microservices-a-to-z-exactly-once-semantics/1788156379814-608044918.png)

---

## 10. Practical / Real-World Usage

A fraud detection service reading raw transaction events shows exactly why exactly once semantics matters.

- A fraud detection service reads raw transaction events
- Flagged results are written exactly once to an alert topic
- No duplicate alerts and no missed fraudulent transaction occurs
- Downstream teams can trust the alert topic without extra deduplication

![Fraud detection service reading raw transaction events with flagged results written exactly once to an alert topic so no duplicate alerts and no missed fraudulent transaction occurs](../images/spring-boot-microservices-a-to-z-exactly-once-semantics/1788156380380-930283522.png)

---

## 11. Error Handling & Troubleshooting

Most exactly once semantics related issues trace back to a broken link between offset commit and output write.

| Problem | Likely Cause | Fix |
|---|---|---|
| Duplicate output records still appear occasionally | Offset commit not joined into the same transaction as the output | Use sendOffsetsToTransaction to bind them atomically |
| Consumers downstream see uncommitted output | Isolation level still set to read uncommitted | Switch downstream consumers to read committed isolation |
| Pipeline throughput drops sharply | Full exactly once semantics applied where at least once would suffice | Reserve exactly once semantics for sensitive workflows |
| Transaction coordinator errors under load | Too many concurrent transactional producers sharing limited coordinator capacity | Scale broker resources or reduce transactional producer concurrency |

> **Note**
> 
> Exactly once semantics only holds when every step of the read process write cycle participates in the exact same transaction.

---

## 12. Testing Performance & Security

### Testing

Verify a simulated crash mid pipeline never produces a duplicate or lost output under exactly once semantics.

### Performance

Exactly once semantics's coordination overhead makes it noticeably slower than at least once so use it deliberately.

### Security

Exactly once semantics introduces no new security surface beyond the standard transaction mechanics elsewhere in this module.

---

## 13. Best Practices

- Reserve exactly once semantics for workflows that cannot tolerate duplicates
- Always bind offset commits to output writes through the same transaction
- Configure every downstream consumer for read committed isolation
- Monitor transaction abort rates as a signal of pipeline health
- Default to at least once with idempotent handling where the stricter guarantee is not required

### Key Takeaway

1. Exactly once semantics combines idempotence and transactions end to end
2. It requires binding offset commits to output writes atomically
3. It gives a stronger guarantee than at least once at the cost of more coordination overhead
4. It suits sensitive workflows like fraud detection or financial processing

