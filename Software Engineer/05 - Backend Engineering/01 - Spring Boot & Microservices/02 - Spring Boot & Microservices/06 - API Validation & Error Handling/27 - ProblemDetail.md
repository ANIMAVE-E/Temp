# ProblemDetail

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-problemdetail

*ProblemDetail is Spring's built in error response type implementing the RFC 7807 standard so teams no longer need to hand roll their own ErrorResponse DTO.*

![ProblemDetail built into Spring 6 implementing RFC 7807](../images/spring-boot-microservices-a-to-z-problemdetail/1787257695294-406040899.png)

---

## 1. What is ProblemDetail?

ProblemDetail is a class introduced in Spring Framework 6 representing an error response in the shape defined by the RFC 7807 Problem Details standard.

Instead of every team inventing its own error response fields ProblemDetail provides a standard set already recognized across the wider HTTP ecosystem.

It can be returned directly from an ExceptionHandler method and Spring automatically serializes it correctly with the proper content type.

> 💡 **Definition**
> 
> ProblemDetail is Spring's built in implementation of the RFC 7807 standard error response format available since Spring Framework 6.

---

## 2. Why ProblemDetail Matters

Every custom ErrorResponse DTO is one more thing to maintain and document while ProblemDetail is already a recognized standard that many client tools understand natively.

### What ProblemDetail gives you

- A standard shape already recognized outside your own application
- No need to design and document a custom error DTO from scratch
- Built in factory methods for common construction patterns
- Room to add custom extension properties when needed
- Automatic correct content type handling out of the box

---

## 3. Analogy: The International Shipping Label

Think of ProblemDetail like an international shipping label format used by every carrier worldwide instead of each company inventing its own label layout.

> 💡 **Analogy**
> 
> A standard label is understood by every warehouse everywhere just like a ProblemDetail response is understood by any client that knows the RFC 7807 shape.

![International shipping label using the same format worldwide not one per carrier](../images/spring-boot-microservices-a-to-z-problemdetail/1787257695775-486024110.png)

---

## 4. Core Concepts

ProblemDetail defines a small standard set of fields plus room for extension.

- type a URI identifying the problem category
- title a short human readable summary
- status the numeric HTTP status code
- detail a specific explanation of this particular occurrence
- instance a URI identifying this specific occurrence

![type title status detail instance and extension properties](../images/spring-boot-microservices-a-to-z-problemdetail/1787257695897-347653301.png)

---

## 5. How It Works

Inside an exception handler a ProblemDetail is typically built using a static factory method like forStatusAndDetail.

The resulting object is returned directly from the handler and Spring automatically serializes it with the application/problem+json content type.

![Exception handled forStatusAndDetail called auto serialized](../images/spring-boot-microservices-a-to-z-problemdetail/1787257696134-365089473.png)

---

## 6. Architecture & Components

ProblemDetail integrates directly into the same ExceptionHandler and RestControllerAdvice mechanisms already used for other error handling.

- ProblemDetail class provided by Spring Framework itself
- Static factory methods for common construction patterns
- setProperty method for adding custom extension fields
- ResponseEntityExceptionHandler as an optional base class using it

---

## 7. Setup & Configuration

No extra dependency is needed since ProblemDetail is part of Spring Framework 6 bundled with Spring Boot 3 and later.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A simple handler returning a ProblemDetail directly.

**java**

```java
@RestControllerAdvice
public class GlobalExceptionHandler { @ExceptionHandler(OrderNotFoundException.class) public ProblemDetail handleNotFound(OrderNotFoundException ex) { return ProblemDetail.forStatusAndDetail(HttpStatus.NOT_FOUND, ex.getMessage()); }
}
```

---

## 9. Advanced Concepts

The setProperty method lets a ProblemDetail carry custom fields beyond the standard ones such as an internal error code or a list of validation issues.

ResponseEntityExceptionHandler is a base class Spring provides that already returns ProblemDetail for many built in exceptions letting you extend it and add your own handlers on top.

![Base ProblemDetail extended with setProperty for extra context](../images/spring-boot-microservices-a-to-z-problemdetail/1787257696233-841093162.png)

---

## 10. Practical / Real-World Usage

Mapping a NotFoundException to a ProblemDetail with an added custom errorCode property is a common real world case combining the standard shape with application specific detail.

![NotFoundException mapped to ProblemDetail with an errorCode property added](../images/spring-boot-microservices-a-to-z-problemdetail/1787257696299-530317671.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| ProblemDetail class not found | Project still on Spring Boot 2 which predates ProblemDetail | Upgrade to Spring Boot 3 or later to use ProblemDetail |
| Response missing a custom field | Custom data set as a plain field instead of through setProperty | Use setProperty to add any custom extension field |
| Content type not application/problem+json | Manually constructed response bypassing ProblemDetail serialization | Return ProblemDetail directly and let Spring handle serialization |
| Mixing ProblemDetail and a custom ErrorResponse DTO | Inconsistent choice made across different handlers | Pick one approach and use it consistently across the whole application |

> **Note**
> 
> ProblemDetail and a custom ErrorResponse DTO solve the same problem. Pick one for the whole application rather than mixing both.

---

## 12. Testing, Performance & Security

### Testing

Test that each handler returns the expected status detail and any custom properties attached through setProperty.

### Performance

ProblemDetail construction and serialization has negligible overhead comparable to any other small DTO returned from a handler.

### Security

Keep the detail field sanitized just like any other error message field. Internal exception specifics still belong only in server side logs.

---

## 13. Best Practices

- Prefer ProblemDetail over a hand rolled DTO for new projects on Spring Boot 3
- Use the static factory methods rather than constructing it manually
- Add custom fields through setProperty rather than subclassing
- Keep the detail field free of sensitive internal information
- Stay consistent by not mixing ProblemDetail with a custom DTO

### Key Takeaway

1. ProblemDetail is Spring's built in RFC 7807 standard error format
2. It is available directly since Spring Framework 6
3. setProperty extends it with custom application specific fields
4. It removes the need to design and maintain a custom ErrorResponse DTO

