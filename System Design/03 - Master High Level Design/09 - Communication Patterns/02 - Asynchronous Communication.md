# Asynchronous Communication

*Master High Level Design › Communication Patterns*

Source: https://algorithmxlr8.io/hld/asynchronous-communication

The story starts with a decision that happens after the order is confirmed.

A customer just placed an order on your e-commerce platform. The payment cleared. The inventory was reserved. The order is confirmed. Now your system needs to do several more things: send a confirmation email, notify the warehouse to pick the items, update the analytics dashboard, award loyalty points, and trigger fraud review in the background.

With synchronous communication, you'd call each of these services one by one. The user waits while you send the email. They wait while you notify the warehouse. They wait while you update analytics. The confirmation page takes 4 seconds to load not because confirming the order was slow, but because everything that happens *after* confirmation is slow.

There's a better question to ask: does the user need to wait for any of this?

The answer is no. The order is already confirmed. The payment cleared. Everything else is a consequence of that event, and it can happen after you've already told the user "your order is placed." You don't need a response before moving on.

This is asynchronous communication. The caller sends a message and continues without waiting. The work happens independently, in the background, on someone else's timeline.

---

## 1. The core difference

In **synchronous communication**, the caller and callee are coupled in time. The caller blocks until the callee responds. They must both be available at the same moment.

In **asynchronous communication**, they are decoupled in time. The caller sends a message and moves on. The callee processes it whenever it's ready. They never need to be available simultaneously.

### Synchronous: user waits 400ms

In a synchronous system, the Order Service waits for every dependent service before responding to the user.

![Synchronous order flow: four sequential 100ms calls total 400ms](../images/asynchronous-communication/1785278099010-452179641.png)

Imagine you place an order on Amazon. The Order Service first sends a request to the Email Service to send a confirmation email, which takes 100ms.

Then it calls the Warehouse Service to reserve the product, taking another 100ms. Next, it calls the Fraud Service to verify the payment, which takes another 100ms.

Finally, it calls the Loyalty Service to add reward points, taking another 100ms.

Since these calls happen one after another, the total response time becomes 400ms, and only then does the user see "Order Placed Successfully". If any one of these services becomes slow or unavailable, the entire order request is delayed.

---

### Asynchronous: user waits 20ms

In an asynchronous system, the Order Service only performs the critical work required to create the order.

![Asynchronous order flow: save order, publish event, respond in 20ms](../images/asynchronous-communication/1785278101392-229235884.png)

Once the order is saved, it publishes an`OrderConfirmed`event to a message queue and immediately responds to the user, which takes only around 20ms.

The customer instantly sees "**Order Placed Successfully**". After the response is already sent, the Email Service sends the confirmation email, the Warehouse Service reserves inventory, the Fraud Service performs fraud checks, and the Loyalty Service adds reward points.

These services process the event independently and can run in parallel. Even if the Email Service is temporarily down, the user's request is not affected because the event remains in the queue and can be processed later when the service becomes available.

---

## 2. Message queues

Asynchronous communication needs a intermediary that holds messages until consumers are ready to process them. This is a message queue (or message broker).

The producer writes a message to the queue. The consumer reads from it when it's ready. The queue persists messages, absorbs spikes, and decouples producer availability from consumer availability.

![Producer writes to a message queue, consumer reads when ready](../images/asynchronous-communication/1785396028048-13423242.png)

### What the broker gives you:

The producer is shielded from consumer failures. If the email service crashes, messages queue up and are processed when it recovers. No emails are lost. The order service doesn't care or know.

Traffic spikes are absorbed. If 10,000 orders come in the next minute, the queue holds 10,000 messages. The warehouse service processes them at whatever rate it can handle. The queue depth grows during the spike and drains after. Neither service knows about the spike.

Consumers scale independently. You can run 1 email worker or 100. Each reads from the same queue. Add workers when processing falls behind. Remove them when it's caught up.

---

## 3. Kafka vs traditional message queues

Not all brokers are the same. The two dominant models have fundamentally different architectures.

### 1. RabbitMQ / SQS (Traditional Queue)

