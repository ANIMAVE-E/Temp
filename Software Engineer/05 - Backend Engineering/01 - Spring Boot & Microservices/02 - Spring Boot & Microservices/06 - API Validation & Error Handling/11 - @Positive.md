# @Positive

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-positive

*@Positive requires a numeric value to be strictly greater than zero rejecting both negative numbers and zero itself. It is more precise than Min for the common case of requiring a positive quantity.*

![Positive requiring a value strictly greater than zero, zero not allowed](../images/spring-boot-microservices-a-to-z-positive/1787222293666-541063643.png)

---

## 1. What is @Positive?

@Positive is a Jakarta Validation constraint that requires a numeric field's value to be strictly greater than zero. Zero itself fails validation and only positive numbers pass.

It reads more clearly than an equivalent Min(1) for integers. It also correctly handles decimal types where Min(1) would incorrectly reject a valid value like 0.5.

It applies to the same numeric types as Min and Max primitives wrapper classes BigDecimal and BigInteger. This gives a precise expressive way to state a value must be a genuine positive quantity.

> 💡 **Definition**
> 
> @Positive requires a numeric value to be strictly greater than zero rejecting both zero and any negative value.

---

## 2. Why @Positive Matters

Many real world quantities like prices weights and distances cannot be zero or negative. Expressing that with Positive is clearer and more correct than an equivalent numeric Min.

### What @Positive gives you

- A precise way to require a positive value and not just non negative
- Correct handling of decimal values unlike a Min(1) workaround
- Clearer intent than a numeric Min for whole positive quantity fields
- Protection against zero values that would break downstream calculations
- A ready made alternative called PositiveOrZero when zero is valid

---

## 3. Analogy: The Bank Balance

Think of Positive like describing a bank balance as positive. A balance of exactly zero is not considered positive. Only a balance above zero earns that description.

> 💡 **Analogy**
> 
> Zero sits right at the boundary but does not count as positive exactly like Positive's strict greater than zero rule.

![Positive analogy as a bank balance where zero is not positive but above zero is](../images/spring-boot-microservices-a-to-z-positive/1787222294294-146153465.png)

---

## 4. Core Concepts

A precise distinction separates Positive from a simple Min based approach.

- Requires a value strictly greater than zero
- Zero itself fails validation under Positive
- PositiveOrZero is the alternative when zero should be allowed
- Correctly handles decimal types unlike an integer based Min workaround

![Positive core concepts zero fails PositiveOrZero allows zero](../images/spring-boot-microservices-a-to-z-positive/1787222295010-431982131.png)

---

## 5. How It Works

During validation the validator engine checks whether the annotated numeric value is less than or equal to zero.

If it is a ConstraintViolation is raised. If the value is greater than zero the field passes without issue.

![Value checked less than or equal zero violation raised](../images/spring-boot-microservices-a-to-z-positive/1787222295645-945323673.png)

---

## 6. Architecture & Components

Positive fits into the same validation pipeline as every other numeric Bean Validation constraint evaluated by Hibernate Validator whenever validation is triggered.

- jakarta.validation.constraints.Positive is the annotation itself
- jakarta.validation.constraints.PositiveOrZero is its zero inclusive counterpart
- Type specific numeric comparison logic in Hibernate Validator
- Often used alone without needing a separate Max constraint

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

Positive applied to a product price field correctly handling decimal values.

**java**

```java
public class ProductRequestDTO { @NotBlank private String name; @Positive private BigDecimal price; // getters and setters
}
```

---

## 9. Advanced Concepts

PositiveOrZero is the natural choice when zero is a legitimate value such as a discount amount that can be zero but never negative. This distinguishes it from a positive only field like a price.

Negative and NegativeOrZero exist as the mirror image constraints. They are useful for fields like a temperature delta or an account debit that must be negative or non positive by definition.

![Positive compared with PositiveOrZero](../images/spring-boot-microservices-a-to-z-positive/1787222296295-787499348.png)

---

## 10. Practical / Real-World Usage

A product price field is a natural real world case. Positive ensures a product can never be listed with a price of exactly zero which would almost always indicate a data entry error.

![price field with Positive rejecting zero cost products](../images/spring-boot-microservices-a-to-z-positive/1787222297112-638059926.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Zero unexpectedly rejected | Positive used where zero is a valid value | Switch to PositiveOrZero if zero should be allowed |
| Decimal edge case behaves oddly with Min | Min(1) used instead of Positive on a decimal field | Use Positive, which correctly handles decimal values |
| Constraint has no effect on a string field | Positive only works on numeric types, not strings | Confirm the field is numeric before applying Positive |
| Negative values still pass unexpectedly | Positive missing from the field entirely | Add Positive or PositiveOrZero explicitly to the field |

> **Note**
> 
> Prefer Positive over Min(1) for decimal fields. Min(1) incorrectly rejects valid fractional values like 0.5 that Positive correctly allows.

---

## 12. Testing, Performance & Security

### Testing

Test with zero a negative value and a positive value. Confirm only the positive case passes Positive validation.

### Performance

A single numeric comparison against zero is among the cheapest possible validation operations. It adds no meaningful overhead.

### Security

Rejecting zero or negative values for fields like price or quantity closes off a class of logic errors such as free or negative cost items slipping through due to malformed input.

---

## 13. Best Practices

- Prefer Positive over Min(1) for decimal or ambiguous numeric fields
- Use PositiveOrZero when zero is a legitimate business value
- Combine with NotNull since Positive alone does not require presence
- Apply consistently to every price quantity or measurement field
- Document clearly whether zero is intentionally excluded

### Key Takeaway

1. Positive requires a value strictly greater than zero
2. It correctly handles decimals unlike a Min(1) workaround
3. PositiveOrZero is the alternative when zero is valid
4. Best suited for prices quantities and other positive fields

