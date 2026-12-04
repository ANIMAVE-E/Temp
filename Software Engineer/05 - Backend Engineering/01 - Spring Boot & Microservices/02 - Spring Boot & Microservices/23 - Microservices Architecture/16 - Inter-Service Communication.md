# Inter-Service Communication

*Spring Boot & Microservices › Microservices Architecture*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-23-microservices-architecture/spring-boot-microservices-a-to-z-inter-service-communication

*Inter-service communication ties REST and messaging together as one decision since real systems usually mix both styles deliberately.*

![Rest and messaging explained separately with inter service communication tying them together as one decision since real systems usually mix both styles deliberately](../images/spring-boot-microservices-a-to-z-inter-service-communication/1788163356504-258355514.png)

---

## 1. What is Inter-Service Communication Decision Making?

The decision is made per interaction rather than once for the whole system.

An immediate need for an answer points toward REST.

Reacting to something that happened points toward messaging.

> 💡 **Definition**
> 
> Inter-service communication decision making is the practice of classifying each cross service interaction individually choosing REST for immediate need cases and messaging for eventual reaction cases.

---

## 2. Why This Decision Matters

Applying one communication style uniformly across an entire system ignores each interaction's actual timing needs.

A deliberate per interaction decision avoids both unnecessary tight coupling and unnecessary complexity.

### What This Decision Framework Provides

- A repeatable method for classifying each interaction
- Avoidance of forcing every interaction into one style
- A shared vocabulary for discussing tradeoffs across a team
- A foundation the remaining Module 23 topics build on directly

---

## 3. Analogy: A City With Roads And A Postal Network

Picture a city with both direct roads and a postal network where urgent trips use the road while routine mail uses the post and both systems coexist serving different everyday needs.

> 💡 **Analogy**
> 
> A city with both direct roads and a postal network has urgent trips use the road while routine mail uses the post. Both systems coexist serving different everyday needs without either replacing the other. Inter-service communication mixes REST and messaging the exact same deliberate way.

![A city with both direct roads and a postal network with urgent trips using the road while routine mail uses the post and both systems coexisting serving different everyday needs](../images/spring-boot-microservices-a-to-z-inter-service-communication/1788163357240-753121446.png)

---

## 4. Core Concepts

A few core ideas define exactly how this decision should be made.

### 4.1 Decision Per Interaction

The decision is made per interaction rather than once for the whole system.

### 4.2 Immediate Need Points To REST

An immediate need for an answer points toward REST.

### 4.3 Reacting To Events Points To Messaging

Reacting to something that happened points toward messaging.

![Core inter service communication ideas including decision made per interaction rather than once for the whole system immediate need for an answer points toward rest and reacting to something that happened points toward messaging](../images/spring-boot-microservices-a-to-z-inter-service-communication/1788163357879-228428092.png)

---

## 5. How It Works

A team maps out every actual interaction before choosing a communication style for each.

1. A team maps out every cross service interaction in a flow
2. Each interaction is classified by its actual timing need
3. REST is chosen for immediate need interactions
4. Messaging is chosen for eventual need interactions

![Team mapping out every cross service interaction in a flow with each interaction classified by its actual timing need rest chosen for immediate need interactions and messaging chosen for eventual need interactions](../images/spring-boot-microservices-a-to-z-inter-service-communication/1788163358590-553520854.png)

---

## 6. Architecture & Components

A real system typically employs both communication styles side by side.

- REST clients for immediate need interactions
- Message brokers for eventual need interactions
- A documented decision framework guiding the choice per interaction
- Service contracts spanning both communication styles

| System Design Style | Tradeoff |
|---|---|
| All REST architecture | Keeps things uniform and simple but risks tight coupling across every interaction in the system |
| Mixed REST and messaging instead | Matches each interaction to its genuine timing need |

---

## 7. Setup & Configuration

A service typically configures both a REST client and a message broker together.

**yaml**

```yaml
spring: application: name: order-service kafka: bootstrap-servers: kafka-broker:9092
services: inventory-service-url: http://inventory-service:8082
```

This exact configuration supports both REST calls and Kafka events within the exact same service.

---

## 8. Basic Implementation

A single business flow can combine both communication styles based on each step's actual need.

**java**

```java
public void placeOrder(CreateOrderRequest request) { boolean available = inventoryClient.checkStock(request.getProductId()); Order order = orderRepository.save(new Order(request)); kafkaTemplate.send("order.events", order.getId(), new OrderPlacedMessage(order));
}
```

This exact method uses a synchronous REST call for the immediate stock check and an asynchronous message for the order placed notification.

---

## 9. Advanced Concepts

Choosing a uniform all REST architecture versus a deliberately mixed approach shapes exactly how well a system scales.

### 9.1 All REST Architecture

An all REST architecture keeps things uniform and simple but risks tight coupling across every interaction in the system.

### 9.2 Mixed REST And Messaging

Mixed REST and messaging instead matches each interaction to its genuine timing need.

![All rest architecture keeping things uniform and simple but risking tight coupling across every interaction in the system compared to mixed rest and messaging instead matching each interaction to its genuine timing need](../images/spring-boot-microservices-a-to-z-inter-service-communication/1788163359359-480187750.png)

---

## 10. Practical / Real-World Usage

The order platform mapping out its full order flow shows exactly how this deliberate mixing plays out.

- The order platform maps out its full order flow
- A stock check is REST a payment confirmation email is messaging
- Every interaction uses exactly the style it needs
- No single style was forced onto every interaction

![Order platform mapping out its full order flow with stock check being rest payment confirmation email being messaging so every interaction uses exactly the style it needs](../images/spring-boot-microservices-a-to-z-inter-service-communication/1788163359993-393970797.png)

---

## 11. Error Handling & Troubleshooting

Most inter-service communication related issues trace back to a communication style mismatched to its actual need.

| Problem | Likely Cause | Fix |
|---|---|---|
| An interaction feels slow due to unnecessary synchronous chaining | REST was used where messaging would have fit better | Reclassify the interaction and switch to messaging if appropriate |
| A downstream reaction feels awkward through REST polling | Messaging would have been the more natural fit | Switch the interaction to an event driven messaging pattern |
| Team inconsistently applies different styles for similar interactions | No documented decision framework exists | Establish and document clear classification guidelines |
| A system's overall coupling feels too tight despite using microservices | Too many interactions defaulted to REST without genuine justification | Reassess interactions against the immediate versus eventual need framework |

> **Note**
> 
> Neither REST nor messaging should ever be the automatic default choice the right style depends entirely on each interaction's actual timing need.

---

## 12. Testing Performance & Security

### Testing

Verify a full business flow behaves correctly across its mix of REST and messaging interactions.

### Performance

A well classified mix of communication styles minimizes unnecessary blocking while preserving immediate answers where truly needed.

### Security

Both REST and messaging interactions need their own appropriate authentication covered next in this module.

---

## 13. Best Practices

- Map out every cross service interaction before choosing a communication style
- Classify each interaction by its actual timing need
- Avoid forcing every interaction into a single uniform style
- Document the decision framework clearly for the whole team
- Reassess classification as a system and its needs evolve

### Key Takeaway

1. Inter-service communication decisions should be made per interaction
2. Immediate need points toward REST eventual reaction points toward messaging
3. Real systems usually mix both styles deliberately
4. A documented decision framework keeps choices consistent across a team