![Traditional queue model: one consumer, message removed after read](../images/asynchronous-communication/1785396028314-886877963.png)

RabbitMQ and SQS follow a queue model where a message is meant to be processed by only one consumer.

**Imagine an e-commerce application** places an `OrderConfirmed` message into RabbitMQ. If the Email Service picks up that message and processes it, the message is removed from the queue immediately. The Warehouse Service or Analytics Service can no longer read it because it no longer exists.

This model is similar to a queue of tasks assigned to workers. Once a worker takes a task, that task disappears from the queue. It is ideal for scenarios like sending emails, generating PDFs, resizing images, or processing background jobs where each piece of work should happen exactly once.

The downside is that if you later build a new service that also needs old order events, those messages are already gone. There is no history to replay.

---

### 2. Kafka (Log Model)

![Kafka log model: multiple consumers read the same retained event](../images/asynchronous-communication/1785278106561-993812867.png)

Kafka works like a continuously growing event log. When an `OrderConfirmed` event is written to Kafka, it stays there for a configured retention period, such as seven days or even several months. Reading a message does not delete it.

Suppose an order is confirmed. The Email Service reads the event and sends an email. The Fraud Service reads the same event and performs fraud checks. The Analytics Service reads the same event and updates dashboards. All these services can consume the exact same message independently because Kafka keeps the event in its log.

Each consumer group maintains its own position, called an offset. The Email Service may have already processed ten million messages, while a newly created Recommendation Service can start from the very beginning and replay all historical order events.

This ability to retain and replay events is what makes Kafka powerful for event-driven architectures, stream processing, analytics pipelines, and systems where multiple services need to react to the same event.

---

## 4. Delivery guarantees

Not all async systems make the same promises about whether a message gets delivered.

![At most once, at least once, and exactly once delivery guarantees](../images/asynchronous-communication/1785278108148-740834492.png)

At-most-once:** Message is sent but not retried on failure. Might be lost. Used for metrics, telemetry where losing some data is acceptable and you'd rather not duplicate.

**At-least-once:** Message is retried until acknowledged. Will be delivered, but might be delivered more than once if the consumer crashes after processing but before acknowledging. The most common guarantee. Requires consumers to be idempotent.

**Exactly-once:** Delivered exactly once, no duplicates, no losses. Hardest to implement. Kafka transactions provide this within Kafka. Extremely rare to achieve truly end-to-end across heterogeneous systems.

**At-least-once is the practical standard.** Design your consumers to be idempotent processing the same message twice has the same effect as processing it once. The simplest approach: use a unique message ID and check if it's already been processed before acting.

**javascript**

```javascript
public void handleOrderConfirmed(OrderConfirmedEvent event) {
    String orderId = event.getOrderId();

    // Idempotency check
    if (emailAlreadySent(orderId)) {
        return; // already processed, skip
    }

    sendConfirmationEmail(orderId);
    markEmailSent(orderId);
}
```

---

## 5.  Event-driven vs Command-driven

Asynchronous messages come in two flavours that look similar but have different semantics.

**Events** announce that something happened. They're facts. The producer doesn't know or care who consumes them.

**javascript**

```javascript
{
  "type": "OrderConfirmed",
  "order_id": "ord-123",
  "user_id": "usr-42",
  "amount": 99.99,
  "timestamp": "2024-01-15T10:23:45Z"
}
```

`OrderConfirmed` is a fact. The order service publishes it and moves on. The email service, warehouse service, and analytics service each subscribe and react independently. The order service doesn't know they exist. This is loose coupling add a new consumer without changing the producer.

**Commands** tell a specific service to do something. The producer knows the consumer exists.

**javascript**

```javascript
{
  "type": "SendConfirmationEmail",
  "to": "alice@example.com",
  "order_id": "ord-123",
  "template": "order_confirmed"
}
```

`SendConfirmationEmail` is a directed instruction. The producer is coupled to the concept of an email service. This is tighter coupling but sometimes the right choice when you need guaranteed single processing of a specific action.

