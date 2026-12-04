# Data Consistency

*Spring Boot & Microservices › Transactions in Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-33-transactions-in-microservices/spring-boot-microservices-a-to-z-data-consistency-m33

*Data consistency is the broader goal transaction boundaries are trying to protect since related data spread across services must eventually agree with each other.*

![Transaction boundary covered where a commit or rollback decision applies while data consistency is the broader goal those boundaries are trying to protect since related data spread across services must eventually agree with each other](../images/spring-boot-microservices-a-to-z-data-consistency-m33/1788416802974-841128270.png)

---

## 1. What is Data Consistency?

Strong consistency means every reader sees the same value immediately after a write.

Eventual consistency means copies converge to the same value given enough time.

Microservices usually trade strong consistency for availability across services.

> 💡 **Definition**
> 
> Data consistency is a spectrum where strong consistency means every reader sees the same value immediately after a write eventual consistency means copies converge to the same value given enough time and microservices usually trade strong consistency for availability across services.

---

## 2. Why Data Consistency Matters

Expecting every service to see a change the instant it happens anywhere demands tight coupling that undermines the independence of each service.

Accepting a short delay before every copy converges instead lets services stay independent while still reaching the same final answer.

### What Accepting Convergence Delay Provides

- Independent services free from tight synchronous coupling
- A correct final state reached without blocking every service on every write
- Better availability since services do not wait on each other constantly
- A realistic model matching how distributed systems behave

---

## 3. Analogy: Two Notebooks Of A Shared Budget

Picture two siblings keeping separate notebooks of the same shared household budget where if one entry is missed the two notebooks stop matching each other and regular reconciliation keeps both notebooks telling the same story.

> 💡 **Analogy**
> 
> Two siblings keeping separate notebooks of the same shared household budget have if one entry is missed the two notebooks stop matching each other. Regular reconciliation keeps both notebooks telling the same story even after a brief gap. Data consistency across services relies on that same kind of regular reconciliation through events.

![Two siblings keeping separate notebooks of the same shared household budget where if one entry is missed the two notebooks stop matching each other and regular reconciliation keeps both notebooks telling the same story](../images/spring-boot-microservices-a-to-z-data-consistency-m33/1788416803578-116300057.png)

---

## 4. Core Concepts

A few core ideas define exactly how data consistency behaves across services.

### 4.1 Strong Consistency

Strong consistency means every reader sees the same value immediately after a write.

### 4.2 Eventual Consistency

Eventual consistency means copies converge to the same value given enough time.

### 4.3 The Common Tradeoff

Microservices usually trade strong consistency for availability across services.

![Core consistency ideas including strong consistency means every reader sees the same value immediately after a write eventual consistency means copies converge to the same value given enough time and microservices usually trade strong consistency for availability across services](../images/spring-boot-microservices-a-to-z-data-consistency-m33/1788416804176-21364547.png)

---

## 5. How It Works

An event published after a local update lets other services catch up to the same state without a synchronous dependency.

1. An order service updates its own copy of an orders status
2. That change is published as an event for other services to consume
3. A shipping service eventually consumes the event and updates its own copy
4. Both services converge on the same order status within a short delay

![Order service updating its own copy of an orders status that change being published as an event for other services to consume a shipping service eventually consuming the event and updating its own copy and both services converging on the same order status within a short delay](../images/spring-boot-microservices-a-to-z-data-consistency-m33/1788416804777-210659048.png)

---

## 6. Architecture & Components

Achieving consistency across services usually means events rather than direct synchronous coordination between databases.

- A local database per service holding that services own copy of data
- An event stream carrying changes for other services to consume
- Consumers that apply incoming changes to keep their own copy current
- Monitoring that flags copies that have drifted apart unexpectedly

| Consistency Expectation Choice | Tradeoff |
|---|---|
| Expecting every service to see a change the instant it happens anywhere | Demands tight coupling that undermines the independence of each service |
| Accepting a short delay before every copy converges instead | Lets services stay independent while still reaching the same final answer |

