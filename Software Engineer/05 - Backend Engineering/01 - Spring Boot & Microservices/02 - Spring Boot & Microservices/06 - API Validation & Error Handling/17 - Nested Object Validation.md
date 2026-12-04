# Nested Object Validation

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-nested-object-validation

*Nested Object Validation ensures that when one DTO contains another as a field the inner object's own constraints are checked too and not just the outer object's top level fields.*

![Parent DTO with a Valid child field whose constraints are also checked](../images/spring-boot-microservices-a-to-z-nested-object-validation/1787222254281-166287617.png)

---

## 1. What is Nested Object Validation?

Nested Object Validation is what happens when a DTO field is itself a complex object and that field is marked with Valid. This causes the validator to recurse into the nested object and check its own constraints too.

Without Valid on the nested field validation stops at the outer object. An AddressDTO nested inside an OrderDTO could contain completely invalid data and no violation would ever be reported.

This cascading behavior works for a single nested object for a List or Set of nested objects and even for multiple levels of nesting. It only requires every level along the path to be marked with Valid.

> 💡 **Definition**
> 
> Nested Object Validation is the cascading of Bean Validation into a nested object field triggered by marking that field with Valid.

---

## 2. Why Nested Object Validation Matters

Real world DTOs are rarely flat. An order has an address a user has a profile and a request often naturally contains other structured objects that also need their own validation.

### What Nested Object Validation gives you

- Complete validation coverage across an entire nested object graph
- No need to manually validate nested objects in service code
- Consistent error reporting that clearly identifies the nested field
- Reuse of the same nested DTO's constraints across every parent that uses it
- Protection against invalid nested data slipping through silently

---

## 3. Analogy: The Nesting Dolls

Think of Nested Object Validation like inspecting a set of Russian nesting dolls. Checking only the outer doll tells you nothing about whether the inner dolls are intact. You have to open it up to inspect them too.

> 💡 **Analogy**
> 
> Valid on a nested field is the instruction to open the outer doll and inspect what is inside rather than stopping at the surface.

![Nested object validation analogy as nesting dolls inspected inside and out](../images/spring-boot-microservices-a-to-z-nested-object-validation/1787222255349-535571954.png)

---

## 4. Core Concepts

A few precise rules govern exactly how cascading validation behaves.

- Valid is required on the nested field for its constraints to be checked
- Works the same way on List or Set elements containing Valid annotated types
- Error paths in violations show the nested field's name for clarity
- Nesting can go multiple levels deep as long as Valid is present at each level

![Nested object validation core concepts Valid required works on list elements error path shows nested name](../images/spring-boot-microservices-a-to-z-nested-object-validation/1787222256132-626419427.png)

---

## 5. How It Works

When the outer object is validated the validator engine checks each field. Upon finding a field marked with Valid it recurses into that field's value and validates it as its own object.

Violations found in the nested object are reported alongside the outer object's own violations. The property path includes the nested field's name making it clear exactly where the problem occurred.

![Parent validated nested Valid field found validator recurses into child](../images/spring-boot-microservices-a-to-z-nested-object-validation/1787222256881-218427196.png)

---

## 6. Architecture & Components

Nested validation is a core part of the standard Bean Validation cascading mechanism and not a separate feature requiring extra setup.

- Valid annotation on the nested field triggers the cascade
- The nested DTO's own constraint annotations evaluated during the cascade
- ConstraintViolation with a nested property path in the error output
- Works identically whether the nested type is a single object or a collection

---

## 7. Setup & Configuration

No special configuration is required beyond the standard validation starter. Nested validation is built into Bean Validation's cascading rules.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

---

## 8. Basic Implementation

An OrderDTO cascading validation into a nested AddressDTO.

**java**

```java
public class AddressDTO { @NotBlank private String street; @NotBlank private String city;
} public class OrderDTO { @NotNull private Long customerId; @Valid @NotNull private AddressDTO shippingAddress;
} @PostMapping("/orders")
public void createOrder(@Valid @RequestBody OrderDTO order) { }
```

---

## 9. Advanced Concepts

Cascading also applies to a List or Set of nested objects. Marking the collection field with Valid causes every element in it to be validated individually with the element's index included in the error path.

Deep nesting where an object contains another object which itself contains another works exactly the same way as long as Valid is present on every field along the chain. Missing it at any single level breaks the cascade from that point onward.

![List of Valid child elements each validated with index shown in the error path](../images/spring-boot-microservices-a-to-z-nested-object-validation/1787222257580-451656090.png)

---

## 10. Practical / Real-World Usage

An OrderDTO with a nested AddressDTO is a very common real world case ensuring street and city are properly validated as part of validating the order as a whole.

![OrderDTO with Valid AddressDTO validating street and city too](../images/spring-boot-microservices-a-to-z-nested-object-validation/1787222258265-110684913.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Nested object constraints silently ignored | Valid missing on the nested field itself | Add Valid to the nested field in the parent DTO |
| List elements not individually validated | Valid missing on the collection field | Add Valid to the List or Set field to cascade into each element |
| Deeply nested field skipped | Valid missing at an intermediate level of the nesting chain | Add Valid at every level along the full nesting path |
| Error message unclear about which nested field failed | Error path not inspected closely enough | Check the full property path in the ConstraintViolation, it includes nested names |

> **Note**
> 
> Cascading validation breaks at the first level missing Valid. Always check every level of a nested chain when constraints seem to be silently skipped.

---

## 12. Testing, Performance & Security

### Testing

Test with an invalid nested object specifically. Confirm the violation surfaces with the correct nested property path and not just a generic top level failure.

### Performance

Cascading adds a small proportional overhead based on how deep and wide the object graph is. This is generally negligible for typical DTO shapes.

### Security

A missing Valid on a nested field is an easy way for invalid or malicious nested data to slip past validation entirely. Always double check cascading on complex request DTOs.

---

## 13. Best Practices

- Always add Valid on any field holding a nested DTO with its own constraints
- Remember Valid is also required on collection fields to validate each element
- Keep nesting reasonably shallow for readability and easier debugging
- Test nested validation explicitly and not just the outer object's own fields
- Check the full property path in error responses when debugging

### Key Takeaway

1. Valid on a nested field cascades validation into that nested object
2. Cascading works for single objects collections and multiple nesting levels
3. Missing Valid at any level silently breaks validation from that point on
4. Nested error paths in violations identify exactly where a problem occurred

