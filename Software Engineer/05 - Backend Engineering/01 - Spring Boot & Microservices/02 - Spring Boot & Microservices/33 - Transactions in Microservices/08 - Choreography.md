# Choreography

*Spring Boot & Microservices › Transactions in Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-33-transactions-in-microservices/spring-boot-microservices-a-to-z-choreography

*Choreography is one way to run a saga with no central coordinator involved since each service reacts to events from others and publishes its own in return.*

![The saga pattern covered steps with matching compensating actions while choreography is one way to run a saga with no central coordinator involved since each service reacts to events from others and publishes its own in return](../images/spring-boot-microservices-a-to-z-choreography/1788417183800-647804954.png)

---

## 1. What is Choreography?

Every service subscribes only to the events relevant to its own step.

A service acts on an incoming event and publishes its own event next.

No single service holds a global view of the entire sagas progress.

> 💡 **Definition**
> 
> Choreography is a saga coordination style where every service subscribes only to the events relevant to its own step a service acts on an incoming event and publishes its own event next and no single service holds a global view of the entire sagas progress.

---

## 2. Why Choreography Matters

Letting choreography grow unbounded across many event types and services makes the overall flow hard to trace since no single place shows the whole picture.

Documenting the event flow explicitly and keeping it small instead keeps choreography understandable even as more services join the flow.

### What Documented Choreography Provides

- New services that can join a flow without changing existing code
- Loose coupling since services only know about events not each other
- A flow that stays traceable when the event map is kept documented
- Natural scalability as more independent participants join over time

---

## 3. Analogy: Dancers Without A Conductor

Picture dancers in a group performance who each know their own cue without a conductor where each dancer watches the others and moves when their moment arrives and the whole routine flows without anyone calling out each step from the front.

> 💡 **Analogy**
> 
> Dancers in a group performance who each know their own cue without a conductor have each dancer watch the others and move when their moment arrives. The whole routine flows without anyone calling out each step from the front of the stage. Choreography gives services that same independent coordinated movement through shared events.

![Dancers in a group performance who each know their own cue without a conductor where each dancer watches the others and moves when their moment arrives and the whole routine flows without anyone calling out each step from the front](../images/spring-boot-microservices-a-to-z-choreography/1788417184442-518989791.png)

---

## 4. Core Concepts

A few core ideas define exactly how choreography behaves.

### 4.1 Focused Subscriptions

Every service subscribes only to the events relevant to its own step.

### 4.2 React And Publish

A service acts on an incoming event and publishes its own event next.

### 4.3 No Global View

No single service holds a global view of the entire sagas progress.

![Core choreography ideas including every service subscribes only to the events relevant to its own step a service acts on an incoming event and publishes its own event next and no single service holds a global view of the entire sagas progress](../images/spring-boot-microservices-a-to-z-choreography/1788417185046-824382537.png)

---

## 5. How It Works

One event flows from service to service each reacting locally and publishing forward without any central controller.

1. The order service publishes an order created event after its own step
2. The payment service consumes that event and performs its own local step
3. The payment service publishes a payment completed event when done
4. The inventory service consumes that event and continues the chain further

![Order service publishing an order created event after its own step the payment service consuming that event and performing its own local step the payment service publishing a payment completed event when done and the inventory service consuming that event and continuing the chain further](../images/spring-boot-microservices-a-to-z-choreography/1788417185662-171598373.png)

---

## 6. Architecture & Components

Choreography relies entirely on an event stream and each service's own subscription and publication logic.

- An event stream carrying every event published in the flow
- Per service consumers subscribed only to events they care about
- Documented event contracts describing what each event means
- Distributed tracing to help follow a flow across many services

| Choreography Scale Choice | Tradeoff |
|---|---|
| Letting choreography grow unbounded across many event types and services | Makes the overall flow hard to trace since no single place shows the whole picture |
| Documenting the event flow explicitly and keeping it small instead | Keeps choreography understandable even as more services join the flow |

---

## 7. Setup & Configuration

Publishing the next event in a choreography chain needs only a listener paired with a publisher inside the same service.

**java**

```java
@KafkaListener(topics = "order-created")
public void onOrderCreated(OrderCreatedEvent event) {
    paymentService.charge(event.orderId());
    eventPublisher.publish(new PaymentCompletedEvent(event.orderId()));
}
```

This exact listener consumes the order event performs the local payment step and publishes the next event in the choreography chain.

---

## 8. Basic Implementation

Adding a new participant to an existing choreography needs only a new subscriber and no change to any existing service.

**java**

```java
@KafkaListener(topics = "order-created")
public void onOrderCreated(OrderCreatedEvent event) {
    fraudCheckService.evaluate(event.orderId());
}
```

This exact listener plugs a new fraud check service into the existing flow simply by subscribing to an event that already exists.

---

## 9. Advanced Concepts

Choosing unbounded growth versus documented small flows changes how traceable a choreography stays over time.

### 9.1 Unbounded Growth

Letting choreography grow unbounded across many event types and services makes the overall flow hard to trace since no single place shows the whole picture.

### 9.2 Documented Small Flows

Documenting the event flow explicitly and keeping it small instead keeps choreography understandable even as more services join the flow.

![Letting choreography grow unbounded across many event types and services making the overall flow hard to trace since no single place shows the whole picture compared to documenting the event flow explicitly and keeping it small instead which keeps choreography understandable even as more services join the flow](../images/spring-boot-microservices-a-to-z-choreography/1788417186310-87418906.png)

---

## 10. Practical / Real-World Usage

Adding a fraud check service shows exactly how choreography lets new participants join without touching existing code.

- A new fraud check service joins the order flow by subscribing to one event
- No existing service needs any code change to accommodate the new participant
- The fraud check simply plugs into the existing event stream and participates
- The flow grows naturally without a central coordinator needing an update

![New fraud check service joining the order flow by subscribing to one event no existing service needing any code change to accommodate the new participant and the fraud check simply plugging into the existing event stream and participating](../images/spring-boot-microservices-a-to-z-choreography/1788417186893-590664824.png)

---

## 11. Error Handling & Troubleshooting

Most choreography issues trace back to an undocumented event a missing subscriber or a flow that grew too tangled to trace.

| Problem | Likely Cause | Fix |
|---|---|---|
| A step never runs even though its event was published | No service is subscribed to that particular event | Verify a subscriber exists for every published event |
| The overall flow is hard to understand or debug | The event map was never documented as the flow grew | Document the event flow explicitly and keep it current |
| A new service accidentally breaks an existing flow | It consumed an event with unexpected side effects | Review event contracts before adding a new subscriber |
| A failure is hard to trace back to its origin | Distributed tracing was not applied across the event chain | Add trace propagation across every event in the choreography |

> **Note**
> 
> Choreography only stays maintainable when the event flow is documented and reviewed as new participants are added.

---

## 12. Testing Performance & Security

### Testing

Verify a full choreography chain completes correctly end to end across every participating service.

### Performance

Choreography scales well since each service processes events independently without waiting on a central coordinator.

### Security

Validate every incoming event since a service should never blindly trust event content without checking it.

---

## 13. Best Practices

- Document the event flow explicitly as new participants join
- Keep event contracts stable and clearly defined
- Add distributed tracing across the entire event chain
- Review new subscribers for unexpected side effects
- Keep choreography flows small and focused where possible

### Key Takeaway

1. Choreography coordinates a saga through events with no central controller
2. Services stay loosely coupled since they only know about events
3. Documentation keeps a growing choreography flow understandable
4. The next topic covers orchestration as the alternative coordination style

