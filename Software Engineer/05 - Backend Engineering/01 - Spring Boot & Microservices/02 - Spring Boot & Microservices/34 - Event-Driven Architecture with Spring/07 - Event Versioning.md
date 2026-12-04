# Event Versioning

*Spring Boot & Microservices › Event-Driven Architecture with Spring*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-34-event-driven-architecture-with-spring/spring-boot-microservices-a-to-z-event-versioning

*Event versioning is how a contract's shape evolves without breaking existing consumers since business needs change over time so a contract cannot stay frozen forever.*

![Event contracts covered the agreed shape between producers and consumers while event versioning is how that shape evolves without breaking existing consumers since business needs change over time so a contract cannot stay frozen forever](../images/spring-boot-microservices-a-to-z-event-versioning/1788419345010-943212280.png)

---

## 1. What is Event Versioning?

Additive changes such as new optional fields rarely break existing consumers.

Removing or renaming a field is a breaking change that needs a new version.

A version identifier lets consumers know exactly which shape they are reading.

> 💡 **Definition**
> 
> Event versioning is a discipline where additive changes such as new optional fields rarely break existing consumers removing or renaming a field is a breaking change that needs a new version and a version identifier lets consumers know exactly which shape they are reading.

---

## 2. Why Event Versioning Matters

Editing an existing event shape in place whenever requirements change breaks every consumer still expecting the old shape with no warning.

Publishing a new version alongside the old one during a transition instead lets consumers migrate on their own schedule without a sudden break.

### What Side By Side Versioning Provides

- A migration path that never forces every consumer to update at once
- No sudden production break caused by an unexpected shape change
- Clear signals about which version is current and which is being retired
- Room for consumers to plan their own migration timelines

---

## 3. Analogy: A Building Code Update

Picture a building code that gets updated without demolishing existing buildings where new construction follows the new code while older buildings keep standing and both versions coexist until older buildings are eventually renovated or retired.

> 💡 **Analogy**
> 
> A building code that gets updated without demolishing existing buildings has new construction follow the new code while older buildings keep standing. Both versions coexist until older buildings are eventually renovated or retired on their own schedule. Event versioning lets a contract evolve that same way without demolishing existing consumers.

![A building code that gets updated without demolishing existing buildings where new construction follows the new code while older buildings keep standing and both versions coexist until older buildings are eventually renovated or retired](../images/spring-boot-microservices-a-to-z-event-versioning/1788419345632-453248292.png)

---

## 4. Core Concepts

A few core ideas define exactly how event versioning behaves.

### 4.1 Safe Additive Changes

Additive changes such as new optional fields rarely break existing consumers.

### 4.2 Breaking Changes Need A Version

Removing or renaming a field is a breaking change that needs a new version.

### 4.3 Explicit Version Identifiers

A version identifier lets consumers know exactly which shape they are reading.

![Core versioning ideas including additive changes such as new optional fields rarely break existing consumers removing or renaming a field is a breaking change that needs a new version and a version identifier lets consumers know exactly which shape they are reading](../images/spring-boot-microservices-a-to-z-event-versioning/1788419346219-389314163.png)

---

## 5. How It Works

A new version publishes alongside the old one giving every consumer a real window to migrate before the old shape retires.

1. A team needs to change an event in a way that would break old consumers
2. They introduce a new version of the event rather than editing the old one
3. Both versions publish side by side for a transition period
4. Once every consumer migrates the old version is retired cleanly

![Team needing to change an event in a way that would break old consumers them introducing a new version of the event rather than editing the old one both versions publishing side by side for a transition period and once every consumer migrates the old version being retired cleanly](../images/spring-boot-microservices-a-to-z-event-versioning/1788419346834-544329240.png)

---

## 6. Architecture & Components

Event versioning needs a naming scheme dual publishing during transitions and tracking of who is still on each version.

- A version identifier embedded in the event name or topic
- Dual publishing of both versions during a transition window
- Consumer tracking to know who has migrated and who has not
- A deprecation timeline communicated clearly to remaining consumers

