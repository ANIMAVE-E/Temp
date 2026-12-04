# @Before

*Spring Boot & Microservices › Spring AOP*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-13-spring-aop/spring-boot-microservices-a-to-z-before

*Before advice runs right before a matched method executes and can only stop that method by throwing an exception.*

![A method call running Before advice first before the real method body executes](../images/spring-boot-microservices-a-to-z-before/1788010467473-981225101.png)

---

## 1. What is @Before?

Before advice is the simplest of the five advice types and always runs prior to the matched method.

It cannot inspect a return value since the method has not run yet and it cannot modify arguments the real method will receive.

The only way Before advice can stop the real method from running is by throwing an exception.

It commonly declares a JoinPoint parameter to inspect the method signature and arguments being called.

> 💡 **Definition**
> 
> Before advice runs prior to a matched method's execution and can only prevent that execution by throwing an exception since it cannot simply skip or return early.

---

## 2. Why @Before Matters

Many cross-cutting concerns naturally fit a pre execution check such as validating input or confirming access.

Before advice offers the simplest possible way to express that kind of concern without the extra complexity Around advice requires.

### What @Before Provides

- A simple guaranteed execution point right before the real method runs
- The ability to block execution entirely by throwing an exception
- Direct access to method signature and arguments through JoinPoint
- A lower complexity alternative to Around advice for pre execution needs

---

## 3. Analogy: A Ticket Check Right Before The Ride Starts

Think of Before advice like a ticket check performed the moment a rider steps up to a ride right before it starts.

> 💡 **Analogy**
> 
> An attendant checks the ticket right as the rider approaches. If the ticket is invalid the attendant refuses entry and the ride never starts for that person. If it checks out the ride proceeds as normal. Before advice works exactly this way running its check right before the real method gets a chance to execute.

![A rider approaching a ride having their ticket checked before the ride starts](../images/spring-boot-microservices-a-to-z-before/1788010468058-875908355.png)

---

## 4. Core Concepts

A few defining properties describe exactly how Before advice behaves.

### 4.1 Always Runs First

Before advice runs before the real method body has any chance to execute.

### 4.2 Cannot Skip By Returning

Returning normally from Before advice always lets the real method proceed. There is no way to silently skip execution.

### 4.3 Can Prevent Execution By Throwing

Throwing an exception from inside Before advice is the only way to stop the real method from running at all.

![Before advice properties including running first not being skippable by return and only preventable through a thrown exception](../images/spring-boot-microservices-a-to-z-before/1788010468674-883148071.png)

---

## 5. How It Works

Every matched method call follows this same short sequence when Before advice applies.

1. A method call matches the pointcut associated with a Before advice
2. The Before advice method executes first
3. If it completes without throwing the real method proceeds normally
4. If it throws an exception the real method never runs at all
5. The thrown exception propagates back to the original caller

![Before advice executing then either proceeding to the real method or blocking it entirely by throwing an exception](../images/spring-boot-microservices-a-to-z-before/1788010469305-187583708.png)

---

## 6. Architecture & Components

Before advice fits into the broader aspect structure covered earlier in this module.

- The Before annotation marking the advice method
- A pointcut expression selecting which methods it applies to
- An optional JoinPoint parameter exposing the intercepted call's details
- The exception thrown as the only mechanism for preventing execution

| Use Case | Why Before Fits |
|---|---|
| Argument validation | A bad argument can be rejected before real logic runs |
| Security pre check | Access can be denied before sensitive logic executes |
| Entry logging | Confirms a method was called regardless of its outcome |

---

## 7. Setup & Configuration

No special configuration beyond the AOP setup earlier is needed for Before advice.

**java**

```java
@Aspect
@Component
public class LoggingAspect { @Before("execution(* com.example.service.*.*(..))") public void logEntry(JoinPoint joinPoint) { log.info("Entering {}", joinPoint.getSignature()); }
}
```

This simple entry logging aspect runs for every method matched by the pointcut expression.

---

## 8. Basic Implementation

Validating an argument before it reaches real logic is a common Before advice pattern.

**java**

```java
@Before("execution(* com.example.service.OrderService.createOrder(..)) && args(request)")
public void validateOrderRequest(OrderRequest request) { if (request.getQuantity() <= 0) { throw new IllegalArgumentException("Quantity must be positive"); }
}
```

Binding the actual argument directly through the args designator lets the advice inspect its value without manually parsing JoinPoint.getArgs.

---

## 9. Advanced Concepts

Before advice is deliberately the right choice for several common but distinct scenarios.

### 9.1 Preventing Execution Through Exceptions

A security check implemented as Before advice throws AccessDeniedException to stop a sensitive method from ever running for an unauthorized caller.

### 9.2 When Before Is Not Enough

A concern needing to inspect or alter the return value or measure total execution time needs Around advice instead since Before never sees the outcome.

![Common Before advice use cases spanning argument validation security pre checks and entry logging](../images/spring-boot-microservices-a-to-z-before/1788010469905-870536929.png)

---

## 10. Practical / Real-World Usage

A permission check on an expense approval method shows Before advice preventing execution cleanly.

- approveExpense is called by some caller
- Before advice checks whether the caller holds the required permission
- A missing permission causes AccessDeniedException to be thrown immediately
- The real approval logic never runs at all for that unauthorized call

![A Before advice checking permission before approveExpense either proceeding or throwing an AccessDeniedException](../images/spring-boot-microservices-a-to-z-before/1788010470504-216791016.png)

---

## 11. Error Handling & Troubleshooting

Most Before advice problems come from expecting it to do something only Around advice can do.

| Problem | Likely Cause | Fix |
|---|---|---|
| A team tries to skip the real method by simply returning early | Before advice cannot prevent execution except by throwing | Throw an appropriate exception instead of attempting an early return |
| Advice needs the method's return value but cannot access it | Before advice runs prior to execution and never sees a result | Switch to AfterReturning or Around advice for that need |
| An argument bound through args never matches | The parameter type or position does not match the real method signature | Verify the args expression matches the actual method signature exactly |
| Validation logic silently never triggers | The pointcut expression does not match the intended method | Verify the pointcut expression against the real method signature |

> **Note**
> 
> Before advice can only block execution by throwing. There is no other mechanism available to prevent the real method from running.

---

## 12. Testing Performance & Security

### Testing

Test both the passing case where the real method runs and the blocking case where an exception correctly prevents it.

### Performance

Before advice adds minimal overhead since it runs once before the real method with no additional wrapping involved.

### Security

Before advice is the natural choice for a security check specifically because throwing from it fully prevents any sensitive logic from executing.

---

## 13. Best Practices

- Use Before advice for straightforward pre execution checks like validation or security
- Throw a clear specific exception rather than a generic one when blocking execution
- Switch to Around advice when the concern needs to see a return value or measure timing
- Bind arguments explicitly through args when advice needs to inspect specific parameters
- Keep Before advice logic focused and fast since it runs on every matched call

### Key Takeaway

1. Before advice always runs prior to the matched method
2. It can only prevent execution by throwing an exception
3. It has no access to the method's eventual return value
4. It suits simple pre execution concerns like validation and security checks

