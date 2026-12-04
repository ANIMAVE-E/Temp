# Data Consistency

*Spring Boot & Microservices › Microservices Architecture*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-23-microservices-architecture/spring-boot-microservices-a-to-z-data-consistency

*Data consistency is the broader goal the multi step workflows distributed transactions coordinated serve since different consistency levels fit different business needs.*

![Distributed transactions coordinated multi step workflows with data consistency as the broader goal those workflows serve since different consistency levels fit different business needs](../images/spring-boot-microservices-a-to-z-data-consistency/1788164179127-998207685.png)

---

## 1. What is Data Consistency?

Strong consistency means every reader sees the latest write instantly.

Eventual consistency allows a brief window of staleness.

The choice depends on how critical immediate accuracy is for a given piece of data.

> 💡 **Definition**
> 
> Data consistency in a distributed system describes how quickly a write becomes visible to other readers ranging from strong consistency's instant visibility to eventual consistency's tolerated staleness.

---

## 2. Why Data Consistency Matters

Different pieces of data carry different stakes an account balance demands far stricter accuracy than a product description.

Choosing the right consistency level per data type balances correctness against availability and scale.

### What Understanding Data Consistency Provides

- A framework for matching consistency level to actual business need
- Clarity on when strong consistency is required
- Permission to relax consistency where staleness is acceptable
- A foundation the eventual consistency topic builds on next

---

## 3. Analogy: A Team Of Editors On One Book

Picture a team of editors working on different chapters of one book where each chapter is accurate on its own moment to moment and the full book only reads perfectly consistent once published.

> 💡 **Analogy**
> 
> A team of editors working on different chapters of one book has each chapter accurate on its own moment to moment. The full book only reads perfectly consistent once published as one finished whole. Data consistency across services works that exact same gradual way.

![A team of editors working on different chapters of one book with each chapter accurate on its own moment to moment and the full book only reading perfectly consistent once published](../images/spring-boot-microservices-a-to-z-data-consistency/1788164180168-772248553.png)

---

## 4. Core Concepts

A few core ideas define exactly how data consistency choices are made.

### 4.1 Strong Consistency

Strong consistency means every reader sees the latest write instantly.

### 4.2 Eventual Consistency

Eventual consistency allows a brief window of staleness.

### 4.3 Choice Depends On Criticality

The choice depends on how critical immediate accuracy is.

![Core data consistency ideas including strong consistency means every reader sees the latest write instantly eventual consistency allows a brief window of staleness and choice depends on how critical immediate accuracy is](../images/spring-boot-microservices-a-to-z-data-consistency/1788164181028-234865907.png)

---

## 5. How It Works

A team decides how quickly other services must see a change before choosing between synchronous and asynchronous propagation.

1. A write happens inside one service's own database
2. A team decides how quickly other services must see that change
3. Strong consistency needs use a synchronous call immediately
4. Relaxed consistency needs use an asynchronous event instead

![Write happening inside one services own database with team deciding how quickly other services must see that change strong consistency needs using a synchronous call immediately and relaxed consistency needs using an asynchronous event instead](../images/spring-boot-microservices-a-to-z-data-consistency/1788164181687-896513356.png)

---

## 6. Architecture & Components

Data consistency choices are expressed through the communication style chosen for a given write's propagation.

- Synchronous REST calls as the strong consistency mechanism
- Asynchronous messaging as the eventual consistency mechanism
- Read models kept in sync through consumed events
- Data type classification guiding which consistency level applies

| Consistency Model | Tradeoff |
|---|---|
| Strong consistency | Requires synchronous coordination every time being simpler to reason about but hurting availability and scale |
| Eventual consistency instead | Scales better but requires designing for stale reads |

---

## 7. Setup & Configuration

A read model is kept eventually consistent by consuming events from the owning service.

**yaml**

```yaml
spring: application: name: order-service kafka: bootstrap-servers: kafka-broker:9092
```

This exact configuration lets order-service consume inventory events to build its own eventually consistent read model.

---

## 8. Basic Implementation

A synchronous call is used deliberately for a strong consistency need.

**java**

```java
public boolean checkStock(String productId) { return inventoryClient.get().uri("/inventory/{id}", productId).retrieve().body(InventoryResponse.class).isAvailable();
}
```

This exact call guarantees the caller sees the exact current stock state rather than a potentially stale cached value.

---

## 9. Advanced Concepts

Choosing strong consistency versus eventual consistency shapes exactly how a system's availability and scale are affected.

### 9.1 Strong Consistency

Strong consistency requires synchronous coordination every time being simpler to reason about but hurting availability and scale.

### 9.2 Eventual Consistency

Eventual consistency instead scales better but requires designing for stale reads.

![Strong consistency requiring synchronous coordination every time being simpler to reason about but hurting availability and scale compared to eventual consistency instead scaling better but requiring designing for stale reads](../images/spring-boot-microservices-a-to-z-data-consistency/1788164182287-441408355.png)

---

## 10. Practical / Real-World Usage

Account balance needing strong consistency versus product description cache tolerating brief staleness shows exactly how this classification plays out.

- Account balance needs strong consistency
- Product description cache instead tolerates brief staleness
- Each data type gets exactly the consistency level it needs
- No single consistency policy is applied blindly across the whole system

![Account balance needing strong consistency with product description cache instead tolerating brief staleness so each data type gets exactly the consistency level it needs](../images/spring-boot-microservices-a-to-z-data-consistency/1788164182854-360193346.png)

---

## 11. Error Handling & Troubleshooting

Most data consistency related issues trace back to a mismatched consistency level chosen for a given data type.

| Problem | Likely Cause | Fix |
|---|---|---|
| Stale data causes an incorrect business decision | Eventual consistency was used where strong consistency was required | Switch that specific interaction to synchronous strong consistency |
| A system feels unnecessarily slow and tightly coupled | Strong consistency was applied everywhere even where staleness would be fine | Relax appropriate interactions to eventual consistency |
| Read models drift out of sync with the source of truth | Event consumption failures were never detected | Monitor consumer lag and add reconciliation checks |
| Team disagreement about which consistency level a feature needs | No documented classification exists for data types | Document consistency requirements explicitly per data type |

> **Note**
> 
> Neither strong nor eventual consistency is universally correct the right choice always depends on each data type's actual criticality.

---

## 12. Testing Performance & Security

### Testing

Verify a strong consistency interaction reflects the exact latest state under concurrent writes.

### Performance

Eventual consistency generally scales better than strong consistency under high load by avoiding synchronous coordination.

### Security

Consistency level choices themselves introduce no new security surface beyond the standard communication mechanics from earlier topics.

---

## 13. Best Practices

- Classify every data type by its actual consistency need
- Reserve strong consistency for critical data
- Design consumers explicitly to tolerate eventual consistency where used
- Document consistency requirements explicitly for every data type
- Monitor for drift between eventually consistent read models and their source of truth

### Key Takeaway

1. Data consistency describes how quickly a write becomes visible to readers
2. Strong consistency gives instant visibility while eventual consistency allows brief staleness
3. The right choice depends on each data type's actual criticality
4. Different data types within one system can need different consistency levels

