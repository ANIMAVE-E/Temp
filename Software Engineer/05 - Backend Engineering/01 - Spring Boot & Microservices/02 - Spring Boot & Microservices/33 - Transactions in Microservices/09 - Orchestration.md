# Orchestration

*Spring Boot & Microservices › Transactions in Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-33-transactions-in-microservices/spring-boot-microservices-a-to-z-orchestration

*Orchestration uses one central component that directs every step since that component calls each service in turn and tracks the flows progress.*

![Choreography covered coordinating a saga with no central controller while orchestration instead uses one central component that directs every step since that component calls each service in turn and tracks the flows progress](../images/spring-boot-microservices-a-to-z-orchestration/1788417287817-500308152.png)

---

## 1. What is Orchestration?

An orchestrator calls each participating service directly one after another.

The orchestrator holds the full sequence and current progress in one place.

Participating services do not need to know about each other at all.

> 💡 **Definition**
> 
> Orchestration is a saga coordination style where an orchestrator calls each participating service directly one after another the orchestrator holds the full sequence and current progress in one place and participating services do not need to know about each other at all.

---

## 2. Why Orchestration Matters

Letting the orchestrator also contain business logic beyond just sequencing turns the orchestrator into a growing bottleneck that services depend on heavily.

Keeping the orchestrator focused purely on sequencing and tracking progress instead leaves real business logic inside the services that own it respectively.

### What A Focused Orchestrator Provides

- One clear place to see the full sequence and current progress
- Services that stay focused on their own business logic
- Easier debugging since the orchestrator tracks exactly where a flow stands
- A design that avoids the orchestrator becoming an overloaded bottleneck

---

## 3. Analogy: An Orchestra Conductor

Picture an orchestra conductor calling out when each section should play where musicians do not decide on their own when to start playing their part and the conductor holds the full score and directs every section in sequence.

> 💡 **Analogy**
> 
> An orchestra conductor calling out when each section should play has musicians not decide on their own when to start playing their part. The conductor holds the full score and directs every section in sequence throughout the piece. Orchestration gives a saga that same central directing role over every participating service.

![An orchestra conductor calling out when each section should play where musicians do not decide on their own when to start playing their part and the conductor holds the full score and directs every section in sequence](../images/spring-boot-microservices-a-to-z-orchestration/1788417288406-44726214.png)

---

## 4. Core Concepts

A few core ideas define exactly how orchestration behaves.

### 4.1 Direct Sequential Calls

An orchestrator calls each participating service directly one after another.

### 4.2 Centralized Progress Tracking

The orchestrator holds the full sequence and current progress in one place.

### 4.3 Services Stay Unaware Of Each Other

Participating services do not need to know about each other at all.

![Core orchestration ideas including an orchestrator calls each participating service directly one after another the orchestrator holds the full sequence and current progress in one place and participating services do not need to know about each other at all](../images/spring-boot-microservices-a-to-z-orchestration/1788417289011-492897148.png)

---

## 5. How It Works

A central component drives the flow forward on success and triggers compensation across completed steps on failure.

1. An orchestrator receives a request to start a new saga flow
2. It calls the first service and waits for confirmation of completion
3. On success it calls the next service in the defined sequence
4. On failure it calls compensating actions on every previously completed service

![Orchestrator receiving a request to start a new saga flow it calling the first service and waiting for confirmation of completion on success it calling the next service in the defined sequence and on failure it calling compensating actions on every previously completed service](../images/spring-boot-microservices-a-to-z-orchestration/1788417289643-712559910.png)

---

## 6. Architecture & Components

An orchestrator sits as a distinct component holding the defined sequence and tracking real time progress.

- A defined step sequence describing the whole saga flow
- Durable state tracking exactly which step is currently active
- Direct calls to each participating service in order
- Compensation logic triggered centrally when any step fails

| Orchestrator Scope Choice | Tradeoff |
|---|---|
| Letting the orchestrator also contain business logic beyond just sequencing | Turns the orchestrator into a growing bottleneck that services depend on heavily |
| Keeping the orchestrator focused purely on sequencing and tracking progress instead | Leaves real business logic inside the services that own it respectively |

