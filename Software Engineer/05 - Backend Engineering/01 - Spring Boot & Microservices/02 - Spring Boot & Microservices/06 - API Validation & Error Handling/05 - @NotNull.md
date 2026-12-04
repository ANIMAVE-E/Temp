# @NotNull

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-notnull

*@NotNull is the most basic Bean Validation constraint. It simply requires that a field's value is not null without caring at all about what the value contains.*

![NotNull requiring a value not be null while an empty string still passes](../images/spring-boot-microservices-a-to-z-notnull/1787222267981-98197842.png)

---

## 1. What is @NotNull?

@NotNull is a Jakarta Validation constraint that fails only when the annotated field's value is literally null. It has no opinion on empty strings empty collections or blank text.

It works on any object type and not just strings. This makes it the correct choice for things like an Integer a Long a Boolean wrapper or a related object reference that must be present.

Because it only checks for null @NotNull alone is often not enough for string fields. @NotBlank or @NotEmpty are usually the more appropriate stricter choice there.

> 💡 **Definition**
> 
> @NotNull is a constraint that fails validation only when a field's value is null with no additional checks on emptiness or content.

---

## 2. Why @NotNull Matters

Many fields especially non string ones like numeric ids or boolean flags just need to exist. @NotNull expresses exactly that requirement without extra assumptions.

### What @NotNull gives you

- A precise way to require presence without assuming a type like String
- Protection against null pointer exceptions further down the call stack
- Clear self documentation that a field is mandatory
- Compatibility with any object type and not just strings and collections
- A building block that combines cleanly with other constraints

---

## 3. Analogy: The Mandatory Form Field

Think of @NotNull like a form field marked with an asterisk. It must be filled in with something. The form does not care yet whether that something is meaningful only that it is not left completely blank.

> 💡 **Analogy**
> 
> The asterisk enforces presence and not quality exactly like NotNull only checks that a value exists and not what that value is.

![NotNull analogy as a form field marked mandatory with an asterisk](../images/spring-boot-microservices-a-to-z-notnull/1787222269131-606931057.png)

---

## 4. Core Concepts

A few precise facts distinguish @NotNull from its stricter cousins.

- Checks only for a null value and nothing about content or length
- Works on any object type unlike string specific constraints
- An empty string still passes NotNull since it is not null
- Often combined with other constraints for a complete rule

![NotNull core concepts null check only works on any object type not an empty string check](../images/spring-boot-microservices-a-to-z-notnull/1787222269964-576290854.png)

---

## 5. How It Works

When validation runs the validator engine checks whether the annotated field's value equals null in the strict Java sense.

If it does a ConstraintViolation is generated with the field's default or custom message. It gets collected alongside any other violations found on the same object.

![Field set to null constraint checked violation generated](../images/spring-boot-microservices-a-to-z-notnull/1787222270664-49214603.png)

---

## 6. Architecture & Components

@NotNull fits into the same validation pipeline as every other Bean Validation constraint evaluated by Hibernate Validator whenever validation is triggered through @Valid or @Validated.

- jakarta.validation.constraints.NotNull is the annotation itself
- Hibernate Validator evaluates the constraint at runtime
- ConstraintViolation represents one failed NotNull check
- Combined constraints layer NotNull with other rules on the same field

---

## 7. Setup & Configuration

No special configuration is required beyond the validation starter already used for Bean Validation.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

---

## 8. Basic Implementation

NotNull applied to a non string field where it is the natural fit.

**java**

```java
public class OrderRequestDTO { @NotNull private Long categoryId; @NotNull private Boolean expressDelivery; // getters and setters
}
```

---

## 9. Advanced Concepts

For strings NotEmpty adds a check that the string is not zero length. NotBlank goes further and also rejects strings that are only whitespace making it the strictest and usually most appropriate choice for text input.

Choosing the right one of these three matters. Using NotNull alone on a string field allows an empty string through which is rarely the intended behavior for a required text field.

![NotNull compared with NotEmpty and NotBlank](../images/spring-boot-microservices-a-to-z-notnull/1787222271335-459884395.png)

---

## 10. Practical / Real-World Usage

A required foreign key reference like a categoryId on an order is a textbook real world use of NotNull. The id must be present but there is no string content to worry about.

![categoryId field enforced with NotNull rejecting an order without it](../images/spring-boot-microservices-a-to-z-notnull/1787222272064-943706338.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Empty string still passes validation | NotNull used on a string field instead of NotBlank | Switch to NotBlank for required text fields |
| Constraint never triggers | Valid or Validated missing on the containing parameter | Add Valid or Validated to trigger validation on the object |
| Primitive field cannot be null checked | Field declared as a primitive type like long instead of Long | Use the wrapper type, such as Long, so null is representable |
| Unclear error message on failure | Default NotNull message used without customization | Provide a clear custom message on the annotation |

> **Note**
> 
> NotNull only works on object types. A primitive like int or long can never be null so use the wrapper type when NotNull needs to apply.

---

## 12. Testing, Performance & Security

### Testing

Test both a null value expecting a violation and a present value expecting the field to pass. Do this for every NotNull annotated field.

### Performance

A NotNull check is effectively a single null comparison. It is among the cheapest possible validation operations.

### Security

Requiring mandatory identifiers and flags with NotNull helps prevent downstream null pointer exceptions that could otherwise be triggered by malformed client input.

---

## 13. Best Practices

- Use NotNull for non string fields that must be present
- Prefer NotBlank over NotNull for required text fields
- Always use wrapper types and not primitives where NotNull is needed
- Combine NotNull with other constraints when more than presence matters
- Write clear custom messages explaining what is required

### Key Takeaway

1. NotNull checks only for a null value and nothing about content
2. It works on any object type unlike string specific constraints
3. For text fields NotBlank is usually the better stricter choice
4. NotNull requires a wrapper type since primitives cannot be null

