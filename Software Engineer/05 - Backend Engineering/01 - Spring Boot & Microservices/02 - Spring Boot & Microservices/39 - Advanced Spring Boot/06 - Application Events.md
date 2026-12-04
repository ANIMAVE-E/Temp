# Application Events

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-application-events-m39

*Application Events let one part of a Spring application publish something that happened without knowing anything about who reacts to it.*

![A publisher raising an application event that fans out to three separate listeners](../images/spring-boot-microservices-a-to-z-application-events-m39/1788507883368-213233557.png)

---

## 1. What are Application Events?

Application Events implement the observer pattern directly inside the Spring container.

A component publishes an event object describing something that happened without referencing any listener directly.

Any bean registered to listen for that event type reacts independently when it is published.

> 💡 **Definition**
> 
> Application Events are Spring's built in observer pattern implementation. ApplicationEventPublisher publishes an event object and any bean annotated with EventListener for that event type reacts to it. The publisher and every listener stay completely decoupled from each other since neither references the other directly.

---

## 2. Why Application Events Matter

Calling several unrelated services directly from one method ties that method tightly to every one of them.

Publishing an event instead lets each interested listener react on its own without the publisher knowing they exist.

### What Application Events Enable

- Complete decoupling between the code that triggers something and the code that reacts to it
- Adding a new reaction to an existing event without touching the original publishing code
- Multiple independent listeners reacting to the exact same event without knowing about each other
- A natural place to hang cross cutting concerns like auditing or notification logic

---

## 3. Analogy: The Fire Alarm System

Pulling a fire alarm triggers sprinklers staff evacuation and a call to the fire department all without the alarm knowing any of them exist.

> 💡 **Analogy**
> 
> Pulling a fire alarm handle sets off a single signal throughout a building. Sprinklers activate staff evacuate and the fire department gets notified all reacting to that one signal independently. The person pulling the alarm never needs to call each of them separately or even know they exist. Application Events work the same way. Publishing one event lets every interested listener react on its own.

![A fire alarm pulled once triggering sprinklers staff evacuation and fire department notification all independently](../images/spring-boot-microservices-a-to-z-application-events-m39/1788507884413-82098800.png)

---

## 4. Core Concepts

Publishing and listening both rest on a small consistent set of building blocks.

### 4.1 ApplicationEventPublisher And Publishing

Any bean can inject ApplicationEventPublisher and call publishEvent to raise a new event object.

### 4.2 EventListener And Custom Event Classes

A method annotated with EventListener automatically receives every event matching its declared parameter type.

![ApplicationEventPublisher and a custom event class both feeding into the event that gets dispatched to listeners](../images/spring-boot-microservices-a-to-z-application-events-m39/1788507885091-361825883.png)

---

## 5. How It Works

Spring resolves and invokes matching listeners automatically once an event is published.

1. A component calls publishEvent passing an event object describing what happened
2. Spring identifies every registered listener whose parameter type matches that event
3. Each matching listener method is invoked in turn to handle the event
4. The publisher continues once every synchronous listener has finished running

![A component publishing an event that Spring dispatches to every matching listener before the publisher continues](../images/spring-boot-microservices-a-to-z-application-events-m39/1788507885891-155208162.png)

---

## 6. Architecture & Components

Events can be handled synchronously asynchronously or scoped to a transaction outcome.

- A plain POJO event class with no required base class in modern Spring versions
- Built in framework events such as ApplicationReadyEvent published automatically at key lifecycle points
- Async listener execution running on a separate thread instead of blocking the publisher
- TransactionalEventListener firing only after the surrounding transaction commits successfully

| Listener Style | Timing |
|---|---|
| Default synchronous listener | Runs immediately blocking the publisher |
| @Async listener | Runs on a separate thread without blocking |
| @TransactionalEventListener | Runs only after the transaction commits |
| Built in framework event | Fires automatically at a specific lifecycle point |

---

## 7. Setup & Configuration

A custom event needs nothing more than a plain class carrying the relevant data.

**java**

