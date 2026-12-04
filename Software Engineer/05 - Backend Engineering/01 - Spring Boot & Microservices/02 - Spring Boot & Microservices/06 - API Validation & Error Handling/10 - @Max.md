# @Max

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-max

*@Max sets a numeric ceiling on a field rejecting any value above a specified threshold. It is the direct counterpart to Min for capping the upper end of a numeric range.*

![Max setting a numeric ceiling a value must not exceed](../images/spring-boot-microservices-a-to-z-max/1787222231449-592077300.png)

---

## 1. What is @Max?

@Max is a Jakarta Validation constraint that requires a numeric field's value to be less than or equal to a specified maximum. The boundary itself is inclusive meaning the maximum value itself is allowed.

Like Min it applies to numeric types primitives wrapper classes BigDecimal and BigInteger. It has no effect on strings or collections since those are constrained separately using Size.

Max is used wherever a value has a natural upper bound. A discount percentage might be capped at 100 an age capped at a reasonable human lifespan or a quantity capped to prevent unreasonable orders.

> 💡 **Definition**
> 
> @Max requires a numeric value to be less than or equal to a specified maximum inclusive of that maximum value itself.

---

## 2. Why @Max Matters

Without an upper bound nothing stops a client from submitting an absurdly large number. A discount of 1000 percent or a quantity of a billion units would pass basic type checks but make no business sense.

### What @Max gives you

- Protection against unreasonably large or nonsensical numeric input
- A clear self documenting ceiling visible directly on the DTO
- Prevention of downstream issues caused by extreme numeric values
- Consistency across every endpoint accepting the same kind of value
- A simple declarative alternative to manual numeric checks

---

## 3. Analogy: The Weight Limit Sign

Think of Max like a weight limit sign on an elevator or bridge. Anything under the limit passes safely. Anything at or above the stated maximum is turned away to prevent a real problem.

> 💡 **Analogy**
> 
> The posted limit itself is still allowed just like Max's boundary is inclusive. Only values strictly above it are rejected.

![Max analogy as a weight limit sign under limit allowed over limit rejected](../images/spring-boot-microservices-a-to-z-max/1787222232182-630294244.png)

---

## 4. Core Concepts

A precise set of rules governs exactly how Max behaves.

- Applies only to numeric types and not strings or collections
- The specified maximum is inclusive so the boundary value passes
- Most commonly paired with Min to define a complete valid range
- Works with primitives wrapper types BigDecimal and BigInteger

![Max core concepts numeric types only inclusive boundary paired with Min for range](../images/spring-boot-microservices-a-to-z-max/1787222232829-941723440.png)

---

## 5. How It Works

During validation the validator engine reads the annotated field's numeric value and compares it directly against the configured maximum.

If the value is strictly greater than the maximum a ConstraintViolation is raised. If it equals or falls below the maximum the field passes without issue.

![Numeric value compared to max violation if exceeded](../images/spring-boot-microservices-a-to-z-max/1787222233453-58992549.png)

---

## 6. Architecture & Components

Max fits into the same validation pipeline as every other Bean Validation constraint evaluated by Hibernate Validator whenever validation is triggered.

- jakarta.validation.constraints.Max is the annotation itself
- value attribute specifies the maximum allowed number
- Type specific numeric comparison logic in Hibernate Validator
- Frequently paired with Min on the same field for a full range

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

Max applied to a discount percentage field capped at 100.

**java**

```java
public class DiscountRequestDTO { @NotNull @Min(0) @Max(100) private Integer discountPercentage; // getters and setters
}
```

---

## 9. Advanced Concepts

Max and Min together express a full inclusive range in a single readable declaration. This is far cleaner than writing manual comparison logic inside the service layer.

For decimal values needing an exclusive upper bound or finer precision DecimalMax is the more appropriate constraint. It supports a boolean flag to make the boundary exclusive rather than inclusive.

![Max compared with DecimalMax for decimal values](../images/spring-boot-microservices-a-to-z-max/1787222234083-907213937.png)

---

## 10. Practical / Real-World Usage

A discount percentage field is a textbook real world case. Max(100) ensures a discount can never exceed 100 percent which would otherwise make no business sense.

![discountPercentage field with Max 100 rejecting values over 100](../images/spring-boot-microservices-a-to-z-max/1787222234866-223558172.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Max applied to a string field, has no effect | Max only works on numeric types, not strings | Use Size for string length constraints instead |
| Decimal values need finer control | Max works with whole number comparisons only | Use DecimalMax for decimal specific boundary control |
| Boundary value unexpectedly rejected | Confusion about inclusive versus exclusive boundaries | Remember Max is inclusive, the maximum value itself passes |
| No lower bound enforced alongside Max | Only Max applied, without a corresponding Min | Add Min alongside Max to fully bound the range |

> **Note**
> 
> Max only applies to numeric types. For string length use Size and for decimal specific exclusive boundaries use DecimalMax instead.

---

## 12. Testing, Performance & Security

### Testing

Test a value exactly at the maximum one above it and one comfortably below it. Confirm the boundary behaves as an inclusive upper bound.

### Performance

A numeric comparison is one of the cheapest possible validation checks. It adds effectively no measurable overhead.

### Security

Enforcing a numeric ceiling prevents extreme values from reaching business logic that assumes reasonable bounds. This closes off a class of abuse or accidental misuse through malformed input.

---

## 13. Best Practices

- Use Max for any numeric field with a meaningful upper bound
- Pair Max with Min whenever a full valid range exists
- Use DecimalMax instead when exclusive boundaries or decimals matter
- Choose boundary values that reflect actual business rules
- Combine with NotNull since Max alone does not require presence

### Key Takeaway

1. Max enforces an inclusive numeric ceiling on a field
2. It applies to numeric types only and not strings or collections
3. Pair with Min for a full range and NotNull for required presence
4. Use DecimalMax instead for exclusive or decimal specific boundaries

