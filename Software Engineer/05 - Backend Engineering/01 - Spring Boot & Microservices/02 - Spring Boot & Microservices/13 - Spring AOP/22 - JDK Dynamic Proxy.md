# JDK Dynamic Proxy

*Spring Boot & Microservices › Spring AOP*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-13-spring-aop/spring-boot-microservices-a-to-z-jdk-dynamic-proxy

*A JDK dynamic proxy is a proxy generated at runtime that implements the same interface as its target using only classes built into the JDK.*

![An interface implemented by both a target implementation class and a generated JDK dynamic proxy](../images/spring-boot-microservices-a-to-z-jdk-dynamic-proxy/1788011276200-666639025.png)

---

## 1. What is a JDK Dynamic Proxy?

A JDK dynamic proxy is built using java.lang.reflect.Proxy which is part of the standard Java class library.

It requires the target bean to implement at least one interface since the generated proxy implements that exact same interface.

Every method call reaching the proxy is routed through a single InvocationHandler implementation.

This is Spring's default proxying strategy whenever a target bean implements at least one interface.

> 💡 **Definition**
> 
> A JDK dynamic proxy is a runtime generated proxy built from java.lang.reflect.Proxy that implements the same interface as its target and routes calls through an InvocationHandler.

---

## 2. Why JDK Dynamic Proxy Matters

This strategy requires no extra library since it uses only classes shipped directly with the JDK itself.

Understanding its interface requirement explains why Spring picks CGLIB automatically for beans without an interface as covered in the next topic.

### What JDK Dynamic Proxy Provides

- A proxying strategy needing no additional third party library dependency
- A clean implementation that presents the exact same interface as the target
- Spring's default proxying choice for any interface implementing bean
- A well understood mature mechanism that has existed since early versions of Java

---

## 3. Analogy: A Stunt Double Cast Under The Same Character Role

Think of a JDK dynamic proxy like a stunt double who gets cast under the exact same character role the original actor plays rather than an entirely new part.

> 💡 **Analogy**
> 
> A stunt double is cast specifically under the same script and character role the original actor already plays. Anyone watching the film sees the same character consistently. A JDK dynamic proxy plays that same role implementing the exact interface its target already implements.

![A stunt double cast under the same character role script as the original actor](../images/spring-boot-microservices-a-to-z-jdk-dynamic-proxy/1788011276850-391332911.png)

---

## 4. Core Concepts

A few required pieces make a JDK dynamic proxy work.

### 4.1 java.lang.reflect.Proxy

This standard JDK class provides the actual runtime proxy generation logic.

### 4.2 InvocationHandler

Every method call on the generated proxy routes through this single interface's invoke method.

### 4.3 The Interface Requirement

This strategy only works when the target bean implements at least one interface since the proxy needs an interface to implement itself.

![JDK dynamic proxy pieces including java.lang.reflect.Proxy InvocationHandler and the interface requirement](../images/spring-boot-microservices-a-to-z-jdk-dynamic-proxy/1788011277565-710079012.png)

---

## 5. How It Works

Spring checks for an interface before choosing this specific proxying strategy.

1. Spring's auto proxy creator checks whether the target bean implements an interface
2. A JDK dynamic proxy is generated implementing that same interface
3. A caller invokes a method on what looks like the original interface implementation
4. That call reaches the InvocationHandler's invoke method first
5. The handler runs any matched advice and delegates to the real target implementation

![A bean implementing an interface generating a JDK dynamic proxy whose invocation handler delegates calls to the real target](../images/spring-boot-microservices-a-to-z-jdk-dynamic-proxy/1788011278230-999821446.png)

---

## 6. Architecture & Components

This proxying strategy relies entirely on standard reflection based JDK classes.

- The target interface both the real implementation and the proxy share
- The real target implementation containing the actual business logic
- The generated JDK dynamic proxy implementing that same interface
- InvocationHandler routing every call through Spring's advice logic

| Aspect | JDK Dynamic Proxy |
|---|---|
| Requires | The target implementing at least one interface |
| Extra dependency | None. Built directly into the JDK |
| Proxy type | Implements the same interface as the target |
| Spring's default when | The bean implements at least one interface |

