# Redis Pub/Sub

*Spring Boot & Microservices › Spring Boot + Redis*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-38-spring-boot-redis/spring-boot-microservices-a-to-z-redis-pubsub

*Redis Pub/Sub lets a publisher broadcast a message to a channel so every subscriber currently listening receives it in real time.*

![A publisher sending a message to a channel that fans out to three connected subscribers](../images/spring-boot-microservices-a-to-z-redis-pubsub/1788506724199-945724049.png)

---

## 1. What is Redis Pub/Sub?

Pub/Sub is a messaging pattern where a publisher sends a message to a named channel.

Every client currently subscribed to that channel receives the message the moment it is published.

Redis does not store the message anywhere so a subscriber that connects even a moment late misses it entirely.

> 💡 **Definition**
> 
> Redis Pub/Sub is a fire and forget messaging pattern built around channels. PUBLISH sends a message to a named channel and SUBSCRIBE registers a client to receive every message sent to that channel while connected. There is no persistence so a message only reaches clients that were actively subscribed at the moment it was published.

---

## 2. Why Redis Pub/Sub Matters

Polling a data source repeatedly to detect a change wastes resources and introduces delay.

Pub/Sub pushes a message the instant something happens letting subscribers react immediately with no polling loop.

### What Redis Pub/Sub Enables

- Real time notification the moment an event happens with no polling delay
- Complete decoupling between a publisher and its subscribers who never reference each other directly
- A simple broadcast mechanism reaching every connected instance of a service at once
- Lightweight fan out to many subscribers from a single publish call

---

## 3. Analogy: The Radio Broadcast

A radio tower broadcasts a signal and only listeners tuned to that exact frequency at that moment hear it.

> 💡 **Analogy**
> 
> A radio tower broadcasts a signal into the air and anyone with a radio tuned to that exact frequency hears it the instant it plays. Anyone not tuned in at that moment simply misses the broadcast with no way to hear it later. Redis Pub/Sub behaves the same way. PUBLISH sends the broadcast and only clients subscribed to that channel right then receive the message.

![A radio tower broadcasting a signal where a tuned in listener hears the message and one not tuned in misses it entirely](../images/spring-boot-microservices-a-to-z-redis-pubsub/1788506725265-990242035.png)

---

## 4. Core Concepts

Pub/Sub combines a simple direct channel model with pattern based subscription for flexibility.

### 4.1 Publishing And Subscribing

PUBLISH sends a message to a channel SUBSCRIBE listens to one exact channel and PSUBSCRIBE listens to any channel matching a wildcard pattern.

### 4.2 Fire And Forget Delivery

A published message is delivered only to clients subscribed at that exact moment with no queue and no replay for late joiners.

![Direct channel subscription alongside pattern based subscription both feeding into fire and forget delivery](../images/spring-boot-microservices-a-to-z-redis-pubsub/1788506726069-532638613.png)

---

## 5. How It Works

Redis checks for active subscribers the instant a message is published and never buffers it for later.

1. A client calls PUBLISH with a channel name and a message payload
2. Redis checks whether any client is currently subscribed to that channel
3. A message with active subscribers is delivered to every one of them immediately
4. A message with no active subscribers is discarded with no record kept anywhere

![A published message checked against active subscribers and either delivered to each one or discarded if nobody is listening](../images/spring-boot-microservices-a-to-z-redis-pubsub/1788506727817-264565016.png)

---

## 6. Architecture & Components

Redis keeps Pub/Sub deliberately simple with no durability layer underneath it.

- A channel that exists only as long as at least one client is subscribed to it
- Pattern matching through PSUBSCRIBE using standard glob style wildcards
- No message persistence and no acknowledgment from the subscriber back to the publisher
- A subscribed connection dedicated to receiving messages and unable to run normal commands

| Command | Purpose |
|---|---|
| PUBLISH | Send a message to a named channel |
| SUBSCRIBE | Listen to one or more exact channel names |
| PSUBSCRIBE | Listen to every channel matching a wildcard pattern |
| UNSUBSCRIBE | Stop listening to a previously subscribed channel |

---

## 7. Setup & Configuration

Spring Data Redis wires subscriptions through RedisMessageListenerContainer rather than a raw connection loop.

**java**

