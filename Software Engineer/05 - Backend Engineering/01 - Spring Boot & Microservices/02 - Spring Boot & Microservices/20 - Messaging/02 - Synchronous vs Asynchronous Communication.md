# Synchronous vs Asynchronous Communication

*Spring Boot & Microservices › Messaging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-20-messaging/spring-boot-microservices-a-to-z-synchronous-vs-asynchronous-communication

*Choosing between synchronous and asynchronous communication between services shapes coupling availability and resilience in ways worth understanding before picking either one.*

![Two services needing to communicate choosing synchronous or asynchronous communication style with different coupling and availability trade offs](../images/spring-boot-microservices-a-to-z-synchronous-vs-asynchronous-communication/1788112115653-236607858.png)

---

## 1. What is Synchronous vs Asynchronous Communication?

Synchronous communication between services means a caller sends a request such as a REST call and blocks waiting for an immediate response.

Asynchronous communication is exactly the messaging where a sender publishes a message to a broker and moves on without waiting.

This distinction is specifically about how services talk to each other over the network rather than the thread level synchronous versus asynchronous execution in the asynchronous processing module earlier in this course.

Choosing the right style for a given interaction directly affects how tightly two services end up coupled.

> 💡 **Definition**
> 
> Synchronous communication blocks the caller for an immediate response while asynchronous communication as messaging lets the sender move on without waiting.

---

## 2. Why This Choice Matters

A synchronous call requires the callee to be available right now or the call simply fails.

An asynchronous message can sit safely in the broker until the receiving service becomes available again.

### What Understanding This Choice Provides

- Clarity on when a caller needs an immediate response
- Awareness of the availability coupling a synchronous call introduces
- Confidence in reaching for messaging when time decoupling helps
- A foundation for designing resilient communication between services

---

## 3. Analogy: A Phone Call Versus A Letter

Think of synchronous communication like a phone call where both people must be present at the same moment while asynchronous communication is like a letter where the sender does not wait for the recipient to open it right away.

> 💡 **Analogy**
> 
> A phone call requires both people to be reachable at the exact same time or the call simply fails to connect. A letter lets the sender move on immediately trusting the postal service to deliver it whenever the recipient is ready. Synchronous and asynchronous service communication play those exact same two roles.

![Two people communicating either through a phone call requiring both present at once or a letter where the sender does not wait](../images/spring-boot-microservices-a-to-z-synchronous-vs-asynchronous-communication/1788112116207-215239493.png)

---

## 4. Core Concepts

A few core ideas define exactly how these two communication styles differ.

### 4.1 Synchronous Blocks And Couples Availability

A synchronous call blocks the caller and requires both services to be available at the exact same moment.

### 4.2 Asynchronous Is The Messaging

Asynchronous communication is exactly the messaging concept routed through a broker.

### 4.3 The Right Choice Depends On The Use Case

Neither style is universally better since the right choice depends entirely on whether the caller needs an immediate result.

![Core communication style ideas including synchronous blocks and couples availability asynchronous is the messaging and the choice depends on the use case](../images/spring-boot-microservices-a-to-z-synchronous-vs-asynchronous-communication/1788112116770-244420672.png)

---

## 5. How It Works

The calling service decides upfront which communication style fits its actual need.

1. A calling service needs something from another service
2. A synchronous REST call is chosen when an immediate answer is required
3. The caller blocks until a response arrives back
4. Asynchronous messaging is chosen instead when an immediate answer is not required

![A calling service needing something with a synchronous call chosen for an immediate answer blocking the caller or asynchronous messaging chosen instead](../images/spring-boot-microservices-a-to-z-synchronous-vs-asynchronous-communication/1788112117352-686755615.png)

---

## 6. Architecture & Components

Both communication styles reappear throughout the remainder of this module and course.

- REST earlier in this course as the common synchronous mechanism
- The broker as the intermediary behind asynchronous messaging
- Message producer and consumer covered next as the concrete asynchronous building blocks
- Resilience patterns elsewhere in this course that lean heavily on asynchronous decoupling

