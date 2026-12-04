# Path Variable Validation

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-path-variable-validation

*Path Variable Validation applies constraint annotations directly to a PathVariable parameter. It catches malformed or out of range URL segments before they ever reach the service layer.*

![PathVariable with a constraint annotation requiring class level Validated](../images/spring-boot-microservices-a-to-z-path-variable-validation/1787222277062-973105200.png)

---

## 1. What is Path Variable Validation?

Path Variable Validation is applying a Bean Validation constraint like Min or Pattern directly to a method parameter annotated with PathVariable rather than to a field inside a DTO.

Unlike RequestBody validation this only works when the containing controller class is itself annotated with Validated at the class level. Without it constraints on simple parameters are silently ignored.

It is especially useful for numeric identifiers in the URL where a value like zero or a negative number is technically parseable but never a valid resource id.

> 💡 **Definition**
> 
> Path Variable Validation applies constraint annotations directly to a PathVariable parameter and requires class level Validated to enforce them.

---

## 2. Why Path Variable Validation Matters

Without it an endpoint like GET /orders/{id} happily accepts id=0 or id=-5. This forces the service or repository layer to handle a case that should have been rejected right at the URL.

### What Path Variable Validation gives you

- Rejection of nonsensical identifiers before they reach the service layer
- A declarative self documenting rule visible right on the method signature
- Consistent 400 style responses for invalid path segments
- Fewer defensive checks needed deeper in the application
- The same validation infrastructure used for request bodies applied consistently

---

## 3. Analogy: The Turnstile Gate

Think of Path Variable Validation like a turnstile that checks a ticket's format before letting anyone through. A clearly malformed ticket is rejected right at the gate and not after the person has already walked halfway down the platform.

> 💡 **Analogy**
> 
> The turnstile is the controller boundary rejecting an obviously invalid path segment before it ever reaches the platform or in this case the service layer.

![Path variable validation analogy as a turnstile checking ticket format before entry](../images/spring-boot-microservices-a-to-z-path-variable-validation/1787222277779-283448456.png)

---

## 4. Core Concepts

A few specific rules define how path variable validation behaves differently from DTO field validation.

- Constraints like Min Max or Pattern applied directly on the parameter
- Requires class level Validated on the controller to activate at all
- Throws ConstraintViolationException and not MethodArgumentNotValidException
- Works the same way for RequestParam parameters too

![Path variable validation core concepts constraint annotations directly on parameter ConstraintViolationException thrown](../images/spring-boot-microservices-a-to-z-path-variable-validation/1787222278411-144725273.png)

---

## 5. How It Works

When a request arrives Spring MVC extracts the path variable's value from the URL and binds it to the target parameter type such as an Integer or Long for a numeric id.

Because the class is Validated an AOP interceptor then checks the bound value against the constraint annotation. If it fails a ConstraintViolationException is thrown before the method body runs.

![Path value extracted constraint checked 400 or continues](../images/spring-boot-microservices-a-to-z-path-variable-validation/1787222279044-907428678.png)

---

## 6. Architecture & Components

Path variable validation relies on the same method level validation machinery discussed with class level Validated applied specifically to PathVariable parameters.

- Validated at the controller class level enabling method parameter checks
- Constraint annotations such as Min on individual PathVariable parameters
- MethodValidationPostProcessor wires the AOP interception
- A global exception handler mapping ConstraintViolationException to a clean response

---

## 7. Setup & Configuration

No extra dependency beyond the validation starter is needed. Only the class level Validated annotation on the controller itself is required.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A controller validating a numeric id path variable directly.

**java**

```java
@RestController
@RequestMapping("/api/orders")
@Validated
public class OrderController { @GetMapping("/{id}") public OrderDTO getOrder(@PathVariable @Min(1) Long id) { return orderService.findById(id); }
}
```

---

## 9. Advanced Concepts

A single endpoint can validate multiple path variables with different constraints simultaneously. An order id might require Min(1) alongside a code path variable requiring a specific Pattern.

Combined with a global exception handler that maps ConstraintViolationException the same way as MethodArgumentNotValidException path variable errors can produce a response shape consistent with body validation errors. This keeps the API's error format uniform.

![Multiple path variables with different constraints validated together](../images/spring-boot-microservices-a-to-z-path-variable-validation/1787222279832-247006680.png)

---

## 10. Practical / Real-World Usage

Rejecting a zero or negative order id directly at /api/orders/{id} is a common real world case. It avoids an unnecessary database lookup for an identifier that could never be valid.

![api orders id with Min 1 rejecting zero or negative values](../images/spring-boot-microservices-a-to-z-path-variable-validation/1787222280465-681590613.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Constraint on PathVariable has no effect | Missing Validated at the class level on the controller | Add Validated to the controller class itself |
| Generic 500 error instead of a clean 400 | No handler registered for ConstraintViolationException | Add a global exception handler for ConstraintViolationException |
| Inconsistent error shape versus body validation errors | Two different exceptions mapped to different response formats | Normalize both exception types to the same error response shape |
| Path variable type mismatch before validation runs | URL segment cannot even be parsed into the target type | Handle type conversion failures separately from constraint violations |

> **Note**
> 
> Path variable constraints are silently ignored without class level Validated. This is the most common reason the validation appears to do nothing.

---

## 12. Testing, Performance & Security

### Testing

Test with a valid id and a zero or negative id. Confirm the endpoint rejects the invalid ones with the expected status code before ever calling the service layer.

### Performance

Rejecting an invalid identifier at the controller boundary avoids an unnecessary database round trip. This is a small but real performance benefit at scale.

### Security

Validating path variables closes a gap that Valid alone leaves open. Treat every path segment as untrusted input just like a request body.

---

## 13. Best Practices

- Always add class level Validated when constraining path variables
- Validate every numeric identifier that has a known valid range
- Handle ConstraintViolationException globally alongside body validation errors
- Keep the error response shape consistent regardless of which exception fired
- Prefer path variable validation over redundant manual checks in the service

### Key Takeaway

1. Path Variable Validation constrains PathVariable parameters directly
2. It requires class level Validated to be enforced at all
3. It throws ConstraintViolationException which is distinct from body validation errors
4. It stops invalid identifiers before an unnecessary service or database call

