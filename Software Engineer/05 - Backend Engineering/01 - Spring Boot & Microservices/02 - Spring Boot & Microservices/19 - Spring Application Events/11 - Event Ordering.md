# Event Ordering

*Spring Boot & Microservices › Spring Application Events*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-19-spring-application-events/spring-boot-microservices-a-to-z-event-ordering

*Event ordering addresses the fact that multiple listeners reacting to the same event run in an arbitrary order by default unless an explicit sequence is configured.*

![Multiple listeners reacting to one event with execution order not guaranteed by default until an Order annotation controls the exact sequence](../images/spring-boot-microservices-a-to-z-event-ordering/1788111782421-939616637.png)

---

## 1. What is Event Ordering?

Event ordering addresses the fact that when several independent listeners react to the same event Spring makes no guarantee about which one runs first.

The Order annotation already established as Spring's general ordering mechanism can be applied to a listener method to control its exact position in that sequence.

Lower values run first meaning a listener explicitly marked with a lower order value executes before one with a higher value.

This becomes important whenever one listener's reaction must happen before another's for correctness reasons.

> 💡 **Definition**
> 
> Event ordering is controlling the execution sequence of multiple listeners reacting to the same event using the Order annotation where lower values run first.

---

## 2. Why Event Ordering Matters

Some situations require one listener's reaction to complete before another begins such as a validation check needing to run before an irreversible action.

Without explicit ordering that dependency between listeners simply cannot be relied upon since the default execution order is arbitrary.

### What Event Ordering Provides

- A predictable execution sequence when order matters between listeners
- A way to ensure a critical check runs before a less critical or irreversible action
- Explicit control rather than relying on an arbitrary default order
- A caution flag for when ordering hints at a deeper design issue between listeners

---

## 3. Analogy: A Fire Alarm With A Safety Critical Step

Think of several people reacting to a fire alarm where by default there is no guarantee who exits first but for one safety critical step such as the person nearest the exit unlocking it before anyone attempts to leave an explicit priority order needs to be established.

> 💡 **Analogy**
> 
> Most people reacting to an alarm can exit in any order without consequence. But a safety critical step like unlocking the exit first needs an explicit deliberate priority. Event ordering plays that exact same role reserved for critical sequencing needs between listeners.

![A fire alarm sounding with no guaranteed exit order except for one safety critical step where the person nearest the exit unlocks it first](../images/spring-boot-microservices-a-to-z-event-ordering/1788111783004-257705865.png)

---

## 4. Core Concepts

A few core ideas define exactly how event ordering works and when it belongs.

### 4.1 Arbitrary Order By Default

Multiple listeners reacting to the same event run in an order that should be treated as arbitrary unless explicitly controlled.

### 4.2 Order Annotation Lower Values Run First

The Order annotation assigns an explicit priority to a listener with lower numeric values running before higher ones.

### 4.3 Ordering As The Exception Not A Crutch

Relying heavily on ordering between supposedly independent listeners is often a sign those reactions share a hidden dependency worth reconsidering.

![Core event ordering ideas including arbitrary order by default order annotation with lower values running first and ordering as the exception not a crutch](../images/spring-boot-microservices-a-to-z-event-ordering/1788111783569-941495806.png)

---

## 5. How It Works

Spring compares Order annotation values across every listener registered for a given event before deciding execution sequence.

1. An event is published to several registered listeners
2. Their Order annotation values are compared against each other
3. The listener with the lower value runs first
4. The listener with the higher value runs after it

![An event published to several listeners with Order annotation values compared so the lower value runs first and the higher value runs after](../images/spring-boot-microservices-a-to-z-event-ordering/1788111784136-9455645.png)

---

## 6. Architecture & Components

Event ordering ties into the exact same listener mechanisms.

- EventListener as the base mechanism ordering applies to
- TransactionalEventListener which can also be ordered within its phase
- The Order annotation as Spring's general purpose ordering mechanism
- The next topic on event driven processing tying this entire module together practically

