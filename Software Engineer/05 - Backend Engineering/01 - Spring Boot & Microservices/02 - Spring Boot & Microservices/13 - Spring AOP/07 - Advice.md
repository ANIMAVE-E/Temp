# Advice

*Spring Boot & Microservices › Spring AOP*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-13-spring-aop/spring-boot-microservices-a-to-z-advice

*Advice is the actual code that runs at every join point a pointcut has selected.*

![A pointcut selecting where advice applies and advice defining what executes there](../images/spring-boot-microservices-a-to-z-advice/1788010089987-916575392.png)

---

## 1. What is Advice?

Advice is the piece of an aspect that does something. A pointcut only decides where while advice decides what.

Spring AOP supports five distinct advice types each running at a different moment relative to the matched method.

Every advice type is covered in depth as its own dedicated topic later in this module.

This topic introduces the shared vocabulary before those individual deep dives.

> 💡 **Definition**
> 
> Advice is the executable code inside an aspect that runs at each join point selected by a pointcut using one of five distinct timing types.

---

## 2. Why Advice Matters

Choosing the right advice type is what determines exactly how a cross-cutting concern behaves relative to the method it advises.

Getting this choice wrong can mean logic runs at the wrong time or cannot access the information it needs.

### What Advice Provides

- The actual executable behavior a pointcut's targeting decision leads to
- Five distinct timing options suited to different situations
- Access to details about the intercepted call through the JoinPoint interface
- The ability to inspect or even alter the outcome depending on the advice type chosen

---

## 3. Analogy: The Procedure A Guard Carries Out At A Checked Doorway

Think of advice like the actual procedure a security guard follows once stationed at a doorway the earlier pointcut rule selected.

> 💡 **Analogy**
> 
> The pointcut decides which doorway gets a guard. Advice is the actual checklist that guard follows once stationed there such as checking ID before entry or logging who passed through. The doorway selection and the guard's actual procedure are two separate decisions working together.

![A security guard stationed at a selected doorway carrying out an actual checking procedure](../images/spring-boot-microservices-a-to-z-advice/1788010090556-125561258.png)

---

## 4. Core Concepts

Five distinct advice types cover every timing scenario Spring AOP supports.

### 4.1 Before

This advice runs right before the matched method executes.

### 4.2 After

This advice runs after the matched method finishes regardless of whether it returned normally or threw an exception.

### 4.3 AfterReturning And AfterThrowing

These two advice types run specifically on a normal return or specifically on a thrown exception.

### 4.4 Around

This is the most powerful advice type wrapping the entire method call and controlling whether it even runs at all.

![Five advice types covering before after afterReturning afterThrowing and around timing](../images/spring-boot-microservices-a-to-z-advice/1788010091142-194396494.png)

---

## 5. How It Works

Multiple advice types can cooperate around the exact same method call.

1. A method call matches a pointcut associated with several advice types
2. Before advice runs first if present
3. The real method body executes
4. AfterReturning runs on a normal result or AfterThrowing runs on a thrown exception
5. After advice always runs last regardless of the outcome

![Before advice running first the real method executing then either AfterReturning or AfterThrowing followed by After always running](../images/spring-boot-microservices-a-to-z-advice/1788010091790-814204187.png)

---

## 6. Architecture & Components

Each advice type maps to its own dedicated annotation covered individually later in this module.

- Before annotated methods running prior to the matched call
- After AfterReturning and AfterThrowing annotated methods running at different completion outcomes
- Around annotated methods wrapping the entire call using ProceedingJoinPoint
- The shared pointcut expression each advice type is attached to

| Advice Type | Runs When |
|---|---|
| Before | Right before the matched method executes |
| After | After the method completes regardless of outcome |
| AfterReturning | After the method returns normally |
| AfterThrowing | After the method throws an exception |
| Around | Wraps the entire call and controls whether it runs at all |

---

## 7. Setup & Configuration