```java
public class OrderPlacedEvent {

    private final String orderId;

    public OrderPlacedEvent(String orderId) {
        this.orderId = orderId;
    }

    public String getOrderId() {
        return orderId;
    }
}
```

No base class or special registration is required for this event to work with Spring's event support.

---

## 8. Basic Implementation

A publisher raises the event and an independent listener reacts to it without either knowing about the other's code.

**java**

```java
@Service
public class OrderService {

    private final ApplicationEventPublisher publisher;

    public OrderService(ApplicationEventPublisher publisher) {
        this.publisher = publisher;
    }

    public void placeOrder(String orderId) {
        publisher.publishEvent(new OrderPlacedEvent(orderId));
    }
}

@Component
public class EmailNotificationListener {

    @EventListener
    public void onOrderPlaced(OrderPlacedEvent event) {
        System.out.println("Sending confirmation for " + event.getOrderId());
    }
}
```

placeOrder never calls the email listener directly yet onOrderPlaced still runs automatically when the event fires.

---

## 9. Advanced Concepts

Listener timing can be tuned to fit how urgent or transaction dependent a reaction needs to be.

### 9.1 Async Listeners

Marking a listener Async runs it on a separate thread so a slow reaction never blocks the publisher's own request.

### 9.2 Transactional Event Listeners

TransactionalEventListener defers a listener until the surrounding transaction commits avoiding a reaction to data that later gets rolled back.

![An event handled by a default synchronous listener an async listener and a transactional listener that only runs after commit](../images/spring-boot-microservices-a-to-z-application-events-m39/1788507886665-694762324.png)

---

## 10. Practical / Real-World Usage

Application Events fit any workflow with several independent reactions to one business event.

- An order placed event triggering an email listener an inventory listener and an analytics listener
- A user registered event triggering a welcome email separately from an audit log entry
- A password changed event triggering a security notification independent of the update logic itself
- A payment failed event triggering both a retry mechanism and an alerting listener

![An order placed event triggering independent email inventory and analytics listeners](../images/spring-boot-microservices-a-to-z-application-events-m39/1788507887446-819746766.png)

---

## 11. Error Handling & Troubleshooting

Most Application Event bugs come from listener timing or an exception disrupting the whole chain.

| Problem | Likely Cause | Fix |
|---|---|---|
| One listener's failure blocks other listeners | A synchronous listener threw an exception interrupting the dispatch chain | Wrap risky listener logic in its own error handling or make it async |
| A listener reacts to data that later gets rolled back | A plain EventListener ran before the surrounding transaction committed | Switch to TransactionalEventListener so it only runs after commit |
| An event seems to publish but nothing happens | No listener method's parameter type matched the event class | Confirm the listener parameter type exactly matches the published event |
| Async listener changes seem to disappear | The async listener ran on a different thread without its own transaction | Give the async listener its own transactional boundary if it writes data |

> **Note**
> 
> Default synchronous listeners all run on the same thread as the publisher. A slow or failing listener directly affects the publisher's own request unless it is explicitly marked async or given its own error handling.

---

## 12. Testing Performance & Security

### Testing

Test that publishing an event triggers every expected listener and that a transactional listener only fires after a commit.

### Performance

Synchronous listeners add their own execution time directly to the publisher's request so heavy work belongs on an async listener.

### Security

Avoid putting sensitive raw data into an event payload that every listener across the application can freely access.

---

## 13. Best Practices

- Keep event classes focused on the data listeners need rather than a whole entity
- Use async listeners for any reaction that should not block the original request
- Use TransactionalEventListener whenever a listener depends on committed data
- Avoid throwing from a synchronous listener since it can disrupt the whole dispatch chain
- Document which listeners react to which events since the coupling is implicit by design

### Key Takeaway

1. Application Events implement the observer pattern directly inside a Spring application
2. ApplicationEventPublisher and EventListener keep publishers and listeners fully decoupled
3. Async and transactional listener variants control exactly when a reaction runs
4. Events fit any scenario with multiple independent reactions to one business happening

