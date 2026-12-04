# Weaving

*Spring Boot & Microservices › Spring AOP*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-13-spring-aop/spring-boot-microservices-a-to-z-weaving

*Weaving is the process that links an aspect's advice to a target class to produce the actual advised object at some specific point in time.*

![A target class and an aspect definition combined through weaving to produce an advised object](../images/spring-boot-microservices-a-to-z-weaving/1788010309872-308776945.png)

---

## 1. What is Weaving?

Weaving is the technical process that combines an aspect with a target class to produce the final advised object.

This process can happen at three different points depending on the AOP implementation. Compile time load time or runtime.

Spring AOP specifically performs runtime weaving by generating a proxy when a bean is created.

Full AspectJ can additionally perform compile time or load time weaving offering deeper capabilities at the cost of extra tooling.

> 💡 **Definition**
> 
> Weaving is the process linking an aspect's advice to a target class producing the advised object either at compile time load time or runtime.

---

## 2. Why Weaving Matters

Understanding when weaving happens explains a lot about what a given AOP implementation can and cannot do.

It also explains why Spring AOP has the specific limitations such as method execution only join points.

### What Understanding Weaving Timing Provides

- Clarity on why Spring AOP is limited to method execution join points
- An understanding of the tradeoffs between simplicity and capability
- The vocabulary needed to compare Spring AOP against full AspectJ accurately
- Insight into why Spring's runtime weaving needs no special build tooling

---

## 3. Analogy: Different Points In Production Where A Security Tag Gets Attached

Think of weaving like the different points in a garment's production where a security tag could be attached to the exact same garment.

> 💡 **Analogy**
> 
> A factory could weave a security thread directly into the fabric during manufacturing. A warehouse could sew a tag on before shipping. A store register could simply clip a tag on at checkout. All three attach the same kind of protection at three completely different points in the garment's journey. Weaving in AOP works the exact same way happening at different points depending on the implementation chosen.

![A security tag attached to the same garment at three different points: the factory the warehouse and the store register](../images/spring-boot-microservices-a-to-z-weaving/1788010310456-679006350.png)

---

## 4. Core Concepts

Three distinct timing options exist across the broader AOP ecosystem.

### 4.1 Compile Time Weaving

This happens during compilation itself modifying bytecode as classes are compiled and requiring a special AspectJ compiler.

### 4.2 Load Time Weaving

This happens when a class is loaded by the JVM using a Java agent to modify bytecode at load time.

### 4.3 Runtime Weaving

This happens when Spring creates a bean generating a proxy rather than modifying the target class's bytecode at all.

![Three weaving times: compile time weaving load time weaving and runtime weaving](../images/spring-boot-microservices-a-to-z-weaving/1788010311040-317611063.png)

---

## 5. How It Works

Each weaving time attaches advice at a different point in a class's lifecycle.

1. Compile time weaving modifies bytecode directly during the compilation step
2. Load time weaving modifies bytecode as the JVM loads a class using a Java agent
3. Runtime weaving in Spring happens during bean creation rather than touching bytecode
4. Spring instead wraps the bean in a generated proxy at this point
5. The proxy becomes the actual advised object used throughout the application

![Compile time load time and runtime weaving each modifying or wrapping a class at a different point](../images/spring-boot-microservices-a-to-z-weaving/1788010311676-794833329.png)

---

## 6. Architecture & Components

Spring's choice of runtime weaving connects directly to everything about proxies and targets.

- The target class weaving ultimately applies advice to
- The aspect definitions describing what advice should apply
- Spring's proxy generation machinery performing the actual runtime weaving
- No bytecode modification step involved anywhere in Spring's approach

| Weaving Time | Mechanism | Requires |
|---|---|---|
| Compile time | Bytecode modified during compilation | A special AspectJ compiler |
| Load time | Bytecode modified during class loading | A Java agent |
| Runtime | Proxy generated at bean creation | No special build tooling |

---

## 7. Setup & Configuration

Spring's runtime weaving needs nothing beyond the standard AOP configuration earlier in this module.

**java**

```java
@Configuration
@EnableAspectJAutoProxy
public class AopConfig {
}
```

No compiler plugin and no Java agent is needed for this style of weaving which is one of Spring AOP's main practical advantages.

---

## 8. Basic Implementation

Weaving happens invisibly whenever a matching bean is created during application startup.

**java**

```java
@Aspect
@Component
public class ExampleAspect { @Before("execution(* com.example.service.*.*(..))") public void beforeExample() { log.info("Advice woven into this method's execution"); }
}
```

No explicit weaving step appears in application code. Spring performs it automatically during the normal bean creation lifecycle.

---

## 9. Advanced Concepts

Each weaving time carries a distinct tradeoff worth understanding.

### 9.1 Why Spring Chose Runtime Weaving

Runtime weaving needs no special compiler and no Java agent making it far simpler to adopt in a typical Spring Boot project.

### 9.2 The Tradeoff Against Full AspectJ

Compile time and load time weaving support a richer set of join points such as field access at the cost of extra tooling complexity that runtime weaving avoids entirely.

![Spring's runtime weaving choice avoiding a special build tool or Java agent for a simpler overall setup](../images/spring-boot-microservices-a-to-z-weaving/1788010312255-647338420.png)

---

## 10. Practical / Real-World Usage

A typical Spring Boot application performs runtime weaving automatically without any developer involvement.

- The Spring application context starts up
- An OrderService bean matching an aspect's pointcut is created
- Runtime weaving applies producing an advised proxy in place of the raw bean
- That advised bean is ready and injected wherever OrderService is needed

![A Spring Boot application starting creating a bean applying runtime weaving and producing an advised bean ready for use](../images/spring-boot-microservices-a-to-z-weaving/1788010312821-197673960.png)

---

## 11. Error Handling & Troubleshooting

Most weaving related confusion comes from expecting compile time or load time capabilities from runtime weaving.

| Problem | Likely Cause | Fix |
|---|---|---|
| A field access join point never triggers advice | Runtime weaving in Spring AOP cannot reach field access join points at all | Use full AspectJ compile time or load time weaving if this capability is needed |
| Advice appears to apply inconsistently across environments | A mix of runtime and load time weaving was configured accidentally | Standardize on one weaving strategy across the whole project |
| A team expects weaving errors at compile time | Runtime weaving only surfaces problems when a bean is created | Test bean creation early such as through a Spring context loading test |
| Setup feels unexpectedly complex for a simple aspect | Load time or compile time weaving was chosen when runtime weaving would suffice | Default to Spring's simpler runtime weaving unless a specific need requires more |

> **Note**
> 
> Spring AOP's runtime weaving is the right default for nearly every application. Reach for full AspectJ weaving only when a genuine need for its richer join point model exists.

---

## 12. Testing Performance & Security

### Testing

Test that a bean expected to be advised receives its advice by loading the real Spring application context in a test.

### Performance

Runtime weaving adds a small one time cost during application startup while compile time weaving pays that cost earlier during the build.

### Security

Weaving timing has no direct security implication on its own beyond the broader proxy and target considerations.

---

## 13. Best Practices

- Default to Spring's runtime weaving unless a specific need requires more
- Reach for compile time or load time weaving only when field or constructor join points are required
- Test bean creation directly to catch weaving related surprises early
- Standardize on one weaving strategy consistently across a project
- Document clearly which weaving strategy a project uses for new team members

### Key Takeaway

1. Weaving links an aspect's advice to a target class to produce an advised object
2. It can happen at compile time load time or runtime depending on the implementation
3. Spring AOP performs runtime weaving through generated proxies at bean creation
4. Runtime weaving trades some capability for a much simpler setup

