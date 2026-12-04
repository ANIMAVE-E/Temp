# Dead Letter Handling

*Spring Boot & Microservices › Spring Cloud Stream*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-35-spring-cloud-stream/spring-boot-microservices-a-to-z-dead-letter-handling

*Dead letter handling is what a team does after a message lands in a dead letter destination rather than the routing step that put it there.*

![Retries exhausted routing a message to a dead letter destination where a team inspects it before either fixing and replaying it or discarding it as unrecoverable](../images/spring-boot-microservices-a-to-z-dead-letter-handling/1788500153667-493898344.png)

---

## 1. What is Dead Letter Handling?

Dead letter handling is the operational process of inspecting diagnosing and resolving messages that ended up in a dead letter destination.

A message reaching a dead letter destination is only the starting point since it still needs investigation before it can be safely closed out or replayed.

This is different from simply enabling a dead letter destination since that only routes the failure without resolving anything.

> 💡 **Definition**
> 
> Dead letter handling is the practice of monitoring inspecting and resolving messages that a binder routed to a dead letter destination after exhausting retries. It covers diagnosing the failure cause deciding whether the message can be safely replayed and closing the loop once resolved. It is an operational discipline built on top of dead letter routing.

---

## 2. Why Dead Letter Handling Matters

A dead letter destination that nobody ever checks becomes a silent graveyard where failed messages disappear from view.

Real production incidents often trace back to a dead letter queue quietly filling up for weeks before anyone noticed.

### What Proper Dead Letter Handling Prevents

- Failed messages sitting unnoticed for weeks with no monitoring in place
- Repeated production incidents caused by the same unresolved root issue
- Lost business events that never get reprocessed after the underlying bug is fixed
- No audit trail explaining why a given message ultimately failed

---

## 3. Analogy: The Post Office Dead Letter Desk

An undeliverable letter goes to the dead letter office. A clerk investigates the address and resends it once corrected.

> 💡 **Analogy**
> 
> A post office does not simply destroy every undeliverable letter. It routes them to a dead letter office where a clerk looks for a correct address and resends what can be salvaged. Dead letter handling in a messaging system works the same way. Landing in the dead letter destination is not the end but the start of a recovery process.

![An undeliverable letter routed to a dead letter office where a clerk investigates the address before resending it with a corrected address](../images/spring-boot-microservices-a-to-z-dead-letter-handling/1788500154727-627047797.png)

---

## 4. Core Concepts

Teams handle dead lettered messages either through manual review or an automated reprocessing pipeline.

### 4.1 Manual Inspection And Replay

A person reviews each dead lettered message individually and decides whether to correct and replay it or discard it.

### 4.2 Automated Reprocessing

A scheduled job periodically attempts to reprocess dead lettered messages automatically useful when failures are often transient even after exhausting the original retry budget.

![Dead letter handling split between manual inspection with human review and automated reprocessing through a scheduled replay job](../images/spring-boot-microservices-a-to-z-dead-letter-handling/1788500155740-337461178.png)

---

## 5. How It Works

A typical dead letter resolution follows a consistent investigation and recovery path.

1. A message lands in the dead letter destination and a monitoring alert fires
2. The team diagnoses the root cause using the captured exception and original topic headers
3. The underlying issue is fixed such as a bug deploy or a data correction
4. The message is republished to the original topic and reprocessed successfully

![A message landing in the DLT firing an alert being diagnosed and fixed before being republished to the original topic and reprocessed successfully](../images/spring-boot-microservices-a-to-z-dead-letter-handling/1788500156437-243401859.png)

---

## 6. Architecture & Components

Effective dead letter handling relies on the context captured alongside the failed message.

- The dead letter destination itself holding failed messages awaiting review
- Headers capturing the original exception message and stack trace
- A reference back to the original topic and partition the message came from
- Monitoring and alerting configured on dead letter destination depth

| Captured Context | Purpose |
|---|---|
| Exception message and stack trace | Explains exactly why processing failed |
| Original topic and partition | Identifies where to republish once fixed |
| Original message headers | Preserves correlation and tracing information |

---

## 7. Setup & Configuration

