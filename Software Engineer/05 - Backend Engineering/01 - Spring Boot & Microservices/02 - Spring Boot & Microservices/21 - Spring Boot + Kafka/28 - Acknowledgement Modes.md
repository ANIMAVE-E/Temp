# Acknowledgement Modes

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-acknowledgement-modes

*Acknowledgement modes control exactly when a manual commit's underlying acknowledge happens offering several granularities from a single record up to a whole batch.*

![Manual commit needs an acknowledge call with ack mode controlling exactly when that happens across several granularities available to choose from](../images/spring-boot-microservices-a-to-z-acknowledgement-modes/1788155157122-652183372.png)

---

## 1. What are Acknowledgement Modes?

An acknowledgement mode is a listener container setting controlling exactly when an offset commit happens.

Options range from committing after every single record to committing only once per whole batch.

A fully manual mode instead waits entirely for an explicit acknowledge call from application code.

> 💡 **Definition**
> 
> An acknowledgement mode is a listener container configuration choosing the exact granularity at which an offset commit happens ranging from per record to per batch to fully manual.

---

## 2. Why Acknowledgement Modes Matter

Different workloads need different tradeoffs between commit overhead and how much work could be duplicated on a crash.

Choosing the right acknowledgement mode lets a team match that tradeoff to a given workload's actual sensitivity.

### What Acknowledgement Modes Provide

- A per record mode for the strictest safety
- A per batch mode for lower commit overhead
- A fully manual mode for complete explicit control
- A configurable tradeoff between overhead and crash recovery precision

---

## 3. Analogy: Signing Off On Deliveries

Picture signing off on each delivered package one by one versus signing off once for the whole truckload where the granularity changes how much could be lost at once.

> 💡 **Analogy**
> 
> Signing off on each delivered package one by one catches a problem immediately for that single package. Signing off once for the whole truckload instead is faster but a problem could affect the entire load at once. Acknowledgement modes offer that exact same choice of granularity.

![Signing off on each delivered package one by one versus signing off once for the whole truckload where granularity changes how much could be lost at once](../images/spring-boot-microservices-a-to-z-acknowledgement-modes/1788155157686-829203280.png)

---

## 4. Core Concepts

A few core ideas define exactly how acknowledgement modes behave.

### 4.1 Record Mode

Record mode acknowledges after every single record giving the strictest possible granularity.

### 4.2 Batch Mode

Batch mode instead acknowledges after the whole poll's batch completes reducing commit overhead.

### 4.3 Manual Mode

Manual mode gives full explicit control by waiting entirely for an application triggered acknowledge call.

![Core ack mode ideas including record mode acknowledging after every single record batch mode acknowledging after the whole poll and manual mode giving full explicit control](../images/spring-boot-microservices-a-to-z-acknowledgement-modes/1788155158253-25495345.png)

---

## 5. How It Works

The listener container reads the configured acknowledgement mode and decides exactly when to commit.

1. An ack mode property is configured on the listener container
2. The container decides exactly when to commit
3. Record or batch mode commits automatically at that point
4. Manual mode instead waits for an explicit acknowledge call

![Ack mode property configured on the listener container with container deciding when to commit record or batch mode committing automatically and manual mode waiting for an explicit acknowledge call](../images/spring-boot-microservices-a-to-z-acknowledgement-modes/1788155158860-458507377.png)

---

## 6. Architecture & Components

Acknowledgement modes sit directly inside the listener container configuration alongside manual commit.

- AckMode enum as the actual configuration switch
- Listener container as what enforces the chosen mode
- Acknowledgment handle passed into a listener for manual mode
- Internal offsets topic as the eventual commit destination regardless of mode

| Ack Mode | Granularity |
|---|---|
| Record | Commits after every single record processed |
| Batch | Commits once after the entire polled batch completes |
| Manual | Commits only on an explicit application triggered acknowledge call |

---

## 7. Setup & Configuration

The ack mode is set directly on the listener container factory configuration.

**yaml**

```yaml
spring: kafka: consumer: group-id: payment-service-group enable-auto-commit: false listener: ack-mode: manual_immediate
```

This exact configuration chooses the manual immediate ack mode committing as soon as acknowledge is called.

---

## 8. Basic Implementation

A record mode listener needs no explicit acknowledge call at all.

**java**

```java
@KafkaListener(topics = "payment.charges", groupId = "payment-service-group", containerFactory = "recordAckFactory")
public void onChargeEvent(ChargeRequestedMessage message) { paymentService.chargeCustomer(message.getOrderId());
}
```

This exact listener relies entirely on the record ack mode committing automatically after this method returns successfully.

---

## 9. Advanced Concepts

Choosing granularity trades commit overhead directly against how much work could be duplicated on a crash.

### 9.1 Finer Granularity

Finer granularity like record mode gives less duplicate work on a crash but more commit overhead overall.

### 9.2 Coarser Granularity

Coarser granularity like batch mode instead gives less overhead but more duplicate work on a crash.

![Finer granularity like record mode giving less duplicate work on a crash but more commit overhead compared to coarser granularity like batch mode instead giving less overhead but more duplicate work](../images/spring-boot-microservices-a-to-z-acknowledgement-modes/1788155159454-681511744.png)

---

## 10. Practical / Real-World Usage

The payment service's need for record level safety shows exactly why manual ack mode was chosen deliberately.

- The payment service needs record level safety
- Manual ack mode is chosen deliberately
- Each charge is acknowledged individually after success
- No batch level ambiguity affects any individual charge

![Payment service needing record level safety with manual ack mode chosen deliberately so each charge is acknowledged individually after success](../images/spring-boot-microservices-a-to-z-acknowledgement-modes/1788155160051-995598691.png)

---

## 11. Error Handling & Troubleshooting

Most acknowledgement mode related issues trace back to mismatched expectations about exactly what granularity a mode provides.

| Problem | Likely Cause | Fix |
|---|---|---|
| A whole batch is reprocessed after one record fails | Batch mode's coarser commit granularity | Switch to record or manual mode for finer control |
| Excessive commit traffic hurting throughput | Record mode used where batch would suffice | Switch to batch mode if per record precision is not required |
| A listener never commits anything | Manual mode configured but acknowledge never called | Verify every success path calls acknowledge explicitly |
| Confusing duplicate behavior during incident review | Team unaware of which ack mode a given listener uses | Document the chosen ack mode explicitly for every listener |

> **Note**
> 
> Batch mode can reprocess an entire poll's worth of records if even one record within it fails.

---

## 12. Testing Performance & Security

### Testing

Verify each ack mode's actual crash recovery behavior matches what a given workload expects.

### Performance

Batch mode generally offers noticeably higher throughput than record mode due to far fewer commit calls.

### Security

Acknowledgement modes introduce no new security surface beyond the standard offset storage elsewhere in this module.

---

## 13. Best Practices

- Match ack mode granularity to a workload's actual sensitivity
- Prefer batch mode by default and reserve record mode for sensitive flows
- Document the chosen ack mode explicitly per listener
- Test crash scenarios for every ack mode used in production
- Never mix conflicting assumptions about ack mode across a team

### Key Takeaway

1. Acknowledgement modes control exactly when an offset commit happens
2. Record mode offers the strictest granularity while batch mode offers the lowest overhead
3. Manual mode gives full explicit control through an application triggered acknowledge call
4. The right mode depends entirely on a workload's tolerance for duplicate processing on a crash

