# Topic

*Spring Boot & Microservices › Messaging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-20-messaging/spring-boot-microservices-a-to-z-topic

*A topic broadcasts each message to every subscribed consumer giving each subscriber its own independent copy unlike a queue's point to point delivery.*

![A queue delivering to exactly one consumer compared to a topic delivering to every subscribed consumer with each getting its own independent copy](../images/spring-boot-microservices-a-to-z-topic/1788112631553-715842212.png)

---

## 1. What is a Topic?

A topic is the second of the two common ways a broker organizes messages with queue as the first.

A topic delivers each message to every subscribed consumer rather than to just one as a queue would.

This broadcast style publish subscribe pattern gives each independent subscriber its own full copy of the message.

A subscriber not listening at the moment a message is published can miss it entirely unless a durable subscription is deliberately configured.

> 💡 **Definition**
> 
> A topic delivers each message to every subscribed consumer giving each one its own independent copy in a broadcast style pattern.

---

## 2. Why Topics Matter

Some scenarios need every independent subscriber to see the exact same event rather than having it distributed to just one of them.

This is exactly the same scenario repeatedly throughout this course where an order placed event needs to independently trigger an email inventory update and analytics tracking.

### What A Topic Provides

- Guaranteed delivery of each message to every subscribed consumer
- A natural fit for the multiple independent side effect scenario repeatedly
- A clean contrast with queue's point to point work distribution use case
- Optional durable subscriptions for subscribers that need to catch up after being briefly offline

---

## 3. Analogy: A Radio Broadcast

Think of a topic like a radio station broadcasting where every tuned in radio receives the exact same broadcast simultaneously with each listener hearing the full content independently rather than a single bank teller line queue where only one customer gets served per teller.

> 💡 **Analogy**
> 
> A bank teller line serves exactly one customer per teller. A radio broadcast instead reaches every single tuned in radio at once with each listener getting the exact same full content independently. A topic plays that exact same broadcast role for messages.

![A radio station broadcasting with every tuned in radio receiving it simultaneously and each listener hearing the full broadcast independently](../images/spring-boot-microservices-a-to-z-topic/1788112632117-957985763.png)

---

## 4. Core Concepts

A few core ideas define exactly how a topic behaves.

### 4.1 Broadcast Publish Subscribe

A topic uses a publish subscribe pattern broadcasting each message to every subscriber rather than routing it to just one.

### 4.2 Every Subscriber Gets A Copy

Each independent subscriber receives its own full copy of the message unaffected by how many other subscribers also received it.

### 4.3 A Late Subscriber May Miss It

A subscriber not yet listening at the moment of publication can miss that specific message entirely by default.

![Core topic ideas including broadcast publish subscribe delivery every subscriber gets its own copy and a late subscriber may miss it](../images/spring-boot-microservices-a-to-z-topic/1788112632684-702639215.png)

---

## 5. How It Works

Every registered subscriber independently receives its own copy of a single published message.

1. A message is published to a topic
2. Several independent subscribers are registered on that topic
3. Each subscriber receives its own copy of the message
4. All subscribers process it independently without knowing about each other

![A message published to a topic with several independent subscribers each receiving its own copy and processing independently](../images/spring-boot-microservices-a-to-z-topic/1788112633287-333513150.png)

---

## 6. Architecture & Components

A topic is one of the two destination types a producer can choose to send a message to.

- Producer as what chooses to send a message to a specific topic
- Consumer as what independently subscribes to that same topic
- Queue as the alternative destination type with point to point delivery
- Consumer groups covered later in this module combining aspects of both patterns

| Destination | Delivery Pattern |
|---|---|
| Queue | Each message goes to exactly one consumer |
| Topic | Each message goes to every subscribed consumer |

---

## 7. Setup & Configuration

A producer publishes a message to a named topic destination.

**java**

```java
broker.publish("order.placed.topic", orderPlacedMessage);
```

This routes the message to a topic where every independently subscribed consumer will receive its own copy.

---

## 8. Basic Implementation

Several independent consumers can each subscribe to that exact same topic name.

**java**

```java
@TopicListener("order.placed.topic")
public void sendConfirmationEmail(OrderPlacedMessage message) { emailService.send(message.getOrderId());
}
```

A completely separate consumer can independently subscribe to that same topic to update inventory without either one knowing the other exists.

---

## 9. Advanced Concepts

A subscriber's timing relative to when a message is published has a real consequence.

### 9.1 The Late Subscriber Risk

A subscriber not listening at the time a message is published misses it entirely by default under a topic's normal broadcast behavior.

### 9.2 Durable Subscriptions

Configuring a durable subscription instead lets that subscriber still receive a message once it reconnects rather than losing it forever.

![A subscriber not listening at publish time missing the message entirely compared to a durable subscription delivering it once reconnected](../images/spring-boot-microservices-a-to-z-topic/1788112633852-984686864.png)

---

## 10. Practical / Real-World Usage

The order placed scenario repeatedly throughout this course shows exactly why a topic fits this need better than a queue.

- An OrderPlacedEvent message is published to a topic
- The email service is subscribed independently to send a confirmation
- The inventory service is subscribed independently to adjust stock
- The analytics service is subscribed independently to record the event

![An OrderPlacedEvent message published to a topic with the email inventory and analytics services each subscribed independently](../images/spring-boot-microservices-a-to-z-topic/1788112634435-6015737.png)

---

## 11. Error Handling & Troubleshooting

Most topic related problems come from confusing its broadcast delivery with queue's point to point delivery.

| Problem | Likely Cause | Fix |
|---|---|---|
| Every subscriber unexpectedly receives every message | A topic was used where queue work distribution was intended | Switch to a queue if only one consumer should handle each message |
| A subscriber missed messages published while it was offline | No durable subscription was configured for that subscriber | Configure a durable subscription as covered in the advanced section |
| Adding a new subscriber does not receive prior published messages | This is expected behavior for a topic without durable subscription | Configure durability if catching up on history matters |
| Two subscribers appear to interfere with each other's processing | They likely share state that should stay independent per subscriber | Ensure each subscriber processes its own copy independently as covered in this topic |

> **Note**
> 
> A topic broadcasts to every subscriber while a queue delivers to only one. Choosing the wrong one silently changes how many services react to a message.

---

## 12. Testing Performance & Security

### Testing

Verify that with multiple subscribers registered each receives its own independent copy of a published message.

### Performance

A topic's cost scales with the number of subscribers since each one receives its own copy unlike a queue's single delivery.

### Security

Every subscriber independently receiving a topic's messages needs its own proper authentication to the broker.

---

## 13. Best Practices

- Use a topic whenever every independent subscriber needs its own copy
- Reserve queue for point to point work distribution instead
- Configure durable subscriptions when a subscriber must not miss messages while offline
- Design each subscriber to process its own copy fully independently of others
- Document which subscribers exist on a given topic for future discoverability

### Key Takeaway

1. A topic delivers each message to every subscribed consumer
2. This broadcast pattern fits scenarios needing several independent reactions to one event
3. A late subscriber can miss a message unless durable subscription is configured
4. It contrasts directly with queue's point to point work distribution pattern

