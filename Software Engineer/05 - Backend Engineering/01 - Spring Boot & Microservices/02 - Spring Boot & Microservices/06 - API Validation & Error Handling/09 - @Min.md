# @Min

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-min

*@Min sets a numeric floor on a field rejecting any value below a specified threshold. It is the natural counterpart to Size but for actual numeric values instead of length or count.*

![Min setting a numeric floor a value must meet or exceed](../images/spring-boot-microservices-a-to-z-min/1787222235780-175211309.png)

---

## 1. What is @Min?

@Min is a Jakarta Validation constraint that requires a numeric field's value to be greater than or equal to a specified minimum. The boundary itself is inclusive meaning the minimum value itself is allowed.

It applies to numeric types including primitives like int and long their wrapper classes as well as BigDecimal and BigInteger. It does not apply to strings or collections since that is what Size is for.

Min is commonly used for quantities ages prices and any other numeric field where negative or unreasonably small values do not make business sense.

> 💡 **Definition**
> 
> @Min requires a numeric value to be greater than or equal to a specified minimum inclusive of that minimum value itself.

---

## 2. Why @Min Matters

Without a floor on numeric fields nothing stops a client from submitting a negative quantity a negative price or an age of zero. These values are technically numeric but nonsensical for the business.

### What @Min gives you

- Protection against negative or nonsensical numeric input
- A clear self documenting floor visible directly on the DTO
- Consistency across every endpoint accepting the same kind of value
- Fewer downstream bugs caused by unexpectedly small or negative numbers
- A simple declarative alternative to manual numeric checks

---

## 3. Analogy: The Minimum Age Requirement

Think of Min like a minimum age requirement at a venue. Anyone below the threshold is turned away at the door. Anyone at or above it is let in without further question.

> 💡 **Analogy**
> 
> The threshold itself counts as acceptable just like Min's boundary is inclusive. The minimum value is allowed and only values below it are rejected.

![Min analogy as a minimum age entry requirement below age rejected](../images/spring-boot-microservices-a-to-z-min/1787222236599-661004274.png)

---

## 4. Core Concepts

A precise set of rules governs exactly how Min behaves.

- Applies only to numeric types and not strings or collections
- The specified minimum is inclusive so the boundary value passes
- Not a length check unlike Size and it checks the actual numeric value
- Works with primitives wrapper types BigDecimal and BigInteger

![Min core concepts numeric types only inclusive boundary not a length check](../images/spring-boot-microservices-a-to-z-min/1787222237264-816098014.png)

---

## 5. How It Works

During validation the validator engine reads the annotated field's numeric value and compares it directly against the configured minimum.

If the value is strictly less than the minimum a ConstraintViolation is raised. If it equals or exceeds the minimum the field passes without issue.

![Numeric value compared to min violation if below](../images/spring-boot-microservices-a-to-z-min/1787222238181-603359686.png)

---

## 6. Architecture & Components

Min fits into the same validation pipeline as every other Bean Validation constraint evaluated by Hibernate Validator whenever validation is triggered.

- jakarta.validation.constraints.Min is the annotation itself
- value attribute specifies the minimum allowed number
- Type specific numeric comparison logic in Hibernate Validator
- Frequently paired with Max on the same field for a full range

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

Min applied to a quantity field that should never be zero or negative.

**java**

```java
public class OrderItemRequestDTO { @NotNull private Long productId; @Min(1) private Integer quantity; // getters and setters
}
```

---

## 9. Advanced Concepts

Min is almost always paired with Max to express a full numeric range such as an age field requiring a value between 18 and 100. Both constraints work together on the same field.

For decimal values DecimalMin offers finer control than Min including the ability to make the boundary exclusive rather than inclusive. This is useful for prices or rates that must be strictly greater than a value.

![Min combined with Max for a full numeric range](../images/spring-boot-microservices-a-to-z-min/1787222238900-699238536.png)

---

## 10. Practical / Real-World Usage

An order quantity field is a natural real world case. Min(1) ensures a client cannot submit a zero or negative quantity when adding an item to an order.

![quantity field with Min 1 rejecting zero or negative values](../images/spring-boot-microservices-a-to-z-min/1787222239553-29515765.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Min applied to a string field, has no effect | Min only works on numeric types, not strings | Use Size for string length constraints instead |
| Decimal values need finer control | Min works with whole number comparisons only | Use DecimalMin for decimal specific boundary control |
| Boundary value unexpectedly rejected | Confusion about inclusive versus exclusive boundaries | Remember Min is inclusive, the minimum value itself passes |
| No upper bound enforced alongside Min | Only Min applied, without a corresponding Max | Add Max alongside Min to fully bound the range |

> **Note**
> 
> Min only applies to numeric types. For string length use Size and for decimal specific exclusive boundaries use DecimalMin instead.

---

## 12. Testing, Performance & Security

### Testing

Test a value exactly at the minimum one below it and one comfortably above it. Confirm the boundary behaves as an inclusive lower bound.

### Performance

A numeric comparison is one of the cheapest possible validation checks. It adds effectively no measurable overhead.

### Security

Enforcing a numeric floor prevents negative or nonsensical values from reaching business logic that assumes non negative input. This closes a class of logic errors that could otherwise be exploited.

---

## 13. Best Practices

- Use Min for any numeric field with a meaningful lower bound
- Pair Min with Max whenever a full valid range exists
- Use DecimalMin instead when exclusive boundaries or decimals matter
- Choose boundary values that reflect actual business rules
- Combine with NotNull since Min alone does not require presence

### Key Takeaway

1. Min enforces an inclusive numeric floor on a field
2. It applies to numeric types only and not strings or collections
3. Pair with Max for a full range and NotNull for required presence
4. Use DecimalMin instead for exclusive or decimal specific boundaries

