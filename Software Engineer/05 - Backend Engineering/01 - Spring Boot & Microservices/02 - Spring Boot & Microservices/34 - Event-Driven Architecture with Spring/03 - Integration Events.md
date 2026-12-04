# Integration Events

*Spring Boot & Microservices › Event-Driven Architecture with Spring*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-34-event-driven-architecture-with-spring/spring-boot-microservices-a-to-z-integration-events

*Integration events are the deliberate subset published across service boundaries since they form a contract other services can rely on even as internal logic changes.*

![Domain events covered facts that often stay inside one service while integration events are the deliberate subset published across service boundaries since they form a contract other services can rely on even as internal logic changes](../images/spring-boot-microservices-a-to-z-integration-events/1788418874116-280162462.png)

---

## 1. What are Integration Events?

An integration event is designed as a public contract for other services.

It is derived from a domain event but shaped for external consumption.

Changing it requires the same care as changing a public API.

> 💡 **Definition**
> 
> An integration event is a published contract where an integration event is designed as a public contract for other services it is derived from a domain event but shaped for external consumption and changing it requires the same care as changing a public api.

---

## 2. Why Integration Events Matter

Reusing an internal domain event class directly as the integration event payload couples every consumer to internal fields that can change at any time.

Defining a dedicated integration event shape separate from the domain event instead keeps external consumers insulated from internal domain model changes.

### What A Dedicated Integration Shape Provides

- Freedom to refactor internal models without breaking external consumers
- A stable contract that other teams can build reliable integrations against
- Clear separation between internal detail and what gets promised externally
- Fewer breaking changes reaching consumers as internal logic evolves

---

## 3. Analogy: An Official Press Release

Picture a company issuing an official press release rather than leaking internal memos where internal memos change constantly as teams work through details and the press release is carefully worded and stays stable once it is issued.

> 💡 **Analogy**
> 
> A company issuing an official press release rather than leaking internal memos has internal memos change constantly as teams work through details. The press release is carefully worded and stays stable once it is issued to the public. An integration event plays that same stable public role for other services.

![A company issuing an official press release rather than leaking internal memos where internal memos change constantly as teams work through details and the press release is carefully worded and stays stable once it is issued](../images/spring-boot-microservices-a-to-z-integration-events/1788418874704-649466675.png)

---

## 4. Core Concepts

A few core ideas define exactly how integration events behave.

### 4.1 A Public Contract

An integration event is designed as a public contract for other services.

### 4.2 Derived From Domain Events

It is derived from a domain event but shaped for external consumption.

### 4.3 Changed With Care

Changing it requires the same care as changing a public API.

![Core integration event ideas including an integration event is designed as a public contract for other services it is derived from a domain event but shaped for external consumption and changing it requires the same care as changing a public api](../images/spring-boot-microservices-a-to-z-integration-events/1788418875291-854955820.png)

---

## 5. How It Works

A translation step maps internal detail into a stable shape before anything crosses a service boundary.

1. A domain event fires inside a service after a business rule runs
2. A translation step maps selected fields into a stable integration event shape
3. The integration event is published to the broker for other services to consume
4. Internal domain event details never leak into what other services receive

![Domain event firing inside a service after a business rule runs a translation step mapping selected fields into a stable integration event shape the integration event being published to the broker for other services to consume and internal domain event details never leaking into what other services receive](../images/spring-boot-microservices-a-to-z-integration-events/1788418875891-196955718.png)

---

## 6. Architecture & Components

Integration events sit at the boundary between internal domain logic and the shared event contract other services depend on.

- A dedicated integration event class separate from internal domain events
- A translation layer mapping domain events into integration event shapes
- Versioning applied to integration events as their contract evolves
- Documentation describing every integration event and its meaning

| Payload Design Choice | Tradeoff |
|---|---|
| Reusing an internal domain event class directly as the integration event payload | Couples every consumer to internal fields that can change at any time |
| Defining a dedicated integration event shape separate from the domain event instead | Keeps external consumers insulated from internal domain model changes |

