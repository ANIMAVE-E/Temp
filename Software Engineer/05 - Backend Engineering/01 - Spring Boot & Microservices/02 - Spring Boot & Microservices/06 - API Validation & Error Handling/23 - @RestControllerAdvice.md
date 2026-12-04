# @RestControllerAdvice

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-restcontrolleradvice

*@RestControllerAdvice is a convenience annotation that combines ControllerAdvice with ResponseBody. It is the standard choice for global exception handling in a REST API.*

![ControllerAdvice plus ResponseBody equals RestControllerAdvice](../images/spring-boot-microservices-a-to-z-restcontrolleradvice/1787257118766-269417655.png)

---

## 1. What is @RestControllerAdvice?

@RestControllerAdvice is a meta-annotation. Underneath it is exactly ControllerAdvice combined with ResponseBody applied together in a single annotation.

Every ExceptionHandler method inside a class annotated this way automatically serializes its return value directly into the response body instead of being treated as a view name.

This makes it the natural fit for any application built with RestController rather than the older view resolving Controller style.

> 💡 **Definition**
> 
> @RestControllerAdvice is ControllerAdvice combined with ResponseBody in one annotation designed for global exception handling in REST APIs.

---

## 2. Why @RestControllerAdvice Matters

Using plain ControllerAdvice in a REST API means remembering to add ResponseBody separately or risk returning a view name instead of actual JSON data.

### What @RestControllerAdvice gives you

- One annotation instead of two for global REST error handling
- Guaranteed JSON serialization for every handler return value
- Less room for a common mistake of forgetting ResponseBody
- The same global scope as ControllerAdvice across all controllers
- A clear signal that a class exists purely for REST error handling

---

## 3. Analogy: The Combo Meal

Think of RestControllerAdvice like ordering a combo meal instead of separate items. Everything you need arrives bundled together in one simple order.

> 💡 **Analogy**
> 
> Ordering the combo avoids forgetting a side item just like RestControllerAdvice avoids forgetting to add ResponseBody separately.

![Combo meal bundling everything together instead of separate ordering](../images/spring-boot-microservices-a-to-z-restcontrolleradvice/1787257119293-190407266.png)

---

## 4. Core Concepts

A few facts define exactly how RestControllerAdvice relates to ControllerAdvice.

- No separate ResponseBody annotation is needed on the class
- It is a meta-annotation built on top of ControllerAdvice
- It supports the exact same scoping attributes as ControllerAdvice
- Every handler method behaves as if it were in a RestController

![No separate ResponseBody needed meta-annotation same scoping attributes](../images/spring-boot-microservices-a-to-z-restcontrolleradvice/1787257119453-401960978.png)

---

## 5. How It Works

When an exception is thrown Spring MVC matches it to a handler method inside the RestControllerAdvice class the same way it would for plain ControllerAdvice.

The matched handler's return value is then serialized directly into the response body as JSON without needing any extra annotation on the method itself.

![Exception thrown matched by handler return value serialized to JSON](../images/spring-boot-microservices-a-to-z-restcontrolleradvice/1787257119633-779004880.png)

---

## 6. Architecture & Components

A RestControllerAdvice class typically sits alongside the standard error response DTO used consistently across a REST API.

- RestControllerAdvice on the class replacing ControllerAdvice plus ResponseBody
- ExceptionHandler methods for each specific error type
- A shared ErrorResponse DTO returned by every handler
- Optional ResponseEntity when full status code control is needed

---

## 7. Setup & Configuration

No extra dependency is needed since RestControllerAdvice is a core part of Spring MVC bundled with the standard web starter.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A global handler class using RestControllerAdvice directly.

**java**

```java
@RestControllerAdvice
public class GlobalApiExceptionHandler { @ExceptionHandler(OrderNotFoundException.class) public ResponseEntity<ErrorResponse> handleNotFound(OrderNotFoundException ex) { ErrorResponse error = new ErrorResponse(404, ex.getMessage()); return ResponseEntity.status(HttpStatus.NOT_FOUND).body(error); } @ExceptionHandler(Exception.class) public ResponseEntity<ErrorResponse> handleGeneric(Exception ex) { ErrorResponse error = new ErrorResponse(500, "Something went wrong"); return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(error); }
}
```

---

## 9. Advanced Concepts

Returning ResponseEntity from a handler inside RestControllerAdvice still works exactly as expected giving full control over both the status code and the response body together.

The same basePackages and assignableTypes scoping attributes available on ControllerAdvice work identically here when the advice should not truly apply to every controller.

![Handler returning a value or ResponseEntity for full control](../images/spring-boot-microservices-a-to-z-restcontrolleradvice/1787257119800-976185005.png)

---

## 10. Practical / Real-World Usage

A single GlobalApiExceptionHandler class returning consistent JSON error bodies across an entire REST API is the standard real world pattern most Spring Boot projects settle on.

![GlobalApiExceptionHandler with RestControllerAdvice returning consistent JSON error bodies](../images/spring-boot-microservices-a-to-z-restcontrolleradvice/1787257119871-67625783.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Response is not valid JSON | ControllerAdvice used without ResponseBody by mistake | Switch to RestControllerAdvice or add ResponseBody explicitly |
| Handler return value treated as a view name | Method annotated inside a plain ControllerAdvice without ResponseBody | Use RestControllerAdvice for any REST focused handler class |
| Status code not set correctly | Handler returns a plain object instead of ResponseEntity | Return ResponseEntity when the status code needs explicit control |
| Advice applies to unintended controllers | No scoping attribute set on the class | Use basePackages or assignableTypes to narrow the scope |

> **Note**
> 
> For any REST API reach for RestControllerAdvice directly rather than combining ControllerAdvice with a separate ResponseBody annotation.

---

## 12. Testing, Performance & Security

### Testing

Test that each handled exception returns valid JSON with the expected status code and error body shape across multiple different controllers.

### Performance

RestControllerAdvice has the same negligible overhead as ControllerAdvice. It only activates when an exception is thrown.

### Security

The generic catch all handler should always return a sanitized message. Detailed exception information belongs in server side logs only.

---

## 13. Best Practices

- Use RestControllerAdvice by default for any REST API error handling
- Return a consistent ErrorResponse DTO from every handler method
- Use ResponseEntity whenever precise status code control is needed
- Keep a generic Exception handler as a final safety net
- Avoid mixing plain ControllerAdvice and RestControllerAdvice in the same app

### Key Takeaway

1. RestControllerAdvice combines ControllerAdvice with ResponseBody
2. It guarantees handler return values serialize directly as JSON
3. It is the standard choice for global exception handling in REST APIs
4. ResponseEntity still works for full status code and body control

