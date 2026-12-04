# Custom Annotations

*Spring Boot & Microservices › Spring AOP*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-13-spring-aop/spring-boot-microservices-a-to-z-custom-annotations

*A custom annotation is a purpose built marker a project defines itself to drive precise annotation based pointcut matching for its own specific concern.*

![A custom annotation declared with runtime retention and a method target becoming a fully working marker](../images/spring-boot-microservices-a-to-z-custom-annotations/1788011124702-8179043.png)

---

## 1. What are Custom Annotations?

A custom annotation is defined using interface style syntax specifically for a project's own needs.

For a custom annotation to work with Spring AOP it must declare runtime retention so it remains visible for reflection at runtime.

It also typically restricts its target to methods since Spring AOP only supports method execution join points.

Once defined it can be referenced directly by the annotation designator covered in the previous topic.

> 💡 **Definition**
> 
> A custom annotation is a project defined marker with runtime retention and a method target used specifically to drive precise annotation based pointcut matching.

---

## 2. Why Custom Annotations Matter

An existing framework annotation like Transactional does not always exist for a project's own specific concern.

A custom annotation gives that concern its own clear self documenting name directly in the source code.

### What Custom Annotations Provide

- A precise self documenting marker for a project's own specific concern
- Freedom from relying on naming conventions or an unrelated existing annotation
- The ability to carry additional data through named elements
- A clean explicit opt in mechanism visible directly in source code

---

## 3. Analogy: A Purpose Built Internal Sticker Rather Than A Generic ID

Think of a custom annotation like a company specific badge sticker designed exactly for one internal purpose rather than trying to repurpose a generic government issued ID for it.

> 💡 **Analogy**
> 
> A generic government ID was never designed for a company's internal cafeteria access system. A purpose built sticker fits that exact internal need perfectly. A custom annotation plays that same purpose built role when an existing framework annotation does not truly fit a project's specific concern.

![A purpose built company badge sticker fitting an internal need exactly compared to a generic government issued ID](../images/spring-boot-microservices-a-to-z-custom-annotations/1788011125358-572043975.png)

---

## 4. Core Concepts

A few required pieces make a custom annotation usable with Spring AOP.

### 4.1 Interface Style Declaration

A custom annotation is declared using the special interface keyword syntax Java reserves for annotation types.

### 4.2 Runtime Retention

The Retention meta annotation must be set to runtime so the annotation remains visible for reflection based matching after compilation.

### 4.3 Method Target Restriction

The Target meta annotation typically restricts the custom annotation to methods matching what Spring AOP can intercept.

![Custom annotation pieces including interface style syntax runtime retention metadata target restriction and optional named elements](../images/spring-boot-microservices-a-to-z-custom-annotations/1788011126029-679107218.png)

---

## 5. How It Works

A custom annotation follows a short lifecycle from definition to runtime matching.

1. A custom annotation is defined with the necessary retention and target metadata
2. It is applied to whichever target methods need to opt into the concern
3. During proxy creation Spring checks each candidate method for that annotation
4. A method carrying the annotation gets matched by the associated pointcut
5. The matched advice applies exactly to those annotated methods going forward

![A custom annotation defined applied to a method and checked at runtime to decide whether matching advice applies](../images/spring-boot-microservices-a-to-z-custom-annotations/1788011126699-38209702.png)

---

## 6. Architecture & Components

A custom annotation typically works alongside the annotation pointcut designator covered in the previous topic.

- The custom annotation type itself with its retention and target metadata
- An annotation pointcut expression referencing the custom annotation by its fully qualified name
- Advice logic that may read annotation element values through reflection
- The target methods explicitly marked with the custom annotation

| Meta Annotation | Purpose |
|---|---|
| Retention | Controls whether the annotation survives into runtime for reflection |
| Target | Restricts which kinds of program elements can carry the annotation |

---

## 7. Setup & Configuration

Defining a custom annotation requires no dependency beyond the AOP setup earlier in this module.

**java**

```java
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target; @Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.METHOD)
public @interface Auditable { String action();
}
```

This custom Auditable annotation declares one required element called action that a method using it must supply a value for.

---

## 8. Basic Implementation

Applying the custom annotation and matching it through a pointcut ties everything together.

**java**

```java
@Auditable(action = "APPROVE")
public void approveExpense(Long expenseId) { expenseRepository.approve(expenseId);
}
```

**java**

```java
@Aspect
@Component
public class AuditAspect { @Before("@annotation(auditable)") public void logAuditableAction(JoinPoint joinPoint, Auditable auditable) { log.info("Auditable action {} triggered on {}", auditable.action(), joinPoint.getSignature()); }
}
```

Binding the annotation itself as an advice parameter gives direct access to its action element value.

---

## 9. Advanced Concepts

Named annotation elements let a single custom annotation drive varied behavior across different methods.

### 9.1 Reading Element Values Inside Advice

Binding the annotation instance directly as a parameter gives advice full access to whatever values a specific usage of the annotation carries.

### 9.2 Common Real World Patterns

Custom annotations like a rate limiting marker or a retry marker follow this same exact pattern each carrying its own specific elements relevant to that concern.

![An annotation carrying a named element read by advice to produce varying behavior per annotation usage](../images/spring-boot-microservices-a-to-z-custom-annotations/1788011127263-775771902.png)

---

## 10. Practical / Real-World Usage

An audit aspect reading a custom annotation's action element shows this pattern in a realistic scenario.

- approveExpense is marked Auditable with an action of APPROVE
- rejectExpense is marked Auditable with an action of REJECT
- The shared audit aspect reads that specific action value from each annotated method
- Each method produces a distinctly labeled audit entry despite sharing one aspect

![An audit aspect reading distinct action values from two differently annotated methods to produce distinct log entries](../images/spring-boot-microservices-a-to-z-custom-annotations/1788011127865-683881566.png)

---

## 11. Error Handling & Troubleshooting

Most custom annotation problems come from missing metadata or an incorrect binding.

| Problem | Likely Cause | Fix |
|---|---|---|
| A custom annotation is never detected at runtime | Retention was left at its default rather than set to runtime | Explicitly set Retention to runtime on the custom annotation |
| The custom annotation cannot be applied to a method | Target was configured to only allow a different element type | Include method in the Target element type list |
| Advice cannot read the annotation's element values | The annotation type was never bound as an advice parameter | Bind the annotation instance directly as a typed advice parameter |
| A required element causes a compile error when applying the annotation | The element has no default value and was not supplied | Either supply a value everywhere the annotation is used or give the element a default |

> **Note**
> 
> Runtime retention is mandatory for any custom annotation meant to drive AOP matching. Without it the annotation disappears after compilation and Spring AOP never sees it.

---

## 12. Testing Performance & Security

### Testing

Test that a method carrying the custom annotation triggers the associated advice and that a nearly identical unmarked method does not.

### Performance

Reading a custom annotation's element values through reflection during advice execution adds negligible overhead for typical usage.

### Security

A custom security annotation gives reviewers an immediately visible marker showing exactly which methods a security aspect protects.

---

## 13. Best Practices

- Always set runtime retention on a custom annotation meant for AOP matching
- Restrict the target to method unless a genuine need for broader application exists
- Give named elements sensible defaults where reasonable to reduce boilerplate at each usage
- Name a custom annotation clearly after the concern it represents
- Bind the annotation instance directly in advice when its element values are needed

### Key Takeaway

1. A custom annotation is a project defined marker built specifically for AOP matching
2. Runtime retention and a method target are required for it to work with Spring AOP
3. Named elements let one custom annotation carry different data at each usage
4. Binding the annotation directly in advice exposes those element values to advice logic

