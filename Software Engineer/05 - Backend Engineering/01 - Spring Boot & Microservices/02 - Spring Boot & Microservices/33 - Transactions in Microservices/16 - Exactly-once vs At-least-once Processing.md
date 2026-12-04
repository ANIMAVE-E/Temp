# Exactly-once vs At-least-once Processing

*Spring Boot & Microservices › Transactions in Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-33-transactions-in-microservices/spring-boot-microservices-a-to-z-exactly-once-vs-at-least-once-processing

*Exactly once and at least once are the two delivery guarantees that motivate retry safe design since most real messaging systems can only practically offer at least once delivery.*

![Retry safe operations covered designing writes to tolerate repeated execution while exactly once and at least once are the two delivery guarantees that motivate that design since most real messaging systems can only practically offer at least once delivery](../images/spring-boot-microservices-a-to-z-exactly-once-vs-at-least-once-processing/1788418466071-511208285.png)

---

## 1. What is Exactly-once vs At-least-once Processing?

At least once means a message may be delivered more than once but never lost.

Exactly once means a message is delivered and processed precisely one time.

True exactly once usually means at least once delivery plus idempotent processing.

> 💡 **Definition**
> 
> Exactly once versus at least once processing is a spectrum where at least once means a message may be delivered more than once but never lost exactly once means a message is delivered and processed precisely one time and true exactly once usually means at least once delivery plus idempotent processing.

---

## 2. Why This Distinction Matters

Chasing true broker level exactly once delivery across every component adds significant complexity and often still fails under real failure scenarios.

Accepting at least once delivery and building idempotent consumers instead achieves the same practical outcome with simpler more proven techniques.

### What Accepting At Least Once Provides

- Simpler infrastructure using widely available at least once brokers
- A practical path to exactly once behavior through idempotent consumers
- Fewer exotic failure modes compared to chasing broker level guarantees
- A design that scales across many teams without specialized broker expertise

---

## 3. Analogy: Certified Mail Versus A Postcard

Picture a certified mail receipt versus an ordinary postcard delivery promise where certified mail guarantees delivery but sometimes resends if no receipt comes back and a true single guaranteed delivery with no possible duplicate is rarely offered by any carrier.

> 💡 **Analogy**
> 
> A certified mail receipt versus an ordinary postcard delivery promise has certified mail guarantee delivery but sometimes resend if no receipt comes back. A true single guaranteed delivery with no possible duplicate is rarely offered by any carrier in practice. Messaging systems face that same practical limit when promising delivery guarantees.

![A certified mail receipt versus an ordinary postcard delivery promise where certified mail guarantees delivery but sometimes resends if no receipt comes back and a true single guaranteed delivery with no possible duplicate is rarely offered by any carrier](../images/spring-boot-microservices-a-to-z-exactly-once-vs-at-least-once-processing/1788418466859-622417787.png)

---

## 4. Core Concepts

A few core ideas define exactly how these two delivery guarantees relate.

### 4.1 At Least Once

At least once means a message may be delivered more than once but never lost.

### 4.2 Exactly Once

Exactly once means a message is delivered and processed precisely one time.

### 4.3 The Practical Combination

True exactly once usually means at least once delivery plus idempotent processing.

![Core delivery guarantee ideas including at least once means a message may be delivered more than once but never lost exactly once means a message is delivered and processed precisely one time and true exactly once usually means at least once delivery plus idempotent processing](../images/spring-boot-microservices-a-to-z-exactly-once-vs-at-least-once-processing/1788418467492-883654594.png)

---

## 5. How It Works

A redelivered message combined with consumer side deduplication produces an outcome that behaves like exactly once processing.

1. A broker delivers a message and waits for the consumer to acknowledge it
2. If the acknowledgment is lost the broker redelivers the same message again
3. The consumer applies its own deduplication logic on the redelivered message
4. The end result looks like exactly once processing even though delivery happened twice

![Broker delivering a message and waiting for the consumer to acknowledge it if the acknowledgment is lost the broker redelivering the same message again the consumer applying its own deduplication logic on the redelivered message and the end result looking like exactly once processing even though delivery happened twice](../images/spring-boot-microservices-a-to-z-exactly-once-vs-at-least-once-processing/1788418468109-909579466.png)

---

## 6. Architecture & Components

Practical exactly once behavior combines a standard at least once broker with idempotency built into every consumer.

- A message broker offering at least once delivery guarantees
- Idempotent consumers built around deduplication and set style writes
- Idempotency keys or event ids tracked across redeliveries
- Monitoring for unusually high redelivery rates as an early warning sign

