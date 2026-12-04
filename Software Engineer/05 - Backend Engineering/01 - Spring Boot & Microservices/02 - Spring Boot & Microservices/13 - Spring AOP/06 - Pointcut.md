# Pointcut

*Spring Boot & Microservices › Spring AOP*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-13-spring-aop/spring-boot-microservices-a-to-z-pointcut

*A pointcut is the expression that filters every candidate join point down to only the specific ones an aspect should apply to.*

![Every candidate join point filtered through a pointcut expression down to only the matched join points](../images/spring-boot-microservices-a-to-z-pointcut/1788010013683-300021743.png)

---

## 1. What is a Pointcut?

A pointcut is a predicate that decides which join points a piece of advice should run at.

In Spring since every join point is a method execution a pointcut is essentially a rule selecting which methods qualify.

A pointcut can be written inline directly on an advice annotation or declared separately as a named reusable pointcut.

This is the piece that decides which of the earlier topic's doorways gets a checkpoint installed.

> 💡 **Definition**
> 
> A pointcut is a predicate expression selecting which join points a specific piece of advice should apply to out of every candidate join point in the application.

---

## 2. Why Pointcut Matters

Without pointcuts an aspect would have no way to target its behavior at exactly the right methods.

A well written pointcut keeps an aspect's reach precise rather than accidentally too broad or too narrow.

### What Pointcuts Provide

- Precise targeting of exactly which methods an aspect applies to
- Reusability through named pointcuts shared across several advice methods
- A declarative way to express targeting rules rather than manual checks in code
- The ability to combine several conditions into one more specific selection

---

## 3. Analogy: The Rule Deciding Which Doorways Get A Checkpoint

Think of a pointcut like the actual security rule that decides which of a building's many doorways receive a checkpoint.

> 💡 **Analogy**
> 
> A building has many doorways but only a security policy decides which specific ones need a checkpoint installed. That policy is the pointcut. The doorways themselves from the earlier topic are just candidates until this rule selects the ones that matter.

![A security rule selecting only certain doorways out of every doorway in the building to receive a checkpoint](../images/spring-boot-microservices-a-to-z-pointcut/1788010014341-886933889.png)

---

## 4. Core Concepts

A pointcut is expressed through a small but expressive language.

### 4.1 A Predicate Over Join Points

At its core a pointcut is simply a true or false test applied to each candidate join point.

### 4.2 Named Reusable Pointcuts

A pointcut declared with its own Pointcut annotation and method can be referenced by name across several different advice methods.

### 4.3 The execution Designator

execution is the most common pointcut designator and it matches method executions based on their signature which is covered in full depth later in this module.

![A pointcut acting as a predicate over join points supporting named reusable pointcuts and the execution designator](../images/spring-boot-microservices-a-to-z-pointcut/1788010015037-851709063.png)

---

## 5. How It Works

Every candidate join point is checked against a pointcut expression before advice ever runs.

1. A candidate join point such as a method call is identified
2. The relevant pointcut expression is evaluated against that join point
3. A matching expression means the associated advice applies at this join point
4. A non matching expression means the advice is skipped entirely for this call
5. This evaluation happens once during proxy creation rather than repeatedly at runtime

![A candidate join point evaluated against a pointcut expression to decide whether advice applies or is skipped](../images/spring-boot-microservices-a-to-z-pointcut/1788010015734-58654214.png)

---

## 6. Architecture & Components

A pointcut fits directly into the aspect structure earlier in this module.

- A pointcut expression written inline or as a named declaration
- The Pointcut annotation marking a method as a named pointcut definition
- Advice annotations referencing either an inline expression or a named pointcut
- Pointcut designators like execution controlling how matching works

| Style | Example |
|---|---|
| Inline pointcut | Before with the expression written directly on the annotation |
| Named pointcut | A separate Pointcut annotated method referenced by name |
| Reused across advice | Several advice methods sharing one named pointcut definition |

---

## 7. Setup & Configuration

No special configuration beyond the AOP starter is needed to declare a pointcut.

**java**

```java
@Aspect
@Component
public class ServiceAspect { @Pointcut("execution(* com.example.service.*.*(..))") public void serviceLayer() { }
}
```

This empty method serves only as a named anchor for the pointcut expression it declares.

---

## 8. Basic Implementation

Referencing a named pointcut by its method name keeps advice declarations short and reusable.

**java**

```java
@Before("serviceLayer()")
public void logBeforeServiceCall(JoinPoint joinPoint) { log.info("Entering {}", joinPoint.getSignature());
}
```

serviceLayer here refers directly to the named pointcut declared in the previous example rather than repeating the raw expression.

---

## 9. Advanced Concepts

Pointcut expressions can be combined using logical operators for more specific targeting.

### 9.1 Combining Pointcuts

**java**

```java
@Pointcut("serviceLayer() && publicMethods()")
public void publicServiceMethods() {
}
```

### 9.2 Sharing One Pointcut Across Several Advice Methods

A single named pointcut can back before after and around advice all at once avoiding duplication of the same targeting expression.

![Two separate named pointcuts combined with a logical AND to produce a narrower combined selection](../images/spring-boot-microservices-a-to-z-pointcut/1788010016576-821647409.png)

---

## 10. Practical / Real-World Usage

A shared named pointcut commonly backs several unrelated aspects at once.

- One serviceLayer pointcut is declared once for the entire service package
- A logging aspect's before advice reuses that same pointcut
- An audit aspect's after advice reuses the exact same pointcut
- A timing aspect's around advice reuses it too without redefining the expression

![One named pointcut reused across logging audit and timing advice methods](../images/spring-boot-microservices-a-to-z-pointcut/1788010017593-250650837.png)

---

## 11. Error Handling & Troubleshooting

Most pointcut related problems come from an expression that does not match what a developer expects.

| Problem | Likely Cause | Fix |
|---|---|---|
| Advice never applies anywhere | The pointcut expression's package or method pattern does not match reality | Verify the exact package and method signature the expression targets |
| A named pointcut body accidentally contains real logic | The method backing Pointcut was expected to be empty but was not | Keep the pointcut method body empty since it only serves as an anchor |
| A combined pointcut matches nothing | The AND combination is stricter than the developer intended | Reconsider whether AND or OR better expresses the intended targeting |
| Two teams duplicate nearly identical pointcut expressions | No shared named pointcut was established for common targeting needs | Extract a shared named pointcut other aspects can reference |

> **Note**
> 
> Keep a named pointcut's backing method body empty. It exists purely as a named anchor for the expression not as real executable logic.

---

## 12. Testing Performance & Security

### Testing

Test that a pointcut expression matches the intended methods and correctly excludes methods it should not touch.

### Performance

Pointcut matching happens once during proxy creation rather than on every single method call which keeps runtime overhead minimal.

### Security

A precise pointcut for a security aspect avoids accidentally leaving sensitive methods unprotected due to an overly narrow expression.

---

## 13. Best Practices

- Prefer named reusable pointcuts over repeating the same inline expression
- Write pointcut expressions as precisely as the actual targeting need requires
- Combine pointcuts deliberately with clear logical operators rather than one sprawling expression
- Keep a named pointcut's backing method body empty
- Test pointcut matching directly against representative method signatures

### Key Takeaway

1. A pointcut is a predicate that selects which join points advice applies to
2. Named pointcuts can be shared across several advice methods
3. Pointcuts can be combined with logical operators for more precise targeting
4. Matching happens once during proxy creation rather than repeatedly at runtime