---

## 7. Setup & Configuration

Defining a dedicated integration event class needs only a stable set of fields separate from the internal domain model.

**java**

```java
public record OrderCompletedIntegrationEvent(
    String orderId,
    String customerId,
    BigDecimal totalAmount
) {}
```

This exact record defines a stable public shape that stays unaffected by changes to the internal order aggregate.

---

## 8. Basic Implementation

Translating a domain event into an integration event before publishing is the core mechanic protecting external consumers.

**java**

```java
@EventListener
public void onOrderCompleted(OrderCompletedDomainEvent event) {
    var integrationEvent = new OrderCompletedIntegrationEvent(
        event.orderId(), event.customerId(), event.totalAmount());
    kafkaTemplate.send("order-completed", integrationEvent);
}
```

This exact listener translates the internal domain event into a stable integration event before it ever reaches the broker.

---

## 9. Advanced Concepts

Choosing to reuse the domain event versus defining a dedicated shape changes how insulated external consumers stay from internal churn.

### 9.1 Reusing The Domain Event

Reusing an internal domain event class directly as the integration event payload couples every consumer to internal fields that can change at any time.

### 9.2 A Dedicated Integration Shape

Defining a dedicated integration event shape separate from the domain event instead keeps external consumers insulated from internal domain model changes.

![Reusing an internal domain event class directly as the integration event payload coupling every consumer to internal fields that can change at any time compared to defining a dedicated integration event shape separate from the domain event instead which keeps external consumers insulated from internal domain model changes](../images/spring-boot-microservices-a-to-z-integration-events/1788418876508-45531975.png)

---

## 10. Practical / Real-World Usage

A major internal refactor shows exactly how a stable integration event shape protects every downstream consumer.

- An order service refactors its internal aggregate structure completely
- The stable order completed integration event shape never changes for consumers
- Every downstream service continues working without any changes on their side
- The refactor ships without any coordination needed with other teams

![Order service refactoring its internal aggregate structure completely the stable order completed integration event shape never changing for consumers and every downstream service continuing working without any changes on their side](../images/spring-boot-microservices-a-to-z-integration-events/1788418877084-87887071.png)

---

## 11. Error Handling & Troubleshooting

Most integration event issues trace back to reused internal classes an undocumented contract or a breaking change shipped without warning.

| Problem | Likely Cause | Fix |
|---|---|---|
| A consumer breaks after an unrelated internal refactor | The integration event reused an internal domain event class directly | Define a dedicated integration event shape separate from internal classes |
| Consumers cannot tell what an event means or when it fires | The integration event contract was never documented | Document every integration event with its meaning and trigger conditions |
| A field change silently breaks a downstream consumer | The contract changed without any versioning or coordination | Version integration event contracts and coordinate breaking changes |
| Sensitive internal data leaks into a published event | The translation step copied more fields than needed | Review translation logic to include only necessary external fields |

> **Note**
> 
> Integration events only stay reliable when they are treated with the same discipline as a versioned public API contract.

---

## 12. Testing Performance & Security

### Testing

Verify the integration event shape stays unaffected when internal domain logic changes in a contract test.

### Performance

Translation from a domain event to an integration event adds negligible overhead compared to the stability it provides.

### Security

Review translation logic carefully since it is the exact point where sensitive internal data could accidentally leak externally.

---

## 13. Best Practices

- Define a dedicated integration event shape separate from domain events
- Document every integration event's meaning and trigger conditions
- Version contracts and coordinate breaking changes with consumers
- Review translation logic for accidentally leaked internal data
- Treat integration event changes with the same care as a public API

### Key Takeaway

1. Integration events form the stable public contract between services
2. They are translated from domain events rather than reused directly
3. A dedicated shape insulates consumers from internal domain changes
4. The next topic covers the event producer role in more detail

