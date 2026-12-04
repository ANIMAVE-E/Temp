# @Aspect

*Spring Boot & Microservices › Spring AOP*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-13-spring-aop/spring-boot-microservices-a-to-z-aspect-m13

*The Aspect annotation marks a class as containing advice but it must be paired with a stereotype annotation like Component to become an active Spring bean.*

![A plain Java class marked with Aspect and Component annotations together becoming a fully functioning aspect bean](../images/spring-boot-microservices-a-to-z-aspect-m13/1788010393280-31409194.png)

---

## 1. What is @Aspect?

The Aspect annotation comes from the AspectJ annotation package which Spring AOP reuses directly.

By itself this annotation only marks a class as an aspect definition. It does not register that class as a Spring bean.

A class marked with Aspect must also carry Component or another stereotype annotation to be picked up by component scanning.

This two annotation requirement is one of the most common early mistakes when writing a first aspect.

> 💡 **Definition**
> 
> The Aspect annotation marks a class as containing advice definitions but requires a separate stereotype annotation like Component to be registered as a Spring bean.

---

## 2. Why @Aspect Matters

This annotation is the concrete entry point every aspect covered earlier in this module uses in real code.

Understanding its exact behavior avoids the frustrating experience of writing an aspect that silently never activates.

### What @Aspect Provides

- A clear marker identifying a class as containing advice definitions
- Compatibility with familiar AspectJ style annotation syntax
- A natural home for pointcut and advice method declarations
- Integration with Spring's proxy creation machinery once properly registered

---

## 3. Analogy: A Crew Uniform That Still Requires Being Hired

Think of the Aspect annotation like an inspection crew uniform that marks someone as belonging to that crew but does not by itself get them any actual assignments.

> 💡 **Analogy**
> 
> Wearing the uniform alone does not put someone on the schedule. They also need to be hired onto the crew's payroll before real inspection duties get assigned. The Aspect annotation plays that same uniform role while Component plays the role of being hired.

![A person wearing an inspection crew uniform who still needs to be hired before receiving real duties](../images/spring-boot-microservices-a-to-z-aspect-m13/1788010393872-425570162.png)

---

## 4. Core Concepts

A short set of facts covers what this annotation does and does not do.

### 4.1 It Only Marks A Class

By itself Aspect does not register the class as a bean or trigger any Spring lifecycle behavior at all.

### 4.2 It Requires Component

A companion stereotype annotation is what registers the class as a bean so component scanning can discover it.

### 4.3 Its AspectJ Origin

This annotation comes directly from the AspectJ project's own annotation package rather than being a Spring specific invention.

![The Aspect annotation originating from the AspectJ annotation package and being reused directly by Spring AOP](../images/spring-boot-microservices-a-to-z-aspect-m13/1788010394438-114328441.png)

---

## 5. How It Works

Both annotations need to be present for an aspect to take effect.

1. Spring performs component scanning across the application
2. A class needs Component or an equivalent stereotype to be registered as a bean at all
3. A registered bean additionally marked Aspect is considered during proxy creation
4. Its pointcuts and advice are applied to any matching target beans
5. A class marked only Aspect without a stereotype annotation is simply ignored entirely

![Component scanning checking for both Component and Aspect before registering and applying an aspect or ignoring the class entirely](../images/spring-boot-microservices-a-to-z-aspect-m13/1788010395159-438613535.png)

---

## 6. Architecture & Components

This annotation ties together several ideas separately in this module.

- The Aspect annotation marking a class's role
- Component or another stereotype registering it as an actual bean
- Pointcut and advice annotations declared as methods inside the class
- Spring's proxy creation machinery discovering and applying registered aspects

| Annotation | Role |
|---|---|
| Aspect | Marks the class as containing advice definitions |
| Component | Registers the class as a Spring bean |
| Both together | Produces a fully functioning active aspect |

---

## 7. Setup & Configuration

The AOP starter dependency earlier in this module brings in everything needed to use this annotation.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-aop</artifactId>
</dependency>
```

No further dependency is required specifically for the Aspect annotation itself.

---

## 8. Basic Implementation

Both annotations always appear together on a working aspect class.

**java**

```java
@Aspect
@Component
public class AuditAspect { @Before("execution(* com.example.service.*.approve*(..))") public void auditApproval() { log.info("An approval action just occurred"); }
}
```

Both annotations must appear here together for this class to function as an active aspect.

---

## 9. Advanced Concepts

Two subtler issues commonly appear once a codebase has several aspects.

### 9.1 The Missing Component Mistake

A very common bug is applying Aspect but forgetting Component causing the class to silently never activate with no error message at all.

### 9.2 Ordering With Order

When several aspect classes apply to the same target the Order annotation controls their relative execution sequence.

![Several aspects applying to the same method with an Order annotation producing a deterministic execution sequence](../images/spring-boot-microservices-a-to-z-aspect-m13/1788010395822-601710792.png)

---

## 10. Practical / Real-World Usage

Writing a new aspect class in a real project always follows this same short recipe.

- A new AuditAspect class is created in the project
- Both Aspect and Component are applied to the class
- Spring's component scan discovers it as a bean during startup
- The declared advice becomes active and advises matching methods automatically

![An AuditAspect file with both annotations applied becoming active inside the Spring application context](../images/spring-boot-microservices-a-to-z-aspect-m13/1788010396456-43520436.png)

---

## 11. Error Handling & Troubleshooting

Most problems with this annotation come from the missing Component mistake described above.

| Problem | Likely Cause | Fix |
|---|---|---|
| An aspect never activates with no error at all | Component or an equivalent stereotype was never added | Add Component alongside Aspect on the class |
| Two aspects run in an unpredictable order | No explicit ordering was declared between them | Apply the Order annotation to control execution sequence |
| A team assumes Aspect alone is enough | The two annotation requirement was never documented clearly | Document this requirement explicitly for new team members |
| An aspect class is found but its advice never triggers | The pointcut expression itself does not match the intended methods | Verify the pointcut expression separately from the registration issue |

> **Note**
> 
> Applying Aspect without Component is a completely silent failure. Spring gives no warning or error when this happens which makes it especially easy to miss.

---

## 12. Testing Performance & Security

### Testing

Test that an aspect class is registered as a bean by loading the real Spring application context rather than only unit testing its logic in isolation.

### Performance

Registering an aspect class as a bean carries the same negligible cost as registering any other Spring component.

### Security

A silently unregistered security aspect is a genuine risk since the missing check gives no error signal at all.

---

## 13. Best Practices

- Always pair Aspect with Component or an equivalent stereotype annotation
- Load the real Spring application context in tests to catch a missing registration
- Use Order explicitly whenever several aspects apply to the same target
- Document this two annotation requirement for new team members
- Double check registration first whenever an aspect appears to silently do nothing

### Key Takeaway

1. Aspect marks a class as containing advice but does not register it as a bean
2. Component or an equivalent stereotype is required for the aspect to activate
3. This annotation originates from the AspectJ annotation package
4. A missing Component annotation is a completely silent and common mistake