No additional configuration beyond the AOP starter is needed to declare advice.

**java**

```java
@Aspect
@Component
public class ExampleAspect { @Before("execution(* com.example.service.*.*(..))") public void beforeExample() { log.info("Advice running before the method"); }
}
```

This minimal example shows the general shape every advice type follows even though each specific annotation is covered in its own topic later.

---

## 8. Basic Implementation

A single aspect can combine several advice types around the same pointcut.

**java**

```java
@Aspect
@Component
public class PaymentLoggingAspect { @Before("execution(* com.example.PaymentService.chargeCard(..))") public void beforeCharge() { log.info("Attempting to charge card"); } @AfterReturning("execution(* com.example.PaymentService.chargeCard(..))") public void afterSuccessfulCharge() { log.info("Card charged successfully"); } @AfterThrowing("execution(* com.example.PaymentService.chargeCard(..))") public void afterFailedCharge() { log.warn("Card charge failed"); }
}
```

Three separate advice methods each handle a different moment around the same payment operation.

---

## 9. Advanced Concepts

Choosing the right advice type for the job matters more than it might first appear.

### 9.1 Choosing The Right Advice Type

Before suits simple pre execution checks. Around suits scenarios needing to control or measure the entire call. AfterReturning and AfterThrowing suit outcome specific handling.

### 9.2 Accessing Results And Exceptions

AfterReturning can bind the actual returned value and AfterThrowing can bind the actual thrown exception directly as method parameters.

![Around advice wrapping code before and after a proceed call to the real method](../images/spring-boot-microservices-a-to-z-advice/1788010092357-62749260.png)

---

## 10. Practical / Real-World Usage

A payment method shows several advice types cooperating around one sensitive operation.

- Before advice logs that a charge is about to be attempted
- The real charge operation executes
- AfterReturning advice logs a successful charge
- AfterThrowing advice logs a failed charge attempt separately

![A chargeCard method with before logging real execution and separate AfterReturning and AfterThrowing logging](../images/spring-boot-microservices-a-to-z-advice/1788010092941-74590901.png)

---

## 11. Error Handling & Troubleshooting

Most advice related confusion comes from choosing the wrong advice type for a given need.

| Problem | Likely Cause | Fix |
|---|---|---|
| Advice needs to stop the method from running but cannot | Before advice was used which cannot prevent execution | Switch to Around advice which controls whether proceed is called |
| Advice needs the returned value but does not receive it | AfterReturning was declared without binding the returning parameter | Bind the returning attribute to a matching method parameter |
| Advice needs the thrown exception but does not receive it | AfterThrowing was declared without binding the throwing parameter | Bind the throwing attribute to a matching method parameter |
| Cleanup logic never runs on a failure path | After was replaced with AfterReturning which skips the exception case | Use After specifically when cleanup must run regardless of outcome |

> **Note**
> 
> Only Around advice can prevent a method from running or replace its result entirely. Every other advice type observes without controlling execution.

---

## 12. Testing Performance & Security

### Testing

Test each advice type independently by triggering a normal return and a thrown exception to confirm the correct advice fires in each case.

### Performance

Around advice carries slightly more overhead than simpler advice types since it wraps the entire invocation rather than a single point.

### Security

Before advice is the natural choice for a security check since it can prevent sensitive logic from ever running when combined with an exception thrown from the advice itself.

---

## 13. Best Practices

- Choose the narrowest advice type that satisfies the requirement
- Reserve Around advice for cases needing to control or wrap the call
- Bind returning and throwing parameters explicitly when advice needs that data
- Use After specifically for cleanup logic that must run regardless of outcome
- Keep each advice method focused on one clear responsibility

### Key Takeaway

1. Advice is the actual code that runs at a pointcut's selected join points
2. Five advice types cover before after afterReturning afterThrowing and around timing
3. Only Around advice can control or prevent the underlying method call
4. Choosing the right advice type depends on exactly what the concern needs to do