Enabling dead lettering with headers preserved is the foundation dead letter handling builds on.

**yaml**

```yaml
spring:
  cloud:
    stream:
      kafka:
        bindings:
          reserveStock-in-0:
            consumer:
              enableDlq: true
              dlqName: orders.DLT
```

Naming the dead letter destination explicitly makes it easier for tooling and dashboards to locate consistently across services.

---

## 8. Basic Implementation

A small admin tool or script reads from the dead letter destination and republishes selected messages to the original topic.

**java**

```java
@Bean
public Consumer<Message<OrderEvent>> orderDltInspector() {
    return message -> {
        String exceptionHeader = (String) message.getHeaders().get("x-exception-message");
        log.warn("Dead lettered order {} failed with {}", message.getPayload().getOrderId(), exceptionHeader);
    };
}
```

Once the root cause is fixed a targeted republish sends the original payload back through the normal processing path.

**java**

```java
streamBridge.send("orders", originalPayload);
```

---

## 9. Advanced Concepts

Captured headers turn dead letter handling from guesswork into a structured investigation.

### 9.1 Exception And Stack Trace Headers

The binder attaches headers carrying the original exception message and stack trace directly onto the dead lettered message so the failure reason travels with it.

### 9.2 Correlation Preservation

Preserving the original correlation id header lets a dead lettered message be traced back through logs and tracing tools even after it leaves its original topic.

![Dead letter message headers carrying the original exception message stack trace and original topic all feeding into root cause analysis](../images/spring-boot-microservices-a-to-z-dead-letter-handling/1788500157155-48888253.png)

---

## 10. Practical / Real-World Usage

A malformed order payload shows dead letter handling closing the loop from detection to a permanent fix.

- A malformed OrderEvent fails validation and lands in orders.DLT
- Operations reviews the message and finds a missing required field
- The upstream producer team fixes a schema bug that was omitting the field
- Once redeployed the same corrected payload is manually replayed through the pipeline

![A malformed order event rejected and landing in orders DLT reviewed by ops leading to an upstream schema fix by the producer team](../images/spring-boot-microservices-a-to-z-dead-letter-handling/1788500157889-447830588.png)

---

## 11. Error Handling & Troubleshooting

Dead letter handling itself can break down without proper monitoring and clear ownership.

| Problem | Likely Cause | Fix |
|---|---|---|
| Dead letter destination grows unnoticed for weeks | No alert exists on dead letter destination depth | Add monitoring and alerting on message count in the dead letter destination |
| Nobody owns resolving dead lettered messages | No clear team or process is assigned to review the destination regularly | Assign clear ownership and a review cadence for each dead letter destination |
| Replayed messages fail identically again | The underlying root cause was never fixed before replaying | Confirm the fix is deployed and verified before replaying any messages |
| Replay accidentally duplicates a side effect | The consumer logic being replayed into is not idempotent | Make consumer logic idempotent before relying on any replay process |

> **Note**
> 
> A dead letter destination without monitoring is functionally the same as silently dropping messages. Alerting is what makes dead lettering a recoverable failure path instead of a hidden one.

---

## 12. Testing Performance & Security

### Testing

Test the full loop by forcing a failure confirming the message lands in the dead letter destination and then replaying it successfully.

### Performance

Batch replay of many dead lettered messages at once can spike downstream load so throttle replay rate deliberately.

### Security

Restrict who can read and replay dead lettered messages since they may contain sensitive payload data alongside error details.

---

## 13. Best Practices

- Alert on dead letter destination depth so failures are noticed immediately not weeks later
- Assign clear ownership for reviewing and resolving dead lettered messages
- Preserve exception and correlation headers to make root cause analysis fast
- Verify a fix is deployed before replaying any previously failed message
- Keep consumer logic idempotent so a replay never duplicates a side effect

### Key Takeaway

1. Dead letter handling is the operational process that follows a message into a dead letter destination
2. Captured exception and correlation headers make diagnosis fast instead of guesswork
3. Manual review and automated reprocessing are the two common resolution paths
4. Monitoring and clear ownership are what keep a dead letter destination from becoming a silent graveyard