| Guarantee Strategy Choice | Tradeoff |
|---|---|
| Chasing true broker level exactly once delivery across every component | Adds significant complexity and often still fails under real failure scenarios |
| Accepting at least once delivery and building idempotent consumers instead | Achieves the same practical outcome with simpler more proven techniques |

---

## 7. Setup & Configuration

Configuring a Kafka consumer for at least once delivery needs only manual acknowledgment after processing completes.

**yaml**

```yaml
spring:
  kafka:
    listener:
      ack-mode: manual
```

This exact configuration acknowledges a message only after processing succeeds guaranteeing at least once delivery under failure conditions.

---

## 8. Basic Implementation

Combining at least once delivery with an idempotency check produces effectively exactly once behavior at the application level.

**java**

```java
@KafkaListener(topics = "payment-events")
public void onPaymentEvent(PaymentEvent event, Acknowledgment ack) {
    if (!processedEventsRepository.exists(event.eventId())) {
        paymentService.charge(event);
        processedEventsRepository.save(event.eventId());
    }
    ack.acknowledge();
}
```

This exact listener processes each event idempotently before acknowledging it delivering effectively exactly once behavior on top of an at least once broker.

---

## 9. Advanced Concepts

Choosing true broker level exactly once versus at least once with idempotent consumers changes overall system complexity significantly.

### 9.1 True Broker Level Exactly Once

Chasing true broker level exactly once delivery across every component adds significant complexity and often still fails under real failure scenarios.

### 9.2 At Least Once With Idempotent Consumers

Accepting at least once delivery and building idempotent consumers instead achieves the same practical outcome with simpler more proven techniques.

![Chasing true broker level exactly once delivery across every component adding significant complexity and often still failing under real failure scenarios compared to accepting at least once delivery and building idempotent consumers instead which achieves the same practical outcome with simpler more proven techniques](../images/spring-boot-microservices-a-to-z-exactly-once-vs-at-least-once-processing/1788418468709-666468695.png)

---

## 10. Practical / Real-World Usage

A payment service shows exactly how idempotent consumers turn at least once delivery into a safe practical outcome.

- A payment service uses at least once delivery from its message broker
- Every charge operation is built to be idempotent using a stable idempotency key
- Customers are never charged twice despite occasional message redelivery
- The team avoids the complexity of chasing true broker level guarantees

![Payment service using at least once delivery from its message broker every charge operation being built to be idempotent using a stable idempotency key and customers never being charged twice despite occasional message redelivery](../images/spring-boot-microservices-a-to-z-exactly-once-vs-at-least-once-processing/1788418469271-176059894.png)

---

## 11. Error Handling & Troubleshooting

Most delivery guarantee issues trace back to a consumer that lacks idempotency or acknowledgment placed before processing completes.

| Problem | Likely Cause | Fix |
|---|---|---|
| A message causes a duplicate side effect after redelivery | The consumer lacks idempotency for that operation | Add idempotent processing before redelivery can cause harm |
| A message is lost after a consumer crash | Acknowledgment happened before processing completed | Acknowledge only after processing fully succeeds |
| Redelivery rates are unexpectedly high | Consumers are timing out or crashing more often than expected | Investigate consumer stability and processing latency |
| Teams struggle to reason about delivery guarantees | The system mixes assumptions from both models inconsistently | Standardize on at least once delivery with idempotent consumers |

> **Note**
> 
> Practical exactly once behavior comes from combining at least once delivery with idempotent consumers rather than from the broker alone.

---

## 12. Testing Performance & Security

### Testing

Verify a simulated redelivery produces exactly one side effect rather than a duplicated one.

### Performance

At least once delivery combined with idempotent consumers scales well without the overhead of exotic exactly once broker protocols.

### Security

Treat redelivery as a normal expected event rather than an anomaly since assuming otherwise can hide real deduplication gaps.

---

## 13. Best Practices

- Accept at least once delivery as the realistic default assumption
- Build every consumer to be idempotent against redelivery
- Acknowledge messages only after processing fully completes
- Monitor redelivery rates as a signal of consumer health
- Avoid chasing exotic broker level exactly once guarantees unnecessarily

### Key Takeaway

1. Most real messaging systems offer at least once not exactly once delivery
2. Idempotent consumers turn at least once into practical exactly once behavior
3. This combination is simpler and more proven than chasing broker guarantees
4. This completes Module 33 on transactions across microservices