---

## 7. Setup & Configuration

Publishing a state change as an event needs only a producer configured alongside the existing local write.

**java**

```java
@Transactional
public void cancelOrder(String orderId) {
    orderRepository.updateStatus(orderId, "CANCELLED");
    eventPublisher.publish(new OrderCancelledEvent(orderId));
}
```

This exact method updates the local order status and publishes an event other services can consume to update their own copies.

---

## 8. Basic Implementation

Consuming that event in another service is the other half of reaching eventual consistency across the two services.

**java**

```java
@KafkaListener(topics = "order-events")
public void onOrderCancelled(OrderCancelledEvent event) {
    shippingRepository.updateStatus(event.orderId(), "CANCELLED");
}
```

This exact listener updates the shipping services own copy shortly after the order service commits its own local change.

---

## 9. Advanced Concepts

Choosing instant synchronization versus accepted delay changes how tightly coupled and available the overall system remains.

### 9.1 Expecting Instant Synchronization

Expecting every service to see a change the instant it happens anywhere demands tight coupling that undermines the independence of each service.

### 9.2 Accepting Convergence Delay

Accepting a short delay before every copy converges instead lets services stay independent while still reaching the same final answer.

![Expecting every service to see a change the instant it happens anywhere demanding tight coupling that undermines the independence of each service compared to accepting a short delay before every copy converges instead which lets services stay independent while still reaching the same final answer](../images/spring-boot-microservices-a-to-z-data-consistency-m33/1788416805381-353605439.png)

---

## 10. Practical / Real-World Usage

A cancelled order shows exactly how eventual consistency plays out as a brief visible delay between two services.

- A customer cancels an order and the order service updates immediately
- The shipping service still shows the old status for a few seconds afterward
- The event arrives shortly after and shipping updates to match the cancellation
- Both services agree on the same status within a short predictable window

![Customer cancelling an order and the order service updating immediately the shipping service still showing the old status for a few seconds afterward and the event arriving shortly after and shipping updating to match the cancellation](../images/spring-boot-microservices-a-to-z-data-consistency-m33/1788416805994-627960421.png)

---

## 11. Error Handling & Troubleshooting

Most data consistency issues trace back to a lost event a missing consumer or a convergence delay far longer than expected.

| Problem | Likely Cause | Fix |
|---|---|---|
| Two services never converge on the same value | An event was lost or never published in the first place | Verify events publish reliably alongside the local write |
| Convergence takes far longer than expected | A consumer is falling behind or backed up on the event stream | Scale consumers or investigate the source of the backlog |
| A service reads stale data right after a related change | The read happened before the convergence delay had elapsed | Design flows to tolerate a brief expected convergence delay |
| Copies drift permanently instead of eventually converging | A consumer silently failed to apply an incoming event | Add monitoring and retries for failed event consumption |

> **Note**
> 
> Data consistency across services depends entirely on events being published consumed and applied reliably.

---

## 12. Testing Performance & Security

### Testing

Verify a local change eventually propagates and every dependent service converges on the same final value.

### Performance

Eventual consistency avoids blocking writes on remote services keeping each service fast and independently scalable.

### Security

Protect the event stream from tampering since a forged event could push incorrect state into every consuming service.

---

## 13. Best Practices

- Design flows that tolerate a brief expected convergence delay
- Monitor consumer lag to catch drifting copies early
- Make event consumption reliable with retries and dead letter handling
- Never assume every service sees a change the instant it happens
- Reserve strong consistency for the rare cases that truly require it

### Key Takeaway

1. Data consistency is the broader goal transaction boundaries protect
2. Eventual consistency lets services stay independent yet converge correctly
3. Reliable event publishing and consumption is what makes convergence work
4. The next topic covers eventual consistency in much greater depth

