# Target

*Spring Boot & Microservices › Spring AOP*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-13-spring-aop/spring-boot-microservices-a-to-z-target

*The target is the original object advice runs against underneath whatever proxy Spring wraps around it.*

![A caller reaching a proxy object that delegates down to the actual target object underneath](../images/spring-boot-microservices-a-to-z-target/1788010162334-721831247.png)

---

## 1. What is a Target?

The target is the plain unwrapped bean that a piece of advice is ultimately applied to.

It is distinct from the proxy which is what external callers interact with and is covered as its own topic next.

The target object contains the real business logic while the proxy adds the aspect behavior around it.

Understanding this distinction is essential for correctly reasoning about how AOP intercepts calls.

> 💡 **Definition**
> 
> The target is the original unwrapped bean containing the real business logic that a proxy wraps in order to apply advice around its methods.

---

## 2. Why Target Matters

Confusing the target with the proxy is one of the most common sources of confusion when debugging AOP behavior.

Knowing which object a caller holds a reference to explains why certain calls get advised and others do not.

### What Understanding Target Provides

- Clarity on exactly which object contains the real business logic
- A foundation for understanding why proxies exist at all
- Insight into why calling a method on this from inside the target bypasses advice
- The vocabulary needed to read Spring's own AOP documentation accurately

---

## 3. Analogy: The Actual Employee Being Observed Not The Badge Reader

Think of the target like the actual employee going about their job while a badge reader at the door is a separate device observing their comings and goings.

> 💡 **Analogy**
> 
> A badge reader logs when an employee enters or leaves but it is not the employee itself. The employee is the one doing the real work. The target object plays that same role as the real worker while the proxy plays the role of the observing badge reader.

![A visitor interacting with a badge reader at the door that observes the actual employee behind it](../images/spring-boot-microservices-a-to-z-target/1788010162890-391217593.png)

---

## 4. Core Concepts

A short set of facts describes what a target is in Spring AOP.

### 4.1 The Original Unwrapped Bean

The target is the plain object Spring would have returned from the container if no aspect applied to it at all.

### 4.2 The Object Advice Runs Against

When advice logic needs to know which specific object it is operating on it is ultimately referring to this target.

### 4.3 target As A Pointcut Designator

A pointcut expression can use target to match join points based on the runtime type of the target object rather than just the method signature.

![The target object described as the original unwrapped bean that advice runs against](../images/spring-boot-microservices-a-to-z-target/1788010163440-222114550.png)

---

## 5. How It Works

Spring wraps a target bean in a proxy during application startup rather than at every individual call.

1. Spring identifies a bean that matches at least one aspect's pointcut
2. It creates a proxy wrapping that original bean which becomes the target
3. The proxy is what gets injected everywhere the bean would normally be injected
4. An external call reaches the proxy first
5. The proxy runs any matched advice and then delegates to the underlying target

![Spring creating a proxy that wraps the target bean and delegates external calls down to it](../images/spring-boot-microservices-a-to-z-target/1788010164023-493269221.png)

---

## 6. Architecture & Components

The relationship between target and proxy sits at the heart of how Spring AOP works.

- The target bean containing the real business logic
- The proxy object wrapping that target and applying advice
- JoinPoint.getTarget exposing the underlying target object to advice
- The target pointcut designator matching based on runtime type

| Concept | Role |
|---|---|
| Target | The original bean containing real business logic |
| Proxy | The wrapping object callers interact with |
| getTarget | Method exposing the underlying target from a JoinPoint |

---

## 7. Setup & Configuration

No special configuration exists specifically for the target concept beyond the standard AOP setup.

**java**

```java
@Aspect
@Component
public class ExampleAspect { @Before("target(com.example.service.OrderService)") public void beforeOrderServiceMethods() { log.info("A method on OrderService's target is about to run"); }
}
```

This pointcut matches based specifically on the target object's runtime type rather than a method name pattern.

---

## 8. Basic Implementation

Advice code can retrieve the actual target object directly through the join point.

**java**

```java
@Before("execution(* com.example.service.*.*(..))")
public void logTargetType(JoinPoint joinPoint) { Object target = joinPoint.getTarget(); log.info("Advising a call on target of type {}", target.getClass().getSimpleName());
}
```

getTarget returns the real underlying object rather than the proxy that intercepted the call.

---

## 9. Advanced Concepts

Understanding target versus proxy sets up an important limitation covered in full detail later in this module.

### 9.1 getTarget Versus getThis

getTarget returns the real underlying object while getThis returns the proxy that intercepted the call. These are often but not always the same reference.

### 9.2 A Preview Of Self Invocation

When a target method calls another method on itself using this that call never passes back through the proxy at all. This important limitation gets its own dedicated topic later in this module.

![A JoinPoint exposing getTarget returning the real object and getThis returning the proxy](../images/spring-boot-microservices-a-to-z-target/1788010164573-856221749.png)

---

## 10. Practical / Real-World Usage

A logging aspect commonly reads the target's class name to enrich log output.

- An external caller invokes a method through the proxy as normal
- The proxy layer applies the matched advice
- The target bean's actual code runs afterward
- A method inside that target bean calling another method on itself bypasses the proxy entirely

![An external call passing through a proxy layer to a target bean while a self call from inside the target bypasses the proxy](../images/spring-boot-microservices-a-to-z-target/1788010165211-654410960.png)

---

## 11. Error Handling & Troubleshooting

Most target related confusion comes from assuming self calls behave the same as external calls.

| Problem | Likely Cause | Fix |
|---|---|---|
| Advice never fires on a self invoked call | The call happened directly on the target through this bypassing the proxy | Refactor the call through a separately injected bean reference |
| getTarget and getThis return different values unexpectedly | A CGLIB or JDK dynamic proxy layer is involved as covered in the next topic | Understand this is expected behavior tied to how Spring's proxying works |
| A target pointcut never matches expected beans | The target designator expects the exact class not an interface it implements | Verify whether the pointcut should reference the interface or the concrete class |
| Logging code assumes the target and proxy are interchangeable | The distinction between target and proxy was not accounted for | Use getTarget explicitly when the real underlying object is needed |

> **Note**
> 
> A call made through this inside the target bean never passes back through the proxy. This single fact explains a large share of AOP related debugging confusion.

---

## 12. Testing Performance & Security

### Testing

Test advice behavior specifically through the proxy reference rather than by calling methods directly on an unwrapped target instance.

### Performance

Delegating from the proxy down to the target adds one extra method call with negligible measurable overhead.

### Security

A security aspect only protects calls that pass through the proxy. A self invoked call on the target bypasses that protection entirely.

---

## 13. Best Practices

- Always test AOP behavior through the injected proxy reference not a raw target instance
- Use getTarget when advice needs the real underlying object
- Never assume a security aspect protects a self invoked call from inside the target
- Understand the target versus proxy distinction before debugging unexpected AOP behavior
- Prefer calling through a separately injected bean when a self advised call is needed

### Key Takeaway

1. The target is the original unwrapped bean containing the real business logic
2. A proxy wraps the target and applies advice around it
3. getTarget on a JoinPoint exposes the real underlying object
4. A self invoked call from inside the target bypasses the proxy entirely

