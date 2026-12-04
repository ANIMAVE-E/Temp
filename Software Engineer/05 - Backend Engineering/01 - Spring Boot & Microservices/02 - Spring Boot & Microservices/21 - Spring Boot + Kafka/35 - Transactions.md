# Transactions

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-transactions-m21

*Kafka transactions extend that single partition protection from idempotent producer across many writes giving an all or nothing commit across multiple topics and partitions.*

![Idempotent producer protects one partition only with Kafka transactions extending that across many writes for an all or nothing commit across multiple topics and partitions](../images/spring-boot-microservices-a-to-z-transactions-m21/1788156304755-486064215.png)

---

## 1. What are Kafka Transactions?

A Kafka transaction groups multiple sends across different topics and partitions into one atomic unit.

A transactional id identifies a producer across restarts letting it recover in flight transactions safely.

Consumers configured for read committed isolation only ever see writes from successfully committed transactions.

> 💡 **Definition**
> 
> A Kafka transaction is an atomic group of writes across one or more topics and partitions that either all become visible together on commit or all roll back together on abort.

---

## 2. Why Transactions Matter

Many workflows need multiple related writes to succeed or fail together such as publishing both an order event and its payment event together.

Without transactions a partial failure could leave one write committed and a related one missing entirely.

### What Transactions Provide

- Atomic all or nothing commits across multiple topics
- Safe recovery of in flight work across a producer restart
- A read committed isolation level for consumers
- A natural extension of idempotent producer's guarantees

---

## 3. Analogy: A Bank Transfer

Picture a bank transfer moving money between two accounts where both sides update together or neither does with no state where money left one account but never arrived.

> 💡 **Analogy**
> 
> A bank transfer moving money between two accounts always updates both sides together or neither does. There is no state where money left one account but never arrived at the other. Kafka transactions guarantee that exact same atomicity across multiple writes.

![A bank transfer moving money between two accounts with both sides updating together or neither does and no state where money left one account but never arrived](../images/spring-boot-microservices-a-to-z-transactions-m21/1788156306148-814436127.png)

---

## 4. Core Concepts

A few core ideas define exactly how Kafka transactions behave.

### 4.1 Transactional Id

A transactional id identifies a producer across restarts letting the broker recover in flight transactions safely.

### 4.2 Begin Commit And Abort

Begin commit and abort calls bound exactly what belongs inside the atomic unit.

### 4.3 Read Committed Isolation

Read committed consumers only ever see writes from successfully committed transactions.

![Core Kafka transaction ideas including transactional id identifying a producer across restarts begin commit and abort bounding the atomic unit and read committed consumers only seeing committed writes](../images/spring-boot-microservices-a-to-z-transactions-m21/1788156307110-371699566.png)

---

## 5. How It Works

A transaction wraps multiple sends between an explicit begin and its eventual commit or abort.

1. A producer begins a transaction
2. Multiple sends happen across different topics and partitions
3. Commit makes every write visible together
4. Abort instead rolls back every write together

![Producer beginning a transaction with multiple sends across different topics and partitions commit making every write visible together and abort instead rolling back every write together](../images/spring-boot-microservices-a-to-z-transactions-m21/1788156307781-425167547.png)

---

## 6. Architecture & Components

Transactions coordinate through a dedicated transaction coordinator role on the broker.

- Transaction coordinator as the broker role managing state
- Transactional id as the producer's persistent identity
- Read committed isolation level as the consumer side guarantee
- Idempotent producer as the underlying foundation transactions build on

| Isolation Level | Behavior |
|---|---|
| Read uncommitted | Consumers see every write immediately including ones that might later be aborted |
| Read committed | Consumers only see writes from successfully committed transactions |

---

## 7. Setup & Configuration

A transactional id prefix and read committed isolation level configure both sides.

**yaml**

```yaml
spring: kafka: producer: transaction-id-prefix: order-service-tx- consumer: properties: isolation.level: read_committed
```

This exact configuration enables transactional sends on the producer and hides uncommitted writes from consumers.

---

## 8. Basic Implementation

Spring Kafka's executeInTransaction method wraps multiple sends atomically.

**java**

```java
kafkaTemplate.executeInTransaction(operations -> { operations.send("order.events", orderId, orderPlacedMessage); operations.send("payment.events", orderId, paymentRequestedMessage); return true;
});
```

This exact call publishes both events atomically committing or aborting them together as one unit.

---

## 9. Advanced Concepts

Isolation level choice on the consumer side determines exactly what visibility a listener gets into in flight transactions.

### 9.1 Read Uncommitted

Read uncommitted consumers see every write immediately including ones that might later be aborted.

### 9.2 Read Committed

Read committed instead only sees writes from successfully committed transactions avoiding any partial or aborted state.

![Read uncommitted consumers seeing every write immediately including ones that might later be aborted compared to read committed instead only seeing writes from successfully committed transactions](../images/spring-boot-microservices-a-to-z-transactions-m21/1788156308354-906712038.png)

---

## 10. Practical / Real-World Usage

The order service writing order and payment events shows exactly why transactions matter.

- The order service writes order and payment events
- Both are published inside one transaction
- Consumers never see an order without its payment
- A failure aborts both writes together leaving no inconsistent state

![Order service writing order and payment events with both published inside one transaction so consumers never see an order without its payment](../images/spring-boot-microservices-a-to-z-transactions-m21/1788156308898-693820621.png)

---

## 11. Error Handling & Troubleshooting

Most transaction related issues trace back to a missing transactional id or a mismatched isolation level.

| Problem | Likely Cause | Fix |
|---|---|---|
| A consumer sees writes from an aborted transaction | Isolation level still set to read uncommitted | Switch the consumer to read committed isolation |
| Producer fails to start transactional sends | No transactional id configured | Configure a stable transaction id prefix |
| Transactions hang without ever committing | An unhandled exception skipped the commit or abort call | Wrap transactional logic in try catch ensuring abort always runs on failure |
| Duplicate transactional ids across instances | Instances sharing the exact same transactional id prefix incorrectly | Ensure each producer instance uses a unique transactional id |

> **Note**
> 
> A consumer still using read uncommitted isolation gains none of the atomicity guarantee a transaction otherwise provides.

---

## 12. Testing Performance & Security

### Testing

Verify a deliberately failed transaction rolls back every one of its writes rather than leaving a partial state.

### Performance

Transactions add coordination overhead compared to plain idempotent sends so reserve them for workflows that need atomicity.

### Security

Every topic involved in a transaction should carry consistent access controls to avoid partial visibility gaps.

---

## 13. Best Practices

- Reserve transactions for multi write atomic workflows
- Always configure consumers for read committed isolation when reading transactional topics
- Ensure every producer instance uses a unique transactional id
- Always handle failures by explicitly aborting rather than leaving a transaction hanging
- Monitor transaction abort rates as a signal of workflow health

### Key Takeaway

1. Kafka transactions extend idempotent producer's guarantee across multiple writes
2. A transactional id lets a producer recover safely across restarts
3. Read committed isolation hides uncommitted or aborted writes from consumers
4. Transactions suit workflows that need atomicity across multiple topics

