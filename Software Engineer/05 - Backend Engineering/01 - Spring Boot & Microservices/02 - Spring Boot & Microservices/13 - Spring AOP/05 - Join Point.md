# Join Point

*Spring Boot & Microservices › Spring AOP*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-13-spring-aop/spring-boot-microservices-a-to-z-join-point

*A join point is one specific point during program execution such as a method call where an aspect could potentially apply.*

![A program's execution containing several distinct method call join points](../images/spring-boot-microservices-a-to-z-join-point/1788009942660-122066367.png)

---

## 1. What is a Join Point?

A join point is a well defined point in a running program where AOP could theoretically insert behavior.

In full AspectJ this can include field access constructor calls and exception handlers among other possibilities.

Spring AOP deliberately supports only one kind of join point. A method execution.

A join point is the actual point in execution itself while a pointcut covered in the next topic is the expression that selects which join points matter.

> 💡 **Definition**
> 
> A join point is a specific point in program execution such as a method call where AOP could apply behavior. Spring AOP restricts this to method execution join points only.

---

## 2. Why Join Point Matters

Understanding exactly what counts as a join point sets clear expectations for what AOP can and cannot intercept.

This is especially important in Spring where the join point model is deliberately narrower than full AspectJ.

### What Understanding Join Points Provides

- A precise mental model for exactly what AOP can intercept in Spring
- Realistic expectations avoiding confusion with full AspectJ capabilities
- The foundation the next topic on pointcuts builds directly on
- Clarity when debugging why an aspect did or did not apply somewhere

---

## 3. Analogy: A Specific Doorway Where A Checkpoint Could Be Placed

Think of a join point like one specific doorway in a building where a security checkpoint could theoretically be installed.

> 💡 **Analogy**
> 
> A building might have a front doorway a side doorway and a loading dock doorway each a candidate location for a checkpoint. The doorway itself is just a physical fact about the building. Whether a checkpoint is placed there is a separate decision. A join point works the exact same way as a candidate location where an aspect could apply.

![A building with a front doorway a side doorway and a loading dock doorway each a candidate checkpoint location](../images/spring-boot-microservices-a-to-z-join-point/1788009943242-866814678.png)

---

## 4. Core Concepts

Spring AOP deliberately narrows the general AOP concept of a join point.

### 4.1 Method Execution Only

In Spring AOP every join point is a method execution. No other kind of join point exists in this framework.

### 4.2 No Field Access Join Points

Unlike full AspectJ Spring AOP cannot intercept a field being read or written directly.

### 4.3 No Constructor Join Points

Spring AOP also cannot intercept object construction itself since Spring beans are typically already constructed before a proxy wraps them.

![Spring AOP join points limited to method execution with no field access or constructor join points](../images/spring-boot-microservices-a-to-z-join-point/1788009943843-192513818.png)

---

## 5. How It Works

Determining whether something is a join point in Spring AOP follows one simple test.

1. A method is invoked somewhere in the running application
2. Spring AOP asks whether this specific invocation is a method execution
3. A method execution always qualifies as a candidate join point
4. Field access or constructor calls never qualify as join points in Spring AOP
5. A candidate join point may or may not be matched by any given pointcut

![A method invocation checked against whether it is a method execution before becoming a candidate join point](../images/spring-boot-microservices-a-to-z-join-point/1788009944494-796220798.png)

---

## 6. Architecture & Components

The JoinPoint interface gives advice code direct access to details about the intercepted call.

- The JoinPoint interface exposing the method signature and arguments
- getSignature revealing exactly which method is being executed
- getArgs revealing the actual arguments passed to that method
- ProceedingJoinPoint an extended version used specifically by around advice

| Join Point Type | Supported In Spring AOP |
|---|---|
| Method execution | Yes |
| Field access | No |
| Constructor call | No |
| Exception handler execution | No |

---

## 7. Setup & Configuration

No special configuration is needed for join points themselves beyond enabling AOP as covered in earlier topics.

**java**

```java
@Aspect
@Component
public class ExampleAspect { @Before("execution(* com.example.service.*.*(..))") public void beforeAnyServiceMethod(JoinPoint joinPoint) { // joinPoint represents the intercepted method execution }
}
```

The JoinPoint parameter here gives direct access to details about whichever method execution triggered this advice.

---

## 8. Basic Implementation

Reading a join point's signature and arguments is a common first step inside advice logic.

**java**

```java
@Before("execution(* com.example.service.*.*(..))")
public void logMethodCall(JoinPoint joinPoint) { String methodName = joinPoint.getSignature().getName(); Object[] args = joinPoint.getArgs(); log.info("Calling {} with arguments {}", methodName, args);
}
```

This simple example logs exactly which method was called and with what arguments using information the join point itself provides.

---

## 9. Advanced Concepts

Comparing Spring AOP against full AspectJ clarifies exactly what is and is not available.

### 9.1 Full AspectJ Join Point Types

Full AspectJ supports field access constructor calls and exception handler execution as join points among several others beyond method execution.

### 9.2 Why Spring AOP Restricts This

Spring AOP is proxy based rather than using compile time bytecode weaving. Proxies can only intercept method calls which is exactly why the join point model stays limited.

![Full AspectJ join points spanning field access constructor calls and exception handlers contrasted with Spring AOP's method execution only subset](../images/spring-boot-microservices-a-to-z-join-point/1788009945140-427621078.png)

---

## 10. Practical / Real-World Usage

Reading details from a join point inside advice is a common everyday pattern.

- An advice method declares a JoinPoint parameter
- getSignature reveals exactly which method triggered this advice
- getArgs reveals the actual arguments passed to that method call
- This information often drives what gets logged or audited

![An advice method reading a JoinPoint's signature and arguments](../images/spring-boot-microservices-a-to-z-join-point/1788009945778-622614887.png)

---

## 11. Error Handling & Troubleshooting

Most join point related confusion comes from expecting AspectJ style capabilities Spring AOP does not offer.

| Problem | Likely Cause | Fix |
|---|---|---|
| An aspect never triggers on a field assignment | Spring AOP has no field access join point at all | Refactor the logic to intercept a method that wraps the field access instead |
| An aspect never triggers during object construction | Spring AOP has no constructor join point | Move the logic to a method executed after construction such as an init method |
| getArgs returns unexpected values | The method signature has more parameters than expected | Verify the actual method signature matches what the advice code assumes |
| A private method's join point is never intercepted | Spring AOP proxies cannot see private methods at all | Move the logic being advised onto a public method |

> **Note**
> 
> Spring AOP only ever sees method execution join points. Any AspectJ tutorial mentioning field or constructor join points does not apply to plain Spring AOP.

---

## 12. Testing Performance & Security

### Testing

Test that advice reading a join point's signature and arguments produces the expected values for a range of representative method calls.

### Performance

Reading a join point's signature and arguments is a lightweight reflection based operation with negligible overhead.

### Security

Be careful logging join point arguments directly since they may contain sensitive data such as a raw password.

---

## 13. Best Practices

- Remember Spring AOP only supports method execution join points
- Use JoinPoint to read method signature and arguments rather than hardcoding assumptions
- Avoid logging sensitive join point arguments directly
- Move logic that needs a field or constructor join point onto a public method instead
- Reach for full AspectJ compile time weaving only when a genuine need for richer join points exists

### Key Takeaway

1. A join point is a specific point in execution where AOP could apply
2. Spring AOP restricts join points to method execution only
3. JoinPoint exposes the method signature and arguments to advice code
4. Full AspectJ supports a richer set of join point types Spring AOP does not

