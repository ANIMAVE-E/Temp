# Topic Exchange

*Spring Boot & Microservices › Spring Boot + RabbitMQ*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-22-spring-boot-rabbitmq/spring-boot-microservices-a-to-z-topic-exchange

*A topic exchange adds wildcard pattern matching on top of what the direct exchange only supports as exact match making dot separated segments useful.*

![Direct exchange only supports exact match with topic exchange adding wildcard pattern matching so dot separated segments become useful](../images/spring-boot-microservices-a-to-z-topic-exchange/1788157565904-601548700.png)

---

## 1. What is a Topic Exchange?

A topic exchange routes a message based on wildcard pattern matching against a dot separated routing key.

A star wildcard matches exactly one segment while a hash wildcard matches zero or more segments.

Routing key segments separated by dots are what make this pattern matching expressive.

> 💡 **Definition**
> 
> A topic exchange is an exchange type that routes a message to every bound queue whose binding pattern matches the message's dot separated routing key using star and hash wildcards.

---

## 2. Why Topic Exchanges Matter

A direct exchange's exact matching becomes unwieldy once categories multiply or need flexible subscription.

A topic exchange lets a single binding capture an entire family of related messages through one pattern.

### What Topic Exchanges Provide

- Flexible pattern based routing beyond exact matching
- A star wildcard matching exactly one segment
- A hash wildcard matching any number of segments
- A natural fit for hierarchical routing key structures

---

## 3. Analogy: A News Subscription By Category And Region

Picture a news subscription by category and region where subscribing to sports star matches every sports region and a specific subscription catches only one exact topic.

> 💡 **Analogy**
> 
> A news subscription by category and region lets subscribing to sports star match every sports region at once. A specific subscription instead catches only one exact topic with no flexibility. A topic exchange offers that exact same choice between broad and narrow subscriptions.

![A news subscription by category and region with subscribing to sports star matching every sports region and a specific subscription catching only one exact topic](../images/spring-boot-microservices-a-to-z-topic-exchange/1788157566495-315653265.png)

---

## 4. Core Concepts

A few core ideas define exactly how a topic exchange behaves.

### 4.1 Star Wildcard

A star wildcard matches exactly one segment in that position within a routing key.

### 4.2 Hash Wildcard

A hash wildcard matches zero or more segments giving much broader matching flexibility.

### 4.3 Dot Separated Segments

Routing key segments separated by dots are what wildcard patterns operate against.

![Core topic exchange ideas including star wildcard matches exactly one segment hash wildcard matches zero or more segments and routing key segments separated by dots](../images/spring-boot-microservices-a-to-z-topic-exchange/1788157567096-732524687.png)

---

## 5. How It Works

Every bound wildcard pattern is evaluated against the incoming message's routing key.

1. A producer publishes with a hierarchical key
2. The topic exchange evaluates every wildcard binding pattern
3. Matching segments satisfy each pattern in turn
4. The message is delivered to every queue with a matching pattern

![Producer publishing with a hierarchical key with topic exchange evaluating every wildcard binding pattern matching segments satisfying each pattern in turn and message delivered to every queue with a matching pattern](../images/spring-boot-microservices-a-to-z-topic-exchange/1788157567746-276487550.png)

---

## 6. Architecture & Components

A topic exchange introduces wildcard syntax layered on top of the same binding mechanics elsewhere.

- TopicExchange class as the Spring AMQP implementation
- Star wildcard as the single segment matcher
- Hash wildcard as the zero or more segment matcher
- Dot separated routing key as what the pattern operates on

| Wildcard Pattern | Matching Behavior |
|---|---|
| Star pattern like order.star.created | Matches any single segment in that position |
| Hash pattern like order.hash | Matches any number of segments including none |

---

## 7. Setup & Configuration

A topic exchange is declared exactly like a direct exchange but bound with wildcard patterns.

**java**

```java
@Bean
public TopicExchange orderEventsTopicExchange() { return new TopicExchange("order.events.topic", true, false);
}
```

This exact bean declares a durable topic exchange ready to accept wildcard bindings.

---

## 8. Basic Implementation

A binding using a hash wildcard captures an entire hierarchy of related events.

**java**

```java
@Bean
public Binding auditBinding(Queue auditQueue, TopicExchange orderEventsTopicExchange) { return BindingBuilder.bind(auditQueue).to(orderEventsTopicExchange).with("order.#");
}
```

This exact binding captures every message whose routing key starts with order regardless of how many segments follow.

---

## 9. Advanced Concepts

Understanding exactly how star and hash wildcards differ is essential to using a topic exchange correctly.

### 9.1 Star Pattern

A star pattern like order.star.created matches any single segment in that exact position.

### 9.2 Hash Pattern

A hash pattern instead matches any number of segments including none giving the broadest possible flexibility.

![Star pattern like order star created matching any single segment in that position compared to hash pattern instead matching any number of segments including none](../images/spring-boot-microservices-a-to-z-topic-exchange/1788157568361-714743888.png)

---

## 10. Practical / Real-World Usage

An audit service wanting every order event shows exactly why the hash wildcard proves valuable.

- The audit service wants every order event
- It binds with order.hash catching every segment after
- New event types automatically flow to audit too
- No binding updates are needed when new event types are introduced

![Audit service wanting every order event binding with order hash catching every segment after so new event types automatically flow to audit too](../images/spring-boot-microservices-a-to-z-topic-exchange/1788157568946-772440339.png)

---

## 11. Error Handling & Troubleshooting

Most topic exchange related issues trace back to a misunderstood wildcard boundary.

| Problem | Likely Cause | Fix |
|---|---|---|
| A star pattern fails to match a multi segment key | Star only matches exactly one segment not several | Use a hash wildcard if multiple segments need matching |
| A hash pattern matches far more than intended | Hash matching zero or more segments too broadly | Narrow the pattern with additional fixed segments before the hash |
| Routing key structure changes break existing bindings | Segment count or order changed without updating bound patterns | Review and update every wildcard binding pattern |
| Case sensitivity causes unexpected mismatches | Wildcard matching is still case sensitive by default | Standardize on consistent casing across routing keys and patterns |

> **Note**
> 
> A topic exchange's wildcard matching only operates on dot separated segments never on partial substrings within a segment.

---

## 12. Testing Performance & Security

### Testing

Verify a range of routing keys against every wildcard pattern to confirm exactly the intended matches occur.

### Performance

Wildcard matching adds modest overhead compared to a direct exchange's simple exact comparison.

### Security

A topic exchange introduces no new security surface beyond the standard exchange access controls.

---

## 13. Best Practices

- Design a hierarchical routing key structure deliberately before adopting wildcards
- Use hash wildcards sparingly to avoid overly broad matching
- Test wildcard patterns against representative routing keys before deploying
- Keep casing consistent since wildcard matching remains case sensitive
- Document every wildcard binding's intended scope clearly

### Key Takeaway

1. A topic exchange enables wildcard pattern matching beyond exact matches
2. A star wildcard matches exactly one segment while a hash wildcard matches any number
3. It fits naturally with hierarchical dot separated routing key structures
4. It suits workloads needing flexible subscription rather than fixed exact categories

