# @Validated

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-validated-m6

*@Validated is Spring's own validation annotation. It is a superset of standard @Valid that adds support for validation groups and enables constraint checking on simple method parameters like path variables.*

![Validated supporting class level validation method level validation and group support](../images/spring-boot-microservices-a-to-z-validated-m6/1787222409960-364573276.png)

---

## 1. What is @Validated?

@Validated is a Spring specific annotation and not part of the Jakarta Validation standard. It can be applied at the class level on a controller or at the parameter level extending what plain @Valid can do.

At the class level @Validated activates method level constraint validation. Simple parameters like @PathVariable or @RequestParam annotated with constraints such as @Min are validated which @Valid alone does not enable.

At the parameter level @Validated works like @Valid but adds the ability to specify validation groups. This lets the same DTO apply different rules depending on which group is active for a given call.

> 💡 **Definition**
> 
> @Validated is Spring's validation annotation enabling class level method parameter validation and validation groups beyond what standard @Valid provides.

---

## 2. Why @Validated Matters

Some validation needs go beyond what a single DTO with fixed constraints can express. Examples include different rules for create versus update or validating a simple path variable directly.

### What @Validated gives you

- Validation of simple parameters like path variables and query parameters
- Support for validation groups applying different rules per operation
- Class level activation that covers every method in a controller
- A cleaner alternative to writing separate DTOs for every rule variation
- Full compatibility with everything @Valid already supports

---

## 3. Analogy: The Packing Checklist

Think of @Validated like packing for different types of trips. A beach trip and a business trip both need a packing checklist but the items on each checklist differ. The process of checking off items stays the same though.

> 💡 **Analogy**
> 
> Validation groups are like choosing which checklist applies. It is the same suitcase but different rules depending on where you are going.

![Validated analogy as different packing checklists for different trip types](../images/spring-boot-microservices-a-to-z-validated-m6/1787222411492-916374365.png)

---

## 4. Core Concepts

A few specific capabilities separate @Validated from plain @Valid.

- Class level Validated enables validation on path and query parameters
- Group interfaces let a single DTO express multiple constraint sets
- ConstraintViolationException is thrown for method parameter violations
- Validated can still be used on RequestBody parameters like Valid

![Validated core concepts class level validation path query params group interfaces](../images/spring-boot-microservices-a-to-z-validated-m6/1787222412448-454154225.png)

---

## 5. How It Works

Placing @Validated at the class level on a controller tells Spring to wrap every method call in that controller with method validation interception.

When any constrained method parameter fails its check a ConstraintViolationException is thrown. A global exception handler can catch this alongside MethodArgumentNotValidException to produce consistent error responses.

![Validated on class enabling method parameter checks throwing ConstraintViolationException](../images/spring-boot-microservices-a-to-z-validated-m6/1787222413269-235544519.png)

---

## 6. Architecture & Components

Behind the scenes class level @Validated relies on Spring AOP to intercept method calls and run validation before the method body executes.

- MethodValidationPostProcessor wires up the AOP interception
- Group interfaces define named subsets of constraints such as OnCreate
- ConstraintViolationException carries every failed constraint for the call
- A global exception handler maps this exception to a clean error response

---

## 7. Setup & Configuration

No extra dependency beyond the validation starter is needed. Method validation support activates automatically once it is on the classpath.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

---

## 8. Basic Implementation

Class level Validated enabling constraint checks on a path variable.

**java**

```java
@RestController
@RequestMapping("/api/products")
@Validated
public class ProductController { @GetMapping("/{id}") public ProductDTO getProduct(@PathVariable @Min(1) Long id) { return productService.findById(id); }
}
```

---

## 9. Advanced Concepts

Validation groups let a single DTO carry rules that only apply for certain operations. A password might be required on creation but not on update using marker interfaces like OnCreate and OnUpdate.

Each constraint declares which group or groups it belongs to. The caller then specifies which group is active for a particular validation pass through @Validated's value attribute.

![Same DTO applying an OnCreate group and an OnUpdate group differently](../images/spring-boot-microservices-a-to-z-validated-m6/1787222414539-605679133.png)

---

## 10. Practical / Real-World Usage

A real world case is rejecting an invalid product id directly at the path variable level using class level Validated plus @Min before the service layer is ever reached.

![PathVariable Min validated through class level Validated rejecting an invalid id](../images/spring-boot-microservices-a-to-z-validated-m6/1787222415323-116271940.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| PathVariable constraint ignored | Missing Validated at the class level on the controller | Add Validated to the controller class itself |
| ConstraintViolationException not caught cleanly | No exception handler registered for it | Add a handler for ConstraintViolationException alongside MethodArgumentNotValidException |
| Wrong rules applied for create versus update | No validation groups used, one rule set applied everywhere | Introduce group interfaces and apply them with Validated |
| Validation groups seem to have no effect | Constraints not assigned to the correct group | Explicitly set the groups attribute on each relevant constraint |

> **Note**
> 
> Class level Validated and parameter level Valid solve different problems. Use class level Validated specifically to validate simple parameters like path variables.

---

## 12. Testing, Performance & Security

### Testing

Test each validation group separately. Confirm create specific and update specific rules are enforced only in their intended context.

### Performance

Method validation through AOP interception adds a small overhead. It is negligible relative to the request processing it protects.

### Security

Validating path variables and query parameters directly closes a gap that plain Valid leaves open. Treat those inputs as untrusted just like a request body.

---

## 13. Best Practices

- Use class level Validated whenever path or query parameters need constraints
- Reserve validation groups for different rule sets and not minor tweaks
- Handle both MethodArgumentNotValidException and ConstraintViolationException globally
- Keep group interfaces small and clearly named for their purpose
- Prefer plain Valid for simplicity when groups are not needed

### Key Takeaway

1. Validated extends Valid with class level and group based validation
2. Class level Validated enables constraints on path and query parameters
3. Validation groups let one DTO apply different rules per operation
4. ConstraintViolationException needs its own exception handler

