# @NotEmpty

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-notempty

*@NotEmpty tightens NotNull one step further requiring a value to be both non null and non empty. It is the right choice for strings lists sets and maps that must contain something.*

![NotEmpty requiring not null and size greater than zero](../images/spring-boot-microservices-a-to-z-notempty/1787222263261-121285835.png)

---

## 1. What is @NotEmpty?

@NotEmpty is a Jakarta Validation constraint that fails when a value is null or when its size is zero. It applies to CharSequence Collection Map and array types.

For a String this means an empty string "" fails. A string containing only whitespace like " " still passes though since it technically has a non zero length.

For a Collection or Map it means the collection must contain at least one element. This makes NotEmpty the natural choice for fields like a list of tags or a set of selected options that cannot be submitted empty.

> 💡 **Definition**
> 
> @NotEmpty requires a value to be non null and non zero in size. It applies to strings collections maps and arrays.

---

## 2. Why @NotEmpty Matters

Plain NotNull would happily accept an empty list or an empty string. That is rarely what a required field means in practice.

### What @NotEmpty gives you

- A precise way to require at least one element in a collection
- Rejection of empty strings unlike NotNull alone
- Uniform behavior across strings collections maps and arrays
- A clearer signal of intent than NotNull for size sensitive fields
- Protection against downstream logic assuming at least one item exists

---

## 3. Analogy: The Shipping Box

Think of NotEmpty like a rule that a shipping box cannot be sent out empty. The box itself must exist and it must contain at least one item. An empty box is rejected before it ever leaves the warehouse.

> 💡 **Analogy**
> 
> NotNull only checks the box exists. NotEmpty also checks there is something inside it.

![NotEmpty analogy as a shipping box rejected when empty](../images/spring-boot-microservices-a-to-z-notempty/1787222264033-945604403.png)

---

## 4. Core Concepts

A few precise rules define exactly how NotEmpty behaves across different types.

- Rejects a null value the same as NotNull
- Rejects a value with size zero such as an empty string or empty collection
- Allows a whitespace only string since its length is not zero
- Applies uniformly to String Collection Map and array types

![NotEmpty core concepts rejects null rejects zero size allows whitespace only string](../images/spring-boot-microservices-a-to-z-notempty/1787222264765-174227566.png)

---

## 5. How It Works

During validation the validator engine checks the annotated value for null first. If it is not null it checks whether its size or length equals zero.

If either check fails a ConstraintViolation is raised. It gets collected alongside any other violations from the same validation pass.

![Collection or string checked null or size zero violation raised](../images/spring-boot-microservices-a-to-z-notempty/1787222265549-290671895.png)

---

## 6. Architecture & Components

NotEmpty participates in the same validation pipeline as every other Bean Validation constraint evaluated by Hibernate Validator when triggered through Valid or Validated.

- jakarta.validation.constraints.NotEmpty is the annotation itself
- Size checking logic specific to CharSequence Collection Map and arrays
- Hibernate Validator is the runtime implementation evaluating the rule
- Often paired with Size to also cap the maximum allowed size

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

NotEmpty applied to a required list field.

**java**

```java
public class ProductRequestDTO { @NotEmpty private List<String> tags; @NotEmpty private String sku; // getters and setters
}
```

---

## 9. Advanced Concepts

NotEmpty is frequently combined with Size to both require at least one element and cap the maximum. For example a tags list could be limited to between one and ten entries.

Remember that NotEmpty on a String still allows whitespace only input. If that must also be rejected NotBlank is the stricter more appropriate constraint instead.

![List of string tags with NotEmpty requiring at least one tag](../images/spring-boot-microservices-a-to-z-notempty/1787222266368-69249089.png)

---

## 10. Practical / Real-World Usage

A shopping cart's item list is a natural real world case. Checkout should be rejected outright if the cart's items list is empty and NotEmpty enforces that directly.

![Shopping cart items with NotEmpty before checkout rejecting an empty cart](../images/spring-boot-microservices-a-to-z-notempty/1787222267133-228106187.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Whitespace only string still passes | NotEmpty used where NotBlank was needed | Switch to NotBlank for text that must have real content |
| Empty list rejected unexpectedly | Client sent an empty array where at least one item is required | Confirm the business rule requires at least one element |
| Constraint has no effect | Valid or Validated missing on the containing parameter | Ensure Valid or Validated triggers validation on the object |
| Size limit not enforced alongside emptiness | Only NotEmpty used without a matching Size constraint | Add Size alongside NotEmpty to also cap the maximum count |

> **Note**
> 
> NotEmpty NotBlank and NotNull look similar but check different things. Pick the one matching the actual business rule and not just habit.

---

## 12. Testing, Performance & Security

### Testing

Test with null an empty value and a populated value for every NotEmpty field. Confirm only the populated case passes.

### Performance

A size check on a collection or string is a cheap constant time operation. It adds negligible overhead to validation.

### Security

Rejecting empty collections early prevents downstream code from assuming at least one item exists. This avoids index out of bounds or similar errors triggered by malformed input.

---

## 13. Best Practices

- Use NotEmpty for collections and maps that must contain something
- Prefer NotBlank over NotEmpty for text that must have real content
- Pair NotEmpty with Size when a maximum count also matters
- Document the minimum expected size clearly in API documentation
- Avoid NotEmpty on optional fields where an empty value is valid

### Key Takeaway

1. NotEmpty requires a value to be non null and non zero in size
2. It applies to strings collections maps and arrays
3. Whitespace only strings still pass unlike NotBlank
4. Combine with Size when a maximum count also needs enforcing

