# @AfterThrowing

*Spring Boot & Microservices › Spring AOP*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-13-spring-aop/spring-boot-microservices-a-to-z-afterthrowing

*AfterThrowing advice runs only when a matched method throws an exception and it observes that exception without ever preventing it from propagating.*

![A method throwing an exception triggering AfterThrowing advice while the exception still propagates afterward](../images/spring-boot-microservices-a-to-z-afterthrowing/1788010714875-895319638.png)

---

## 1. What is @AfterThrowing?

AfterThrowing advice fires exclusively when the matched method throws an exception.

It never fires when the method returns normally which is the mirror image of AfterReturning covered in the previous topic.

A throwing attribute binds the actual thrown exception directly as a parameter on the advice method.

Unlike a real catch block AfterThrowing cannot suppress the exception. It always continues propagating to the original caller after the advice runs.

> 💡 **Definition**
> 
> AfterThrowing advice fires only when a matched method throws an exception binding that exception as a read only parameter without preventing it from propagating.

---

## 2. Why @AfterThrowing Matters

Failure specific concerns like alerting or error metrics need a hook that only fires on genuine failure.

AfterThrowing expresses this failure only intent precisely without risking accidentally swallowing an exception the way a careless catch block might.

### What @AfterThrowing Provides

- Guaranteed access to the actual exception a method threw
- Automatic skipping of advice logic whenever the method succeeded instead
- A safe way to react to failure without any risk of swallowing the exception
- Type filtering when the throwing parameter is declared with a specific exception type

---

## 3. Analogy: An Incident Report Filed Automatically Without Preventing The Accident

Think of AfterThrowing advice like an incident report that gets filed automatically whenever an accident happens without the report itself doing anything to prevent or undo that accident.

> 💡 **Analogy**
> 
> A workplace incident report gets filed the moment an accident occurs. Filing that report does not un-happen the accident. It simply records what happened for later review. AfterThrowing advice plays that same observing role reacting to a failure without ever stopping it from happening.

![An incident report filed automatically after an accident occurs without preventing the accident itself](../images/spring-boot-microservices-a-to-z-afterthrowing/1788010715657-948257130.png)

---

## 4. Core Concepts

A few defining properties describe exactly how AfterThrowing advice behaves.

### 4.1 Only Fires On An Exception

This advice type never runs when the matched method completes normally.

### 4.2 The throwing Attribute

This attribute binds the actual thrown exception directly as a parameter so advice code can inspect its details.

### 4.3 Cannot Suppress The Exception

Unlike a genuine catch block AfterThrowing advice never stops the original exception from continuing to propagate up to the caller.

![AfterThrowing advice properties including only firing on an exception binding it through throwing and never suppressing it](../images/spring-boot-microservices-a-to-z-afterthrowing/1788010716333-43012632.png)

---

## 5. How It Works

The advice only activates on the failure completion path.

1. A method call matches the pointcut associated with an AfterThrowing advice
2. The real method body executes
3. A thrown exception causes it to be bound to the throwing parameter
4. The AfterThrowing advice method runs with that bound exception
5. The original exception continues propagating to the caller afterward regardless

