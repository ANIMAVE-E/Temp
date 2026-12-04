# Custom Annotations

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-custom-annotations-m39

*A custom annotation declares application specific metadata that reflection or AOP can read to trigger cross cutting behavior without touching business logic directly.*

![A method carrying a custom annotation read through reflection or AOP triggering a cross cutting concern](../images/spring-boot-microservices-a-to-z-custom-annotations-m39/1788508452591-289024506.png)

---

## 1. What is a Custom Annotation?

A custom annotation is a user defined interface marked with meta annotations that describe how it can be used.

It carries no behavior on its own until something reads it through reflection or intercepts it through AOP.

Once processed it can trigger logging security checks or any other cross cutting concern declaratively.

> 💡 **Definition**
> 
> A custom annotation is a user defined marker built from meta annotations like Target and Retention. On its own it carries no logic and simply attaches metadata to a class method or field. Something else such as a reflection based scanner or an AOP aspect reads that metadata at runtime and turns it into actual behavior.

---

## 2. Why Custom Annotations Matter

Cross cutting concerns like logging or authorization checks otherwise get copied into every method that needs them.

A custom annotation expresses that intent declaratively in one line while the actual logic lives in exactly one place.

### What Custom Annotations Enable

- Declarative cross cutting behavior applied with a single line on any method
- Self documenting code where the annotation name states the intent clearly
- Centralized logic for a concern instead of scattered duplicated implementations
- Composed stereotype annotations bundling several existing annotations into one

---

## 3. Analogy: The Custom Rubber Stamp

A company invents its own rubber stamp meaning something specific and stamping a document with it triggers a defined workflow.

> 💡 **Analogy**
> 
> A company creates its own custom rubber stamp reading urgent handle within twenty four hours. Stamping a document with it does not process anything by itself but every clerk in the office knows exactly what workflow to follow the moment they see it. A custom annotation behaves the same way inside code. It marks intent clearly and something else in the system reacts to that mark consistently.

![A company creating a custom rubber stamp that triggers a specific workflow once applied to a document](../images/spring-boot-microservices-a-to-z-custom-annotations-m39/1788508453959-792030614.png)

---

## 4. Core Concepts

Custom annotations rest on meta annotations describing their shape plus a way for something to read them at runtime.

### 4.1 Meta Annotations And Composed Annotations

Target and Retention describe where an annotation can apply and how long it survives while a composed annotation bundles several existing ones together.

### 4.2 Processing Via Reflection Or AOP

A runtime retained annotation can be inspected directly through reflection or intercepted transparently through an AOP aspect.

![A custom annotation built from meta annotations or composed from several annotations both ending up readable at runtime](../images/spring-boot-microservices-a-to-z-custom-annotations-m39/1788508454809-519500378.png)

---

## 5. How It Works

An annotation only becomes useful once its retention policy lets something read it after compilation.

1. The annotation is declared with runtime retention so it survives into the running application
2. It is applied to a target method or class
3. Either reflection inspects it directly or an AOP aspect intercepts calls to annotated methods
4. The matching behavior executes based on what the annotation and its attributes describe

![A runtime retained annotation applied to a method and processed through either reflection or an aspect to execute matching behavior](../images/spring-boot-microservices-a-to-z-custom-annotations-m39/1788508455528-891259988.png)

---

## 6. Architecture & Components

A handful of meta annotations control exactly how a custom annotation behaves.

- Target restricting which element types the annotation can be placed on
- Retention controlling whether the annotation survives to runtime or only exists in source or class files
- Documented including the annotation in generated API documentation
- Inherited allowing a subclass to inherit an annotation placed on its superclass

| Meta Annotation | Purpose |
|---|---|
| @Target | Restricts where the annotation can be applied |
| @Retention | Controls how long the annotation survives after compilation |
| @Documented | Includes the annotation in generated documentation |
| @Inherited | Lets a subclass inherit an annotation from its superclass |

---

## 7. Setup & Configuration

A custom annotation intended for AOP interception needs runtime retention and a method level target.

**java**

