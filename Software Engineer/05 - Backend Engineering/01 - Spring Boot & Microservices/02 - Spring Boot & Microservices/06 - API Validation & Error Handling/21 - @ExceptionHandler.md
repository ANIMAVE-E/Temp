# @ExceptionHandler

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-exceptionhandler

*@ExceptionHandler marks a method as the handler for a specific exception type. It is the core building block behind every clean error response in a Spring Boot application.*

![ExceptionHandler method catching a specific exception and returning a response](../images/spring-boot-microservices-a-to-z-exceptionhandler/1787238904850-737972700.png)

---

## 1. What is @ExceptionHandler?

@ExceptionHandler is a Spring MVC annotation placed on a method to declare that method as the handler for one or more specific exception types.

When Spring catches a matching exception thrown anywhere during request processing it routes control to the annotated method instead of letting the exception crash the request.

The annotated method can build whatever response makes sense for that exception. Setting a status code a message and any other details the client needs.

> 💡 **Definition**
> 
> @ExceptionHandler marks a method as the designated handler for one or more exception types thrown during request processing.

---

## 2. Why @ExceptionHandler Matters

Without ExceptionHandler every exception either crashes the request with a generic error page or requires manual try catch blocks scattered across every controller method.

### What @ExceptionHandler gives you

- A declarative way to map exception types to specific responses
- Handler logic kept separate from normal business logic
- Reusable handling shared across many controller methods
- Full control over the exact response shape for each error
- A foundation for building centralized error handling

---

## 3. Analogy: Hospital Triage

Think of ExceptionHandler like hospital triage. A symptom is identified and the patient is routed to exactly the specialist trained to handle that specific problem.

> 💡 **Analogy**
> 
> The specialist for a broken bone is not the same as the specialist for a fever just like a NotFoundException handler differs from a ValidationException handler.

![Hospital triage identifying a symptom and routing to the right specialist](../images/spring-boot-microservices-a-to-z-exceptionhandler/1787238905401-651807176.png)

---

## 4. Core Concepts

A few attributes and rules define exactly how ExceptionHandler behaves.

- value attribute lists which exception classes the method handles
- Method signature is flexible and can accept the exception as a parameter
- The method can return ResponseEntity for full control over status and body
- Spring matches the most specific exception type available

![value attribute flexible method signature and returning ResponseEntity](../images/spring-boot-microservices-a-to-z-exceptionhandler/1787238905562-533382365.png)

---

## 5. How It Works

When an exception is thrown Spring MVC looks for an ExceptionHandler method whose declared exception type matches the thrown exception.

Once matched by type the handler method runs and builds whatever response it wants which Spring MVC then serializes and sends back to the client.

![Exception thrown matched by type and handler builds the response](../images/spring-boot-microservices-a-to-z-exceptionhandler/1787238905648-581608144.png)

---

## 6. Architecture & Components

ExceptionHandler methods can live inside a single controller for local handling or inside a ControllerAdvice class for handling shared across the whole application.

- ExceptionHandler annotation declared on the handling method
- The exception class or classes it is registered for
- A response body built inside the method itself
- Optional ControllerAdvice wrapping for application wide scope

---

## 7. Setup & Configuration

No extra dependency is needed since ExceptionHandler is a core part of Spring MVC bundled with the standard web starter.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A local ExceptionHandler defined directly inside a controller class.

**java**

```java
@RestController
public class OrderController { @GetMapping("/orders/{id}") public OrderDTO getOrder(@PathVariable Long id) { return orderService.findById(id); } @ExceptionHandler(OrderNotFoundException.class) public ResponseEntity<String> handleNotFound(OrderNotFoundException ex) { return ResponseEntity.status(HttpStatus.NOT_FOUND).body(ex.getMessage()); }
}
```

---

## 9. Advanced Concepts

A single ExceptionHandler method can handle multiple exception types at once by listing several classes in its value attribute avoiding duplicate handler methods for related errors.

When defined inside a ControllerAdvice class instead of a single controller the same handler applies across every controller in the application making it the foundation for true centralized error handling.

![One handler method handling two different exception types](../images/spring-boot-microservices-a-to-z-exceptionhandler/1787238905741-152972487.png)

---

## 10. Practical / Real-World Usage

Mapping an OrderNotFoundException to a clean 404 response with a clear message is a very common real world use of ExceptionHandler.

![OrderNotFoundException matched by ExceptionHandler returning 404 with a clear message](../images/spring-boot-microservices-a-to-z-exceptionhandler/1787238905836-273739691.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Handler method never runs | Exception type does not match the declared value attribute | Confirm the thrown exception matches or extends the declared type |
| Wrong handler runs for a related exception | Multiple handlers overlap without clear specificity | Keep handler exception types distinct and specific |
| Local handler does not cover other controllers | ExceptionHandler defined inside one controller only | Move it into a ControllerAdvice class for application wide scope |
| Response body missing expected fields | Handler method builds an incomplete response manually | Return a consistent structured error DTO from every handler |

> **Note**
> 
> A local ExceptionHandler only covers the controller it is defined in. Use ControllerAdvice when the same handling should apply everywhere.

---

## 12. Testing, Performance & Security

### Testing

Test that triggering each specific exception produces the exact status code and response body the handler is expected to return.

### Performance

ExceptionHandler resolution has negligible overhead. It only runs when an exception is thrown which should be the exceptional case.

### Security

Never return the raw exception message directly if it might contain internal details. Build a sanitized message inside the handler instead.

---

## 13. Best Practices

- Keep each handler focused on one specific exception type
- Move shared handlers into a ControllerAdvice class
- Return a consistent structured error response from every handler
- Log the real exception details even when the client response is sanitized
- Avoid catching overly broad exception types like a plain Exception

### Key Takeaway

1. ExceptionHandler declares a method as the handler for specific exceptions
2. Spring matches the thrown exception to the most specific handler available
3. Local handlers cover one controller while ControllerAdvice covers all
4. It is the core building block behind clean centralized error handling

