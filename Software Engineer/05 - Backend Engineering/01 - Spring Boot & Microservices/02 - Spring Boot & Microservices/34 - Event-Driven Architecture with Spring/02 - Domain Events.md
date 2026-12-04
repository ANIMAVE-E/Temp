# Domain Events

*Spring Boot & Microservices › Event-Driven Architecture with Spring*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-34-event-driven-architecture-with-spring/spring-boot-microservices-a-to-z-domain-events

*Domain events are the specific facts that matter inside one business bounded context since not every internal change deserves to become a publicly published event.*

![Event driven microservices covered communicating through published facts while domain events are the specific facts that matter inside one business bounded context since not every internal change deserves to become a publicly published event](../images/spring-boot-microservices-a-to-z-domain-events/1788418769953-252530775.png)

---

## 1. What are Domain Events?

A domain event represents something meaningful that happened in the business domain.

It is named in past tense since it describes something that already occurred.

It often stays internal to one bounded context rather than crossing service boundaries.

> 💡 **Definition**
> 
> A domain event is a fact where a domain event represents something meaningful that happened in the business domain it is named in past tense since it describes something that already occurred and it often stays internal to one bounded context rather than crossing service boundaries.

---

## 2. Why Domain Events Matter

Publishing every internal domain event straight to external services leaks internal implementation details that other services should never depend on.

Keeping domain events internal and translating only selected ones outward instead lets internal models change freely without breaking external consumers.

### What Internal Domain Events Provide

- Freedom to change internal models without breaking other services
- A clear separation between internal detail and external contract
- Simpler internal logic since not every change needs external coordination
- A foundation for translating meaningful events into integration events deliberately

---

## 3. Analogy: A Ship's Log

Picture a ships log recording only events that matter to the voyage where the crew does not log every footstep taken on deck throughout the day and they log things like departed port or crossed the equator instead.

> 💡 **Analogy**
> 
> A ships log recording only events that matter to the voyage has the crew not log every footstep taken on deck throughout the day. They log things like departed port or crossed the equator instead since those are the meaningful moments. Domain events capture that same selective record of what truly matters inside a business process.

![A ships log recording only events that matter to the voyage where the crew does not log every footstep taken on deck throughout the day and they log things like departed port or crossed the equator instead](../images/spring-boot-microservices-a-to-z-domain-events/1788418770553-96646941.png)

---

## 4. Core Concepts

A few core ideas define exactly how domain events behave.

### 4.1 Meaningful Business Facts

A domain event represents something meaningful that happened in the business domain.

### 4.2 Past Tense Naming

It is named in past tense since it describes something that already occurred.

### 4.3 Staying Internal

It often stays internal to one bounded context rather than crossing service boundaries.

![Core domain event ideas including a domain event represents something meaningful that happened in the business domain it is named in past tense since it describes something that already occurred and it often stays internal to one bounded context rather than crossing service boundaries](../images/spring-boot-microservices-a-to-z-domain-events/1788418771154-241010236.png)

---

## 5. How It Works

A meaningful change raised inside an aggregate can stay internal or get translated into a broader integration event for other services.

1. A business rule triggers a meaningful change inside an aggregate
2. The aggregate raises a domain event describing what just happened
3. Other parts of the same service can react to that event internally
4. If other services need to know the event may be translated into an integration event

![Business rule triggering a meaningful change inside an aggregate the aggregate raising a domain event describing what just happened other parts of the same service reacting to that event internally and if other services need to know the event may be translated into an integration event](../images/spring-boot-microservices-a-to-z-domain-events/1788418771770-195269475.png)

---

## 6. Architecture & Components

Domain events live close to the aggregate that raises them and typically get handled inside the same service.

- Aggregates that raise domain events as part of their business logic
- An internal event bus dispatching domain events within the service
- Handlers reacting to domain events without crossing service boundaries
- A deliberate translation step for events that need to reach other services