![A method's thrown exception binding to AfterThrowing advice which runs before the exception continues propagating](../images/spring-boot-microservices-a-to-z-afterthrowing/1788010717026-317840655.png)

---

## 6. Architecture & Components

AfterThrowing advice complements the After and AfterReturning advice types.

- The AfterThrowing annotation marking the advice method
- The throwing attribute binding the actual thrown exception
- A pointcut expression selecting which methods it applies to
- AfterReturning as the natural counterpart handling the success path instead

| Attribute | Purpose |
|---|---|
| pointcut | Selects which methods this advice applies to |
| throwing | Names the parameter the thrown exception gets bound to |

---

## 7. Setup & Configuration

No special configuration beyond the AOP setup earlier is needed for AfterThrowing advice.

**java**

```java
@Aspect
@Component
public class PaymentAlertAspect { @AfterThrowing(pointcut = "execution(* com.example.service.PaymentService.chargeCard(..))", throwing = "ex") public void alertOnFailedCharge(PaymentException ex) { log.warn("Card charge failed: {}", ex.getMessage()); }
}
```

The throwing attribute here binds the actual thrown PaymentException directly as a method parameter.

---

## 8. Basic Implementation

A common pattern uses this advice to increment a failure metric only on genuine errors.

**java**

```java
@AfterThrowing(pointcut = "execution(* com.example.service.OrderService.*(..))", throwing = "ex")
public void recordFailureMetric(Exception ex) { metricsRegistry.counter("order.failures", "exception", ex.getClass().getSimpleName()).increment();
}
```

This metric only ever increments when an OrderService method throws rather than on every single call.

---

## 9. Advanced Concepts

Type filtering and the inability to suppress exceptions are the two most important subtleties here.

### 9.1 Type Specific Exception Filtering

Declaring the throwing parameter as a specific exception subtype means this advice only fires for that specific exception type or its subtypes rather than every possible exception.

### 9.2 Cannot Suppress Or Replace The Exception

AfterThrowing advice can log record or alert but it can never stop the original exception from reaching the caller. Only Around advice combined with its own try catch logic can swallow or replace an exception.

![A specifically typed throwing parameter automatically filtering out exceptions that do not match its declared type](../images/spring-boot-microservices-a-to-z-afterthrowing/1788010717604-480335489.png)

---

## 10. Practical / Real-World Usage

A payment failure flow shows AfterThrowing capturing exactly the failure case.

- chargeCard is called and the payment gateway rejects the charge
- The service throws a PaymentException as a result
- AfterThrowing advice binds that exact exception as its parameter
- The advice sends an alert while the exception still propagates to the original caller

![A failed chargeCard call throwing a PaymentException bound to AfterThrowing advice that sends an alert](../images/spring-boot-microservices-a-to-z-afterthrowing/1788010718153-845029945.png)

---

## 11. Error Handling & Troubleshooting

Most AfterThrowing problems come from parameter binding mismatches or a mistaken expectation about suppression.

| Problem | Likely Cause | Fix |
|---|---|---|
| Advice never fires despite a failure | The throwing parameter's declared type never matches the actual thrown exception | Loosen the parameter type or verify the actual thrown exception type |
| A team expects the exception to be suppressed | AfterThrowing can never prevent an exception from propagating | Use Around advice with its own try catch if suppression is needed |
| Advice logs the wrong exception detail | A generic Exception parameter masks the actual specific subtype | Bind the throwing parameter with the most specific relevant exception type |
| The throwing attribute name does not match the parameter name | A typo or mismatch between the annotation attribute and the method parameter | Ensure the throwing value exactly matches the advice method's parameter name |

> **Note**
> 
> AfterThrowing never suppresses an exception. It only observes one as it passes through on its way back to the original caller.

---

## 12. Testing Performance & Security

### Testing

Test both a successful call confirming the advice does not fire and a failing call confirming it fires with the correct bound exception.

### Performance

AfterThrowing advice adds minimal overhead comparable to other single point advice types since it only activates on the less common failure path.

### Security

Be careful about what exception details get logged since some exception messages may contain sensitive information.

---

## 13. Best Practices

- Use AfterThrowing specifically for logic that only makes sense on a genuine failure
- Bind the throwing parameter with the narrowest exception type the actual concern needs
- Never assume AfterThrowing can suppress or replace the thrown exception
- Pair it with AfterReturning when both outcomes need distinct handling
- Avoid logging sensitive details from a bound exception message

### Key Takeaway

1. AfterThrowing fires only when the matched method throws an exception
2. The throwing attribute binds the actual thrown exception as a parameter
3. It never suppresses the exception which always continues propagating
4. A specific exception type acts as an automatic filter on which failures trigger it