Events enable fan-out: one event, many consumers. Commands enable targeted single-consumer processing. Most real systems use both.

---

### What breaks in async

**Observability becomes harder.** A synchronous call chain has a clean trace: A called B called C, total 150ms. An async chain is fragmented across services, time, and queues. You need distributed tracing with trace IDs propagated through messages.

**javascript**

```javascript
{
  "type": "OrderConfirmed",
  "order_id": "ord-123",
  "trace_id": "abc-xyz-789"   ← propagate this through every downstream message
}
```

**Failure is invisible to the caller.** If the email service fails processing, the order service doesn't know. You need dead-letter queues a separate queue where messages that fail after N retries are sent and monitoring on queue depths and error rates.

**Ordering is not guaranteed across partitions.** Kafka guarantees order within a partition. If two events for the same order go to different partitions, a consumer might process them out of order. Use consistent partitioning (partition by `order_id`) to ensure all events for one entity land in the same partition.

**Eventual consistency is the trade-off.** The order is confirmed in the order service's database. The warehouse system sees it 200ms later. During that window, the two systems disagree. This is usually fine. For some operations (bank transfers, inventory deduction) it's not and those operations need to stay synchronous or use a distributed transaction pattern.

---

## 6. Sync and Async together

Most real systems use both. The question is knowing which to use when.

![Synchronous critical path followed by asynchronous side effects](../images/asynchronous-communication/1785278109868-877134042.png)

When you place an order, the system first does the important work like charging your card and checking inventory. These steps are **synchronous** because the user is waiting and the order cannot be confirmed unless they succeed.

Once the order is confirmed, the system publishes an `OrderConfirmed` event. Then other tasks like sending an email, updating analytics, adding loyalty points, and notifying the warehouse happen in the background. These are **asynchronous** because the user does not need to wait for them.

The simple rule is:

- Synchronous:** The user is waiting for the answer, and the business process cannot continue without it.
- Asynchronous:** The work can happen later, can be retried if it fails, and the user does not need to know immediately.

In short, **critical business operations are synchronous, and side effects are asynchronous.**

---

## 7. Synchronous vs Asynchronous Communication

![Synchronous caller waits versus asynchronous caller continues](../images/asynchronous-communication/1785278111576-263431444.png)

---

## 8. Real-World Uses of Asynchronous Communication

![Order placed instantly while background tasks run asynchronously](../images/asynchronous-communication/1785278113218-816465551.png)

When you place an order on Amazon, the website immediately says "Order Placed Successfully.**" After that, several things happen in the background: an email is sent, inventory is updated, reward points are added, and analytics systems record the purchase.

This is asynchronous communication because the user does not wait for all these operations to finish.

---

## 9. HLD interview ( How to talk about this )

**Name what makes async appropriate: **After the order is confirmed, sending the email, notifying the warehouse, updating analytics none of these block the user's response. They're side effects. I'd publish an `OrderConfirmed` event to Kafka and let each downstream service consume it independently. The order service's responsibility ends when the event is published.

**Show you understand the delivery guarantee: **I'd use at-least-once delivery since exactly-once is complex and expensive. All consumers need to be idempotent they check whether they've already processed a message with a given ID before acting. The email service checks if it already sent for this order ID. The loyalty service checks if points were already awarded.

**Address observability: **Because the processing is fragmented across services and time, I'd propagate a trace ID through every message. When something fails, I can query by trace ID across all services to see the full journey. I'd also monitor queue depths if the warehouse queue is growing, the warehouse service is falling behind and I need to scale consumers

**Distinguish Kafka from simpler queues: **I'd use Kafka here rather than SQS because the same `OrderConfirmed` event needs to fan out to four separate consumer groups simultaneously. With SQS each message goes to one consumer. With Kafka, each consumer group independently reads the entire topic email service, warehouse, analytics, and fraud all get every event without the producer needing to know about them.

**Show you know when not to use it: **The payment call stays synchronous I can't confirm the order without knowing the charge succeeded. Async there would mean confirming an order before knowing if the card cleared, which is wrong. Synchronous for the critical path, async for everything that flows from it.
