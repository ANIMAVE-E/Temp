# Global Exception Handling

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-global-exception-handling

*Global Exception Handling is the complete strategy of covering every failure mode in an application through one consistent RestControllerAdvice class instead of scattered handling.*

![One global handler class handling every exception type with a consistent JSON shape](../images/spring-boot-microservices-a-to-z-global-exception-handling/1787257259314-118848852.png)

---

## 1. What is Global Exception Handling?

Global Exception Handling is the practice of designing a single cohesive class that covers validation errors not found errors and unexpected failures across an entire application.

It builds directly on ExceptionHandler and RestControllerAdvice. Those are the mechanisms while Global Exception Handling is the overall strategy of using them well together.

A well built global handler treats every distinct failure mode deliberately instead of letting some slip through to a generic fallback that hides what went wrong.

> 💡 **Definition**
> 
> Global Exception Handling is the strategy of covering every failure mode in an application through one consistent centralized error handling class.

---

## 2. Why Global Exception Handling Matters

A real application throws many kinds of exceptions. Validation failures missing resources permission errors and genuine bugs all need different but consistent treatment.

### What a solid Global Exception Handling strategy gives you

- Every failure mode covered deliberately instead of falling through generically
- One place to see the entire error handling surface of the application
- A predictable response shape clients can rely on for every error
- Easier debugging since every error path is traceable to one location
- A safety net that catches truly unexpected exceptions gracefully

---

## 3. Analogy: The Single Customer Service Line

Think of Global Exception Handling like a single customer service line for an entire company. Every kind of complaint reaches one place instead of ten different confusing numbers.

> 💡 **Analogy**
> 
> Callers do not need to guess which department to reach just like exceptions do not need to guess which handler will catch them.

![One customer service line handling every complaint type instead of ten numbers](../images/spring-boot-microservices-a-to-z-global-exception-handling/1787257259897-111081011.png)

---

## 4. Core Concepts

A complete global handler typically covers a small set of well known categories.

- Validation errors from MethodArgumentNotValidException and ConstraintViolationException
- Not found errors for missing resources like orders or users
- Business rule violations specific to the application domain
- A generic fallback for truly unexpected exceptions

![Validation errors not found errors and a generic fallback](../images/spring-boot-microservices-a-to-z-global-exception-handling/1787257260068-325804271.png)

---

## 5. How It Works

An exception thrown anywhere in the application is routed to the global handler class the same way any RestControllerAdvice would intercept it.

Spring matches the exception to the most specific handler method available producing one uniform response shape regardless of where the exception originated.

![Exception anywhere routed to the global handler returning a uniform response](../images/spring-boot-microservices-a-to-z-global-exception-handling/1787257260172-370037206.png)

---

## 6. Architecture & Components

A well organized global handler groups related exceptions together while keeping each handler method focused on one specific case.

- One RestControllerAdvice class as the single entry point
- Specific handler methods for known exception types
- A shared ErrorResponse DTO used by every handler
- A generic Exception handler as the final safety net

---

## 7. Setup & Configuration

No extra dependency is needed beyond the standard web and validation starters already used elsewhere in the application.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId>
</dependency>
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A global handler covering validation and not found errors together.

**java**

```java
@RestControllerAdvice
public class GlobalExceptionHandler { @ExceptionHandler(MethodArgumentNotValidException.class) public ResponseEntity<ErrorResponse> handleValidation(MethodArgumentNotValidException ex) { String message = ex.getBindingResult().getFieldError().getDefaultMessage(); return ResponseEntity.badRequest().body(new ErrorResponse(400, message)); } @ExceptionHandler(OrderNotFoundException.class) public ResponseEntity<ErrorResponse> handleNotFound(OrderNotFoundException ex) { return ResponseEntity.status(HttpStatus.NOT_FOUND).body(new ErrorResponse(404, ex.getMessage())); }
}
```

---

## 9. Advanced Concepts

Spring matches handlers by most specific type first. Order handlers from most specific to a generic Exception fallback so nothing important gets swallowed by the catch all.

Layering handlers this way means a unexpected bug still reaches the generic fallback and returns a clean 500 instead of crashing the request entirely.

![Specific handlers first with a generic Exception fallback last](../images/spring-boot-microservices-a-to-z-global-exception-handling/1787257260294-207098868.png)

---

## 10. Practical / Real-World Usage

An e-commerce API handling OrderNotFoundException validation errors and a generic 500 fallback all through one class is the standard real world shape of this pattern.

![E-commerce API handling OrderNotFoundException validation errors and a generic 500](../images/spring-boot-microservices-a-to-z-global-exception-handling/1787257260413-835414260.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Some exceptions still crash with a raw stack trace | No generic Exception handler defined as a fallback | Add a final generic Exception handler covering everything else |
| Wrong handler catches an exception | Handlers not ordered from specific to generic properly | Rely on Spring matching the most specific type rather than declaration order |
| Validation errors return an unclear message | Generic exception message returned instead of the actual field error | Extract the specific field error from MethodArgumentNotValidException |
| Error responses look different across endpoints | Some controllers still have their own local handlers | Remove local handlers and rely on the global class consistently |

> **Note**
> 
> Always keep a generic Exception handler as the final safety net. Without it a truly unexpected bug still crashes the request ungracefully.

---

## 12. Testing, Performance & Security

### Testing

Test every known failure mode explicitly plus one deliberately unexpected exception confirming the generic fallback still produces a clean response.

### Performance

A well designed global handler adds no meaningful overhead. It only runs on the exceptional path when something has already gone wrong.

### Security

The generic fallback handler is the most important place to avoid leaking details. Log the real exception fully while returning only a sanitized message.

---

## 13. Best Practices

- Cover every known failure mode with its own specific handler
- Always include a generic Exception handler as the final fallback
- Return one consistent ErrorResponse shape across every handler
- Remove any local controller level handlers to avoid inconsistency
- Log full exception details server side while sanitizing client responses

### Key Takeaway

1. Global Exception Handling is a complete strategy not just one annotation
2. It builds on ExceptionHandler and RestControllerAdvice together
3. Cover known failures specifically and unknown failures generically
4. One consistent response shape makes the whole API easier to consume

