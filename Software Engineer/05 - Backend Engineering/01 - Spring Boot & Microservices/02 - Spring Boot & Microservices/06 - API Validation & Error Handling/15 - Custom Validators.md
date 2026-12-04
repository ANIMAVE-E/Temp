# Custom Validators

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-custom-validators

*Custom Validators let you express business specific validation rules as reusable annotations. They extend Bean Validation beyond what its built in constraints like NotBlank or Pattern can express.*

![Custom annotation paired with a ConstraintValidator registered with the validation engine](../images/spring-boot-microservices-a-to-z-custom-validators/1787222147000-296348630.png)

---

## 1. What are Custom Validators?

A Custom Validator is a two part construct. It has a new annotation you define and a ConstraintValidator implementation that contains the actual validation logic run when that annotation is used.

This lets you validate rules that have no generic built in constraint. You can check a username is not already taken verify two password fields match or confirm a date falls within an allowed business range.

Once defined a custom validator is used exactly like any built in constraint. It is applied as an annotation on a field or class and triggered the same way through Valid or Validated.

> 💡 **Definition**
> 
> A Custom Validator is a developer defined annotation paired with a ConstraintValidator implementation. It extends Bean Validation with business specific rules.

---

## 2. Why Custom Validators Matter

Real business rules frequently go beyond what generic format or range checks can express. Without custom validators that logic ends up scattered as manual if statements throughout service code.

### What Custom Validators give you

- A reusable declarative way to express business specific rules
- Validation logic that lives in one clear testable place
- Consistency means the same rule is enforced identically everywhere it is used
- The ability to check against external state like a database during validation
- Cleaner DTOs and service code free of repeated manual validation logic

---

## 3. Analogy: The House Rule Checklist

Think of a Custom Validator like a house specific rule added to a standard inspection checklist. Generic building codes cover common concerns. A particular building might still need an extra rule unique to its own situation.

> 💡 **Analogy**
> 
> The generic checklist is Bean Validation's built in constraints. The added house rule is your custom validator addressing something specific to your own domain.

![Custom validators analogy as a house rule checklist written by the business](../images/spring-boot-microservices-a-to-z-custom-validators/1787222147715-199657754.png)

---

## 4. Core Concepts

A few pieces work together to define a complete custom validator.

- Constraint meta-annotation marks your annotation as a validation constraint
- isValid method contains the actual validation logic on the validator class
- ConstraintValidatorContext allows custom error messages at runtime
- The annotation and validator are linked together explicitly

![Custom validator core concepts Constraint meta-annotation isValid method ConstraintValidatorContext](../images/spring-boot-microservices-a-to-z-custom-validators/1787222148399-784572206.png)

---

## 5. How It Works

When validation runs for every field annotated with your custom annotation the validator engine instantiates your ConstraintValidator. It calls its isValid method passing in the field's value.

That method returns true or false. If false a ConstraintViolation is generated using either the default message or one you customize through the context object.

![Value passed in isValid runs custom logic true or false result](../images/spring-boot-microservices-a-to-z-custom-validators/1787222149048-480770767.png)

---

## 6. Architecture & Components

A complete custom validator consists of a small well defined set of files working together.

- The annotation interface marked with Constraint and target metadata
- The ConstraintValidator implementation containing isValid
- A default error message defined in the annotation or a message bundle
- Optional Spring bean injection inside the validator for things like a repository

---

## 7. Setup & Configuration

No special configuration is required beyond the standard validation starter. Custom validators build directly on top of it.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A minimal custom constraint checking that a string does not contain any digits.

**java**

```java
@Target(ElementType.FIELD)
@Retention(RetentionPolicy.RUNTIME)
@Constraint(validatedBy = NoDigitsValidator.class)
public @interface NoDigits { String message() default "must not contain digits"; Class<?>[] groups() default {}; Class<? extends Payload>[] payload() default {};
} public class NoDigitsValidator implements ConstraintValidator<NoDigits, String> { @Override public boolean isValid(String value, ConstraintValidatorContext context) { return value == null ||!value.matches(".*\\d.*"); }
}
```

---

## 9. Advanced Concepts

Field level custom validators check one field in isolation. A class level custom validator targeting ElementType.TYPE can compare multiple fields against each other like confirming a password and confirmPassword field match.

A custom validator class can also be a Spring bean itself. It can inject a repository or service to check against real data such as verifying a username is not already taken in the database.

![Field level constraint compared with class level cross field constraint](../images/spring-boot-microservices-a-to-z-custom-validators/1787222149718-641364943.png)

---

## 10. Practical / Real-World Usage

A UniqueUsername custom validator is a common real world case. It injects a repository into the validator to check the database and reject a signup if the requested username is already taken.

![UniqueUsername checking the database and rejecting a duplicate](../images/spring-boot-microservices-a-to-z-custom-validators/1787222150469-4469856.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Custom validator never runs | Constraint attribute not correctly linked to the validator class | Verify validatedBy on the annotation points to the right class |
| Injected repository is null inside validator | Validator not managed as a Spring bean | Ensure the validator class is a component or otherwise Spring managed |
| Cross field rule not enforced | Validator applied to the wrong field instead of the class | Target the custom constraint at the class, not an individual field |
| Custom error message not showing | Message left as the interpolated default without customization | Override the message via ConstraintValidatorContext when needed |

> **Note**
> 
> A custom validator that needs a Spring managed dependency like a repository must itself be recognized as a Spring bean for that injection to work.

---

## 12. Testing, Performance & Security

### Testing

Unit test the ConstraintValidator directly. Call isValid with a range of valid and invalid inputs independent of the rest of the validation pipeline.

### Performance

A custom validator that queries a database like a uniqueness check is more expensive than a pure in memory check. Be mindful of this cost on high traffic endpoints.

### Security

Business critical rules enforced only through a custom validator should still be double checked at the service layer. Validation can theoretically be bypassed by code paths that skip it.

---

## 13. Best Practices

- Reach for a custom validator only when no built in constraint fits
- Keep isValid logic focused and side effect free where possible
- Use class level constraints for genuine cross field validation
- Write clear specific default error messages
- Unit test custom validators directly and thoroughly

### Key Takeaway

1. Custom Validators pair a new annotation with a ConstraintValidator
2. They extend Bean Validation to express business specific rules
3. Class level constraints enable genuine cross field validation
4. Validators can be Spring beans to check against real data like a database