| Style | Availability Requirement |
|---|---|
| Synchronous | Both services must be up at the same moment |
| Asynchronous | Sender and receiver decoupled in time |

---

## 7. Setup & Configuration

A synchronous call uses a standard REST client earlier in this course.

**java**

```java
PriceResponse response = restTemplate.getForObject("/pricing/" + productId, PriceResponse.class);
```

This call blocks the caller until the pricing service responds requiring that service to be available right now.

---

## 8. Basic Implementation

An asynchronous equivalent publishes a message rather than waiting for a direct response.

**java**

```java
messagePublisher.publish(new OrderConfirmationRequested(orderId));
```

This call returns immediately without waiting for the confirmation service to process the request letting that service pick it up whenever it becomes available.

---

## 9. Advanced Concepts

Synchronous communication introduces a real cascading failure risk that asynchronous messaging avoids.

### 9.1 The Cascading Failure Risk

Synchronous communication requiring both services up at once means a downstream outage can directly cascade into a failure for the calling service too.

### 9.2 Asynchronous Absorbs Temporary Outages

Asynchronous messaging decouples availability entirely letting the broker absorb a temporary outage without the sender ever noticing.

![Synchronous communication requiring both services up at once risking cascading failure compared to asynchronous messaging decoupling availability with the broker absorbing outages](../images/spring-boot-microservices-a-to-z-synchronous-vs-asynchronous-communication/1788112117935-978424599.png)

---

## 10. Practical / Real-World Usage

A checkout flow shows both communication styles used deliberately for their own genuine strengths.

- A checkout flow needs two different kinds of interactions
- A price check uses a synchronous call since the customer needs an immediate answer
- A confirmation email uses asynchronous messaging since no immediate response is needed
- Each interaction uses whichever style fits its own actual requirement

![A checkout flow using a synchronous price check for an immediate answer and asynchronous messaging for the confirmation email](../images/spring-boot-microservices-a-to-z-synchronous-vs-asynchronous-communication/1788112118502-292009368.png)

---

## 11. Error Handling & Troubleshooting

Most problems around this choice come from defaulting to one style everywhere without weighing the actual trade offs.

| Problem | Likely Cause | Fix |
|---|---|---|
| A downstream outage cascades into failures elsewhere | Synchronous calls were used where messaging would decouple availability | Consider asynchronous messaging for interactions that do not need an immediate response |
| A customer never sees an immediate price or availability answer | Asynchronous messaging was used where the caller needs a result now | Use a synchronous call for anything requiring an immediate response |
| A team defaults to synchronous calls everywhere out of habit | The availability coupling risk was never deliberately considered | Evaluate each interaction against the trade offs covered in this topic |
| Messaging is used for something needing an instant answer | Asynchronous communication was applied to a synchronous need | Switch that specific interaction back to a synchronous call |

> **Note**
> 
> Neither communication style is universally correct. Choose synchronous when an immediate answer is required and asynchronous messaging when it is not.

---

## 12. Testing Performance & Security

### Testing

Test synchronous interactions for behavior when the callee is temporarily unavailable and asynchronous interactions for correct eventual delivery.

### Performance

A synchronous call adds the callee's full latency directly to the caller while an asynchronous message returns almost immediately regardless of downstream processing time.

### Security

Both styles need their own access control considerations though a synchronous call typically carries the caller's identity more directly than an asynchronous message.

---

## 13. Best Practices

- Use synchronous communication only when an immediate response is required
- Default to asynchronous messaging when time decoupling benefits the interaction
- Evaluate cascading failure risk before relying heavily on synchronous calls
- Mix both styles deliberately within one system based on each interaction's actual need
- Document why a specific interaction uses one style over the other

### Key Takeaway

1. Synchronous communication blocks the caller and couples availability between services
2. Asynchronous communication is exactly the messaging
3. Synchronous calls risk cascading failure while asynchronous messaging absorbs outages
4. The right choice depends entirely on whether the caller needs an immediate result

