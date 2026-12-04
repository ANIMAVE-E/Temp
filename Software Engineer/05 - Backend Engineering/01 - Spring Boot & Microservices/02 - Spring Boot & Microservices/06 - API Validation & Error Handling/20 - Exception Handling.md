# Exception Handling

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-exception-handling

*Exception Handling is how a Spring Boot application turns an unexpected error into a clean predictable response instead of leaking a raw stack trace to the client.*

![Exception thrown as an uncaught generic 500 or handled into a clean response](../images/spring-boot-microservices-a-to-z-exception-handling/1787238738441-735620819.png)

---

## 1. What is Exception Handling?

Exception Handling is the practice of catching errors that occur during request processing and converting them into a controlled well structured HTTP response.

Without any handling Spring Boot returns a default error page or a generic 500 response that exposes internal details and gives the client no useful information about what went wrong.

Good exception handling means every failure mode maps to a specific status code and a clear message so clients can react appropriately instead of guessing.

> 💡 **Definition**
> 
> Exception Handling is the mechanism that converts an error thrown anywhere in a request into a controlled predictable HTTP response.

---

## 2. Why Exception Handling Matters

An unhandled exception in production looks unprofessional and can leak sensitive details like class names file paths or database structure to an attacker.

### What good Exception Handling gives you

- Consistent error response shapes across every endpoint
- No internal implementation details leaking to the client
- Correct status codes that clients can react to programmatically
- One central place to change how errors are reported
- A clear separation between business logic and error formatting

---

## 3. Analogy: The Lost Baggage Desk

Think of Exception Handling like an airport lost baggage desk. Something has already gone wrong but there is a clear calm process to follow instead of chaos and confusion.

> 💡 **Analogy**
> 
> The passenger is informed clearly and given a next step just like a client receives a clear error response instead of a confusing crash.

![Lost baggage desk following a clear process and informing the passenger calmly](../images/spring-boot-microservices-a-to-z-exception-handling/1787238738933-833070767.png)

---

## 4. Core Concepts

Spring Boot supports a few different approaches to handling exceptions each suited to a different scope.

- Try catch blocks inside a controller for very localized handling
- Centralized handling through a global exception handler class
- A consistent error response shape reused across every failure
- Exception hierarchies that map naturally to specific status codes

![Try catch in controller centralized handling and a consistent error shape](../images/spring-boot-microservices-a-to-z-exception-handling/1787238739015-112716730.png)

---

## 5. How It Works

An exception thrown anywhere in the service layer propagates up through the call stack unless something catches it along the way.

If nothing catches it locally it eventually reaches a central handling point where it is caught mapped to a status code and turned into a structured response body.

![Exception in service propagating up and caught at a central point](../images/spring-boot-microservices-a-to-z-exception-handling/1787238739090-27577616.png)

---

## 6. Architecture & Components

A well organized exception handling setup usually has a small number of clearly defined pieces working together.

- Custom exception classes representing specific failure conditions
- A central exception handler that maps exceptions to responses
- A standard error response DTO used for every failure
- Logging tied to the handler so errors are still traceable

---

## 7. Setup & Configuration

No extra dependency is needed beyond the standard web starter since exception handling is built on core Spring MVC features.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A simple try catch inside a controller method handling one specific case.

**java**

```java
@GetMapping("/orders/{id}")
public ResponseEntity<OrderDTO> getOrder(@PathVariable Long id) { try { return ResponseEntity.ok(orderService.findById(id)); } catch (OrderNotFoundException ex) { return ResponseEntity.status(HttpStatus.NOT_FOUND).build(); }
}
```

---

## 9. Advanced Concepts

Custom exceptions usually extend RuntimeException so they do not need to be declared on every method signature and can propagate freely up to a central handler.

Building a small exception hierarchy lets related failures share common handling logic while still allowing specific cases like validation errors to be treated differently from a generic not found error.

![RuntimeException extended by NotFoundException and ValidationException](../images/spring-boot-microservices-a-to-z-exception-handling/1787238739167-609969441.png)

---

## 10. Practical / Real-World Usage

A NotFoundException thrown when a requested resource does not exist is a very common real world case mapped cleanly to a 404 response with a clear JSON body.

![NotFoundException thrown caught and mapped to 404 with a JSON body](../images/spring-boot-microservices-a-to-z-exception-handling/1787238739250-439663043.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Client sees a raw stack trace | No exception handling configured at all | Add try catch blocks or a central exception handler |
| Every error returns the same generic 500 | No mapping between exception types and status codes | Map each specific exception to its own status code |
| Sensitive details appear in the response | Internal exception message returned directly to the client | Return a sanitized message and log the real details server side |
| Errors handled inconsistently across endpoints | Exception handling scattered across individual controllers | Centralize handling in one place instead of per controller |

> **Note**
> 
> Never return a raw exception message directly to the client. Log the real details server side and return a clean sanitized message instead.

---

## 12. Testing, Performance & Security

### Testing

Test that each custom exception maps to the expected status code and response body when thrown from a controller or service method.

### Performance

Exception handling itself has negligible overhead. The real cost comes from whatever failure triggered the exception in the first place.

### Security

Always sanitize error messages returned to the client. Stack traces and internal exception details should only ever go to server side logs.

---

## 13. Best Practices

- Use specific custom exceptions instead of generic RuntimeException everywhere
- Centralize handling rather than repeating try catch across controllers
- Log full exception details server side while sanitizing client responses
- Map every distinct failure to its own specific status code
- Keep the error response shape consistent across the whole API

### Key Takeaway

1. Exception Handling turns raw errors into clean predictable responses
2. Central handling beats scattered try catch blocks across controllers
3. Custom exception hierarchies map naturally to specific status codes
4. Never leak internal exception details directly to the client

