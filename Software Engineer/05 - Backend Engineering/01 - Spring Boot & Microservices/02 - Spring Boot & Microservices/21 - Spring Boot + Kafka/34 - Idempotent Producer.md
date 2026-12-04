# Idempotent Producer

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-idempotent-producer

*An idempotent producer closes the exact gap that network retries can open ensuring the broker drops exact duplicates automatically.*

![Network retries can duplicate a write with idempotent producer closing that gap so broker drops exact duplicates automatically](../images/spring-boot-microservices-a-to-z-idempotent-producer/1788156235602-6517875.png)

---

## 1. What is an Idempotent Producer?

An idempotent producer is a producer configuration guaranteeing that a retried send never results in a duplicate write on the broker.

Each record carries a producer id and sequence number uniquely identifying it.

The broker tracks the last seen sequence per partition and silently drops anything it has already seen.

> 💡 **Definition**
> 
> An idempotent producer is a producer mode where every record carries a unique producer id and sequence number letting the broker detect and drop retried duplicates automatically.

---

## 2. Why Idempotent Producers Matter

A producer's automatic retry on a timeout can otherwise create a duplicate write if the original send succeeded.

Idempotence closes that exact gap giving exactly once semantics at the single partition level without any extra application logic.

### What Idempotent Producers Provide

- Automatic duplicate detection at the broker level
- No application code changes required to benefit
- Exactly once delivery within a single partition
- A safe foundation for the transactions feature covered next

---

## 3. Analogy: Registered Mail With A Serial Number

Picture registered mail with a serial number on each envelope where the post office recognizes a resent envelope instantly and a duplicate copy is discarded rather than delivered twice.

> 💡 **Analogy**
> 
> Registered mail with a serial number on each envelope lets the post office recognize a resent envelope instantly. A duplicate copy is discarded rather than delivered twice. An idempotent producer protects Kafka writes the exact same way.

![Registered mail with a serial number on each envelope with post office recognizing a resent envelope instantly and duplicate copy discarded rather than delivered twice](../images/spring-boot-microservices-a-to-z-idempotent-producer/1788156236167-206445001.png)

---

## 4. Core Concepts

A few core ideas define exactly how an idempotent producer behaves.

### 4.1 Producer Id And Sequence Number

A producer id and sequence number together identify each record uniquely per partition.

### 4.2 Broker Tracks Last Seen Sequence

The broker tracks the last seen sequence for each producer id per partition.

### 4.3 Retried Sends Are Dropped

A retried send whose sequence number has already been seen is silently dropped by the broker.

![Core idempotent producer ideas including producer id and sequence number identify each record broker tracks the last seen sequence and retried sends with a seen sequence are dropped](../images/spring-boot-microservices-a-to-z-idempotent-producer/1788156236715-185112131.png)

---

## 5. How It Works

A sequence number check at the broker is what prevents the duplicate write.

1. A producer sends a record with a sequence number
2. A network issue forces an automatic retry
3. The broker sees the same sequence number again
4. The duplicate write is silently dropped

![Producer sending a record with a sequence number network issue forcing an automatic retry broker seeing the same sequence number again and duplicate write silently dropped](../images/spring-boot-microservices-a-to-z-idempotent-producer/1788156237297-235162038.png)

---

## 6. Architecture & Components

Idempotence is a lightweight addition directly on top of the standard producer configuration.

- Producer id as the unique identity assigned per producer session
- Sequence number as the per record ordering token
- Broker's in memory tracking of last seen sequences
- Transactions as the natural extension covered next in this module

| Guarantee Scope | Behavior |
|---|---|
| Idempotence | Guarantees per partition only with no cross partition protection |
| Transactions | Extends guarantees across multiple partitions and topics |

---

## 7. Setup & Configuration

Idempotence is enabled through a single producer property.

**yaml**

```yaml
spring: kafka: producer: properties: enable.idempotence: true
```

This exact configuration enables idempotence for this producer ensuring every retried send is deduplicated automatically.

---

## 8. Basic Implementation

No application code changes are required to benefit from idempotence once enabled.

**java**

```java
public void chargeCustomer(String orderId) { kafkaTemplate.send("payment.charges", orderId, new ChargeRequestedMessage(orderId));
}
```

This exact call is automatically deduplicated by the broker if the underlying network request is retried.

---

## 9. Advanced Concepts

Idempotence's exact guarantee scope matters when reasoning about multi partition workflows.

### 9.1 Per Partition Scope

Idempotence guarantees per partition only offering no duplicate protection across multiple partitions.

### 9.2 Transactions Extend That Scope

Transactions instead extend those guarantees across multiple partitions and topics together.

![Idempotence guaranteeing per partition only with no duplicate protection across multiple partitions compared to transactions instead extending guarantees across multiple partitions and topics](../images/spring-boot-microservices-a-to-z-idempotent-producer/1788156237882-297592088.png)

---

## 10. Practical / Real-World Usage

The payment service enabling idempotence shows exactly how this protection plays out.

- The payment service enables idempotence
- A timed out acknowledgment automatically retries safely
- No charge event is ever written twice
- No custom deduplication logic is needed in application code

![Payment service enabling idempotence with a timed out ack automatically retrying safely so no charge event is ever written twice](../images/spring-boot-microservices-a-to-z-idempotent-producer/1788156238466-174588723.png)

---

## 11. Error Handling & Troubleshooting

Most idempotent producer related issues trace back to conflicting configuration or a misunderstanding of its scope.

| Problem | Likely Cause | Fix |
|---|---|---|
| Duplicate writes still appear across different partitions | Idempotence's per partition scope was assumed to be global | Use transactions if cross partition guarantees are needed |
| Producer configuration rejected at startup | Conflicting settings such as unordered retries alongside idempotence | Align retry and ordering settings with idempotence's requirements |
| Sequence number errors appear in logs | A producer instance restarted with a stale producer id | Allow the client to reinitialize its producer id cleanly |
| Team assumes idempotence replaces manual deduplication entirely | A misunderstanding about its exact scope | Clarify the per partition boundary explicitly |

> **Note**
> 
> Idempotence protects against producer side retries only not against an application publishing the same event twice deliberately.

---

## 12. Testing Performance & Security

### Testing

Verify a simulated network retry under idempotence never results in a duplicate record on the broker.

### Performance

Idempotence adds negligible overhead making it a safe default for nearly every producer.

### Security

Idempotence introduces no new security surface beyond the standard producer configuration elsewhere in this module.

---

## 13. Best Practices

- Enable idempotence by default for nearly every producer
- Understand its per partition scope before assuming broader protection
- Pair it with transactions when cross partition guarantees are needed
- Avoid manually restarting producer instances unnecessarily mid stream
- Document the exact guarantee scope for teams relying on it

### Key Takeaway

1. An idempotent producer prevents duplicate writes caused by retried sends
2. It relies on a producer id and sequence number tracked by the broker
3. Its guarantee scope is limited to a single partition
4. Transactions extend that guarantee further across multiple partitions and topics