| Publishing Scope Choice | Tradeoff |
|---|---|
| Publishing every internal domain event straight to external services | Leaks internal implementation details that other services should never depend on |
| Keeping domain events internal and translating only selected ones outward instead | Lets internal models change freely without breaking external consumers |

---

## 7. Setup & Configuration

Raising a domain event inside an aggregate needs only Spring's built in application event publisher.

**java**

```java
public class Order {
    private List<Object> domainEvents = new ArrayList<>();
    public void addLine(OrderLine line) {
        lines.add(line);
        domainEvents.add(new OrderLineAddedEvent(id, line));
    }
}
```

This exact aggregate collects domain events internally as business logic runs before anything gets published anywhere.

---

## 8. Basic Implementation

Handling a domain event internally inside the same service is a common pattern for keeping logic decoupled but local.

**java**

```java
@EventListener
public void onOrderLineAdded(OrderLineAddedEvent event) {
    pricingService.recalculateTotal(event.orderId());
}
```

This exact listener reacts to the domain event within the same service without any external service ever being involved.

---

## 9. Advanced Concepts

Choosing to publish every domain event externally versus keeping them internal changes how tightly other services couple to internal details.

### 9.1 Publishing Every Domain Event

Publishing every internal domain event straight to external services leaks internal implementation details that other services should never depend on.

### 9.2 Keeping Domain Events Internal

Keeping domain events internal and translating only selected ones outward instead lets internal models change freely without breaking external consumers.

![Publishing every internal domain event straight to external services leaking internal implementation details that other services should never depend on compared to keeping domain events internal and translating only selected ones outward instead which lets internal models change freely without breaking external consumers](../images/spring-boot-microservices-a-to-z-domain-events/1788418772375-335425180.png)

---

## 10. Practical / Real-World Usage

A pricing recalculation shows exactly how a domain event can stay entirely internal to one service.

- An order aggregate raises an order line added domain event internally
- A pricing calculator inside the same service reacts and recalculates the total
- No other service ever sees that internal event at all
- The order service is free to change this internal logic anytime

![Order aggregate raising an order line added domain event internally a pricing calculator inside the same service reacting and recalculating the total and no other service ever seeing that internal event at all](../images/spring-boot-microservices-a-to-z-domain-events/1788418772957-393985272.png)

---

## 11. Error Handling & Troubleshooting

Most domain event issues trace back to over publishing internal details or under publishing events other services need.

| Problem | Likely Cause | Fix |
|---|---|---|
| Other services break whenever internal logic changes | Internal domain events are published directly without translation | Translate domain events into a stable integration event before publishing |
| A needed change never reaches other services | The domain event was never translated into an integration event | Identify which domain events other services need and translate them |
| Internal handlers fire in an unexpected order | Handler ordering was never defined explicitly | Define explicit ordering for handlers with dependencies |
| Domain events grow to include too much unrelated detail | Events were designed around convenience rather than meaning | Keep domain events focused on one meaningful business fact |

> **Note**
> 
> Domain events only stay useful when they represent one clear meaningful fact rather than a convenient dumping ground for state.

---

## 12. Testing Performance & Security

### Testing

Verify a business rule raises the expected domain event with the correct data attached.

### Performance

Internal domain event handling adds negligible overhead since it never leaves the process boundary.

### Security

Review which domain events get translated into integration events since that translation is where sensitive internal detail could leak.

---

## 13. Best Practices

- Name domain events in past tense describing what happened
- Keep domain events focused on one meaningful business fact
- Translate only deliberately selected events into external integration events
- Review translation points carefully for leaked internal detail
- Keep internal handlers simple and easy to reason about

### Key Takeaway

1. Domain events capture meaningful facts inside one bounded context
2. They often stay internal rather than crossing service boundaries
3. Deliberate translation protects other services from internal churn
4. The next topic covers integration events used across service boundaries

