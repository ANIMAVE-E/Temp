# Declarative Transactions

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-declarative-transactions

*Declarative transactions let a single Transactional annotation manage an entire transaction boundary without any manual commit or rollback code.*

![A method call annotated Transactional running through a generated proxy that decides the outcome against the database](../images/spring-boot-microservices-a-to-z-declarative-transactions/1787980996727-402516663.png)

---

## 1. What is Declarative Transactions?

A declarative transaction is one configured entirely through the Transactional annotation rather than through explicit code.

Spring generates a proxy around the annotated method that handles beginning committing and rolling back automatically.

The developer only states the intent through the annotation's attributes.

It is the default and by far the most common way transactions get written across a typical Spring codebase.

> 💡 **Definition**
> 
> A declarative transaction is a transaction managed automatically by a Spring generated proxy based on the Transactional annotation rather than by explicit code.

---

## 2. Why Declarative Transactions Matter

Writing the same begin commit and rollback sequence by hand in every transactional method is repetitive and easy to get subtly wrong.

Declarative transactions remove that repetition entirely by generating the same reliable sequence automatically.

### What Declarative Transactions Provide

- Consistent transaction handling across an entire codebase with one convention
- No manual commit or rollback code cluttering business logic
- Configuration through simple annotation attributes rather than code
- A single well tested proxy mechanism applied uniformly everywhere

---

## 3. Analogy: A Posted House Rule Instead Of Repeating It To Every Visitor

Think of declarative transactions like a single posted house rule sign instead of explaining the same rule to every visitor individually.

> 💡 **Analogy**
> 
> A posted sign states the rule once and every visitor follows it automatically. Repeating the rule out loud to each visitor works but wastes effort and invites mistakes. Declarative transactions post that same rule once through an annotation.

![A posted house rule sign covering every visitor compared to repeating the same rule to each one individually](../images/spring-boot-microservices-a-to-z-declarative-transactions/1787980998003-733593291.png)

---

## 4. Core Concepts

Declarative transactions rest entirely on Spring's proxy based AOP mechanism for the Transactional annotation itself.

### 4.1 The Transactional Annotation

The Transactional annotation is the single entry point for declaring a method or class as transactional.

### 4.2 Proxy Generation

Spring generates a proxy at startup for every bean containing at least one Transactional method.

### 4.3 Attribute Driven Configuration

Propagation isolation readOnly and rollback rules are all configured through simple annotation attributes.

### 4.4 Declarative Versus Programmatic

Declarative transactions trade fine grained code level control for far less boilerplate across the common case.

| Style | Boilerplate | Control Granularity |
|---|---|---|
| Declarative | Minimal | Whole method boundary |
| Programmatic | More code required | Any specific block of code |

![Declarative transactions trading less code for less control compared to programmatic transactions trading more code for more control](../images/spring-boot-microservices-a-to-z-declarative-transactions/1787980998753-347469391.png)

---

## 5. How It Works

Spring scans every managed bean at startup looking for the Transactional annotation.

Any bean it finds gets wrapped in a proxy that intercepts calls to its annotated methods.

1. Spring scans components during startup for Transactional annotated methods
2. It generates a proxy wrapping each bean containing at least one such method
3. That proxy intercepts every external call to an annotated method
4. It manages beginning committing and rolling back the transaction around that call

![Component scanning finding transactional methods generating a proxy and that proxy managing commit and rollback](../images/spring-boot-microservices-a-to-z-declarative-transactions/1787980999586-841200018.png)

---

## 6. Architecture & Components

The exact same pieces for propagation isolation and rollback rules power declarative transactions end to end.

Nothing extra needs to be introduced beyond what those earlier topics already established.

- The Transactional annotation carrying every configuration attribute
- The Spring generated proxy intercepting annotated method calls
- The PlatformTransactionManager performing the actual commit or rollback
- The RuleBasedTransactionAttribute deciding rollback behavior per exception

---

## 7. Setup & Configuration

No extra dependency is required beyond the standard Spring Data JPA starter already used for transactions.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

Spring Boot enables declarative transaction management automatically once a transaction manager bean is present.

---

## 8. Basic Implementation

A service method declared transactional with no extra attributes needed for the common case.

**java**

```java
@Service
public class OrderService { @Transactional public void placeOrder(Order order) { orderRepository.save(order); inventoryRepository.reserveStock(order.getItems()); }
}
```

A class level default applied once and inherited by every public method on the class.

**java**

```java
@Service
@Transactional
public class OrderService { public void placeOrder(Order order) { orderRepository.save(order); } public void cancelOrder(Long orderId) { orderRepository.markCancelled(orderId); }
}
```

---

## 9. Advanced Concepts

Declarative transactions only work when the call passes through the generated proxy from outside the class.

A call made from one method to another on the exact same class bypasses that proxy entirely.

### 9.1 Self Invocation Limitation

Calling a Transactional method from another method in the same class never goes through the proxy and gets no transactional behavior at all.

![An external call reaching a proxy wrapped method with transactional behavior compared to a self invocation call skipping it](../images/spring-boot-microservices-a-to-z-declarative-transactions/1787981028327-866188497.png)

### 9.2 AspectJ Weaving As An Alternative

AspectJ compile time or load time weaving can apply transactional behavior even to self invocation calls at the cost of more complex build tooling.

---

## 10. Practical / Real-World Usage

Declarative transactions are the standard default across nearly every service method in a typical Spring application.

- Service layer methods wrapping one or more repository calls
- Class level defaults applied across an entire service with rare per method overrides
- Read only declarative transactions on query heavy service methods

![A checkout endpoint calling a service method whose declarative transaction saves an order and confirms it](../images/spring-boot-microservices-a-to-z-declarative-transactions/1787981000953-644240042.png)

---

## 11. Error Handling & Troubleshooting

Most declarative transaction problems trace directly back to the proxy mechanism not applying where a developer assumed it would.

| Problem | Likely Cause | Fix |
|---|---|---|
| Transactional annotation seems to have no effect | Self invocation call bypassed the proxy entirely | Move the call to a separate bean or method invoked externally |
| Private method marked Transactional never gets wrapped | Spring's default proxy mechanism cannot intercept private methods | Make the method public or use AspectJ weaving instead |
| Nested call unexpectedly runs in its own transaction | REQUIRES_NEW propagation was set where REQUIRED was intended | Review the propagation value against the intended behavior |
| Bean fails to start with a proxy related error | Final classes or methods cannot be proxied by the default mechanism | Remove the final modifier or switch to interface based proxies |

> **Note**
> 
> Declarative transactions depend entirely on an external call passing through the generated proxy. Self invocation is the single most common way that dependency silently breaks.

---

## 12. Testing Performance & Security

### Testing

Test declarative transactions through the actual Spring managed bean rather than by instantiating the class directly and bypassing the proxy.

### Performance

Proxy generation happens once at startup so declarative transactions add negligible per call overhead afterward.

### Security

Consistent declarative boundaries reduce the chance of a sensitive multi step operation accidentally missing transactional protection.

---

## 13. Best Practices

- Prefer declarative transactions for the common whole method case
- Keep Transactional methods public to stay compatible with the default proxy mechanism
- Avoid self invocation calls that silently bypass transactional behavior
- Apply class level Transactional defaults for consistently transactional services
- Reach for programmatic transactions only when a partial boundary is required

### Key Takeaway

1. Declarative transactions are managed automatically through the Transactional annotation
2. A generated proxy applies that management around every annotated method call
3. Self invocation calls bypass the proxy and lose transactional behavior
4. They remain the standard default choice across nearly every Spring codebase

