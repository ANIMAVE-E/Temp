# Custom Events

*Spring Boot & Microservices › Spring Application Events*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-19-spring-application-events/spring-boot-microservices-a-to-z-custom-events

*Custom events bring together the event object ApplicationEventPublisher and EventListener into deliberate practical design for a real application domain.*

![Generic examples used so far replaced by real domain specific event types with deliberate payload and granularity choices](../images/spring-boot-microservices-a-to-z-custom-events/1788111134201-657557457.png)

---

## 1. What are Custom Events?

Custom events are event classes deliberately designed around a real application domain rather than the generic examples used throughout the earlier topics in this module.

Designing a good custom event means making deliberate choices about naming payload content and granularity.

This topic is the practical synthesis of the event object ApplicationEventPublisher and EventListener turning those individual pieces into real domain design.

Getting these choices right directly determines how useful and maintainable an application's event driven design becomes.

> 💡 **Definition**
> 
> Custom events are deliberately designed application specific event classes making careful naming payload and granularity choices for a real domain.

---

## 2. Why Custom Event Design Matters

A poorly designed event either forces listeners to make extra round trips for missing data or bloats every published event with data most listeners never need.

Deliberate design avoids both extremes producing events that are pleasant to work with across an entire codebase.

### What Good Custom Event Design Provides

- Clear past tense domain specific naming that reads as an obvious fact
- A payload sized appropriately for what listeners need
- Deliberate granularity avoiding both an overly generic event and excessive fragmentation
- A dedicated package keeping event types organized and easy to discover

---

## 3. Analogy: A Well Designed Set Of Business Forms

Think of designing custom events like designing a set of forms for a business process where one overly generic misc request form forces everyone reading it to figure out what is being asked while a well designed set of purpose built forms avoids that confusion entirely.

> 💡 **Analogy**
> 
> A single generic misc request form leaves every reader guessing at what is needed. Overly fragmented forms for every tiny variation create their own maintenance burden. A well designed set of purpose built forms strikes the right balance and custom events aim for that exact same balance.

![A business process with an overly generic misc request form compared to a well designed set of purpose built forms](../images/spring-boot-microservices-a-to-z-custom-events/1788111134755-837845853.png)

---

## 4. Core Concepts

A few core ideas guide well designed custom events.

### 4.1 Past Tense Domain Naming

A custom event should be named as a past tense domain fact such as PaymentFailedEvent or UserRegisteredEvent building on the naming convention in the event object topic.

### 4.2 A Goldilocks Zone Payload

A payload should include enough data for listeners to react without an extra database round trip while avoiding an entire heavyweight entity most listeners never fully need.

### 4.3 Deliberate Granularity

Choosing between one broad event with a reason field and several precise events is a deliberate design decision with real trade offs either way.

![Core custom event design ideas including past tense domain naming a goldilocks zone payload and deliberate granularity between broad and precise](../images/spring-boot-microservices-a-to-z-custom-events/1788111135320-186603584.png)

---

## 5. How It Works

Designing a custom event starts from identifying a genuine domain outcome worth broadcasting.

1. A genuine domain outcome is identified such as a payment failing
2. An event class is deliberately designed specifically for that outcome
3. Its payload is sized for exactly what listeners need
4. The resulting class is placed in a dedicated events package for discoverability

![A genuine domain outcome identified with an event class designed for it payload sized for listener needs and placed in a dedicated events package](../images/spring-boot-microservices-a-to-z-custom-events/1788111135903-1356003.png)

---

## 6. Architecture & Components

Custom events combine every piece earlier in this module into real domain code.

- The event object as the base shape every custom event follows
- ApplicationEventPublisher as what sends these custom types
- EventListener as what receives them based on their specific type
- A dedicated events package organizing every custom event type for a domain

| Payload Choice | Trade Off |
|---|---|
| Id only | Minimal size but may force an extra lookup |
| Entire entity | No extra lookup needed but unnecessary size and coupling |
| Deliberately chosen fields | The goldilocks zone balance |