---

## 7. Setup & Configuration

No explicit configuration is required since this is Spring's default strategy for interface implementing beans.

**java**

```java
@Configuration
@EnableAspectJAutoProxy
public class AopConfig {
}
```

Leaving proxyTargetClass at its default false value lets Spring use a JDK dynamic proxy automatically for any bean implementing an interface.

---

## 8. Basic Implementation

A service implementing an interface receives a JDK dynamic proxy automatically once an aspect applies to it.

**java**

```java
public interface OrderService { Order createOrder(OrderRequest request);
} @Service
public class OrderServiceImpl implements OrderService { @Override public Order createOrder(OrderRequest request) { // real business logic return new Order(); }
}
```

Injecting OrderService anywhere in the application injects a generated JDK dynamic proxy once an aspect matches this bean.

---

## 9. Advanced Concepts

The interface only nature of this proxy carries an important practical limitation.

### 9.1 Only Interface Methods Are Proxied

A JDK dynamic proxy only implements methods declared on the target interface. A method that exists only on the concrete implementation class is never advised.

### 9.2 Why This Guides Interface Design

Keeping every method that needs advice on the interface itself rather than adding extra methods only on the implementation avoids this silent gap in coverage.

![A call through an interface reference properly advised contrasted with a call through a concrete class reference that is not advised at all](../images/spring-boot-microservices-a-to-z-jdk-dynamic-proxy/1788011278947-280920393.png)

---

## 10. Practical / Real-World Usage

A repository interface commonly demonstrates JDK dynamic proxying in a typical Spring application.

- OrderRepository is defined as an interface
- JpaOrderRepository implements that interface with the real persistence logic
- A JDK dynamic proxy is generated implementing the same OrderRepository interface
- A controller depending on the OrderRepository interface type receives that proxy transparently

![An OrderRepository interface implemented by both a JpaOrderRepository implementation and a generated JDK dynamic proxy injected into a controller](../images/spring-boot-microservices-a-to-z-jdk-dynamic-proxy/1788011279598-302732701.png)

---

## 11. Error Handling & Troubleshooting

Most JDK dynamic proxy problems come from casting to a concrete class or expecting non interface methods to be advised.

| Problem | Likely Cause | Fix |
|---|---|---|
| A ClassCastException occurs casting to the implementation class | A JDK dynamic proxy only implements the declared interface never the concrete class | Depend on the interface type rather than casting to the implementation class |
| A method never gets advised despite matching a pointcut | The method exists only on the implementation class and not on the interface | Move the method declaration onto the interface itself |
| Spring unexpectedly uses CGLIB instead of a JDK dynamic proxy | proxyTargetClass was set to true somewhere in configuration | Check for an explicit proxyTargetClass setting overriding the default |
| A field declared with the implementation type receives an error | The field type should be the interface type Spring can proxy | Change the field declaration to use the interface type |

> **Note**
> 
> A JDK dynamic proxy can only advise methods declared on the target interface. Any method existing only on the concrete implementation is silently never advised.

---

## 12. Testing Performance & Security

### Testing

Test advice behavior specifically through the interface typed reference rather than casting to the concrete implementation class in a test.

### Performance

JDK dynamic proxies generally offer comparable performance to CGLIB proxies for typical application workloads.

### Security

A security aspect targeting a method that only exists on the implementation class rather than the interface would silently never apply which is a real security gap.

---

## 13. Best Practices

- Declare every method needing advice on the interface itself
- Depend on interface types throughout the application rather than concrete implementation types
- Never cast an injected interface typed bean to its concrete implementation class
- Set proxyTargetClass explicitly when consistent CGLIB behavior is needed instead
- Verify advice coverage carefully whenever an interface and implementation diverge in their method sets

### Key Takeaway

1. A JDK dynamic proxy implements the same interface as its target using only JDK classes
2. It requires the target to implement at least one interface
3. It only proxies methods declared on that interface never implementation only methods
4. This is Spring's default strategy for any interface implementing bean