| Change Strategy Choice | Tradeoff |
|---|---|
| Editing an existing event shape in place whenever requirements change | Breaks every consumer still expecting the old shape with no warning |
| Publishing a new version alongside the old one during a transition instead | Lets consumers migrate on their own schedule without a sudden break |

---

## 7. Setup & Configuration

Publishing a versioned event needs only a version suffix added to the topic name alongside the existing one.

**java**

```java
kafkaTemplate.send("order-completed-v1", legacyEvent);
kafkaTemplate.send("order-completed-v2", newShapeEvent);
```

This exact code publishes both the old and new event shapes during a transition period so no consumer is forced to migrate immediately.

---

## 8. Basic Implementation

Deriving the new version's event from the same business data as the old one keeps both shapes consistent during the transition.

**java**

```java
OrderCompletedEventV2 newEvent = new OrderCompletedEventV2(
    order.getId(), order.getSubtotal(), order.getTax());
```

This exact construction builds the new version's richer shape from the same order data used to build the legacy version.

---

## 9. Advanced Concepts

Choosing in place edits versus side by side versioning changes whether consumers get a real chance to migrate before something breaks.

### 9.1 Editing In Place

Editing an existing event shape in place whenever requirements change breaks every consumer still expecting the old shape with no warning.

### 9.2 Side By Side Versioning

Publishing a new version alongside the old one during a transition instead lets consumers migrate on their own schedule without a sudden break.

![Editing an existing event shape in place whenever requirements change breaking every consumer still expecting the old shape with no warning compared to publishing a new version alongside the old one during a transition instead which lets consumers migrate on their own schedule without a sudden break](../images/spring-boot-microservices-a-to-z-event-versioning/1788419347447-953986658.png)

---

## 10. Practical / Real-World Usage

Splitting a field into two shows exactly how versioning gives consumers a clean migration path.

- A payment service needs to split one amount field into separate tax and subtotal fields
- It publishes a v2 event alongside the existing v1 event for three months
- Every consumer migrates to v2 at its own pace before v1 is retired
- No consumer experiences a sudden unexpected break during the transition

![Payment service needing to split one amount field into separate tax and subtotal fields it publishing a v2 event alongside the existing v1 event for three months and every consumer migrating to v2 at its own pace before v1 is retired](../images/spring-boot-microservices-a-to-z-event-versioning/1788419348031-920498917.png)

---

## 11. Error Handling & Troubleshooting

Most versioning issues trace back to an in place breaking edit a missing deprecation timeline or a consumer left behind at retirement.

| Problem | Likely Cause | Fix |
|---|---|---|
| A consumer suddenly breaks after an unrelated deployment | The event shape was edited in place instead of versioned | Publish a new version rather than editing the existing shape |
| An old version is retired while a consumer still depends on it | No tracking existed for which consumers had migrated | Track consumer migration status before retiring an old version |
| Dual publishing significantly increases producer complexity | No clear timeline was set for the transition period | Set a clear deprecation timeline to bound the dual publishing period |
| Consumers are unsure which version is current | Version status was never communicated clearly | Document current and deprecated versions with clear status |

> **Note**
> 
> Event versioning only protects consumers when breaking changes always ship as a new version rather than an in place edit.

---

## 12. Testing Performance & Security

### Testing

Verify both versions of an event validate correctly against their respective contracts during a transition.

### Performance

Dual publishing during a transition adds modest overhead but is far cheaper than an uncoordinated production break.

### Security

Ensure both event versions apply the same access controls so a new version does not accidentally expose data the old one restricted.

---

## 13. Best Practices

- Always version breaking changes rather than editing shapes in place
- Set a clear deprecation timeline for every transition period
- Track which consumers have migrated before retiring an old version
- Communicate current and deprecated version status clearly
- Favor additive changes when they can satisfy the requirement

### Key Takeaway

1. Event versioning lets contracts evolve without breaking consumers
2. Side by side publishing gives consumers time to migrate safely
3. Breaking changes always deserve a new version not an in place edit
4. The next topic covers event schema as the technical format underneath

