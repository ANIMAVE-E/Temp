# @AfterReturning

*Spring Boot & Microservices › Spring AOP*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-13-spring-aop/spring-boot-microservices-a-to-z-afterreturning

*AfterReturning advice runs only when a matched method returns normally and it can read the actual returned value directly.*

![A method returning normally triggering AfterReturning advice while a thrown exception skips it entirely](../images/spring-boot-microservices-a-to-z-afterreturning/1788010639878-807638013.png)

---

## 1. What is @AfterReturning?

AfterReturning advice fires exclusively when the matched method completes with a normal return.

It never fires when the method throws an exception which is exactly what distinguishes it from the plain After advice covered in the previous topic.

A returning attribute binds the actual returned value directly as a parameter on the advice method.

It offers only read access to that value. It cannot modify what the caller ultimately receives.

> 💡 **Definition**
> 
> AfterReturning advice fires only on a normal method return and can bind the actual returned value as a read only parameter through the returning attribute.

---

## 2. Why @AfterReturning Matters

Some concerns only make sense on a genuine success such as logging a created resource's id or triggering a notification.

AfterReturning expresses this success only intent precisely without needing manual outcome checking inside the advice body.

### What @AfterReturning Provides

- Guaranteed access to the actual value the method returned
- Automatic skipping of advice logic whenever the method threw instead
- A clean success specific hook without manual conditional checking
- Type filtering when the returning parameter is declared with a specific type

---

## 3. Analogy: A Trophy Ceremony Held Only For A Completed Race

Think of AfterReturning advice like a trophy ceremony held only for a runner who crosses the finish line rather than one who dropped out partway through.

> 💡 **Analogy**
> 
> A trophy ceremony celebrates a completed race. A runner who drops out never gets one at all since there is nothing to celebrate. AfterReturning advice works the exact same way running only when there is a genuine successful result to react to.

![A trophy ceremony held for a runner who finishes the race while a runner who drops out receives no ceremony](../images/spring-boot-microservices-a-to-z-afterreturning/1788010640606-116648869.png)

---

## 4. Core Concepts

A few defining properties describe exactly how AfterReturning advice behaves.

### 4.1 Only Fires On Success

This advice type never runs when the matched method throws an exception of any kind.

### 4.2 Read Only Access To The Result

The returning parameter exposes the actual returned value but advice code cannot change what the original caller ultimately receives.

### 4.3 Optional Type Filtering

Declaring the returning parameter with a specific type causes the advice to only fire when the actual return value matches that type.

![AfterReturning advice properties including only firing on success read only result access and no ability to modify the value](../images/spring-boot-microservices-a-to-z-afterreturning/1788010641305-265159198.png)

---

## 5. How It Works

The advice only activates on one specific completion path.

1. A method call matches the pointcut associated with an AfterReturning advice
2. The real method body executes
3. A normal return causes the value to be bound to the returning parameter
4. The AfterReturning advice method runs with that bound value
5. A thrown exception instead skips this advice entirely

![A method's normal return binding the result and triggering AfterReturning advice while a thrown exception skips it](../images/spring-boot-microservices-a-to-z-afterreturning/1788010641962-247537181.png)

---

## 6. Architecture & Components

AfterReturning advice complements the After and AfterThrowing advice types.

- The AfterReturning annotation marking the advice method
- The returning attribute binding the actual return value
- A pointcut expression selecting which methods it applies to
- AfterThrowing as the natural counterpart handling the failure path instead

| Attribute | Purpose |
|---|---|
| pointcut | Selects which methods this advice applies to |
| returning | Names the parameter the return value gets bound to |

---

## 7. Setup & Configuration

No special configuration beyond the AOP setup earlier is needed for AfterReturning advice.

**java**

```java
@Aspect
@Component
public class OrderLoggingAspect { @AfterReturning(pointcut = "execution(* com.example.service.OrderService.placeOrder(..))", returning = "order") public void logSuccessfulOrder(Order order) { log.info("Order placed successfully with id {}", order.getId()); }
}
```

The returning attribute here binds the actual placed Order object directly as a method parameter.

---

## 8. Basic Implementation

A common pattern uses this advice to trigger a notification only on genuine success.

**java**

```java
@AfterReturning(pointcut = "execution(* com.example.service.PaymentService.chargeCard(..))", returning = "receipt")
public void notifyOnSuccessfulCharge(Receipt receipt) { notificationService.sendReceipt(receipt);
}
```

This notification only ever fires when chargeCard succeeds and produces a real Receipt object.

---

## 9. Advanced Concepts

Type filtering and the read only limitation are the two most important subtleties to understand.

### 9.1 Type Specific Filtering

Declaring the returning parameter as a specific subtype means this advice only fires for methods whose actual returned value matches that type at runtime.

### 9.2 Cannot Modify The Result

Unlike Around advice AfterReturning can only observe the return value. A concern that needs to replace or transform the result requires Around advice instead.

![A specifically typed returning parameter automatically filtering out mismatched return types](../images/spring-boot-microservices-a-to-z-afterreturning/1788010642586-850614744.png)

---

## 10. Practical / Real-World Usage

An order placement flow shows AfterReturning capturing exactly the success case.

- placeOrder is called and completes its real logic successfully
- The resulting Order object is returned normally
- AfterReturning advice binds that exact Order object as its parameter
- The advice logs the newly created order's id for later reference

![A successfully placed order returning an Order object bound to AfterReturning advice that logs the order id](../images/spring-boot-microservices-a-to-z-afterreturning/1788010643330-230175598.png)

---

## 11. Error Handling & Troubleshooting

Most AfterReturning problems come from parameter binding mismatches or an unexpected type filter.

| Problem | Likely Cause | Fix |
|---|---|---|
| Advice never fires despite a successful call | The returning parameter's declared type never matches the actual return type | Loosen the parameter type or verify the actual returned type carefully |
| An exception seems to silently skip logging | This is expected. AfterReturning never fires on a thrown exception | Add AfterThrowing separately if failure logging is also needed |
| Advice attempts to modify the returned value with no effect | AfterReturning only offers read only access to the result | Switch to Around advice when the result needs to change |
| The returning attribute name does not match the parameter name | A typo or mismatch between the annotation attribute and the method parameter | Ensure the returning value exactly matches the advice method's parameter name |

> **Note**
> 
> AfterReturning can only observe a successful result. Any concern that needs to alter what the caller ultimately receives requires Around advice instead.

---

## 12. Testing Performance & Security

### Testing

Test both a successful call confirming the advice fires with the correct bound value and a failing call confirming it does not fire at all.

### Performance

AfterReturning advice adds minimal overhead comparable to other single point advice types.

### Security

Be careful about what gets logged from a returned value since some results may carry sensitive data that should not appear in plain logs.

---

## 13. Best Practices

- Use AfterReturning specifically for logic that only makes sense on a genuine success
- Bind the returning parameter with the narrowest type the actual concern needs
- Never assume AfterReturning can modify the returned value
- Pair it with AfterThrowing when both outcomes need distinct handling
- Avoid logging sensitive fields from a bound returned value

### Key Takeaway

1. AfterReturning fires only when the matched method returns normally
2. The returning attribute binds the actual returned value as a parameter
3. It offers read only access and cannot change the result
4. A specific parameter type acts as an automatic filter on which returns trigger it

