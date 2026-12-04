# TTL

*Spring Boot & Microservices › Spring Boot + RabbitMQ*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-22-spring-boot-rabbitmq/spring-boot-microservices-a-to-z-ttl-m22

*TTL itself is the general expiry concept behind what retry used as one part of a delay mechanism applying to both individual messages and whole queues.*

![Retry used ttl as one part of a delay mechanism with ttl itself as the general expiry concept behind it applying to both individual messages and whole queues](../images/spring-boot-microservices-a-to-z-ttl-m22/1788158681637-412939413.png)

---

## 1. What is TTL?

TTL stands for time to live and defines exactly how long a message can sit unconsumed before it expires.

A per message ttl is set on an individual publish while a per queue ttl applies uniformly to every message in it.

Expired messages either drop entirely or dead letter depending on the queue's configuration.

> 💡 **Definition**
> 
> TTL is the time to live value determining how long a message can remain unconsumed before it expires either being dropped or dead lettered depending on queue configuration.

---

## 2. Why TTL Matters

Some messages lose all value after a certain point such as a stale price quote nobody should act on anymore.

TTL ensures those stale messages never reach a consumer wasting processing effort on outdated data.

### What TTL Provides

- Automatic expiry of messages that have outlived their usefulness
- A choice between per message and per queue granularity
- The delay mechanism underlying delayed retry patterns
- Protection against processing effort wasted on stale data

---

## 3. Analogy: An Expiration Date On Food

Picture an expiration date stamped on a food item where past that date the item is no longer considered good and it gets discarded or pulled from the shelf automatically.

> 💡 **Analogy**
> 
> An expiration date stamped on a food item means past that date the item is no longer considered good. It gets discarded or pulled from the shelf automatically without anyone needing to check manually. TTL expires messages the exact same automatic way.

![An expiration date stamped on a food item with past that date the item no longer considered good and it getting discarded or pulled from the shelf automatically](../images/spring-boot-microservices-a-to-z-ttl-m22/1788158682207-143643479.png)

---

## 4. Core Concepts

A few core ideas define exactly how ttl behaves.

### 4.1 Per Message TTL

A per message ttl is set on an individual publish giving fine grained control.

### 4.2 Per Queue TTL

A per queue ttl applies uniformly to every message in it regardless of individual settings.

### 4.3 Expired Message Handling

Expired messages drop entirely or dead letter depending on the queue's configuration.

![Core ttl ideas including per message ttl set on an individual publish per queue ttl applies uniformly to every message in it and expired messages drop or dead letter depending on configuration](../images/spring-boot-microservices-a-to-z-ttl-m22/1788158682772-789400879.png)

---

## 5. How It Works

The broker continuously tracks exactly how long a message has sat unconsumed against its ttl.

1. A message carries or inherits a ttl value
2. The broker tracks how long it has sat unconsumed
3. The ttl expires before any consumer receives it
4. The message is dropped or routed to a dlx based on configuration

![A message carrying or inheriting a ttl value with broker tracking how long it has sat unconsumed ttl expiring before any consumer receives it and message dropped or routed to a dlx based on config](../images/spring-boot-microservices-a-to-z-ttl-m22/1788158683356-254402719.png)

---

## 6. Architecture & Components

TTL ties directly into the dead letter exchange mechanics elsewhere in this module.

- x-message-ttl as the queue level argument setting a uniform expiry
- expiration property as the per message override
- Dead letter exchange as the optional destination for expired messages
- Broker internal expiry tracking as what enforces the actual timing

| TTL Granularity | Tradeoff |
|---|---|
| Queue level ttl | Applies the same limit to every message giving simple uniform expiry |
| Message level ttl instead | Gives fine grained control per individual publish |

---

## 7. Setup & Configuration

A queue level ttl is set as a simple argument at declaration time.

**java**

```java
@Bean
public Queue priceQuoteQueue() { return QueueBuilder.durable("price.quote.queue").withArgument("x-message-ttl", 3000).build();
}
```

This exact bean expires every message on price.quote.queue after three seconds unconsumed.

---

## 8. Basic Implementation

A message level ttl override is set directly on the message properties per publish.

**java**

```java
MessageProperties properties = MessagePropertiesBuilder.newInstance().setExpiration("1000").build();
Message message = MessageBuilder.withBody(payload).andProperties(properties).build();
rabbitTemplate.send("pricing.exchange", "quote.issued", message);
```

This exact call overrides the queue level ttl giving this specific quote message only one second to live.

---

## 9. Advanced Concepts

Choosing between queue level and message level ttl depends on how uniform expiry needs are across a queue.

### 9.1 Queue Level TTL

A queue level ttl applies the same limit to every message giving simple uniform expiry.

### 9.2 Message Level TTL

A message level ttl instead gives fine grained control per individual publish.

![Queue level ttl applying the same limit to every message giving simple uniform expiry compared to message level ttl instead giving fine grained control per individual publish](../images/spring-boot-microservices-a-to-z-ttl-m22/1788158683943-215614049.png)

---

## 10. Practical / Real-World Usage

Price quote messages only being valid briefly shows exactly why ttl matters for this kind of workload.

- Price quote messages are only valid briefly
- The queue is configured with a short ttl automatically
- Stale quotes never reach a consumer at all
- No manual cleanup logic was needed anywhere in application code

![Price quote messages only valid briefly with queue configured with a short ttl automatically so stale quotes never reach a consumer at all](../images/spring-boot-microservices-a-to-z-ttl-m22/1788158684505-228234684.png)

---

## 11. Error Handling & Troubleshooting

Most ttl related issues trace back to a value that does not match actual message relevance windows.

| Problem | Likely Cause | Fix |
|---|---|---|
| Valid messages expire before a slow consumer can process them | A ttl set too short relative to actual processing capacity | Increase the ttl or scale consumer capacity |
| Stale messages still get processed | No ttl configured on a queue that needs one | Add an appropriate x-message-ttl argument |
| Expired messages disappear without any trace | No dead letter exchange configured to catch expired messages | Configure a dlx if visibility into expired messages matters |
| Inconsistent expiry behavior across message types | Mixed queue and message level ttl without clear convention | Document which granularity applies where across the system |

> **Note**
> 
> A message level ttl always overrides a queue level ttl when both are set together.

---

## 12. Testing Performance & Security

### Testing

Verify a message configured with a short ttl expires or dead letters as expected under realistic timing.

### Performance

TTL based expiry meaningfully reduces wasted processing effort on stale or irrelevant data.

### Security

TTL introduces no new security surface beyond the standard queue access controls.

---

## 13. Best Practices

- Set ttl values based on actual message relevance windows
- Pair ttl with a dlx when visibility into expired messages matters
- Use message level ttl only when different expiry needs exist within one queue
- Document ttl choices explicitly for operational clarity
- Monitor expired message counts as a signal of consumer capacity issues

### Key Takeaway

1. TTL defines how long a message can remain unconsumed before expiring
2. It can be set per message or uniformly per queue
3. Expired messages drop or dead letter depending on configuration
4. It underlies the delayed retry pattern covered earlier in this module

