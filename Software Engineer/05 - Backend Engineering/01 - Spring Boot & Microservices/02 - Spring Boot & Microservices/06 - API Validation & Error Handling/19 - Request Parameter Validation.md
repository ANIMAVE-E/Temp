# Request Parameter Validation

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-request-parameter-validation

*Request Parameter Validation applies constraint annotations directly to a RequestParam parameter. It stops malformed or out of range query values before they ever reach the service layer.*

![RequestParam with a constraint annotation requiring class level Validated](../images/spring-boot-microservices-a-to-z-request-parameter-validation/1787238550612-351035660.png)

---

## 1. What is Request Parameter Validation?

Request Parameter Validation is applying a Bean Validation constraint like Min or Max directly to a method parameter annotated with RequestParam rather than to a field inside a DTO.

It uses the exact same mechanism as Path Variable Validation. Both require the containing controller class to be annotated with Validated at the class level or the constraints are silently ignored.

Optional query parameters need special care since a missing parameter is often bound as null. A constraint like NotNull would then reject every request that omits it unless a defaultValue is set.

> 💡 **Definition**
> 
> Request Parameter Validation applies constraint annotations directly to a RequestParam parameter and requires class level Validated to enforce them.

---

## 2. Why Request Parameter Validation Matters

Query parameters like page size or sort direction are easy to overlook. An endpoint that silently accepts a pageSize of ten thousand can be used to pull far more data than intended.

### What Request Parameter Validation gives you

- Rejection of nonsensical query values before they reach the service layer
- A declarative rule visible right on the method signature
- Consistent 400 style responses for invalid query parameters
- Protection against abuse through oversized page sizes or limits
- The same validation infrastructure used everywhere else applied consistently

---

## 3. Analogy: The Search Filter Box

Think of Request Parameter Validation like a search form's filter box. Only values within a sensible allowed range are accepted. Anything wildly out of range gets rejected before the search even runs.

> 💡 **Analogy**
> 
> The filter box rejects an obviously unreasonable value right at entry, just like Request Parameter Validation rejects an out of range query value at the controller boundary.

![Search filter box only accepting values within the allowed range](../images/spring-boot-microservices-a-to-z-request-parameter-validation/1787238550816-43210073.png)

---

## 4. Core Concepts

A few specific rules define how request parameter validation behaves.

- Uses the same class level Validated requirement as path variable validation
- Optional parameters need careful handling since a missing value binds as null
- Size and Pattern work well for string query parameters
- Min and Max work well for numeric query parameters like page size

![Same mechanism as PathVariable with careful null handling for optional params and Size or Pattern for strings](../images/spring-boot-microservices-a-to-z-request-parameter-validation/1787238550982-760989852.png)

---

## 5. How It Works

When a request arrives Spring MVC extracts the query parameter's value from the URL and binds it to the target parameter type.

Because the class is Validated an AOP interceptor checks the bound value against the constraint annotation. A ConstraintViolationException is thrown before the method body runs if it fails.

![Query param extracted and checked with a violation raised if invalid](../images/spring-boot-microservices-a-to-z-request-parameter-validation/1787238551229-4828785.png)

---

## 6. Architecture & Components

Request parameter validation shares its underlying machinery with path variable validation. Both rely on class level Validated to enable method parameter checks.

- Validated at the controller class level enabling method parameter checks
- Constraint annotations such as Min or Pattern on individual RequestParam parameters
- defaultValue on RequestParam avoiding unwanted null related violations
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

A controller validating a page size query parameter directly.

**java**

```java
@RestController
@RequestMapping("/api/products")
@Validated
public class ProductController { @GetMapping public List<ProductDTO> list( @RequestParam(defaultValue = "20") @Min(1) @Max(100) int pageSize) { return productService.findPage(pageSize); }
}
```

---

## 9. Advanced Concepts

Optional parameters combined with defaultValue avoid a common trap. Without a default a missing int parameter fails to bind at all rather than triggering a clean validation error.

Pattern is useful for query parameters expecting a specific structured format such as a sort direction restricted to only asc or desc through a regular expression.

![Optional param with defaultValue applied first then the constraint checked](../images/spring-boot-microservices-a-to-z-request-parameter-validation/1787238551382-331511568.png)

---

## 10. Practical / Real-World Usage

Capping a pageSize query parameter at a sensible maximum is a very common real world case. It prevents a client from requesting an unreasonably large page and overloading the server.

![pageSize query param capped with Max 100 preventing abuse](../images/spring-boot-microservices-a-to-z-request-parameter-validation/1787238551466-496194979.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Constraint on RequestParam has no effect | Missing Validated at the class level on the controller | Add Validated to the controller class itself |
| Missing optional param fails to bind entirely | No defaultValue set on a primitive RequestParam | Add a defaultValue or use a wrapper type instead of a primitive |
| Generic 500 error instead of a clean 400 | No handler registered for ConstraintViolationException | Add a global exception handler for ConstraintViolationException |
| Very large page size accepted | No Max constraint set on the page size parameter | Add a Max constraint capping the allowed page size |

> **Note**
> 
> Request parameter constraints are silently ignored without class level Validated. This is the same trap that affects path variable validation.

---

## 12. Testing, Performance & Security

### Testing

Test with a valid value a value below the minimum and a value above the maximum. Confirm the endpoint rejects invalid ones with the expected status code.

### Performance

Capping page size query parameters protects against expensive queries that could otherwise return far more data than the client needs.

### Security

Unbounded query parameters like page size are a real denial of service vector. Always cap them explicitly rather than trusting client supplied values.

---

## 13. Best Practices

- Always add class level Validated when constraining request parameters
- Set a sensible defaultValue for optional numeric parameters
- Cap page size and similar limits explicitly with Max
- Handle ConstraintViolationException globally alongside body validation errors
- Use Pattern for structured string parameters like sort direction

### Key Takeaway

1. Request Parameter Validation constrains RequestParam parameters directly
2. It requires class level Validated to be enforced at all
3. Optional parameters need a defaultValue to avoid binding issues
4. Capping limits like page size protects against abuse and overload

