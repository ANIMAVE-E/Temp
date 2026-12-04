# Why Distributed Transactions Are Difficult

*Spring Boot & Microservices › Transactions in Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-33-transactions-in-microservices/spring-boot-microservices-a-to-z-why-distributed-transactions-are-difficult

*Distributed transactions are difficult because network calls can fail in ways local calls cannot since a remote service can crash right after committing but before confirming success.*

![Distributed transactions covered spanning changes across services while they are difficult because network calls can fail in ways local calls cannot since a remote service can crash right after committing but before confirming success](../images/spring-boot-microservices-a-to-z-why-distributed-transactions-are-difficult/1788416612428-117684503.png)

---

## 1. What Makes Distributed Transactions Difficult?

Network calls can time out without revealing whether the remote side acted or not.

Services can crash between committing locally and reporting success upstream.

Locking resources across services for a coordinated commit hurts availability.

> 💡 **Definition**
> 
> The difficulty in distributed transactions comes from the fact that network calls can time out without revealing whether the remote side acted or not services can crash between committing locally and reporting success upstream and locking resources across services for a coordinated commit hurts availability.

---

## 2. Why This Difficulty Matters

Assuming a timeout always means the remote operation never happened leads to unsafe blind retries that can duplicate an already committed change.

Treating a timeout as an unknown outcome requiring verification instead lets the calling service check state before deciding whether to retry.

### What Treating Timeouts As Unknown Provides

- Protection against accidentally duplicating an already committed change
- A calling service that verifies state instead of guessing blindly
- Fewer double charges duplicate shipments and similar costly mistakes
- A pattern that scales safely as more services participate in a flow

---

## 3. Analogy: A Mailed Contract Awaiting Countersignature

Picture mailing a signed contract to a partner and waiting for their countersignature where the envelope could be lost delayed or the reply could never arrive and the sender cannot tell if their partner signed but the reply got lost.

> 💡 **Analogy**
> 
> Mailing a signed contract to a partner and waiting for their countersignature has the envelope get lost delayed or the reply never arrive at all. The sender cannot tell if their partner signed but the reply got lost somewhere along the way. Distributed transactions face that exact same uncertainty over an unreliable network.

![Mailing a signed contract to a partner and waiting for their countersignature where the envelope could be lost delayed or the reply could never arrive and the sender cannot tell if their partner signed but the reply got lost](../images/spring-boot-microservices-a-to-z-why-distributed-transactions-are-difficult/1788416613012-472117383.png)

---

## 4. Core Concepts

A few core ideas define exactly why distributed transactions are hard to get right.

### 4.1 Ambiguous Timeouts

Network calls can time out without revealing whether the remote side acted or not.

### 4.2 Crashes Between Commit And Confirmation

Services can crash between committing locally and reporting success upstream.

### 4.3 Availability Cost Of Locking

Locking resources across services for a coordinated commit hurts availability.

![Core difficulty ideas including network calls can time out without revealing whether the remote side acted or not services can crash between committing locally and reporting success upstream and locking resources across services for a coordinated commit hurts availability](../images/spring-boot-microservices-a-to-z-why-distributed-transactions-are-difficult/1788416613613-243718665.png)

---

## 5. How It Works

A single lost response after a successful remote commit creates exactly the ambiguity that makes distributed coordination hard.

1. A service calls a downstream service as one step in a business operation
2. The downstream service commits its change but the response never arrives back
3. The calling service sees only a timeout with no information about what happened
4. Retrying blindly risks applying the same change twice on the downstream side

![Service calling a downstream service as one step in a business operation the downstream service committing its change but the response never arriving back the calling service seeing only a timeout with no information about what happened and retrying blindly risking applying the same change twice on the downstream side](../images/spring-boot-microservices-a-to-z-why-distributed-transactions-are-difficult/1788416614247-643746362.png)

---

## 6. Architecture & Components

Handling this difficulty needs status checks idempotent operations and durable tracking of what has already happened.

- A status query endpoint that reveals the true outcome of a prior call
- Idempotency keys that make retries safe regardless of prior attempts
- Durable saga state tracking exactly which steps have completed
- Timeouts and retry policies tuned for realistic network conditions

