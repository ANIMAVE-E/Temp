# @ControllerAdvice

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-controlleradvice

*@ControllerAdvice turns a single class into a global exception handler applied across every controller in the application instead of just one.*

![ControllerAdvice class registered globally applying across all controllers](../images/spring-boot-microservices-a-to-z-controlleradvice/1787239041382-722099661.png)

---

## 1. What is @ControllerAdvice?

@ControllerAdvice is a class level annotation that lets a class contain shared logic like ExceptionHandler methods applied across all controllers in a Spring Boot application.

It solves the scope problem of local ExceptionHandler methods. A handler defined inside one controller only covers that controller while a ControllerAdvice covers everything by default.

Spring detects any class annotated with ControllerAdvice automatically during component scanning and registers its handler methods for use application wide.

> 💡 **Definition**
> 
> @ControllerAdvice marks a class as a global component whose ExceptionHandler methods apply across every controller in the application.

---

## 2. Why @ControllerAdvice Matters

Repeating the same ExceptionHandler logic across dozens of controllers is repetitive and easy to get inconsistent as an application grows.

### What @ControllerAdvice gives you

- One central place for exception handling across the whole application
- Consistent error responses without duplicating handler logic
- A clean separation between business controllers and error formatting
- Easier maintenance when the error response shape needs to change
- The foundation for a true global exception handling strategy

---

## 3. Analogy: The Central Help Desk

Think of ControllerAdvice like a central help desk in a large company. It serves every department instead of each team running its own separate reception.

> 💡 **Analogy**
> 
> One well staffed help desk handling every department is far more consistent than each team improvising its own way of handling visitors.

![Central help desk serving every department instead of one team alone](../images/spring-boot-microservices-a-to-z-controlleradvice/1787239041906-33766967.png)

---

## 4. Core Concepts

A few pieces work together inside a typical ControllerAdvice class.

- ExceptionHandler methods declared inside the advice class
- ResponseStatus can annotate a handler to set a default status code
- basePackages attribute can scope the advice to specific packages
- assignableTypes attribute can scope the advice to specific controllers

![ExceptionHandler methods inside ResponseStatus and basePackages to scope](../images/spring-boot-microservices-a-to-z-controlleradvice/1787239041982-782126602.png)

---

## 5. How It Works

When an exception is thrown in any controller Spring MVC checks registered ControllerAdvice classes for a matching ExceptionHandler method.

Once intercepted the matching handler method inside the advice class runs exactly like a local handler would building and returning the response.

![Exception in any controller intercepted by advice and handler method runs](../images/spring-boot-microservices-a-to-z-controlleradvice/1787239042059-722471889.png)

---

## 6. Architecture & Components

A well designed ControllerAdvice class groups related handlers together while keeping the class itself focused purely on error handling concerns.

- One ControllerAdvice class dedicated to global exception handling
- Multiple ExceptionHandler methods for different exception types
- A shared error response DTO reused across every handler
- Optional scoping attributes when application wide is too broad

---

## 7. Setup & Configuration

No extra dependency is needed since ControllerAdvice is a core part of Spring MVC bundled with the standard web starter.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A global handler class applying across every controller.

**java**

```java
@ControllerAdvice
@ResponseBody
public class GlobalExceptionHandler { @ExceptionHandler(OrderNotFoundException.class) public ResponseEntity<String> handleNotFound(OrderNotFoundException ex) { return ResponseEntity.status(HttpStatus.NOT_FOUND).body(ex.getMessage()); } @ExceptionHandler(Exception.class) public ResponseEntity<String> handleGeneric(Exception ex) { return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("Something went wrong"); }
}
```

---

## 9. Advanced Concepts

RestControllerAdvice combines ControllerAdvice with ResponseBody in a single annotation removing the need to add ResponseBody separately on the class.

The scoping attributes basePackages and assignableTypes let a ControllerAdvice apply to only a subset of controllers when true application wide scope is not wanted.

![ControllerAdvice compared with RestControllerAdvice adding ResponseBody](../images/spring-boot-microservices-a-to-z-controlleradvice/1787239042139-222245727.png)

---

## 10. Practical / Real-World Usage

A GlobalExceptionHandler class catching validation errors not found errors and generic errors application wide is a very common real world pattern.

![GlobalExceptionHandler catching validation errors not found errors and generic errors](../images/spring-boot-microservices-a-to-z-controlleradvice/1787239042225-51860518.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| ControllerAdvice never triggers | Class not picked up by component scanning | Ensure the class is in a scanned package or explicitly registered |
| Handler in advice never runs | A local handler in the controller shadows the global one | Remove the duplicate local handler or make it more specific |
| Response missing JSON content type | ResponseBody missing from a plain ControllerAdvice class | Add ResponseBody or switch to RestControllerAdvice |
| Advice applies too broadly | No scoping attribute set when only some controllers should be covered | Use basePackages or assignableTypes to narrow the scope |

> **Note**
> 
> A local ExceptionHandler inside a controller always takes priority over a matching one inside a ControllerAdvice class.

---

## 12. Testing, Performance & Security

### Testing

Test each exception type against multiple different controllers confirming the same global handler applies consistently everywhere.

### Performance

ControllerAdvice resolution adds negligible overhead. It only activates when an exception is thrown during request processing.

### Security

A generic catch all handler for Exception should never leak internal details. Always return a sanitized message while logging the real error server side.

---

## 13. Best Practices

- Use one ControllerAdvice class for all shared exception handling
- Prefer RestControllerAdvice for REST APIs to avoid an extra annotation
- Keep handler methods focused and delegate formatting to a shared DTO
- Add a catch all generic handler as a final safety net
- Scope the advice narrowly only when true global handling is not wanted

### Key Takeaway

1. ControllerAdvice turns a class into a global exception handler
2. It solves the scope limitation of controller local handlers
3. RestControllerAdvice combines it with ResponseBody in one step
4. Local handlers always take priority over matching global ones

