# ApplicationEvent

*Spring Boot & Microservices › Spring Application Events*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-19-spring-application-events/spring-boot-microservices-a-to-z-applicationevent

*An event object is the fact carrying record of something that already happened built to be published and read by listeners rather than to dictate what should happen next.*

![Something already having happened captured by an event object carried to every listener](../images/spring-boot-microservices-a-to-z-applicationevent/1788110863079-12271904.png)

---

## 1. What is an Event Object?

An event object represents something that has already happened carrying whatever data listeners might need to react to it.

It sits at the center of the application events concept serving as the actual payload passed from publisher to listener.

Historically Spring required extending a legacy ApplicationEvent base class though modern Spring allows any arbitrary object to serve as an event.

How this object gets published is covered fully in the next topic on ApplicationEventPublisher.

> 💡 **Definition**
> 
> An event object is the fact carrying record of something that already happened carrying whatever data listeners need built as a payload rather than an instruction.

---

## 2. Why The Event Object Matters

Every listener needs enough context to react meaningfully to whatever happened.

The event object is exactly what carries that context from the publisher to every independent listener without coupling them directly.

### What A Well Designed Event Object Provides

- A clear immutable record of exactly what already happened
- Enough payload data for a listener to react without needing to look anything else up
- A naming convention that reads as a completed fact rather than a command
- The concrete payload that flows through the publish subscribe mechanism

---

## 3. Analogy: An Incident Report Form

Think of an event object like an incident report form filled out after something already happened recording only the facts rather than any instructions for what anyone should do about it.

> 💡 **Analogy**
> 
> An incident report form records what happened where and when without telling anyone how to respond. Whoever reads that report decides their own reaction independently. An event object plays that exact same fact recording role leaving the reaction entirely to the listeners.

![An incident occurring with a report form filled out recording facts rather than instructions for what to do](../images/spring-boot-microservices-a-to-z-applicationevent/1788110863622-571641965.png)

---

## 4. Core Concepts

A few core ideas define what makes a well designed event object.

### 4.1 Past Tense Naming

An event object is typically named in the past tense such as OrderPlacedEvent rather than PlaceOrderEvent since it represents something that has already happened.

### 4.2 Carries The Payload

The event object carries whatever data listeners need such as the order details in an order placed scenario.

### 4.3 Immutability Preferred

Keeping the event object immutable once created is good practice since it represents a fixed fact that should never change after the moment it describes.

![Core event object ideas including past tense naming carries the payload and immutability preferred for the event object](../images/spring-boot-microservices-a-to-z-applicationevent/1788110864186-699272649.png)

---

## 5. How It Works

An event object is constructed with the relevant data right after the operation it describes finishes.

1. Relevant data becomes available once an operation completes
2. An event object is constructed carrying that data
3. The event object is passed to the publisher covered in the next topic
4. Every interested listener receives that same event object

![Relevant data available after an operation completes with an event object constructed and passed to the publisher covered in the next topic](../images/spring-boot-microservices-a-to-z-applicationevent/1788110864755-494165942.png)

---

## 6. Architecture & Components

Event objects connect directly to the surrounding pieces of this module's event mechanism.

- Application events as the broader publish subscribe concept this object plugs into
- ApplicationEventPublisher covered in the next topic as the mechanism that sends this object
- EventListener covered after that as the mechanism that receives this object
- Custom events covered later in this module for defining application specific event types

| Approach | Requirement |
|---|---|
| Legacy ApplicationEvent base class | Must extend ApplicationEvent |
| Modern arbitrary object | Any plain object works as an event |

---

## 7. Setup & Configuration

A modern event class is defined as a plain immutable object with no required base class.

**java**

```java
public class OrderPlacedEvent { private final Long orderId; public OrderPlacedEvent(Long orderId) { this.orderId = orderId; } public Long getOrderId() { return orderId; }
}
```

This class needs no special base class or annotation to serve as a fully functional event object under modern Spring.

---

## 8. Basic Implementation

The event object is constructed with real data right after the operation it describes finishes.

**java**

```java
OrderPlacedEvent event = new OrderPlacedEvent(savedOrder.getId());
```

This creates the immutable fact carrying object ready to be handed to the publisher covered in the very next topic.

---

## 9. Advanced Concepts

Understanding the legacy base class helps recognize older Spring code even though modern projects rarely need it.

### 9.1 The Legacy ApplicationEvent Base Class

Historically every event had to extend the ApplicationEvent base class which came with built in source and timestamp fields inherited from EventObject.

### 9.2 The Modern Arbitrary POJO Approach

Since Spring 4 point 2 any plain object can serve as an event allowing much simpler event definitions with no required base class at all.

![The legacy ApplicationEvent base class with built in source and timestamp compared to the modern arbitrary POJO approach allowing simpler event definitions](../images/spring-boot-microservices-a-to-z-applicationevent/1788110865352-559864671.png)

---

## 10. Practical / Real-World Usage

An order placed event shows exactly how the event object captures a completed fact ready for listeners.

- An order is saved successfully to the database
- An OrderPlacedEvent is created carrying that order's details
- The resulting object is an immutable fact ready to publish
- No decision about what should happen next is baked into this object at all

![An order saved successfully with an OrderPlacedEvent created carrying order details as an immutable fact ready to publish](../images/spring-boot-microservices-a-to-z-applicationevent/1788110865902-4113429.png)

---

## 11. Error Handling & Troubleshooting

Most event object related problems come from missing payload data or misleading naming.

| Problem | Likely Cause | Fix |
|---|---|---|
| A listener cannot access data it needs | The event object was constructed without the required payload | Include every field a listener needs when constructing the event |
| An event object appears mutable and gets modified unexpectedly | Fields were declared without immutability in mind | Make fields final and avoid exposing setters as covered in the core concepts section |
| An event name is confusing about whether it already happened | The class was named in present or future tense rather than past tense | Rename it to a past tense fact as covered earlier |
| Old code still extends the legacy ApplicationEvent base class unnecessarily | The codebase has not yet adopted the modern arbitrary object approach | Consider migrating to a plain object as covered in the advanced section |

> **Note**
> 
> Keep an event object immutable and named as a past tense fact. It should record what already happened not describe what anyone should do about it.

---

## 12. Testing Performance & Security

### Testing

Verify an event object carries exactly the data a listener needs to react correctly.

### Performance

Constructing a simple immutable event object is extremely lightweight with negligible overhead.

### Security

Avoid including sensitive data directly in an event object's payload unless every listener needs and is authorized to see it.

---

## 13. Best Practices

- Name event classes as past tense facts describing what already happened
- Make event objects immutable once constructed
- Include only the payload data listeners need
- Prefer the modern arbitrary object approach over the legacy base class for new code
- Avoid embedding sensitive data unnecessarily in an event's payload

### Key Takeaway

1. An event object is the fact carrying record of something that already happened
2. It carries whatever payload listeners need
3. Modern Spring allows any plain object rather than requiring the legacy base class
4. It forms the concrete payload the publisher covered next sends