---

## 7. Setup & Configuration

A dedicated events package organizes every custom event type consistently across a domain.

**java**

```java
package com.example.order.events; public class OrderPlacedEvent { private final Long orderId; private final Long customerId; public OrderPlacedEvent(Long orderId, Long customerId) { this.orderId = orderId; this.customerId = customerId; }
}
```

This includes exactly the two identifiers most listeners need rather than either the bare id alone or the entire order entity.

---

## 8. Basic Implementation

A precise event for a different domain outcome shows granularity applied deliberately.

**java**

```java
public class PaymentFailedEvent { private final Long orderId; private final String reason; public PaymentFailedEvent(Long orderId, String reason) { this.orderId = orderId; this.reason = reason; }
}
```

This precise event carries exactly the order id and failure reason rather than being folded into one broad generic order changed event with a type field.

---

## 9. Advanced Concepts

Payload sizing sits on a real spectrum with genuine trade offs at both extremes.

### 9.1 Too Minimal A Payload

A payload containing only an id forces every listener to make an extra database round trip just to get data it needs.

### 9.2 Too Heavy A Payload

Including an entire heavyweight entity avoids that extra round trip but introduces unnecessary coupling and payload size most listeners never use.

![A payload with only an id forcing an extra database round trip compared to an entire heavyweight entity introducing unnecessary coupling and size](../images/spring-boot-microservices-a-to-z-custom-events/1788111136472-857670302.png)

---

## 10. Practical / Real-World Usage

An order domain shows exactly how several precisely named custom events replace one overly generic alternative.

- The order domain needs several distinct event types
- OrderPlacedEvent is designed precisely for a successful order
- PaymentFailedEvent is designed precisely for a failed payment
- UserRegisteredEvent is designed precisely for a new user signing up

![An order domain with OrderPlacedEvent PaymentFailedEvent and UserRegisteredEvent each designed precisely](../images/spring-boot-microservices-a-to-z-custom-events/1788111137033-485591013.png)

---

## 11. Error Handling & Troubleshooting

Most custom event design problems come from getting payload size or granularity wrong.

| Problem | Likely Cause | Fix |
|---|---|---|
| Listeners repeatedly make extra database calls | The payload only carries an id rather than needed context | Include the fields listeners need as covered in the advanced section |
| Event classes feel bloated with unused fields | An entire heavyweight entity was used as the payload | Trim the payload to needed fields as covered in the advanced section |
| Listeners constantly branch on a type or reason field | One overly broad event was used to cover many distinct outcomes | Split it into several precise events as shown in the basic implementation |
| A large number of nearly identical tiny event classes accumulate | Granularity was taken too far in the opposite direction | Consider consolidating closely related outcomes into one broader event |

> **Note**
> 
> Aim for the goldilocks zone on payload size and granularity. Both extremes create real maintenance and performance costs across a codebase.

---

## 12. Testing Performance & Security

### Testing

Verify each custom event carries exactly the data its known listeners rely on.

### Performance

A well sized payload avoids both unnecessary extra database round trips and unnecessarily bloated event objects passed through the publish subscribe mechanism.

### Security

Avoid including sensitive data in a custom event's payload unless every possible listener needs and is authorized to see it.

---

## 13. Best Practices

- Name every custom event as a clear past tense domain fact
- Size each payload deliberately for what listeners need
- Choose granularity deliberately rather than defaulting to either extreme
- Organize custom events into a dedicated package per domain
- Avoid embedding sensitive data unnecessarily in a shared event payload

### Key Takeaway

1. Custom events apply deliberate design to the event mechanism earlier
2. Naming payload sizing and granularity are the three core design decisions
3. A goldilocks zone payload avoids both extra round trips and unnecessary bloat
4. This topic completes the practical synthesis before the remaining specialized listener topics

