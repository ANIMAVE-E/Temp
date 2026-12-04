# Event Contracts

*Spring Boot & Microservices › Event-Driven Architecture with Spring*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-34-event-driven-architecture-with-spring/spring-boot-microservices-a-to-z-event-contracts

*An event contract is the agreed shape that lets both sides trust each other since without a written contract producers and consumers drift apart over time.*

![Producers and consumers covered both sides of publishing and receiving while an event contract is the agreed shape that lets both sides trust each other since without a written contract producers and consumers drift apart over time](../images/spring-boot-microservices-a-to-z-event-contracts/1788419253991-733198600.png)

---

## 1. What are Event Contracts?

A contract defines field names types and which fields are required.

A contract is owned by the producer but agreed with every known consumer.

Contract tests catch breaking changes before they ever reach production.

> 💡 **Definition**
> 
> An event contract is an agreement where a contract defines field names types and which fields are required a contract is owned by the producer but agreed with every known consumer and contract tests catch breaking changes before they ever reach production.

---

## 2. Why Event Contracts Matter

Letting the event shape exist only inside the producers source code leaves consumers guessing at the shape until something breaks in production.

Writing and publishing an explicit shared contract document instead gives both sides a reference they can check without reading each others code.

### What Explicit Contracts Provide

- A shared reference both teams can check without reading source code
- Fewer surprises when a producer changes an event shape
- A basis for automated contract tests catching breaks early
- Clearer coordination when a breaking change needs to happen

---

## 3. Analogy: A Template Form Both Sides Agree On

Picture a template form that both sender and receiver agree to fill out the same way where if either side starts using a different form the other cannot read it correctly and agreeing on the form ahead of time avoids confusion on both ends.

> 💡 **Analogy**
> 
> A template form that both sender and receiver agree to fill out the same way has if either side starts using a different form the other cannot read it correctly. Agreeing on the form ahead of time avoids confusion on both ends of the exchange. An event contract gives producers and consumers that same shared template.

![A template form that both sender and receiver agree to fill out the same way where if either side starts using a different form the other cannot read it correctly and agreeing on the form ahead of time avoids confusion on both ends](../images/spring-boot-microservices-a-to-z-event-contracts/1788419254615-734889608.png)

---

## 4. Core Concepts

A few core ideas define exactly how event contracts behave.

### 4.1 Defining Fields And Types

A contract defines field names types and which fields are required.

### 4.2 Producer Owned Agreement

A contract is owned by the producer but agreed with every known consumer.

### 4.3 Contract Testing

Contract tests catch breaking changes before they ever reach production.

![Core contract ideas including a contract defines field names types and which fields are required a contract is owned by the producer but agreed with every known consumer and contract tests catch breaking changes before they ever reach production](../images/spring-boot-microservices-a-to-z-event-contracts/1788419255235-357415600.png)

---

## 5. How It Works

A proposed contract gets reviewed agreed and published before any future change is checked against it through automated tests.

1. A producer team proposes an event contract for a new integration event
2. Known consumer teams review the contract and agree to it before it ships
3. The contract is published somewhere both sides can reference it later
4. Contract tests verify every future change still matches what was agreed

![Producer team proposing an event contract for a new integration event known consumer teams reviewing the contract and agreeing to it before it ships the contract being published somewhere both sides can reference it later and contract tests verifying every future change still matches what was agreed](../images/spring-boot-microservices-a-to-z-event-contracts/1788419255852-133984061.png)

---

## 6. Architecture & Components

Event contracts need a published document a review process and automated tests keeping the two in sync.

- A published document describing every event field and type
- A review process involving known consumer teams before shipping
- Automated contract tests running in the producer's build pipeline
- A registry tracking which consumers depend on which events

| Contract Approach Choice | Tradeoff |
|---|---|
| Letting the event shape exist only inside the producers source code | Leaves consumers guessing at the shape until something breaks in production |
| Writing and publishing an explicit shared contract document instead | Gives both sides a reference they can check without reading each others code |

---

## 7. Setup & Configuration

Defining a contract as a JSON schema is a common way to describe an event shape in a language neutral format.

**json**

```json
{"type": "object", "required": ["orderId", "totalAmount"], "properties": {"orderId": {"type": "string"}, "totalAmount": {"type": "number"}}}
```

This exact schema documents the required fields and types for the order completed event in a format any team can reference.

---

## 8. Basic Implementation

Writing a contract test against the schema is the core mechanic that catches a breaking change before it ships.

**java**

```java
@Test
void orderCompletedEventMatchesContract() {
    var event = new OrderCompletedIntegrationEvent("o1", "c1", BigDecimal.TEN);
    assertThat(schemaValidator.validate(event)).isTrue();
}
```

This exact test verifies the actual event still matches the published contract before the producer's build is allowed to pass.

---

## 9. Advanced Concepts

Choosing an implicit shape versus an explicit shared contract changes how visible a breaking change is before it causes damage.

### 9.1 Implicit Shape In Source Code

Letting the event shape exist only inside the producers source code leaves consumers guessing at the shape until something breaks in production.

### 9.2 Explicit Shared Contract

Writing and publishing an explicit shared contract document instead gives both sides a reference they can check without reading each others code.

![Letting the event shape exist only inside the producers source code leaving consumers guessing at the shape until something breaks in production compared to writing and publishing an explicit shared contract document instead which gives both sides a reference they can check without reading each others code](../images/spring-boot-microservices-a-to-z-event-contracts/1788419256451-770195810.png)

---

## 10. Practical / Real-World Usage

Renaming a widely used event field shows exactly how a documented contract prevents a silent breaking change.

- A team plans to rename a field in a widely used integration event
- They check the contract document and see three different consumers depend on it
- They coordinate the change with all three teams instead of breaking it silently
- The rename ships smoothly with every consumer updated in step

![Team planning to rename a field in a widely used integration event them checking the contract document and seeing three different consumers depend on it and them coordinating the change with all three teams instead of breaking it silently](../images/spring-boot-microservices-a-to-z-event-contracts/1788419257032-436823789.png)

---

## 11. Error Handling & Troubleshooting

Most contract issues trace back to an undocumented shape a missing test or a consumer that was never identified before a change shipped.

| Problem | Likely Cause | Fix |
|---|---|---|
| A breaking change ships without anyone noticing | No contract test exists to catch the mismatch | Add automated contract tests to the producer's build pipeline |
| A consumer discovers a break only in production | The consumer was never identified during the change review | Maintain a registry tracking which consumers depend on which events |
| Teams disagree about what a field means | The contract document lacks clear field descriptions | Add clear descriptions to every field in the contract document |
| Contract documents fall out of date with real event shapes | Contracts are updated manually and inconsistently | Generate contract documents from the actual event schema automatically |

> **Note**
> 
> Event contracts only prevent breakage when they are checked by automated tests rather than trusted informally.

---

## 12. Testing Performance & Security

### Testing

Verify every published event passes validation against its documented contract in the producer's test suite.

### Performance

Contract validation adds negligible overhead when run as part of the build pipeline rather than at runtime.

### Security

Contracts should never document sensitive internal fields that were never meant to be shared with other services.

---

## 13. Best Practices

- Document every event contract in a shared reference location
- Add automated contract tests to the producer's build pipeline
- Maintain a registry of which consumers depend on which events
- Coordinate breaking changes with every known consumer team
- Generate contract documents automatically where possible

### Key Takeaway

1. Event contracts define the agreed shape between producers and consumers
2. Explicit documentation prevents silent drift and breaking changes
3. Automated contract tests catch problems before they reach production
4. The next topic covers event versioning for evolving contracts safely

