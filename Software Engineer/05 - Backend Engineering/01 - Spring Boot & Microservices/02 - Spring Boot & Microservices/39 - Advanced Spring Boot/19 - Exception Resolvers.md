# Exception Resolvers

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-exception-resolvers

*An exception resolver translates an exception thrown during request processing into a proper HTTP error response instead of letting it crash the request unhandled.*

![An exception thrown and passed through a resolver chain until a matching resolver produces an error response](../images/spring-boot-microservices-a-to-z-exception-resolvers/1788509903364-90221001.png)

---

## 1. What is an Exception Resolver?

HandlerExceptionResolver is the Spring MVC mechanism that catches an exception and turns it into a response.

Every exception thrown from a controller or interceptor eventually passes through this mechanism.

The familiar ExceptionHandler and ControllerAdvice annotations are built directly on top of this same interface.

> 💡 **Definition**
> 
> An exception resolver is a HandlerExceptionResolver implementation that converts an exception into an HTTP response. DispatcherServlet catches any exception a controller throws and passes it through a chain of registered resolvers until one produces a result. ExceptionHandlerExceptionResolver is the specific resolver that powers the familiar ExceptionHandler annotation most applications use directly.

---

## 2. Why Exception Resolvers Matter

Wrapping every controller method in its own try catch block for error handling creates repeated inconsistent code.

A centralized exception resolver produces one consistent error response format across an entire API.

### What Exception Resolvers Enable

- One consistent error response format across every endpoint in an application
- Mapping a specific domain exception to exactly the HTTP status code it deserves
- Hiding internal exception details from clients while still logging the full detail
- Centralized exception handling logic instead of repeated try catch blocks everywhere

---

## 3. Analogy: The Emergency Response Dispatcher

An emergency dispatcher determines which specific response team to send based on the type of call rather than every caller needing to know who to contact.

> 💡 **Analogy**
> 
> An emergency dispatcher receives a call and determines exactly which response team to send based on what kind of emergency it is. The caller never needs to know which specific department handles a fire versus a medical emergency. An exception resolver plays that same role inside an application. Whatever exception is thrown the resolver determines exactly which response to send back without the original calling code needing to know that logic itself.

![An emergency dispatcher routing a call to the fire team or medical team based on the type of emergency](../images/spring-boot-microservices-a-to-z-exception-resolvers/1788509904531-246254684.png)

---

## 4. Core Concepts

A low level interface and a high level annotation both share the same underlying resolution contract.

### 4.1 The HandlerExceptionResolver Interface

resolveException is the single method every resolver implements returning either a ModelAndView or null to pass along.

### 4.2 ExceptionHandlerExceptionResolver

This specific built in resolver scans for ExceptionHandler annotated methods and is what most applications interact with directly.

![The HandlerExceptionResolver interface and ExceptionHandlerExceptionResolver both sharing the same underlying resolution contract](../images/spring-boot-microservices-a-to-z-exception-resolvers/1788509905314-402316845.png)

---

## 5. How It Works

DispatcherServlet tries each registered resolver in order until one successfully produces a result.

1. A controller or interceptor throws an exception during request processing
2. DispatcherServlet catches that exception before it can crash the request entirely
3. Each registered resolver is tried in order and a null return means try the next one
4. The first resolver returning a non null result determines the final error response

![An exception caught by DispatcherServlet and passed through resolvers in order until one produces the final response](../images/spring-boot-microservices-a-to-z-exception-resolvers/1788509906047-673332686.png)

---

## 6. Architecture & Components

Spring Boot registers several resolvers by default each covering a different resolution strategy.

- ExceptionHandlerExceptionResolver handling methods annotated with ExceptionHandler
- ResponseStatusExceptionResolver handling exceptions annotated with ResponseStatus
- DefaultHandlerExceptionResolver handling common Spring MVC exceptions with sensible defaults
- A custom resolver that can be added to the chain for application specific needs

| Resolver | Handles |
|---|---|
| ExceptionHandlerExceptionResolver | Methods annotated with ExceptionHandler |
| ResponseStatusExceptionResolver | Exceptions annotated with ResponseStatus |
| DefaultHandlerExceptionResolver | Common built in Spring MVC exceptions |
| Custom HandlerExceptionResolver | Application specific resolution logic |

