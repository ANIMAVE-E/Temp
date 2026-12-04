# @Email

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-email

*@Email checks that a string looks like a well formed email address. It catches obviously malformed input before it ever reaches business logic or an actual email delivery attempt.*

![Email checking basic format, not a full RFC validator](../images/spring-boot-microservices-a-to-z-email/1787222164230-306074167.png)

---

## 1. What is @Email?

@Email is a Jakarta Validation constraint that checks a CharSequence value against a pattern resembling a valid email address. This is generally something with a local part an at sign and a domain part.

It is a format check only. It confirms the string looks like an email address but does not verify that the address exists or can receive mail. That requires an entirely separate step like sending a confirmation email.

By default a null value passes Email validation since Email only checks format and not presence. This is why it is almost always combined with NotBlank for a required email field.

> 💡 **Definition**
> 
> @Email checks that a string matches the general shape of an email address without verifying the address exists or is deliverable.

---

## 2. Why @Email Matters

Catching an obviously malformed email address at the API boundary is far cheaper than discovering it later when a confirmation or notification email fails to send.

### What @Email gives you

- Early rejection of clearly malformed email input
- A declarative self documenting way to express the email format rule
- Consistency across every endpoint that accepts an email address
- Customizable pattern matching through the regexp attribute
- A first line check before more expensive verification like a confirmation email

---

## 3. Analogy: The Envelope Address

Think of Email like a postal worker checking an envelope's address format before it enters the sorting system. The format looks correct with street city and postal code present. That alone does not guarantee delivery will succeed though.

> 💡 **Analogy**
> 
> Format checking catches obviously broken addresses early. Only an actual delivery attempt confirms the address truly works exactly like Email versus a real confirmation email.

![Email analogy as an envelope address format checked but delivery not guaranteed](../images/spring-boot-microservices-a-to-z-email/1787222164862-58146927.png)

---

## 4. Core Concepts

A few precise facts define exactly what Email does and does not check.

- The default pattern can be overridden through the regexp attribute
- Email does not verify the address exists or is reachable
- Almost always combined with NotBlank for a required email field
- Applies to CharSequence types generally String fields

![Email core concepts customizable regexp does not verify existence combine with NotBlank](../images/spring-boot-microservices-a-to-z-email/1787222165583-80254236.png)

---

## 5. How It Works

During validation the validator engine checks the annotated string against a regular expression describing the general local part at domain part shape of an email address.

If the string does not match that shape a ConstraintViolation is raised. If it does match the field passes regardless of whether the address is deliverable.

![String checked against local at domain shape violation if malformed](../images/spring-boot-microservices-a-to-z-email/1787222166230-625718800.png)

---

## 6. Architecture & Components

Email fits into the same validation pipeline as every other Bean Validation constraint evaluated by Hibernate Validator whenever validation is triggered.

- jakarta.validation.constraints.Email is the annotation itself
- regexp attribute allows a custom pattern to override the default
- flags attribute controls regex matching behavior like case insensitivity
- Hibernate Validator's built in email pattern used when regexp is not set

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

Email combined with NotBlank on a signup DTO.

**java**

```java
public class SignupRequestDTO { @NotBlank @Email private String email; @NotBlank private String password; // getters and setters
}
```

---

## 9. Advanced Concepts

The regexp attribute lets you enforce a stricter pattern than the default. For example it can restrict accepted domains or require a specific structure beyond the generic email shape.

For genuine confidence an email address is real and reachable a confirmation email flow is the only reliable approach. Sending a verification link the user must click is what works since format validation alone cannot guarantee deliverability.

![Default email pattern compared with a custom regexp attribute](../images/spring-boot-microservices-a-to-z-email/1787222166850-244641726.png)

---

## 10. Practical / Real-World Usage

A signup form's email field is the classic real world case. Email combined with NotBlank rejects both missing and clearly malformed addresses before an account is ever created.

![Signup email field with Email plus NotBlank rejecting a malformed address](../images/spring-boot-microservices-a-to-z-email/1787222167747-560549029.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Null email passes validation unexpectedly | Email alone does not check for presence | Combine Email with NotBlank for a required field |
| Valid looking email still rejected | Default pattern too strict for an edge case domain | Consider a custom regexp if the default is overly restrictive |
| Obviously fake email still accepted | Email only checks format, not real deliverability | Add a confirmation email flow for genuine verification |
| Case sensitivity causes unexpected rejections | Custom regexp written without case insensitive flags | Set the flags attribute to CASE_INSENSITIVE where appropriate |

> **Note**
> 
> Email format validation is a first filter and not proof an address is real. Pair it with a confirmation email flow wherever deliverability matters.

---

## 12. Testing, Performance & Security

### Testing

Test with a valid email a clearly malformed string and an empty value. Confirm Email combined with NotBlank behaves correctly across all three cases.

### Performance

Regular expression matching against a short string is fast. It adds negligible overhead to request validation.

### Security

Rejecting malformed email input early reduces the risk of downstream code including email sending logic encountering unexpected or malicious input.

---

## 13. Best Practices

- Always combine Email with NotBlank for a required email field
- Rely on the default pattern unless a genuine business reason requires a custom one
- Use a confirmation email flow for real deliverability verification
- Avoid overly restrictive custom regexp patterns that reject valid addresses
- Normalize email casing consistently before storage separate from validation

### Key Takeaway

1. Email checks format only and not whether an address exists
2. It does not check for null so combine it with NotBlank when required
3. The regexp attribute allows a custom pattern when needed
4. Genuine deliverability confidence requires a confirmation email flow

