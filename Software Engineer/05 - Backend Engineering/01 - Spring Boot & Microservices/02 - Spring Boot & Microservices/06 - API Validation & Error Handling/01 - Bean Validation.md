# Bean Validation

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-bean-validation

*Bean Validation is the Jakarta standard for declaring validation rules directly on Java class fields using annotations. It is what powers request validation across Spring Boot applications.*

![Bean Validation as the Jakarta Validation spec implemented by Hibernate Validator](../images/spring-boot-microservices-a-to-z-bean-validation/1787222099765-357712458.png)

---

## 1. What is Bean Validation?

Bean Validation is a Java specification and part of Jakarta EE. It defines a standard set of annotations for declaring constraints on object fields such as requiring a value to be non blank or within a numeric range.

Spring Boot uses Hibernate Validator the reference implementation of Bean Validation to enforce these constraints whenever validation is triggered. This most commonly happens through @Valid on a controller parameter.

Bean Validation is not tied to any single layer. The same annotations and validator engine work on DTOs entities and plain Java objects wherever validation is needed.

> 💡 **Definition**
> 
> Bean Validation is a Java standard for declaring field level validation constraints through annotations. It is enforced by a validator implementation like Hibernate Validator.

---

## 2. Why Bean Validation Matters

Without a shared standard every team invents its own ad hoc validation logic. It ends up scattered across services and controllers hard to reuse and easy to get inconsistent.

### What Bean Validation gives you

- A declarative self documenting way to express validation rules
- A single standard shared across the whole Java ecosystem
- Integration built directly into Spring MVC through @Valid
- Reusable constraints across DTOs entities and plain objects
- The ability to write custom constraints when built in ones are not enough

---

## 3. Analogy: The Airport Security Checkpoint

Think of Bean Validation like an airport security checkpoint. Every passenger goes through the same standard checklist. Only those who pass every check are allowed to board.

> 💡 **Analogy**
> 
> The checklist is the set of constraint annotations. The checkpoint staff is the validator engine checking every rule before anything proceeds further.

![Bean Validation analogy as an airport security checkpoint verifying a checklist before boarding](../images/spring-boot-microservices-a-to-z-bean-validation/1787222100432-942429836.png)

---

## 4. Core Concepts

A wide set of built in constraint annotations covers most everyday validation needs.

- NotNull and NotBlank ensure a value is present
- Size restricts string length or collection size
- Pattern validates a string against a regular expression
- Custom constraints handle rules the built in annotations cannot express

![Bean Validation core annotations NotNull Size Pattern custom constraints](../images/spring-boot-microservices-a-to-z-bean-validation/1787222101135-381324744.png)

---

## 5. How It Works

Validation is typically triggered by @Valid in Spring MVC. The validator engine then walks every constrained field on the object and evaluates each annotation's rule against the field's actual value.

Every rule that fails produces a ConstraintViolation. All violations are collected together so a caller sees every validation problem at once rather than one at a time.

![Object with constraints checked by the validator engine collecting violations](../images/spring-boot-microservices-a-to-z-bean-validation/1787222101814-631859921.png)

---

## 6. Architecture & Components

Bean Validation is a specification. Hibernate Validator is the concrete implementation Spring Boot uses by default when the validation starter is on the classpath.

- Jakarta Validation API defines the standard annotations and interfaces
- Hibernate Validator implements that specification in Spring Boot
- Validator interface exposes methods to trigger validation programmatically
- ConstraintViolation represents one failed rule with its error message

---

## 7. Setup & Configuration

The validation starter brings Hibernate Validator onto the classpath.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

---

## 8. Basic Implementation

Standard constraint annotations applied to a DTO and triggered through @Valid.

**java**

```java
public class RegisterRequestDTO { @NotBlank @Size(min = 3, max = 30) private String username; @NotBlank @Pattern(regexp = ".+@.+\\..+") private String email; // getters and setters
} @PostMapping("/register")
public ResponseEntity<Void> register(@Valid @RequestBody RegisterRequestDTO request) { userService.register(request); return ResponseEntity.ok().build();
}
```

---

## 9. Advanced Concepts

When built in constraints are not enough a custom annotation paired with a ConstraintValidator implementation lets you express arbitrary business rules such as verifying a username is not already taken.

Validation groups let a single DTO apply different rule subsets for different operations. Cross field validation checking one field against another is possible through a class level custom constraint.

![Custom annotation with a ConstraintValidator enforcing a custom rule](../images/spring-boot-microservices-a-to-z-bean-validation/1787222102877-281769220.png)

---

## 10. Practical / Real-World Usage

A registration form is a natural real world example. Every field gets validated by Bean Validation before the new user is ever persisted to the database.

![Registration form validated before being stored in the database](../images/spring-boot-microservices-a-to-z-bean-validation/1787222104199-697238846.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Validation not triggered at all | Missing Valid annotation on the controller parameter | Add @Valid immediately before the RequestBody parameter |
| Custom constraint never runs | ConstraintValidator not correctly linked to the annotation | Verify the annotation references the validator class correctly |
| Only one error shown at a time | Fail fast mode enabled instead of collecting all violations | Disable fail fast unless intentionally needed |
| Validation error messages unclear | Default constraint messages used without customization | Provide clear custom messages on each constraint annotation |

> **Note**
> 
> Bean Validation collects every failing constraint by default. Pair it with a global exception handler to return all errors to the client in one response.

---

## 12. Testing, Performance & Security

### Testing

Unit test custom validators directly using the Validator interface. Integration test endpoints with both valid and deliberately invalid payloads.

### Performance

Validation adds a small constant overhead per request. This is negligible compared to the cost of processing invalid data further downstream.

### Security

Bean Validation is a first line of defense and not a full security layer. Still apply business logic checks and authorization independently of field level constraints.

---

## 13. Best Practices

- Prefer built in constraints before writing a custom one
- Write clear specific messages on every constraint annotation
- Keep validation on DTOs not on entities to separate concerns
- Use validation groups sparingly only when rules differ
- Always pair Valid with a global exception handler for clean errors

### Key Takeaway

1. Bean Validation is the Jakarta standard for declarative field validation
2. Hibernate Validator is the implementation Spring Boot uses by default
3. Valid on a controller parameter triggers validation automatically
4. Custom constraints extend validation to arbitrary business rules