---

## 7. Setup & Configuration

A raw custom resolver implements the interface directly though most applications never need to go this low level.

**java**

```java
public class CustomExceptionResolver implements HandlerExceptionResolver {

    @Override
    public ModelAndView resolveException(HttpServletRequest request, HttpServletResponse response,
            Object handler, Exception ex) {
        if (ex instanceof OutOfStockException) {
            response.setStatus(409);
            return new ModelAndView();
        }
        return null;
    }
}
```

Returning null for anything other than OutOfStockException lets the chain continue trying the next registered resolver.

---

## 8. Basic Implementation

Most applications use ControllerAdvice with ExceptionHandler which is a far more convenient way to reach the same underlying mechanism.

**java**

```java
@ControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(OutOfStockException.class)
    public ResponseEntity<ErrorResponse> handleOutOfStock(OutOfStockException ex) {
        return ResponseEntity.status(409).body(new ErrorResponse(ex.getMessage()));
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<ErrorResponse> handleGeneric(Exception ex) {
        return ResponseEntity.status(500).body(new ErrorResponse("Internal error"));
    }
}
```

Every controller in the application now produces a consistent JSON error body without any individual controller writing its own try catch block.

---

## 9. Advanced Concepts

Resolution follows careful rules about specificity and chain continuation.

### 9.1 Most Specific Handler Wins

When several ExceptionHandler methods could match Spring chooses the one whose declared exception type is closest to the actual thrown exception.

### 9.2 Passing Through The Chain

A resolver returning null explicitly signals that the next resolver in the chain should be tried instead.

![An exception matched to the most specific handler method available whether an exact match or a parent exception type](../images/spring-boot-microservices-a-to-z-exception-resolvers/1788509906848-899052.png)

---

## 10. Practical / Real-World Usage

Centralized exception resolution shapes how an entire API communicates failure to its clients.

- A consistent JSON error body format used identically across every endpoint
- Mapping specific domain exceptions like OutOfStockException to their correct HTTP status code
- Hiding internal stack trace details from clients while logging the full detail server side
- A fallback generic handler catching anything not specifically anticipated

![A REST API producing a consistent JSON error format mapping domain exceptions to status codes and hiding internal details from clients](../images/spring-boot-microservices-a-to-z-exception-resolvers/1788509907514-662973049.png)

---

## 11. Error Handling & Troubleshooting

Most exception resolver bugs come from an unmatched exception type or an unhelpful fallback.

| Problem | Likely Cause | Fix |
|---|---|---|
| A client sees a raw generic error page | No resolver matched the specific exception type that was thrown | Add a handler for that exception type or verify a broad fallback handler exists |
| The wrong handler method runs for an exception | A less specific handler was registered ahead of a more specific one | Rely on Spring's own specificity rules rather than manual ordering tricks |
| Internal details leak into a client facing response | A generic handler returned the raw exception message directly | Return a sanitized message to clients while logging the full detail separately |
| A custom resolver seems to have no effect | It always returned null even for exceptions it was meant to handle | Confirm the resolver returns a non null result for the cases it should own |

> **Note**
> 
> Returning null from every branch of a custom resolver effectively disables it entirely letting every exception fall through to the next resolver or ultimately an unhandled default error page.

---

## 12. Testing Performance & Security

### Testing

Test that each specific exception type produces its intended status code and error body through a real controller invocation.

### Performance

Exception resolution only runs on the failure path so it has no meaningful cost on the far more common successful request.

### Security

Never return a raw stack trace or internal exception message directly to a client in a production environment.

---

## 13. Best Practices

- Use ControllerAdvice with ExceptionHandler rather than a raw HandlerExceptionResolver for most needs
- Always include a broad fallback handler catching anything not specifically anticipated
- Return sanitized error messages to clients while logging full detail server side
- Map domain exceptions to the HTTP status code that best reflects their real meaning
- Keep error response format consistent across every endpoint in the application

### Key Takeaway

1. An exception resolver converts a thrown exception into a proper HTTP error response
2. ExceptionHandler and ControllerAdvice are the convenient high level entry point most applications use
3. Multiple resolvers form a chain tried in order until one produces a result
4. Centralized resolution keeps error responses consistent and hides internal details from clients

