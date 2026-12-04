# What is Messaging

*Spring Boot & Microservices › Messaging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-20-messaging/spring-boot-microservices-a-to-z-what-is-messaging

*Messaging is genuine inter process communication between separate services routed through a dedicated broker rather than the in process events.*

![In process events staying within one service with messaging crossing service boundaries instead through a broker as the intermediary](../images/spring-boot-microservices-a-to-z-what-is-messaging/1788112031584-301129181.png)

---

## 1. What is Messaging?

Messaging is communication between separate services or processes routed through a dedicated intermediary called a broker.

This is exactly the distributed half of event driven architecture explicitly flagged at the very end of the previous module on in process application events.

Unlike a direct network call between two services messaging never requires the sender and receiver to be available at the exact same moment.

This module builds up the core building blocks of messaging piece by piece starting with the message itself and the broker that carries it.

> 💡 **Definition**
> 
> Messaging is inter process communication between separate services routed through a dedicated broker rather than a direct network call or the in process events.

---

## 2. Why Messaging Matters

A microservices system needs a way for separate services to communicate without each one depending on the other being available right now.

Messaging solves that by introducing a broker that holds a message until an interested service is ready to receive it.

### What Messaging Provides

- Communication between separate services rather than within one process
- Decoupling in time so sender and receiver never need to be available simultaneously
- A foundation the remaining topics in this module build piece by piece
- A clean distinction from the in process events

---

## 3. Analogy: A Postal Service Between Separate Buildings

Continuing the building analogy at the end of the previous module think of messaging like a postal service connecting completely separate buildings across a city where mail always goes through a dedicated post office rather than someone literally walking a letter directly between the two.

> 💡 **Analogy**
> 
> The internal PA system works only within one building's walls. Reaching a separate building across the city needs a postal service with a dedicated post office acting as the intermediary. Messaging plays that exact same role connecting entirely separate services.

![Separate buildings across a city connected by a post office acting as the intermediary rather than someone walking a letter directly between them](../images/spring-boot-microservices-a-to-z-what-is-messaging/1788112032152-717025549.png)

---

## 4. Core Concepts

A few core ideas set the foundation for everything covered later in this module.

### 4.1 Inter Process Not In Process

Messaging always crosses a genuine process boundary unlike the in process events.

### 4.2 A Dedicated Broker Intermediary

A broker sits between the sender and receiver rather than either service calling the other directly.

### 4.3 Building Blocks Ahead In This Module

Message producer consumer and queue are covered as dedicated concrete topics right after this one building this concept up piece by piece.

![Core messaging ideas including inter process not in process a dedicated broker intermediary and building blocks covered ahead in this module](../images/spring-boot-microservices-a-to-z-what-is-messaging/1788112032719-906193866.png)

---

## 5. How It Works

A typical messaging flow routes everything through the broker rather than a direct connection.

1. One service has something worth sharing with another
2. A message is sent to the broker rather than directly to the other service
3. The broker holds that message until an interested consumer is ready
4. The interested service receives it independently on its own schedule

![One service having something to share with a message sent to the broker holding it until an interested service receives it independently](../images/spring-boot-microservices-a-to-z-what-is-messaging/1788112033303-570266099.png)

---

## 6. Architecture & Components

Messaging is built from a small set of pieces this module explores one at a time.

- The message itself covered in the next topic as the unit of communication
- Producer and consumer covered next as the two ends of a messaging exchange
- Queue and topic covered later as the two common ways a broker organizes messages
- Broker covered later as the dedicated intermediary this entire topic already introduced

| Communication Style | Coupling In Time |
|---|---|
| Direct network call | Both services must be available simultaneously |
| Messaging through a broker | Sender and receiver decoupled even in time |

---

## 7. Setup & Configuration

This conceptual topic introduces no configuration itself since the concrete broker specific setup is covered in dedicated later topics of this module.

**java**

```java
// A service sends a message to a broker rather than calling another service directly
// concrete producer and consumer mechanics are covered in the topics right after this one
```

This sketch captures the overall shape of messaging which the following topics turn into fully working code against a real broker.

---

## 8. Basic Implementation

A conceptual comparison shows exactly how a direct call and a message exchange differ in shape.

**java**

```java
// Direct call: inventoryService.checkStock(orderId);
// Messaging: send a StockCheckRequested message to the broker instead
```

The direct call requires the inventory service to be reachable right now while the message can sit safely in the broker until that service is ready.

---

## 9. Advanced Concepts

The real value of messaging becomes clear when comparing it directly against a plain network call between services.

### 9.1 The Direct Call Coupling Problem

A direct network call between two services requires both to be available at the exact same moment for the call to succeed.

### 9.2 Messaging Decouples In Time

Routing through a broker decouples sender and receiver in time letting either one be temporarily unavailable without losing the communication.

![A direct network call requiring both services up simultaneously compared to messaging through a broker decoupling sender and receiver even in time](../images/spring-boot-microservices-a-to-z-what-is-messaging/1788112033885-42362748.png)

---

## 10. Practical / Real-World Usage

An order service and an inventory service in separate deployments show exactly why messaging fits a microservices system.

- The order service and the inventory service run as separate deployments
- The order service publishes a message to the broker
- The inventory service consumes that message independently whenever it is ready
- Neither service needs the other to be available at the exact same instant

![An order service and inventory service in separate deployments with the order service publishing to the broker and the inventory service consuming independently](../images/spring-boot-microservices-a-to-z-what-is-messaging/1788112034451-514959585.png)

---

## 11. Error Handling & Troubleshooting

Most problems at this conceptual level come from confusing messaging with either a direct call or the in process events.

| Problem | Likely Cause | Fix |
|---|---|---|
| A service call fails whenever the other service is briefly down | A direct network call was used where messaging would fit better | Consider routing through a broker as covered in this topic |
| An event never reaches a separate service | In process events were used across a service boundary | Use messaging through a broker for genuine cross service communication |
| Confusion arises about which mechanism to use for a given case | The distinction between in process events and messaging was not clearly understood | Remember in process events stay within one service while messaging crosses boundaries |
| A team defaults to direct calls everywhere without considering messaging | The decoupling benefit was not weighed deliberately | Evaluate whether time decoupling benefits the specific use case |

> **Note**
> 
> Messaging and the in process events solve different problems. Messaging crosses a real service boundary while events stay within one process.

---

## 12. Testing Performance & Security

### Testing

Verify that a message sent to a broker is received by an independent consumer without requiring both services to be simultaneously available.

### Performance

Messaging trades a small amount of latency for the broker's involvement in exchange for the resilience of not requiring both services online at once.

### Security

A broker sitting between services introduces its own access control considerations covered fully as this module progresses into concrete broker topics.

---

## 13. Best Practices

- Use messaging for genuine cross service communication rather than in process events
- Reserve messaging for cases benefiting from time decoupling
- Understand the broker's role as the intermediary before diving into concrete implementations
- Keep the distinction between messaging and a direct network call clear across a team
- Build up the concrete mechanics gradually through the topics covered next in this module

### Key Takeaway

1. Messaging is inter process communication routed through a dedicated broker
2. It is the distributed counterpart to the in process events
3. A broker decouples sender and receiver even in time unlike a direct network call
4. This module builds up message producer consumer queue and broker as dedicated topics ahead

