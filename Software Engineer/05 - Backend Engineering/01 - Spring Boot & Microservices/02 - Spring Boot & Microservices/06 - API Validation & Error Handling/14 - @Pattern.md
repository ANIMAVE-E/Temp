# @Pattern

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-pattern

*@Pattern gives you full control over a string field's allowed shape requiring it to match a regular expression you specify. It is useful for anything Email and Size cannot express on their own.*

![Pattern using a regexp attribute a string must match the regex](../images/spring-boot-microservices-a-to-z-pattern/1787222289531-573939810.png)

---

## 1. What is @Pattern?

@Pattern is a Jakarta Validation constraint that requires a CharSequence value to match a regular expression supplied through its required regexp attribute.

Unlike the built in shape checks like Email Pattern lets you define exactly what a valid string looks like for a specific field. This covers phone numbers postal codes custom identifiers or any other structured text format.

Like Email Pattern only checks format. A null value passes by default so it is typically combined with NotBlank when the field is also required.

> 💡 **Definition**
> 
> @Pattern requires a string to match a specified regular expression giving full control over the exact allowed shape of a text field.

---

## 2. Why @Pattern Matters

Business rules frequently require text to follow a specific structure that no built in constraint expresses directly. Examples include an order code a coupon format or a country specific phone number.

### What @Pattern gives you

- Full control over the exact allowed shape of a text field
- A declarative rule instead of manual regex checks scattered in service code
- Consistency across every endpoint accepting the same structured format
- Reusable patterns for common cases like phone numbers or codes
- Clear testable validation logic expressed in one place

---

## 3. Analogy: The Stencil Template

Think of Pattern like a stencil template used for spray painting a shape. Only paint that fits exactly within the stencil's cutout appears correctly. Anything outside that exact shape is blocked.

> 💡 **Analogy**
> 
> The stencil defines an exact allowed shape just like a regular expression defines the exact allowed shape of a valid string under Pattern.

![Pattern analogy as a stencil template shape must match exactly](../images/spring-boot-microservices-a-to-z-pattern/1787222290180-298716190.png)

---

## 4. Core Concepts

A few attributes and rules define exactly how Pattern behaves.

- regexp is a required attribute holding the regular expression itself
- flags allows regex flags like CASE_INSENSITIVE to be applied
- Applies to CharSequence types generally String fields
- A null value passes by default so combine with NotBlank when required

![Pattern core concepts regexp required flags for case insensitivity applies to CharSequence](../images/spring-boot-microservices-a-to-z-pattern/1787222290929-89258287.png)

---

## 5. How It Works

During validation the validator engine compiles the configured regular expression and matches it against the entire annotated string value.

If the string does not match the pattern a ConstraintViolation is raised. If it matches fully the field passes validation.

![String value matched against regex violation if no match](../images/spring-boot-microservices-a-to-z-pattern/1787222291580-331380851.png)

---

## 6. Architecture & Components

Pattern fits into the same validation pipeline as every other Bean Validation constraint evaluated by Hibernate Validator whenever validation is triggered.

- jakarta.validation.constraints.Pattern is the annotation itself
- regexp attribute holds the actual regular expression
- flags attribute is an array of Pattern.Flag values
- Java's standard java.util.regex engine underneath the constraint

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

Pattern restricting a username to letters digits and underscores only.

**java**

```java
public class SignupRequestDTO { @NotBlank @Pattern(regexp = "^[a-zA-Z0-9_]{3,20}$") private String username; // getters and setters
}
```

---

## 9. Advanced Concepts

Pattern is commonly used for phone numbers postal codes and internally defined identifier formats like order codes. The exact shape here is a specific business rule rather than a generic standard.

For complex reusable patterns defining the regular expression as a shared constant rather than repeating it inline across DTOs keeps validation rules consistent and easier to update in one place.

![Pattern used for phone numbers postal codes and custom ID formats](../images/spring-boot-microservices-a-to-z-pattern/1787222292277-965807999.png)

---

## 10. Practical / Real-World Usage

Restricting a username to alphanumeric characters and underscores is a common real world case. Pattern rejects anything containing spaces or special characters that could cause problems elsewhere in the system.

![username field restricted to alphanumeric and underscore via Pattern](../images/spring-boot-microservices-a-to-z-pattern/1787222292978-689733395.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Valid looking input still rejected | Regex anchors missing, causing partial unintended matches | Anchor the pattern with caret and dollar sign for a full match |
| Null value passes unexpectedly | Pattern alone does not check for presence | Combine Pattern with NotBlank for a required field |
| Regex behaves differently than expected | Special regex characters not escaped correctly | Carefully escape literal characters that have regex meaning |
| Same pattern duplicated across many DTOs | Regex written inline repeatedly instead of shared | Extract the pattern into a shared constant used everywhere |

> **Note**
> 
> Always anchor a Pattern regex with caret and dollar sign. An unanchored pattern can accept strings with extra unwanted characters.

---

## 12. Testing, Performance & Security

### Testing

Test with strings that should pass strings that should fail and edge cases right at the pattern's boundary. Confirm the regex behaves exactly as intended.

### Performance

Regex matching against typical field length strings is fast. Avoid catastrophically complex patterns though that could cause excessive backtracking on malicious input.

### Security

Poorly written regular expressions can be vulnerable to ReDoS which is denial of service through pathological backtracking. Keep patterns simple and test them against long adversarial input.

---

## 13. Best Practices

- Anchor patterns fully with caret and dollar sign for exact matches
- Extract commonly reused patterns into shared constants
- Combine Pattern with NotBlank when the field is also required
- Keep regular expressions simple to avoid ReDoS vulnerabilities
- Document what format the pattern enforces for API consumers

### Key Takeaway

1. Pattern requires a string to match a specified regular expression
2. It gives full control where built in constraints are not specific enough
3. Always anchor the pattern to avoid partial unintended matches
4. Combine with NotBlank when the pattern constrained field is required