---

## 7. Setup & Configuration

Defining an orchestrator's step sequence needs only a list of steps each service call maps against in order.

**java**

```java
List<SagaStep> steps = List.of(
    new ReserveInventoryStep(),
    new ChargePaymentStep(),
    new ShipOrderStep()
);
```

This exact sequence defines the order in which the orchestrator will call each participating service during the saga.

---

## 8. Basic Implementation

Running the sequence and compensating on failure is the core loop that drives an orchestrator through a saga.

**java**

```java
for (SagaStep step : steps) {
    boolean ok = step.execute(context);
    if (!ok) {
        compensatePreviousSteps(context);
        break;
    }
}
```

This exact loop advances through the sequence on success and triggers compensation for prior steps the moment one step fails.

---

## 9. Advanced Concepts

Choosing to embed business logic versus keeping the orchestrator focused changes whether it becomes an overloaded bottleneck.

### 9.1 Embedding Business Logic

Letting the orchestrator also contain business logic beyond just sequencing turns the orchestrator into a growing bottleneck that services depend on heavily.

### 9.2 Keeping The Orchestrator Focused

Keeping the orchestrator focused purely on sequencing and tracking progress instead leaves real business logic inside the services that own it respectively.

![Letting the orchestrator also contain business logic beyond just sequencing turning the orchestrator into a growing bottleneck that services depend on heavily compared to keeping the orchestrator focused purely on sequencing and tracking progress instead which leaves real business logic inside the services that own it respectively](../images/spring-boot-microservices-a-to-z-orchestration/1788417290275-115138630.png)

---

## 10. Practical / Real-World Usage

Investigating a stuck order shows exactly how orchestration gives engineers one clear place to check progress.

- An engineer needs to know exactly where a customers order flow currently stands
- They query the orchestrators state instead of searching logs across services
- The orchestrator returns the exact step the order is currently waiting on
- The investigation finishes in minutes rather than hours of log searching

![Engineer needing to know exactly where a customers order flow currently stands them querying the orchestrators state instead of searching logs across services and the orchestrator returning the exact step the order is currently waiting on](../images/spring-boot-microservices-a-to-z-orchestration/1788417290858-585055023.png)

---

## 11. Error Handling & Troubleshooting

Most orchestration issues trace back to lost state a stuck step or an orchestrator that grew too much responsibility over time.

| Problem | Likely Cause | Fix |
|---|---|---|
| A saga appears stuck with no progress | The orchestrator crashed without persisting its current state | Persist orchestrator state durably after every step transition |
| The orchestrator becomes a performance bottleneck | It absorbed business logic beyond simple sequencing | Move business logic back into the owning services |
| A step fails silently without triggering compensation | The orchestrator does not correctly detect that step's failure | Ensure every step call reports failure clearly to the orchestrator |
| Scaling the orchestrator becomes difficult | It grew into a single point of coordination for too many flows | Split orchestration by flow type across multiple orchestrators |

> **Note**
> 
> An orchestrator only stays healthy when it sticks to sequencing and tracking progress rather than absorbing business logic.

---

## 12. Testing Performance & Security

### Testing

Verify the orchestrator correctly advances on success and compensates correctly on a forced failure at each step.

### Performance

Keep the orchestrator lightweight so it scales alongside the flows it coordinates rather than becoming a bottleneck.

### Security

Protect orchestrator state from tampering since altering it could trigger incorrect steps against real services.

---

## 13. Best Practices

- Keep orchestrators focused purely on sequencing and tracking
- Persist orchestrator state durably at every step transition
- Split orchestration by flow type as the platform grows
- Leave real business logic inside the services that own it
- Monitor orchestrator health as a critical coordination dependency

### Key Takeaway

1. Orchestration coordinates a saga through one central component
2. A focused orchestrator avoids becoming an overloaded bottleneck
3. It gives engineers a single clear place to track flow progress
4. The next topic covers compensating transactions used by both styles