```java
@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
public @interface LogExecutionTime {
}
```

This bare annotation carries no logic yet but can now be placed on any method intended for timing.

---

## 8. Basic Implementation

An AOP aspect gives the annotation its actual behavior by intercepting every method carrying it.

**java**

```java
@Aspect
@Component
public class LogExecutionTimeAspect {

    @Around("@annotation(LogExecutionTime)")
    public Object logTime(ProceedingJoinPoint joinPoint) throws Throwable {
        long start = System.currentTimeMillis();
        Object result = joinPoint.proceed();
        long duration = System.currentTimeMillis() - start;
        System.out.println(joinPoint.getSignature() + " took " + duration + "ms");
        return result;
    }
}
```

Any method annotated LogExecutionTime now gets its duration measured automatically with zero code repeated inside the method itself.

---

## 9. Advanced Concepts

Custom annotations can also compose existing Spring annotations into one convenient stereotype.

### 9.1 Composed Stereotype Annotations

A single custom annotation can bundle Service and Transactional together enforcing a consistent convention across an entire module.

### 9.2 Reading Annotation Attributes

AnnotatedElementUtils reads attribute values off a custom annotation letting an aspect or scanner adjust behavior based on those values.

![A service annotation and a transactional annotation composed together into one custom annotation applied consistently](../images/spring-boot-microservices-a-to-z-custom-annotations-m39/1788508456308-541860570.png)

---

## 10. Practical / Real-World Usage

Custom annotations commonly express cross cutting policy decisions declaratively across a codebase.

- LogExecutionTime measuring and logging how long an annotated method takes to run
- RequiresPermission checking authorization before an annotated method executes
- Idempotent marking an endpoint that safely tolerates duplicate requests
- A composed stereotype annotation enforcing consistent service layer conventions

![An application using LogExecutionTime RequiresPermission and Idempotent annotations all processed through one AOP aspect layer](../images/spring-boot-microservices-a-to-z-custom-annotations-m39/1788508456945-775496084.png)

---

## 11. Error Handling & Troubleshooting

Most custom annotation bugs come from a retention mismatch or an AOP proxy limitation.

| Problem | Likely Cause | Fix |
|---|---|---|
| An annotation seems completely ignored at runtime | It was declared with source or class retention instead of runtime | Set Retention to RUNTIME so it survives for reflection or AOP to read |
| A custom annotation has no effect when called from within the same class | AOP proxies only intercept calls arriving from outside the bean | Call the annotated method through an injected bean reference rather than self invocation |
| The annotation can be placed somewhere unintended | Target was left too broad or omitted entirely | Restrict Target explicitly to the exact element types the annotation supports |
| An aspect throws a class cast exception on the annotation | The wrong annotation type was referenced in the pointcut expression | Confirm the pointcut expression references the exact custom annotation class |

> **Note**
> 
> AOP based custom annotations rely on Spring's proxy mechanism. A method calling another annotated method on itself bypasses the proxy entirely and the annotation's behavior never triggers for that internal call.

---

## 12. Testing Performance & Security

### Testing

Test that an annotated method's cross cutting behavior triggers correctly when called from outside the bean through a real Spring context.

### Performance

AOP interception adds a small consistent overhead per call which stays negligible for most cross cutting concerns like logging.

### Security

Treat an authorization related custom annotation as security critical code and test its failure paths as carefully as the success path.

---

## 13. Best Practices

- Always set runtime retention for any annotation meant to be read by reflection or AOP
- Restrict Target explicitly to avoid an annotation being applied somewhere it makes no sense
- Keep the actual logic in one aspect or processor rather than scattering it
- Name a custom annotation clearly enough that its purpose is obvious without documentation
- Remember AOP proxies only intercept external calls when designing annotation driven behavior

### Key Takeaway

1. A custom annotation is inert metadata until reflection or AOP gives it real behavior
2. Meta annotations like Target and Retention control where and how long it applies
3. AOP aspects commonly turn a custom annotation into declarative cross cutting behavior
4. Composed stereotype annotations bundle several existing annotations into one consistent convention

