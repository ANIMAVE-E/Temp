# Eventual Consistency

*Spring Boot & Microservices › Transactions in Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-33-transactions-in-microservices/spring-boot-microservices-a-to-z-eventual-consistency-m33

*Eventual consistency is the model microservices rely on most often since copies of data across services converge after a short predictable delay.*

![Data consistency covered the spectrum from strong to eventual while eventual consistency is the model microservices rely on most often since copies of data across services converge after a short predictable delay](../images/spring-boot-microservices-a-to-z-eventual-consistency-m33/1788416924003-992730699.png)

---

## 1. What is Eventual Consistency?

A write commits locally first before any other service learns about it.

An event carries that change to other services on their own schedule.

During the propagation window different services may temporarily disagree.

> 💡 **Definition**
> 
> Eventual consistency is a model where a write commits locally first before any other service learns about it an event carries that change to other services on their own schedule and during the propagation window different services may temporarily disagree.

---

## 2. Why Eventual Consistency Matters

Designing user facing screens that assume instant cross service agreement confuses users when two screens briefly show different values for the same thing.

Designing screens that account for a short convergence window instead sets correct user expectations about when data will fully settle.

### What Designing For Convergence Provides

- User interfaces that set correct expectations instead of confusing users
- Services that stay fast since writes never wait on remote confirmation
- A realistic model matching how the underlying system works
- Fewer support tickets caused by brief unexplained mismatches

---

## 3. Analogy: News Spreading By Word Of Mouth

Picture news spreading through a town by word of mouth rather than a broadcast where not everyone hears the news at the exact same moment and given enough time everyone in town ends up knowing the same story.

> 💡 **Analogy**
> 
> News spreading through a town by word of mouth rather than a broadcast has not everyone hear the news at the exact same moment. Given enough time everyone in town ends up knowing the same story regardless of when they first heard it. Eventual consistency lets data spread across services that same way.

![News spreading through a town by word of mouth rather than a broadcast where not everyone hears the news at the exact same moment and given enough time everyone in town ends up knowing the same story](../images/spring-boot-microservices-a-to-z-eventual-consistency-m33/1788416924609-40079201.png)

---

## 4. Core Concepts

A few core ideas define exactly how eventual consistency behaves.

### 4.1 Local Commit First

A write commits locally first before any other service learns about it.

### 4.2 Asynchronous Propagation

An event carries that change to other services on their own schedule.

### 4.3 A Temporary Disagreement Window

During the propagation window different services may temporarily disagree.

![Core eventual consistency ideas including a write commits locally first before any other service learns about it an event carries that change to other services on their own schedule and during the propagation window different services may temporarily disagree](../images/spring-boot-microservices-a-to-z-eventual-consistency-m33/1788416925197-529270226.png)

---

## 5. How It Works

A local commit returns success immediately while an event handles spreading the change to every other interested service.

1. A service commits a local change and immediately returns success
2. An event describing that change is published to an event stream
3. Interested services consume the event at their own pace over time
4. Each consumer applies the change until every copy reflects the same state

![Service committing a local change and immediately returning success an event describing that change being published to an event stream interested services consuming the event at their own pace over time and each consumer applying the change until every copy reflects the same state](../images/spring-boot-microservices-a-to-z-eventual-consistency-m33/1788416925795-621382364.png)

---

## 6. Architecture & Components

Eventual consistency needs a reliable event stream and consumers that eventually catch up to the latest state.

- An event stream carrying changes published by each service
- Consumers that process events and update their own local copies
- Retry and dead letter handling for events that fail to apply
- Dashboards showing how far behind each consumer currently sits

| User Interface Design Choice | Tradeoff |
|---|---|
| Designing user facing screens that assume instant cross service agreement | Confuses users when two screens briefly show different values for the same thing |
| Designing screens that account for a short convergence window instead | Sets correct user expectations about when data will fully settle |

---

## 7. Setup & Configuration

Publishing a change event alongside a local commit needs only the event publisher wired into the existing service method.

**java**

```java
@Transactional
public void updateProfilePhoto(String userId, String photoUrl) {
    accountRepository.updatePhoto(userId, photoUrl);
    eventPublisher.publish(new ProfilePhotoChangedEvent(userId, photoUrl));
}
```

This exact method commits the local change first and then publishes an event that other services will eventually consume.

---

## 8. Basic Implementation

Consuming that event and applying it locally is what turns the published change into eventual agreement across services.

**java**

```java
@KafkaListener(topics = "profile-events")
public void onPhotoChanged(ProfilePhotoChangedEvent event) {
    chatRepository.updatePhoto(event.userId(), event.photoUrl());
}
```

This exact listener updates the chat services own copy of the photo shortly after the account service commits its own change.

---

## 9. Advanced Concepts

Choosing screens built around instant agreement versus screens built around a convergence window changes how users perceive brief mismatches.

### 9.1 Assuming Instant Agreement

Designing user facing screens that assume instant cross service agreement confuses users when two screens briefly show different values for the same thing.

### 9.2 Designing For The Convergence Window

Designing screens that account for a short convergence window instead sets correct user expectations about when data will fully settle.

![Designing user facing screens that assume instant cross service agreement confusing users when two screens briefly show different values for the same thing compared to designing screens that account for a short convergence window instead which sets correct user expectations about when data will fully settle](../images/spring-boot-microservices-a-to-z-eventual-consistency-m33/1788416926469-343425788.png)

---

## 10. Practical / Real-World Usage

Updating a profile photo shows exactly how a brief convergence window plays out visibly across two services.

- A user updates their profile photo in the account service
- The chat service still shows the old photo for a few seconds afterward
- The chat service updates once it consumes the profile changed event
- Both services show the same photo within a short predictable window

![User updating their profile photo in the account service the chat service still showing the old photo for a few seconds afterward and the chat service updating once it consumes the profile changed event](../images/spring-boot-microservices-a-to-z-eventual-consistency-m33/1788416927026-328198029.png)

---

## 11. Error Handling & Troubleshooting

Most eventual consistency issues trace back to slow consumers a lost event or a convergence window longer than users expect.

| Problem | Likely Cause | Fix |
|---|---|---|
| A service shows stale data for an unusually long time | The consumer for that service has fallen far behind on the event stream | Scale the consumer or investigate the source of the backlog |
| Two services never converge on the same value | An event was lost before the consumer could process it | Add retries and dead letter handling for failed event consumption |
| Users report confusing mismatches between screens | The interface does not account for the expected convergence window | Design the interface to reflect pending state during convergence |
| Convergence appears to work then silently regresses | A later event overwrote a more recent local change incorrectly | Order event application using a reliable sequence or timestamp |

> **Note**
> 
> Eventual consistency only feels acceptable to users when the convergence window stays short and predictable.

---

## 12. Testing Performance & Security

### Testing

Verify a local change propagates to every dependent service within an acceptable time window.

### Performance

Eventual consistency keeps writes fast since a service never blocks waiting for remote services to confirm a change.

### Security

Protect the event stream from tampering since a forged event could push incorrect state into every consuming service.

---

## 13. Best Practices

- Design interfaces that account for a short expected convergence window
- Monitor consumer lag to catch slow propagation early
- Order event application reliably to avoid stale overwrites
- Add retries and dead letter handling for failed event consumption
- Set clear expectations with users about when data fully settles

### Key Takeaway

1. Eventual consistency lets services stay fast and independent
2. Changes propagate through events rather than synchronous coordination
3. A short predictable convergence window keeps the experience acceptable
4. The next topic covers the saga pattern for coordinating multi step flows

