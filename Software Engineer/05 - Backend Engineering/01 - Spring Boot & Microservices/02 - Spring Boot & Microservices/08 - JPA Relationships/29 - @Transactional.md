# @Transactional

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-transactional

*@Transactional declares a transaction boundary on a method letting Spring manage the actual begin commit and rollback automatically.*

![Transactional annotation declares a transaction boundary spring manages it automatically](../images/spring-boot-microservices-a-to-z-transactional/1787581251002-56234485.png)

---

## 1. What is @Transactional?

@Transactional is placed on a method or class to declare that method as a transactional unit of work.

Spring wraps that method in a proxy that handles starting the transaction and either committing or rolling it back.

This is the standard way transactions get declared in Spring applications rather than managing them manually.

> 💡 **Definition**
> 
> @Transactional declares a method as a transactional unit of work managed automatically by a Spring generated proxy.

---

## 2. Why @Transactional Matters

Manually starting and committing transactions by hand in every method would be repetitive and error prone.

### What @Transactional gives you

- Automatic transaction management with a single annotation
- Configurable propagation and isolation through simple attributes
- Automatic rollback triggered by unchecked exceptions
- Consistent transactional behavior across an entire codebase
- Far less boilerplate compared to manual transaction handling

---

## 3. Analogy: Wrapping Paper Around A Gift Set

Think of @Transactional like wrapping paper around a gift set. Everything inside gets handled as one unit with a single wrap applied.

> 💡 **Analogy**
> 
> The wrapping paper does not care what is inside. It just bundles everything together. Transactional works the exact same way around method logic.

![Wrapping paper around a gift set everything inside handled as one unit applied with a single annotation](../images/spring-boot-microservices-a-to-z-transactional/1787581251595-998951220.png)

---

## 4. Core Concepts

A handful of attributes cover what needs tuning on @Transactional.

- propagation controlling how nested transactional calls behave
- isolation controlling how visible concurrent changes are
- rollbackFor specifying which exception types trigger a rollback
- readOnly marking a transaction as purely read oriented

![Propagation attribute isolation attribute rollback for attribute](../images/spring-boot-microservices-a-to-z-transactional/1787581251783-542115626.png)

---

## 5. How It Works

A call to a transactional method goes through a Spring generated proxy wrapping the real method.

That proxy starts the transaction before the real method runs. It then commits or rolls back once the method exits based on the outcome.

![Method called through a proxy proxy starts the transaction commits or rolls back on exit](../images/spring-boot-microservices-a-to-z-transactional/1787581251871-19236856.png)

---

## 6. Architecture & Components

@Transactional depends entirely on Spring's proxy based AOP mechanism to take effect.

- The Transactional annotation on the target method or class
- The Spring generated proxy wrapping that method call
- The transaction manager coordinating the actual database transaction
- The commit or rollback decision made based on the method outcome

---

## 7. Setup & Configuration

No extra dependency is required beyond the standard Spring Data JPA starter.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A service method spanning two repository calls under one transaction.

**java**

```java
@Service
public class OrderService { @Transactional public void placeOrder(Order order) { orderRepository.save(order); inventoryRepository.reserveStock(order.getItems()); }
}
```

---

## 9. Advanced Concepts

Calling a transactional method from another method inside the very same class bypasses the proxy entirely.

That self invocation call never passes through Spring's proxy mechanism at all so the Transactional annotation on it has effectively no effect.

![Self invocation bypasses the proxy transactional has no effect on internal calls](../images/spring-boot-microservices-a-to-z-transactional/1787581252013-818281576.png)

---

## 10. Practical / Real-World Usage

Placing Transactional on a service method that wraps multiple repository calls together is the standard everyday usage pattern seen across nearly every Spring application.

![Transactional on a service method multiple repository calls wrapped together standard everyday usage pattern](../images/spring-boot-microservices-a-to-z-transactional/1787581252106-118714547.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Transaction seems to have no effect | Self invocation call bypassing the proxy entirely | Move the transactional call to a different bean instead |
| Changes not rolled back on failure | A checked exception thrown without rollbackFor configured | Add rollbackFor covering the specific checked exception type |
| Read only optimization not applying | readOnly attribute left unset for a purely read operation | Set readOnly to true for methods that only read data |
| Unexpected new transaction for a nested call | Propagation defaulting to REQUIRED unintentionally starting fresh | Set propagation explicitly to match the intended nested behavior |

> **Note**
> 
> Self invocation is one of the most common and confusing Transactional pitfalls. Always call through a separate bean instead.

---

## 12. Testing, Performance & Security

### Testing

Test that a failure inside a transactional method correctly triggers a rollback of every operation performed so far.

### Performance

Marking purely read operations with readOnly true can enable useful database and provider level optimizations.

### Security

Correct transaction boundaries help prevent sensitive multi step operations from ever landing in a partially completed state.

---

## 13. Best Practices

- Apply Transactional at the service layer rather than the repository layer
- Avoid self invocation calls that silently bypass the proxy
- Set readOnly true explicitly for purely read oriented methods
- Configure rollbackFor when checked exceptions must trigger rollback
- Keep transactional method bodies focused and reasonably short

### Key Takeaway

1. @Transactional declares a method as a managed transactional unit
2. It relies entirely on Spring's proxy based mechanism to function
3. Self invocation calls bypass that proxy and lose transactional behavior
4. Its attributes fine tune propagation isolation and rollback rules