| Order Value | Execution Priority |
|---|---|
| Lower value | Runs earlier |
| Higher value | Runs later |

---

## 7. Setup & Configuration

The Order annotation is applied directly to a listener method alongside EventListener.

**java**

```java
@Order(1)
@EventListener
public void validateOrder(OrderPlacedEvent event) { orderValidationService.validate(event.getOrderId());
}
```

This assigns the lowest priority value ensuring this validation listener runs before any listener with a higher order value.

---

## 8. Basic Implementation

A second listener with a higher order value runs only after the validation listener has completed.

**java**

```java
@Order(2)
@EventListener
public void triggerShipment(OrderPlacedEvent event) { shipmentService.initiateShipment(event.getOrderId());
}
```

This ensures the irreversible shipment trigger only runs after the validation listener has had a chance to run first.

---

## 9. Advanced Concepts

Reaching for ordering too often can itself be a signal worth paying attention to.

### 9.1 The Hidden Dependency Warning Sign

Two listeners that seem to need a strict order between them often share a hidden dependency that questions whether they should truly be separate listeners at all.

### 9.2 Reserving Ordering For Genuine Cases

Ordering should be reserved for independent listeners with a real priority need rather than used as a crutch for a poorly decomposed design.

![Two listeners seeming to need a strict order suggesting a hidden dependency with ordering reserved only for independent priority needs](../images/spring-boot-microservices-a-to-z-event-ordering/1788111784719-9749525.png)

---

## 10. Practical / Real-World Usage

An order placed event shows exactly why validation needs to run before an irreversible action.

- An OrderPlacedEvent is published once an order is saved
- A validation listener is ordered to run first
- An irreversible shipment trigger listener is ordered to run after it
- This ensures validation completes before anything irreversible happens

![An OrderPlacedEvent published with a validation listener ordered first and an irreversible shipment trigger listener running after](../images/spring-boot-microservices-a-to-z-event-ordering/1788111785302-557532377.png)

---

## 11. Error Handling & Troubleshooting

Most event ordering related problems come from missing order values or over relying on ordering unnecessarily.

| Problem | Likely Cause | Fix |
|---|---|---|
| Listeners run in an unexpected sequence | No explicit Order annotation was applied to either listener | Add explicit Order values as shown in the setup section |
| An irreversible action runs before validation completes | The two listeners lack a defined order relative to each other | Order the validation listener with a lower value as covered in this topic |
| Many listeners depend on a strict chain of orderings | This likely signals a hidden dependency worth reconsidering | Review whether those listeners should be merged as covered in the advanced section |
| Adding a new listener breaks an assumed but undeclared order | The original order was never explicitly declared through Order | Always declare order explicitly rather than relying on incidental default behavior |

> **Note**
> 
> Reach for explicit ordering only when listeners need a specific priority relative to each other. Heavy reliance on ordering often signals those listeners should be redesigned instead.

---

## 12. Testing Performance & Security

### Testing

Verify that ordered listeners execute in the expected sequence especially after adding a new listener to the same event.

### Performance

Ordering itself adds no meaningful overhead since it only determines the sequence in which already registered listeners run.

### Security

Ensuring a validation listener runs before an irreversible action has real security implications for preventing unauthorized or invalid actions.

---

## 13. Best Practices

- Apply explicit Order values whenever listener sequence matters
- Never rely on the arbitrary default order for anything correctness sensitive
- Treat heavy reliance on ordering as a signal to review listener design
- Document why a specific order was chosen when it is not immediately obvious
- Test ordered listeners explicitly especially when adding new ones later

### Key Takeaway

1. Multiple listeners reacting to one event run in an arbitrary order by default
2. The Order annotation gives explicit control with lower values running first
3. Ordering fits genuine priority needs like validation before an irreversible action
4. Heavy reliance on ordering often signals a deeper design issue worth reconsidering