| Timeout Handling Choice | Tradeoff |
|---|---|
| Assuming a timeout always means the remote operation never happened | Leads to unsafe blind retries that can duplicate an already committed change |
| Treating a timeout as an unknown outcome requiring verification instead | Lets the calling service check state before deciding whether to retry |

---

## 7. Setup & Configuration

Adding a reasonable timeout and retry policy is a common starting point for handling this uncertainty in a resilient way.

**yaml**

```yaml
resilience4j:
  retry:
    instances:
      paymentCall:
        max-attempts: 3
        wait-duration: 500ms
```

This exact configuration limits retries to three attempts giving the calling service a bounded window before falling back to a status check.

---

## 8. Basic Implementation

Checking status before retrying is the safest response to a timeout that leaves the true outcome unknown.

**java**

```java
public void handleTimeout(String paymentId) {
    PaymentStatus status = paymentService.getStatus(paymentId);
    if (status != PaymentStatus.SUCCEEDED) {
        paymentService.retry(paymentId);
    }
}
```

This exact handler checks the real payment status before retrying avoiding a duplicate charge if the original call succeeded.

---

## 9. Advanced Concepts

Choosing to assume failure versus verifying state changes whether a timeout can safely trigger a retry.

### 9.1 Assuming Failure

Assuming a timeout always means the remote operation never happened leads to unsafe blind retries that can duplicate an already committed change.

### 9.2 Verifying State

Treating a timeout as an unknown outcome requiring verification instead lets the calling service check state before deciding whether to retry.

![Assuming a timeout always means the remote operation never happened leading to unsafe blind retries that can duplicate an already committed change compared to treating a timeout as an unknown outcome requiring verification instead which lets the calling service check state before deciding whether to retry](../images/spring-boot-microservices-a-to-z-why-distributed-transactions-are-difficult/1788416614879-641285210.png)

---

## 10. Practical / Real-World Usage

A payment timeout shows exactly how a status check prevents a customer from being charged twice.

- A payment call times out right after the downstream service committed the charge
- The calling service queries payment status instead of blindly retrying
- It finds the charge already succeeded and avoids double charging the customer
- The order proceeds correctly using the confirmed payment status

![Payment call timing out right after the downstream service committed the charge the calling service querying payment status instead of blindly retrying and it finding the charge already succeeded and avoiding double charging the customer](../images/spring-boot-microservices-a-to-z-why-distributed-transactions-are-difficult/1788416615479-346837919.png)

---

## 11. Error Handling & Troubleshooting

Most difficulties trace back to blind retries a missing status endpoint or saga state that was never persisted durably.

| Problem | Likely Cause | Fix |
|---|---|---|
| A customer is charged twice after a timeout | The calling service retried blindly without checking status first | Query status before retrying any timed out remote call |
| The system cannot tell whether a step completed | No status query endpoint exists for that operation | Add a status endpoint exposing the true outcome of the operation |
| A crash mid operation leaves no record of progress | Saga state was kept only in memory rather than persisted | Persist progress durably after every completed step |
| Retries eventually give up without resolving the ambiguity | The retry policy lacks a fallback to manual or automated reconciliation | Add a reconciliation process for cases retries cannot resolve |

> **Note**
> 
> Distributed transactions stay difficult because the network itself can never guarantee a clear answer about what happened.

---

## 12. Testing Performance & Security

### Testing

Verify a simulated timeout after a successful remote commit does not result in a duplicated change.

### Performance

A status check before retrying adds one extra call but avoids the far larger cost of reconciling a duplicated operation later.

### Security

Protect status query endpoints since they reveal sensitive operation outcomes and should not be open to unauthorized callers.

---

## 13. Best Practices

- Treat every timeout as an unknown outcome rather than a failure
- Expose status endpoints for operations that participate in distributed flows
- Persist saga progress durably rather than only in memory
- Add reconciliation for cases automated retries cannot resolve
- Design every retried operation to be safely idempotent

### Key Takeaway

1. Network uncertainty is the core reason distributed transactions are hard
2. A timeout should trigger verification rather than a blind retry
3. Durable state tracking makes recovery from partial failure possible
4. The next topic covers drawing transaction boundaries deliberately

