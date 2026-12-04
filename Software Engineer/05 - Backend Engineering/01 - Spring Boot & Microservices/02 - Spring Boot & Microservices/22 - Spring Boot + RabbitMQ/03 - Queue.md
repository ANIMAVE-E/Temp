# Queue

*Spring Boot & Microservices › Spring Boot + RabbitMQ*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-22-spring-boot-rabbitmq/spring-boot-microservices-a-to-z-queue-m22

*A queue is where messages wait for consumption inside a broker hosting many queues at once giving first in first out ordering within a single queue.*

![Broker hosts many queues at once with queue as where messages wait for consumption giving first in first out ordering within a single queue](../images/spring-boot-microservices-a-to-z-queue-m22/1788157129084-962327690.png)

---

## 1. What is a Queue?

A queue is the durable storage location within a broker where routed messages wait until a consumer pulls them off.

Messages are stored in order until delivered following a strict first in first out sequence.

Multiple consumers can share one queue with messages distributed round robin across them.

> 💡 **Definition**
> 
> A queue is a first in first out storage structure inside a broker holding routed messages until a subscribed consumer pulls them off and acknowledges receipt.

---

## 2. Why Queues Matter

A queue decouples the moment a message is routed from the moment it is processed.

Sharing one queue across multiple consumers naturally balances load without any custom distribution logic.

### What Queues Provide

- Ordered storage of messages awaiting consumption
- Natural load balancing across multiple consumers
- Durability options that survive a broker restart
- A clean decoupling between routing and actual processing

---

## 3. Analogy: A Physical Line At A Ticket Counter

Picture a physical line at a ticket counter where the first person in line is served first and new arrivals join the back of the line.

> 💡 **Analogy**
> 
> A physical line at a ticket counter always serves the first person in line first. New arrivals join the back of the line rather than cutting in. A RabbitMQ queue enforces that exact same fairness for messages.

![A physical line at a ticket counter with first person in line served first and new arrivals joining the back of the line](../images/spring-boot-microservices-a-to-z-queue-m22/1788157129685-532661484.png)

---

## 4. Core Concepts

A few core ideas define exactly how a queue behaves.

### 4.1 Messages Stored In Order

Messages are stored in order until delivered preserving the sequence they arrived in.

### 4.2 Multiple Consumers Share One Queue

Multiple consumers can share one queue with the broker distributing messages round robin across them.

### 4.3 Durable Queues Survive Restarts

Durable queues survive a broker restart keeping their unconsumed messages intact.

![Core queue ideas including messages stored in order until delivered multiple consumers can share one queue round robin and durable queues surviving a broker restart](../images/spring-boot-microservices-a-to-z-queue-m22/1788157130277-93396355.png)

---

## 5. How It Works

A message's time in the queue ends only once a consumer successfully acknowledges it.

1. An exchange routes a message into a queue
2. The message waits in order behind earlier entries
3. The first available consumer pulls it off
4. The message is removed once successfully acknowledged

![Exchange routing a message into a queue with message waiting in order behind earlier entries first available consumer pulling it off and message removed once successfully acknowledged](../images/spring-boot-microservices-a-to-z-queue-m22/1788157130876-140644995.png)

---

## 6. Architecture & Components

A queue's behavior is shaped by a handful of key properties set at declaration time.

- Queue name as its unique identifier within a virtual host
- Durability flag as what determines survival across restarts
- Queue type as either classic or quorum affecting replication behavior
- Bound exchanges as what determines which messages ever reach it

| Queue Type | Tradeoff |
|---|---|
| Classic queue | The original design offering simple and well understood behavior |
| Quorum queue | Replicated across nodes for stronger durability at added overhead |

---

## 7. Setup & Configuration

A queue is declared as a bean with durability and type options set explicitly.

**java**

```java
@Bean
public Queue orderProcessingQueue() { return QueueBuilder.durable("order.processing.queue").quorum().build();
}
```

This exact bean declares a durable quorum queue replicated across the broker cluster for stronger durability.

---

## 8. Basic Implementation

A listener consuming from this queue is declared using the standard RabbitListener annotation covered in detail later in this module.

**java**

```java
@RabbitListener(queues = "order.processing.queue")
public void onOrderMessage(OrderPlacedMessage message) { inventoryService.reserveStock(message.getOrderId());
}
```

This exact listener receives messages the queue distributes to it as one of potentially several sharing consumers.

---

## 9. Advanced Concepts

Choosing between a classic and a quorum queue depends on how strictly a workload needs durability guarantees.

### 9.1 Classic Queue

The classic queue type is the original design offering simple and well understood behavior.

### 9.2 Quorum Queue

A quorum queue instead is replicated across nodes for stronger durability at some added operational overhead.

![Classic queue type being the original design offering simple and well understood behavior compared to quorum queue instead being replicated across nodes for stronger durability](../images/spring-boot-microservices-a-to-z-queue-m22/1788157131476-755010599.png)

---

## 10. Practical / Real-World Usage

An order processing queue with three workers shows exactly how natural load balancing works.

- The order processing queue has three workers
- Each worker pulls the next available message
- Workload naturally balances across all three
- No custom distribution logic was needed anywhere in application code

![Order processing queue with three workers with each worker pulling the next available message so workload naturally balances across all three](../images/spring-boot-microservices-a-to-z-queue-m22/1788157132059-254777985.png)

---

## 11. Error Handling & Troubleshooting

Most queue related issues trace back to a durability mismatch or an uneven consumer distribution.

| Problem | Likely Cause | Fix |
|---|---|---|
| Messages lost after a broker restart | A non durable queue holding messages that needed persistence | Declare the queue as durable and use persistent messages |
| One consumer receives far more messages than others | Prefetch settings not tuned for even distribution | Adjust prefetch to balance load more evenly |
| Queue grows unbounded without any consumer draining it | No active listener subscribed to the queue | Verify a listener is actively consuming from the queue |
| Quorum queue replication lag under heavy load | Insufficient cluster resources for the replication factor chosen | Scale cluster resources or adjust the replication factor |

> **Note**
> 
> A queue only guarantees ordering for messages it delivers to a single consumer never across multiple sharing consumers.

---

## 12. Testing Performance & Security

### Testing

Verify messages distribute evenly across multiple consumers sharing the same queue under realistic load.

### Performance

Quorum queues trade some throughput for stronger durability compared to classic queues.

### Security

Queue access should be scoped through virtual host permissions rather than left open to every connecting client.

---

## 13. Best Practices

- Use durable queues for anything that must survive a broker restart
- Choose quorum queues for workloads needing strong durability guarantees
- Tune prefetch to achieve even load distribution across consumers
- Never assume ordering across multiple consumers sharing one queue
- Monitor queue depth as an early signal of consumer capacity issues

### Key Takeaway

1. A queue stores routed messages in order until a consumer pulls them off
2. Multiple consumers sharing a queue naturally balance load round robin
3. Durable and quorum queues protect against broker restarts and node failures
4. Ordering is only guaranteed within a single queue not across multiple consumers

