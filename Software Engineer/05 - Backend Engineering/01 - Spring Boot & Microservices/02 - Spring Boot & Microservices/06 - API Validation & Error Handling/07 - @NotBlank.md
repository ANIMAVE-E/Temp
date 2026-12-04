# @NotBlank

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-notblank

*@NotBlank is the strictest of the three presence constraints requiring a string to contain real non whitespace content. It is the usual right choice for required text fields.*

![NotBlank trimming whitespace and requiring real content](../images/spring-boot-microservices-a-to-z-notblank/1787222258979-312003985.png)

---

## 1. What is @NotBlank?

@NotBlank is a Jakarta Validation constraint applicable only to CharSequence types like String. It requires the value to be non null and to contain at least one non whitespace character after trimming.

This means null fails an empty string "" fails and a whitespace only string like " " also fails. Only strings with actual visible content pass.

Because it is specific to text NotBlank does not work on collections or numeric types the way NotEmpty does. It is purpose built for the most common real world case which is required text input.

> 💡 **Definition**
> 
> @NotBlank requires a CharSequence to be non null and contain at least one non whitespace character. It is the strictest of the presence constraints for text.

---

## 2. Why @NotBlank Matters

A required name or username field that only rejects null or empty strings still lets a user submit a string of spaces. That is almost never a valid value in practice.

### What @NotBlank gives you

- Rejection of whitespace only input that NotEmpty would let through
- The most accurate constraint for required human entered text fields
- Consistent behavior regardless of leading or trailing whitespace
- A clear self documenting signal that meaningful text is required
- Fewer downstream bugs caused by effectively empty but non empty strings

---

## 3. Analogy: The Signature Line

Think of NotBlank like a signature line on a legal document. A blank scribble or a stray pen mark does not count as a signature. Only genuine recognizable content satisfies the requirement.

> 💡 **Analogy**
> 
> Just as a signature line demands real intent and not just any mark NotBlank demands real content and not just any non empty string.

![NotBlank analogy as a signature line requiring real content not a blank scribble](../images/spring-boot-microservices-a-to-z-notblank/1787222259630-136796646.png)

---

## 4. Core Concepts

A precise set of rules governs exactly how NotBlank evaluates a value.

- Applies only to CharSequence types and not collections or arrays
- Trims whitespace before checking the remaining length
- Rejects null empty strings and whitespace only strings
- Passes any string with at least one non whitespace character

![NotBlank core concepts CharSequence only trims before checking rejects null empty whitespace](../images/spring-boot-microservices-a-to-z-notblank/1787222260262-710670453.png)

---

## 5. How It Works

When validation runs the validator engine first checks whether the string is null. If not it trims the string and checks whether the trimmed length is zero.

If the trimmed string has zero length meaning the original was empty or entirely whitespace a ConstraintViolation is raised for that field.

![String value trimmed and checked violation if zero length](../images/spring-boot-microservices-a-to-z-notblank/1787222260949-264734010.png)

---

## 6. Architecture & Components

NotBlank fits into the same validation pipeline as every other constraint evaluated by Hibernate Validator whenever Valid or Validated triggers validation.

- jakarta.validation.constraints.NotBlank is the annotation itself
- Internal trimming and length check logic in Hibernate Validator
- Often paired with Size to also enforce a minimum or maximum length
- Frequently combined with Pattern for format specific text rules

---

## 7. Setup & Configuration

No special configuration is required beyond the standard validation starter.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

---

## 8. Basic Implementation

NotBlank applied to required text fields on a registration DTO.

**java**

```java
public class RegisterRequestDTO { @NotBlank @Size(min = 3, max = 20) private String username; @NotBlank private String displayName; // getters and setters
}
```

---

## 9. Advanced Concepts

NotBlank is often combined with Pattern for fields needing both real content and a specific format such as a username that must be non blank and also match an allowed character set.

NotBlank does not itself sanitize input so pairing it with server side trimming before persistence is still good practice. This way stored data reflects the intent of the validation.

![NotBlank combined with Pattern for stricter text validation](../images/spring-boot-microservices-a-to-z-notblank/1787222261583-34323930.png)

---

## 10. Practical / Real-World Usage

A username field is a textbook real world case. NotBlank ensures a submission of only spaces is rejected just as firmly as a completely empty submission.

![username field with NotBlank rejecting spaces only submissions](../images/spring-boot-microservices-a-to-z-notblank/1787222262315-266388781.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Applied to a non string field, causes an error | NotBlank used on a type that is not a CharSequence | Use NotEmpty or NotNull for non string types instead |
| Whitespace only input still saved | Trimming happens after storage rather than during validation | Trust NotBlank at validation time, still trim before persisting |
| Constraint has no effect | Valid or Validated missing on the containing parameter | Ensure Valid or Validated triggers validation on the object |
| Confusing overlap with NotEmpty | Unclear which constraint fits a given text field | Default to NotBlank for any human entered text field |

> **Note**
> 
> For any required text field a human types in NotBlank is almost always the right default. Reach for NotEmpty only for non text collections.

---

## 12. Testing, Performance & Security

### Testing

Test with null an empty string a whitespace only string and genuine content. Confirm only genuine content passes NotBlank validation.

### Performance

Trimming and checking string length is a cheap constant time operation. It adds negligible overhead to request validation.

### Security

Rejecting whitespace only input helps prevent subtle issues where a seemingly present but effectively empty value slips past weaker checks and causes problems downstream.

---

## 13. Best Practices

- Default to NotBlank for required human entered text fields
- Reserve NotEmpty for collections maps and arrays instead
- Pair NotBlank with Size to also constrain length where relevant
- Still trim input server side before persisting even after validation
- Combine with Pattern when a specific text format is also required

### Key Takeaway

1. NotBlank requires real non whitespace content in a string
2. It is the strictest of NotNull NotEmpty and NotBlank
3. Applies only to CharSequence types unlike NotEmpty
4. The correct default for most required text input fields

