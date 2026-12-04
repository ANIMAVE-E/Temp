# Proxy

*Spring Boot & Microservices › Spring AOP*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-13-spring-aop/spring-boot-microservices-a-to-z-proxy

*A proxy is the runtime wrapper object Spring generates around a target bean to intercept calls and apply advice before delegating onward.*

![A caller reaching a proxy that runs advice logic before delegating to the real target object](../images/spring-boot-microservices-a-to-z-proxy/1788010233326-411576818.png)

---

## 1. What is a Proxy?

A proxy is an object that stands in for another object presenting the exact same interface to callers.

It intercepts every call intended for the real object giving it a chance to run additional logic first.

This is a classic object oriented design pattern that AOP relies on directly to apply aspects at runtime.

Spring supports two specific proxy implementation strategies covered individually in their own topics later in this module.

> 💡 **Definition**
> 
> A proxy is a wrapper object presenting the same interface as a real target object while intercepting every call to run additional logic before delegating onward.

---

## 2. Why Proxy Matters

The proxy is the actual mechanism that makes AOP possible at all in Spring.

Without a proxy standing between a caller and the real target there would be no place for advice logic to run.

### What The Proxy Mechanism Provides

- A transparent interception point every caller passes through automatically
- No code change required inside the target class itself
- A clean separation between the real business logic and the applied aspect behavior
- Automatic generation handled entirely by Spring during startup

---

## 3. Analogy: A Receptionist Standing Between A Visitor And The Person They Want To See

Think of a proxy like a receptionist who intercepts every visitor before they reach the person they came to see.

> 💡 **Analogy**
> 
> A visitor asks the receptionist for a specific person. The receptionist might log the visit check an appointment or simply announce the visitor before letting them through. The visitor never interacts directly with the person until the receptionist has done their part. A proxy plays that exact same intermediary role for every method call.

![A visitor speaking with a receptionist who intercepts the request before the person being visited is reached](../images/spring-boot-microservices-a-to-z-proxy/1788010233907-138709196.png)

---

## 4. Core Concepts

A short set of properties describes what makes something a proxy in the AOP sense.

### 4.1 The Same Interface

A proxy exposes the exact same interface or class as the object it wraps so callers cannot tell the difference.

### 4.2 Interception

Every call reaching the proxy gives it a chance to run advice logic before the real object ever gets involved.

### 4.3 Delegation

After running its own logic the proxy forwards the call to the real target object to perform the actual work.

![The proxy pattern implementing the same interface intercepting every call and delegating to the real object](../images/spring-boot-microservices-a-to-z-proxy/1788010234489-425675768.png)

---

## 5. How It Works

Spring creates proxies once during startup rather than generating one per call.

1. During startup Spring checks whether a bean matches any aspect's pointcut
2. A matching bean gets wrapped inside a generated proxy object
3. That proxy is what gets injected everywhere the bean is used
4. Every later call reaches the proxy first
5. The proxy runs matched advice and delegates the actual work to the real target

![A matching bean wrapped in a generated proxy during startup that is injected wherever the bean is used](../images/spring-boot-microservices-a-to-z-proxy/1788010235073-327294005.png)

---

## 6. Architecture & Components

The proxy sits at the center of the AOP infrastructure covered across this entire module.

- The target bean the proxy ultimately wraps
- The advice logic the proxy runs before or around the real call
- Spring's auto proxy creation mechanism generating this wrapper automatically
- One of two concrete proxy strategies covered individually later in this module

| Piece | Role |
|---|---|
| Proxy | Intercepts calls and applies advice before delegating |
| Target | The real object containing the actual business logic |
| Advice | The logic the proxy runs during interception |

---

## 7. Setup & Configuration

Enabling AOP through the earlier configuration is what triggers Spring's proxy creation machinery.

**java**

```java
@Configuration
@EnableAspectJAutoProxy
public class AopConfig {
}
```

This annotation activates the automatic proxy creation process Spring performs for every bean matching a declared aspect.

---

## 8. Basic Implementation

Injecting a bean that has an aspect applied to it injects the generated proxy rather than the raw target.

**java**

```java
@RestController
public class OrderController { private final OrderService orderService; OrderController(OrderService orderService) { this.orderService = orderService; }
}
```

If OrderService has an aspect applied to it the orderService field here holds a reference to the generated proxy rather than a plain OrderService instance.

---

## 9. Advanced Concepts

Spring chooses between two different proxy implementation strategies depending on the target.

### 9.1 Two Proxy Strategies

JDK dynamic proxies work against interfaces while CGLIB proxies work against concrete classes through subclassing. Both are covered in their own dedicated topics later in this module.

### 9.2 One Time Creation

Proxy creation happens once during application startup rather than on every individual method call which keeps the ongoing runtime overhead small.

![A choice between a JDK dynamic proxy strategy and a CGLIB proxy strategy](../images/spring-boot-microservices-a-to-z-proxy/1788010235639-723695579.png)

---

## 10. Practical / Real-World Usage

A controller calling into a service shows the proxy operating invisibly in a typical request.

- A controller calls a method on what it believes is a plain OrderService bean
- That call reaches the generated proxy first
- Logging advice runs automatically as part of that interception
- The real OrderService logic finally executes once the proxy delegates the call

![A controller calling an injected proxy that runs logging advice before delegating to the real OrderService logic](../images/spring-boot-microservices-a-to-z-proxy/1788010236213-200861079.png)

---

## 11. Error Handling & Troubleshooting

Most proxy related problems come from a call that never passes through the generated wrapper.

| Problem | Likely Cause | Fix |
|---|---|---|
| A ClassCastException appears when casting an injected bean | Code assumed a specific concrete type the actual proxy does not match | Depend on the interface type rather than casting to a concrete class |
| Advice never runs despite a matching pointcut | The call happened directly on the target bypassing the proxy entirely | Ensure the call passes through the injected proxy reference |
| Final methods or classes are never advised | CGLIB proxying cannot subclass a final class or override a final method | Avoid marking classes or methods needing advice as final |
| Two different proxy instances behave inconsistently | Confusing the proxy with a separately constructed raw instance | Always obtain the bean through Spring's container rather than manual instantiation |

> **Note**
> 
> Always interact with a bean through the reference Spring injects rather than manually constructing it. Only the injected proxy reference carries the applied advice.

---

## 12. Testing Performance & Security

### Testing

Test advice behavior specifically through a Spring managed proxy reference obtained from the application context rather than a manually constructed instance.

### Performance

Proxy creation happens once at startup and each intercepted call adds only a small predictable overhead beyond the real method's own work.

### Security

A security aspect only protects calls that pass through the proxy layer as covered in the earlier target topic.

---

## 13. Best Practices

- Always obtain beans through Spring's container rather than manual construction
- Depend on interface types where practical to keep proxying flexible
- Avoid marking classes or methods that need advice as final
- Understand which proxy strategy applies to a given bean when debugging odd behavior
- Test AOP behavior specifically through the injected proxy reference

### Key Takeaway

1. A proxy wraps a target object presenting the same interface to callers
2. It intercepts calls to run advice before delegating to the real target
3. Spring generates proxies once during startup for beans matching an aspect
4. A call bypassing the proxy never triggers any applied advice

