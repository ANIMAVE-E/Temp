# @Negative

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-negative

*@Negative is the mirror image of Positive requiring a numeric value to be strictly less than zero. It is useful for fields that by definition must represent a decrease a debit or a deficit.*

![Negative requiring a value strictly less than zero, zero not allowed](../images/spring-boot-microservices-a-to-z-negative/1787222249762-276761466.png)

---

## 1. What is @Negative?

@Negative is a Jakarta Validation constraint that requires a numeric field's value to be strictly less than zero. Zero itself fails validation and only negative numbers pass.

It applies to the same numeric types as Positive and Min primitives wrapper classes BigDecimal and BigInteger. It is used far less often but is exactly right for fields that by definition represent a reduction.

Common use cases include a debit amount a temperature drop or an adjustment representing a refund. A positive or zero value in these cases would be a logic error in the domain.

> 💡 **Definition**
> 
> @Negative requires a numeric value to be strictly less than zero rejecting both zero and any positive value.

---

## 2. Why @Negative Matters

Some fields are meaningless or actively dangerous if they are ever positive or zero. An account debit recorded as a positive number could silently corrupt a running balance calculation.

### What @Negative gives you

- A precise way to enforce that a value represents a genuine decrease
- Protection against sign errors that could corrupt downstream calculations
- Clear self documenting intent for fields that must be negative by definition
- A ready made alternative called NegativeOrZero when zero is also valid
- Consistency with Positive for the full range of sign based constraints

---

## 3. Analogy: The Thermostat Reading

Think of Negative like describing a thermostat reading as below zero. A reading of exactly zero degrees is not below zero. Only a negative reading qualifies.

> 💡 **Analogy**
> 
> Zero sits right at the boundary but is not itself below zero exactly like Negative's strict less than zero rule.

![Negative analogy as a thermostat reading where zero is not below zero](../images/spring-boot-microservices-a-to-z-negative/1787222250466-249832195.png)

---

## 4. Core Concepts

A precise distinction mirrors the one seen with Positive.

- Requires a value strictly less than zero
- Zero itself fails validation under Negative
- NegativeOrZero is the alternative when zero should be allowed
- Applies to the same numeric types as Positive and Min

![Negative core concepts zero fails NegativeOrZero allows zero](../images/spring-boot-microservices-a-to-z-negative/1787222251146-110209154.png)

---

## 5. How It Works

During validation the validator engine checks whether the annotated numeric value is greater than or equal to zero.

If it is a ConstraintViolation is raised. If the value is less than zero the field passes without issue.

![Value checked greater than or equal zero violation raised](../images/spring-boot-microservices-a-to-z-negative/1787222251863-732853722.png)

---

## 6. Architecture & Components

Negative fits into the same validation pipeline as every other numeric Bean Validation constraint evaluated by Hibernate Validator whenever validation is triggered.

- jakarta.validation.constraints.Negative is the annotation itself
- jakarta.validation.constraints.NegativeOrZero is its zero inclusive counterpart
- Type specific numeric comparison logic in Hibernate Validator
- Rarely paired with Max since the constraint already implies an upper bound of zero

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

Negative applied to an account adjustment amount that must always represent a debit.

**java**

```java
public class AccountAdjustmentRequestDTO { @NotNull private Long accountId; @Negative private BigDecimal adjustmentAmount; // getters and setters
}
```

---

## 9. Advanced Concepts

NegativeOrZero is appropriate when a value represents something like a temperature offset that could legitimately be zero meaning no change at all or negative meaning a genuine drop.

In practice teams often prefer a single unsigned amount field paired with a separate direction or type field such as debit versus credit rather than relying on sign alone to convey meaning. Negative alone does not document why the sign matters.

![Negative compared with NegativeOrZero](../images/spring-boot-microservices-a-to-z-negative/1787222252739-25791839.png)

---

## 10. Practical / Real-World Usage

An account adjustment amount representing only debits is a real world case. Negative ensures the field can never accidentally hold a positive credit amount by mistake.

![adjustmentAmount field with Negative allowing only debits](../images/spring-boot-microservices-a-to-z-negative/1787222253414-554422640.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Zero unexpectedly rejected | Negative used where zero is a valid value | Switch to NegativeOrZero if zero should be allowed |
| Field meaning unclear from sign alone | Negative used without documenting what a negative value represents | Add a clear field name and comment explaining the sign convention |
| Constraint has no effect on a string field | Negative only works on numeric types, not strings | Confirm the field is numeric before applying Negative |
| Positive values still pass unexpectedly | Negative missing from the field entirely | Add Negative or NegativeOrZero explicitly to the field |

> **Note**
> 
> Negative is used far less often than Positive. Reserve it specifically for fields whose entire meaning depends on always being below zero.

---

## 12. Testing, Performance & Security

### Testing

Test with zero a positive value and a negative value. Confirm only the negative case passes Negative validation.

### Performance

A single numeric comparison against zero is among the cheapest possible validation operations. It adds no meaningful overhead.

### Security

Enforcing a negative sign on debit style fields prevents a class of financial or accounting logic errors caused by a mis-signed value slipping through unvalidated input.

---

## 13. Best Practices

- Reserve Negative for fields whose meaning depends on being below zero
- Use NegativeOrZero when zero is also a legitimate business value
- Prefer a separate direction field over sign alone when clarity matters more
- Combine with NotNull since Negative alone does not require presence
- Document clearly what a negative value represents for the field

### Key Takeaway

1. Negative requires a value strictly less than zero
2. It is the mirror image of Positive for values that must be a decrease
3. NegativeOrZero is the alternative when zero is also valid
4. Use it specifically for debit deficit or reduction style fields

