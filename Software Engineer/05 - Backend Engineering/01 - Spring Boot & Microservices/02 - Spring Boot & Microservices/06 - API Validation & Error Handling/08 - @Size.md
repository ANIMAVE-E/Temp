# @Size

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-size

*@Size constrains a value's length or count between a minimum and maximum bound. It works across strings collections maps and arrays wherever a range makes sense.*

![Size with a min bound and a max bound](../images/spring-boot-microservices-a-to-z-size/1787222391343-55689923.png)

---

## 1. What is @Size?

@Size is a Jakarta Validation constraint that checks a value's length or element count falls within a specified min and max range inclusive on both ends.

For a String it checks character length. For a Collection or Map it checks the number of elements or entries. For an array it checks the array length.

Both min and max are optional defaulting to 0 and Integer.MAX_VALUE respectively. You can specify only a minimum only a maximum or both together depending on the actual rule needed.

> 💡 **Definition**
> 
> @Size constrains a string's length or a collection's element count to fall within a specified minimum and maximum range.

---

## 2. Why @Size Matters

Presence alone meaning whether a value exists is often not enough. Real world fields usually have practical length or count limits that also need enforcement.

### What @Size gives you

- Protection against absurdly long input overwhelming storage or display
- Enforcement of minimum meaningful length for fields like usernames
- A consistent way to cap collection size across the API
- Clear self documenting bounds visible directly on the DTO
- Prevention of downstream issues caused by oversized input

---

## 3. Analogy: The Parking Spot

Think of Size like a parking spot with a minimum and maximum vehicle length. A motorcycle might be too small to register as parked correctly and an oversized truck simply will not fit. Both are rejected by the same size rule.

> 💡 **Analogy**
> 
> The parking spot enforces both a lower and upper bound at once exactly like Size enforces both a minimum and a maximum on the same field.

![Size analogy as a parking spot rejecting vehicles too small or too large](../images/spring-boot-microservices-a-to-z-size/1787222392173-230175731.png)

---

## 4. Core Concepts

Size applies its length or count check consistently across several different types.

- String length measured in characters
- Collection size measured as the number of elements
- Array length measured the same way as a Java array's length
- Map size measured as the number of key value entries

![Size applying to string length collection size and array length](../images/spring-boot-microservices-a-to-z-size/1787222392945-296546042.png)

---

## 5. How It Works

During validation the validator engine measures the annotated value's length or size depending on its type. This might be a string's character count or a collection's element count.

That measured value is compared against the configured min and max. If it falls outside that inclusive range a ConstraintViolation is generated.

![Length or size measured compared to range violation if outside](../images/spring-boot-microservices-a-to-z-size/1787222393797-554024695.png)

---

## 6. Architecture & Components

Size fits into the same validation pipeline as every other Bean Validation constraint evaluated during the same pass as NotBlank NotEmpty and any custom rules.

- jakarta.validation.constraints.Size is the annotation itself
- min and max attributes define the inclusive allowed range
- Type specific length or size measurement logic in Hibernate Validator
- Frequently combined with NotBlank or NotEmpty on the same field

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

Size applied to both a string field and a list field on the same DTO.

**java**

```java
public class ProfileRequestDTO { @NotBlank @Size(min = 3, max = 20) private String username; @Size(max = 500) private String bio; @Size(max = 5) private List<String> interests; // getters and setters
}
```

---

## 9. Advanced Concepts

Size is commonly combined with NotBlank for password strength style rules requiring both real content and a minimum length. A password field might need at least eight characters for example.

For numeric ranges rather than length or count Min and Max are the correct constraints instead. Size specifically measures length and count and not the numeric value itself.

![NotBlank combined with Size min and max for password strength rules](../images/spring-boot-microservices-a-to-z-size/1787222394578-193357464.png)

---

## 10. Practical / Real-World Usage

A user profile is a common real world case. A username needs a minimum and maximum length and a bio field is capped at a reasonable maximum to keep display consistent.

![username with min 3 max 20 and bio capped at 500 characters](../images/spring-boot-microservices-a-to-z-size/1787222395500-380644425.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Numeric range constraint not working | Size used on a number instead of Min and Max | Use Min and Max for numeric value ranges, not Size |
| Empty string still passes Size | Size default min is zero, allowing empty values | Add NotBlank or NotEmpty alongside Size where emptiness matters |
| Max length allows unexpectedly long input | Max attribute omitted, defaulting to Integer MAX VALUE | Explicitly set a sensible max value for the field |
| Collection size not enforced | Size mistakenly applied to a non collection field | Confirm Size targets a String, Collection, Map, or array |

> **Note**
> 
> Size checks length and count and not numeric value. Use Min and Max instead when the actual number itself needs bounding.

---

## 12. Testing, Performance & Security

### Testing

Test values just below the minimum just above the maximum and within range. Confirm the boundary conditions behave exactly as expected.

### Performance

Measuring length or size is a fast constant time operation for strings and most collection types. It adds negligible validation overhead.

### Security

A missing max on a text field is a real risk. Unbounded input can be used to exhaust memory or storage so always set a sensible upper bound.

---

## 13. Best Practices

- Always set an explicit max on user submitted text fields
- Combine Size with NotBlank or NotEmpty when emptiness also matters
- Use Min and Max and not Size for numeric value ranges
- Choose bounds that reflect real business and storage constraints
- Document size limits clearly for API consumers

### Key Takeaway

1. Size constrains length or count between an inclusive min and max
2. It works across strings collections maps and arrays
3. It does not check numeric value and only checks length or element count
4. Combine with NotBlank or NotEmpty when emptiness must also be rejected