```java
@Bean
public RedisMessageListenerContainer container(RedisConnectionFactory factory, MessageListener listener) {
    RedisMessageListenerContainer container = new RedisMessageListenerContainer();
    container.setConnectionFactory(factory);
    container.addMessageListener(listener, new ChannelTopic("orders"));
    return container;
}
```

This container manages the dedicated subscribed connection and dispatches incoming messages to the registered listener.

---

## 8. Basic Implementation

A publisher and a listener together form the two halves of a working Pub/Sub feature.

**java**

```java
@Service
public class OrderEventPublisher {

    private final StringRedisTemplate redisTemplate;

    public OrderEventPublisher(StringRedisTemplate redisTemplate) {
        this.redisTemplate = redisTemplate;
    }

    public void publishOrderCreated(String orderId) {
        redisTemplate.convertAndSend("orders", "created:" + orderId);
    }
}

@Component
public class OrderEventListener implements MessageListener {

    @Override
    public void onMessage(Message message, byte[] pattern) {
        System.out.println("Received: " + message.toString());
    }
}
```

publishOrderCreated broadcasts an event and every registered listener bean receives it through onMessage.

---

## 9. Advanced Concepts

Pattern based subscription lets one listener cover a whole family of related channels at once.

### 9.1 Pattern Subscription With PSUBSCRIBE

Subscribing to a wildcard pattern such as orders.* catches every message published to orders.created orders.shipped and orders.cancelled with one subscription.

### 9.2 Choosing Pub/Sub Versus Streams

Pub/Sub fits ephemeral real time signals while Redis Streams fits cases that need message history and guaranteed delivery.

![A publisher sending order events matched by one wildcard pattern subscription covering created shipped and cancelled channels](../images/spring-boot-microservices-a-to-z-redis-pubsub/1788506728665-613942187.png)

---

## 10. Practical / Real-World Usage

Pub/Sub fits any feature where an immediate signal matters more than a durable record of every message.

- Broadcasting a cache invalidation signal to every running instance at once
- Pushing a real time notification to a connected client the moment an event occurs
- Fanning out a chat message to every subscriber of a chat room channel
- Updating a live dashboard the instant a monitored metric changes

![A microservice using Pub/Sub for cache invalidation broadcast real time notification and live dashboard updates](../images/spring-boot-microservices-a-to-z-redis-pubsub/1788506729425-357760968.png)

---

## 11. Error Handling & Troubleshooting

Most Pub/Sub surprises come from expecting a delivery guarantee that the pattern was never designed to provide.

| Problem | Likely Cause | Fix |
|---|---|---|
| A subscriber never receives an important message | The subscriber connected after the message was already published | Use Redis Streams instead when message history and replay truly matter |
| Messages appear lost during a subscriber restart | The subscribed connection was down for the exact window the message was sent | Design any Pub/Sub consumer to tolerate occasional gaps in the message stream |
| A slow subscriber seems to affect message delivery | A blocked listener callback can back up delivery to that specific client | Keep listener callbacks fast and offload heavy work to a separate thread |
| A pattern subscription matches unexpected channels | The wildcard pattern was broader than intended | Tighten the pattern to match only the specific channel family needed |

> **Note**
> 
> Pub/Sub gives no delivery guarantee whatsoever. Any feature that cannot tolerate losing a message during a brief subscriber outage should use a durable mechanism such as Redis Streams or a proper message broker instead.

---

## 12. Testing Performance & Security

### Testing

Test both the publish path and the listener path against a real or containerized Redis instance including a scenario with no active subscriber.

### Performance

Publishing and delivering a message is extremely fast since Redis simply forwards bytes to already connected clients with no storage step.

### Security

Avoid publishing sensitive raw data on a channel that any client with network access could subscribe to and read.

---

## 13. Best Practices

- Use Pub/Sub only for signals a subscriber can safely miss without breaking correctness
- Reach for Redis Streams instead whenever durable delivery or replay is required
- Keep listener callbacks fast and move heavy processing onto a separate thread
- Namespace channel names clearly such as orders dot created for pattern subscriptions
- Monitor for subscriber disconnects since a gap in listening means silently missed messages

### Key Takeaway

1. Redis Pub/Sub broadcasts a message to every client subscribed to a channel at that moment
2. PUBLISH sends a message while SUBSCRIBE and PSUBSCRIBE register interest in one or many channels
3. Delivery is fire and forget with no persistence and no guarantee for a late subscriber
4. Pub/Sub fits real time signals while Streams fits cases that need durable message history

